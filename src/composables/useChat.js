import { computed, ref } from 'vue'
import { ElMessage } from 'element-plus'
import { sendChatMessage } from '@/api/chat'
import { ApiError, errorText, getToken } from '@/api/http'
import { initialMessages, quickChips } from '@/data/chat'

const MAX_LENGTH = 500

export function useChat(options = {}) {
  const { source = 'pc', requireAuth = false, notify } = options
  const tip =
    notify ||
    ((message, type = 'info') => ElMessage({ message, type, plain: true }))

  const messages = ref(initialMessages.map((m) => ({ ...m })))
  const draft = ref('')
  const sending = ref(false)
  const sessionId = ref(0)

  const chips = computed(() => quickChips)

  function pushBotMessage() {
    const msg = { from: 'bot', text: '', heart: true, products: [] }
    messages.value.push(msg)
    return messages.value[messages.value.length - 1]
  }

  async function send(text) {
    const content = (text ?? draft.value).trim()
    if (!content) {
      tip('先输入想问的内容吧', 'info')
      return
    }
    if (content.length > MAX_LENGTH) {
      tip('内容不能超过 500 字', 'warning')
      return
    }
    if (sending.value) return
    if (requireAuth && !getToken()) {
      tip('登录后才能和小蜜聊天哦', 'info')
      return
    }

    messages.value.push({ from: 'me', text: content, heart: false, products: [] })
    draft.value = ''

    sending.value = true
    const botMsg = pushBotMessage()
    let streamed = ''

    try {
      const result = await sendChatMessage({
        sessionId: sessionId.value,
        content,
        source,
        onEvent(event, data) {
          if (event === 'delta') {
            streamed += data?.text || ''
            botMsg.text = streamed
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
          }
        },
      })
      if (result?.sessionId) sessionId.value = result.sessionId
    } catch (err) {
      if (err?.name === 'AbortError') return
      const code = err instanceof ApiError ? err.code : -1
      botMsg.text = err?.message || errorText(code)
      botMsg.heart = false
      tip(botMsg.text, 'warning')
    } finally {
      if (!botMsg.text) botMsg.text = '今天也辛苦了，先歇一会儿吧'
      sending.value = false
    }
  }

  return { messages, draft, chips, send, sending, sessionId }
}