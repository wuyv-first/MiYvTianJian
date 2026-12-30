import { computed, ref } from 'vue'
import { ElMessage } from 'element-plus'
import { listChatMessages, listChatSessions, sendChatMessage } from '@/api/chat'
import { ApiError, errorText, isLoggedIn } from '@/api/http'
import { initialMessages, quickChips } from '@/data/chat'

const MAX_LENGTH = 500
const REPLY_POLL_TIMES = 8
const REPLY_POLL_GAP = 2500
const RETRY_POLL_TIMES = 5
const RETRY_POLL_GAP = 1500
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

function isPageLeave() {
  return leaving
}

function isInterrupted(err) {
  if (isPageLeave()) return true
  if (err?.name === 'AbortError') return true
  return false
}

function isNetworkFailure(err) {
  if (err?.name === 'AbortError') return false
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
  const failedSession = ref(saved?.failedSession ? String(saved.failedSession) : '')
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
          failedSession: failedSession.value,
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
    if (last?.from === 'bot' && !last.text && !last.failed) messages.value.pop()
  }

  function adoptBackend(list) {
    messages.value = list.map(toLocalMessage)
    pending.value = false
    persistState()
  }

  function reset() {
    sessionId.value = ''
    pending.value = false
    failedSession.value = ''
    messages.value = initialMessages.map((m) => ({ ...m }))
    persistState()
  }

  function newSession() {
    reset()
    return true
  }

  function lastIndex(from) {
    for (let i = messages.value.length - 1; i >= 0; i -= 1) {
      if (messages.value[i].from === from) return i
    }
    return -1
  }

  async function switchSession(id) {
    if (!persist) return false
    if (sending.value) return false
    if (restoring) await restoring
    const sid = String(id)
    try {
      const list = await listChatMessages(sid)
      sessionId.value = sid
      failedSession.value = ''
      if (Array.isArray(list) && list.length) {
        adoptBackend(list)
      } else {
        pending.value = false
        messages.value = initialMessages.map((m) => ({ ...m }))
        persistState()
      }
      return true
    } catch (err) {
      if (isAuthError(err)) {
        onUnauthorized?.()
        return false
      }
      tip(err?.message || '会话加载失败，请稍后重试', 'warning')
      return false
    }
  }

  function findAskIndex(list, askText) {
    for (let i = list.length - 1; i >= 0; i -= 1) {
      const m = list[i]
      if (m?.role !== 'user') continue
      if (!askText) return i
      if ((m.content || '') === askText) return i
    }
    return -1
  }

  async function fetchLatestReply(sid, askText) {
    for (let i = 0; i < RETRY_POLL_TIMES; i += 1) {
      try {
        const list = await listChatMessages(sid)
        if (Array.isArray(list) && list.length) {
          const askIdx = findAskIndex(list, askText)
          if (askIdx >= 0) {
            const reply = list.slice(askIdx + 1).find((m) => m.role === 'assistant' && m.content)
            if (reply) return { list, pending: false }
          } else if (i >= 1) {
            return { list: null, pending: false }
          }
        } else if (i >= 1) {
          return { list: null, pending: false }
        }
      } catch (err) {
        if (isAuthError(err)) {
          onUnauthorized?.()
          return { list: null, pending: false }
        }
        if (err instanceof ApiError && err.code === 40403) return { list: null, pending: false }
      }
      if (i < RETRY_POLL_TIMES - 1) await new Promise((r) => setTimeout(r, RETRY_POLL_GAP))
    }
    return { list: null, pending: true }
  }

  async function retry() {
    if (sending.value) return false
    if (restoring) await restoring
    const idx = lastIndex('bot')
    const failedMsg = idx >= 0 ? messages.value[idx] : null
    if (!failedMsg?.failed) return false

    const userIdx = lastIndex('me')
    const userMsg = userIdx >= 0 ? messages.value[userIdx] : null

    sending.value = true
    try {
      const sid = failedSession.value || sessionId.value
      if (sid && userMsg) {
        const { list, pending: stillRunning } = await fetchLatestReply(sid, userMsg.text || '')
        if (list) {
          sessionId.value = sid
          failedSession.value = ''
          adoptBackend(list)
          return 'recovered'
        }
        if (stillRunning) return 'waiting'
      }

      if (!userMsg) return false
      const failedIdx = lastIndex('bot')
      if (failedIdx >= 0) messages.value.splice(failedIdx, 1)
      messages.value.splice(messages.value.indexOf(userMsg), 1)
      failedSession.value = ''
      persistState()
      sending.value = false
      const resent = await send(userMsg.text, { image: userMsg.image })
      return resent ? 'resent' : false
    } finally {
      sending.value = false
    }
  }

  function rollback() {
    if (sending.value) return false
    const idx = lastIndex('bot')
    if (idx < 0 || !messages.value[idx].failed) return false
    messages.value.splice(idx, 1)
    const userIdx = lastIndex('me')
    let restored = ''
    if (userIdx >= 0) {
      const userMsg = messages.value[userIdx]
      restored = userMsg.text || ''
      messages.value.splice(userIdx, 1)
      if (!userMsg.image && userMsg.text) draft.value = userMsg.text
    }
    failedSession.value = ''
    pending.value = false
    persistState()
    return restored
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
      botMsg.text = isNetworkFailure(err) ? '请求失败，请检查网络后重试' : err?.message || errorText(err instanceof ApiError ? err.code : -1)
      botMsg.heart = false
      botMsg.failed = true
      failedSession.value = sessionId.value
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

  return {
    messages,
    draft,
    chips,
    send,
    sending,
    sessionId,
    pending,
    restore,
    reset,
    retry,
    rollback,
    newSession,
    switchSession,
  }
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
    retry: state.retry,
    rollback: state.rollback,
    newSession: state.newSession,
    switchSession: state.switchSession,
  }
}