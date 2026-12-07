import { defineStore } from 'pinia'
import { computed, ref } from 'vue'
import { listServiceMessages, markServiceMessagesRead, sendServiceMessage } from '@/api/serviceMessages'

function fmt(t) {
  if (!t) return ''
  const s = String(t).replace('T', ' ')
  return s.length >= 16 ? s.slice(11, 16) : s
}

function toMsg(m) {
  return {
    id: m.id,
    from: m.role === 'user' ? 'user' : 'admin',
    text: m.content,
    time: fmt(m.created_time),
    handled: m.handled === 1,
  }
}

export const useServiceStore = defineStore('service', () => {
  const messages = ref([])
  const loaded = ref(false)
  const unread = computed(() => messages.value.filter((m) => m.from === 'user' && !m.handled).length)

  async function load() {
    try {
      const list = await listServiceMessages()
      messages.value = (list || []).map(toMsg)
      loaded.value = true
    } catch (e) {
      messages.value = []
    }
  }

  async function send(text) {
    const t = text.trim()
    if (!t) return false
    const msg = await sendServiceMessage(t)
    messages.value.push(toMsg(msg))
    return true
  }

  async function markRead() {
    try {
      await markServiceMessagesRead()
      messages.value = messages.value.map((m) => ({ ...m, handled: true }))
    } catch (e) {
      /* ignore */
    }
  }

  return { messages, loaded, unread, load, send, markRead }
})