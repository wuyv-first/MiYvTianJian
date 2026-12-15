import { computed, ref } from 'vue'
import { ElMessage } from 'element-plus'
import { listChatMessages, listChatSessions, sendChatMessage } from '@/api/chat'
import { ApiError, errorText, isLoggedIn } from '@/api/http'
import { initialMessages, quickChips } from '@/data/chat'

const MAX_LENGTH = 500
const REPLY_POLL_TIMES = 8
const REPLY_POLL_GAP = 2500
const PERSIST_THROTTLE = 1200
const STREAM_TIMEOUT = 120000

const registry = new Map()

let leaving = false
if (typeof window !== 'undefined') {
  window.addEventListener('beforeunload', () => {
    leaving = true
  })
  window.addEventListener('pagehide', () => {
    leaving = true
  })
  window.addEventListener('pageshow', () => {
    leaving = false
  })
}

function isInterrupted(err) {
  if (leaving) return true
  if (err?.name === 'AbortError') return true
  return !(err instanceof ApiError) || err.code === -1 || err.code === -2
}

function isAuthError(err) {
  return err instanceof ApiError && (err.code === 40101 || err.code === 40102)
}

function readStore(storeKey) {
  try {
    const raw = localStorage.getItem(storeKey)
    if (!raw) return null
    const data = JSON.parse(raw)
    return data && typeof data === 'object' ? data : null
  } catch {
    return null
  }
}

function createState({ source, persist, requireAuth, onUnauthorized, tip }) {
  const storeKey = `miyu_chat_${source}`
  const saved = persist ? readStore(storeKey) : null

  const messages = ref(
    Array.isArray(saved?.messages) && saved.messages.length
      ? saved.messages.map((m) => ({ ...m }))
      : initialMessages.map((m) => ({ ...m })),
  )
  const draft = ref('')
  const sending = ref(false)
  const sessionId = ref(saved?.sessionId ? String(saved.sessionId) : '')
  const pending = ref(Boolean(saved?.pending))
  const chips = computed(() => quickChips)

  let restoring = null
  let persistTimer = null
  let recoverTimer = null

  function scheduleRecover() {
    if (!persist || recoverTimer) return
    recoverTimer = setTimeout(() => {
      recoverTimer = null
      restore()
    }, 1500)
  }

  function persistState() {
    if (!persist) return
    try {
      localStorage.setItem(
        storeKey,
        JSON.stringify({
          sessionId: sessionId.value,
          messages: messages.value.slice(-80),
          pending: pending.value,
        }),
      )
    } catch {}
  }

  function persistThrottled() {
    if (!persist) return
    if (persistTimer) return
    persistTimer = setTimeout(() => {
      persistTimer = null
      persistState()
    }, PERSIST_THROTTLE)
  }

  function pushBotMessage() {
    messages.value.push({ from: 'bot', text: '', heart: true, products: [] })
    return messages.value[messages.value.length - 1]
  }

  function toLocalMessage(m) {
    return {
      from: m.role === 'assistant' ? 'bot' : 'me',
      text: m.content || '',
      heart: m.role === 'assistant',
      products: [],
    }
  }

  function dropStuckPlaceholder() {
    const last = messages.value[messages.value.length - 1]
    if (last?.from === 'bot' && !last.text) messages.value.pop()
  }

  function adoptBackend(list) {
    messages.value = list.map(toLocalMessage)
    pending.value = false
    persistState()
  }

  function reset() {
    sessionId.value = ''
    pending.value = false
    messages.value = initialMessages.map((m) => ({ ...m }))
    persistState()
  }

  async function send(text, options = {}) {
    const image = options.image || ''
    const content = (text ?? draft.value).trim()
    if (!content && !image) {
      tip('先输入想问的内容吧', 'info')
      return false
    }
    if (content.length > MAX_LENGTH) {
      tip('内容不能超过 500 字', 'warning')
      return false
    }
    if (sending.value) return false
    if (requireAuth && !isLoggedIn()) {
      if (onUnauthorized) onUnauthorized()
      else tip('登录后才能和小蜜聊天哦', 'info')
      return false
    }
    if (restoring) await restoring

    messages.value.push({ from: 'me', text: content, image, heart: false, products: [] })
    draft.value = ''
    pending.value = true
    persistState()

    sending.value = true
    const botMsg = pushBotMessage()
    let streamed = ''
    let interrupted = false
    const controller = new AbortController()
    const watchdog = setTimeout(() => controller.abort(), STREAM_TIMEOUT)

    try {
      const result = await sendChatMessage({
        sessionId: sessionId.value || 0,
        content: content || (image ? '（我发了一张图片）' : content),
        source,
        signal: controller.signal,
        onEvent(event, data) {
          if (event === 'delta') {
            streamed += data?.text || ''
            botMsg.text = streamed
            persistThrottled()
          } else if (event === 'product') {
            botMsg.products = Array.isArray(data?.products) ? data.products : []
          } else if (event === 'done') {
            if (data?.full_text) botMsg.text = data.full_text
            botMsg.heart = !data?.safety_flag
          } else if (event === 'restart') {
            streamed = ''
            botMsg.text = ''
            botMsg.products = []
          } else if (event === 'error') {
            botMsg.text = errorText(data?.code)
            botMsg.heart = false
          } else if (event === 'session') {
            if (data?.id != null) {
              sessionId.value = String(data.id)
              persistState()
            }
          }
        },
      })
      if (result?.sessionId) sessionId.value = result.sessionId
      pending.value = false
      if (!botMsg.text) {
        botMsg.text = '今天也辛苦了，先歇一会儿吧'
        botMsg.heart = true
      }
      persistState()
      return true
    } catch (err) {
      if (isAuthError(err)) {
        messages.value.splice(messages.value.indexOf(botMsg), 1)
        pending.value = false
        persistState()
        if (onUnauthorized) onUnauthorized()
        else tip('登录已失效，请重新登录', 'warning')
        return false
      }
      if (isInterrupted(err)) {
        interrupted = true
        persistState()
        scheduleRecover()
        return false
      }
      botMsg.text = err?.message || errorText(err instanceof ApiError ? err.code : -1)
      botMsg.heart = false
      pending.value = false
      tip(botMsg.text, 'warning')
      persistState()
      return false
    } finally {
      sending.value = false
      if (interrupted) {
        if (!botMsg.text) {
          messages.value.splice(messages.value.indexOf(botMsg), 1)
          persistState()
        }
      }
    }
  }

  async function pollReply(sid) {
    for (let i = 0; i < REPLY_POLL_TIMES; i += 1) {
      try {
        const list = await listChatMessages(sid)
        if (Array.isArray(list) && list.length && list[list.length - 1]?.role === 'assistant') {
          adoptBackend(list)
          return
        }
      } catch (err) {
        if (isAuthError(err)) {
          onUnauthorized?.()
          return
        }
        if (err instanceof ApiError && err.code === 40403) {
          reset()
          return
        }
        break
      }
      if (i < REPLY_POLL_TIMES - 1) await new Promise((r) => setTimeout(r, REPLY_POLL_GAP))
    }
    pending.value = false
    dropStuckPlaceholder()
    persistState()
  }

  async function doRestore() {
    if (!persist) return 'ok'
    if (!isLoggedIn()) return 'guest'
    if (sending.value) return 'ok'

    if (pending.value) {
      let sid = sessionId.value
      if (!sid) {
        try {
          const sessions = await listChatSessions({ pageNum: 1, pageSize: 1 })
          const latest = Array.isArray(sessions) ? sessions[0] : null
          if (latest?.id != null) {
            sid = String(latest.id)
            sessionId.value = sid
          }
        } catch (err) {
          if (isAuthError(err)) {
            onUnauthorized?.()
            return 'unauthorized'
          }
        }
      }
      if (sid) {
        const last = messages.value[messages.value.length - 1]
        if (!last || last.from !== 'bot' || last.text) pushBotMessage()
        await pollReply(sid)
        return 'ok'
      }
      pending.value = false
      dropStuckPlaceholder()
      persistState()
      return 'ok'
    }

    const localCached = messages.value.length > 1

    if (sessionId.value) {
      if (localCached) return 'ok'
      try {
        const list = await listChatMessages(sessionId.value)
        if (Array.isArray(list) && list.length) adoptBackend(list)
        return 'ok'
      } catch (err) {
        if (isAuthError(err)) {
          onUnauthorized?.()
          return 'unauthorized'
        }
        if (err instanceof ApiError && err.code === 40403) reset()
        return 'ok'
      }
    }

    if (localCached) return 'ok'

    try {
      const sessions = await listChatSessions({ pageNum: 1, pageSize: 1 })
      const latest = Array.isArray(sessions) ? sessions[0] : null
      if (latest?.id != null) {
        sessionId.value = String(latest.id)
        const list = await listChatMessages(sessionId.value)
        if (Array.isArray(list) && list.length) adoptBackend(list)
      }
    } catch (err) {
      if (isAuthError(err)) {
        onUnauthorized?.()
        return 'unauthorized'
      }
    }
    return 'ok'
  }

  async function restore() {
    if (restoring) return restoring
    restoring = doRestore()
    try {
      return await restoring
    } finally {
      restoring = null
    }
  }

  return { messages, draft, chips, send, sending, sessionId, pending, restore, reset }
}

export function clearChatState(source = 'app') {
  const state = registry.get(source)
  if (state) {
    state.reset()
    registry.delete(source)
  }
  try {
    localStorage.removeItem(`miyu_chat_${source}`)
  } catch {}
}

export function useChat(options = {}) {
  const { source = 'pc', requireAuth = false, notify, onUnauthorized, persist = false } = options
  const tip =
    notify ||
    ((message, type = 'info') => ElMessage({ message, type, plain: true }))

  let state = persist ? registry.get(source) : null
  if (!state) {
    state = createState({ source, persist, requireAuth, onUnauthorized, tip })
    if (persist) registry.set(source, state)
  }

  return {
    messages: state.messages,
    draft: state.draft,
    chips: state.chips,
    send: state.send,
    sending: state.sending,
    sessionId: state.sessionId,
    pending: state.pending,
    restore: state.restore,
    reset: state.reset,
  }
}