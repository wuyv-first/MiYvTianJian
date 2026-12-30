<template>
  <div class="chat" :class="{ full, enterable }" @click="onClick">
    <img class="chat-peach" :src="chatPeach" alt="" />
    <img class="chat-flower" :src="chatFlower" alt="" />

    <h2 class="chat-title">蜜语</h2>
    <IconHeart class="chat-heart" />
    <p class="chat-sub">和我聊聊吧，关于甜，关于生活</p>

    <div v-if="full" class="chat-ops">
      <button class="chat-op" type="button" :disabled="sending" @click.stop="emit('new-session')">
        新对话
      </button>
      <button class="chat-op" type="button" :disabled="sending" @click.stop="openHistory">
        历史
      </button>
    </div>

    <div ref="listRef" class="msgs">
      <template v-for="(m, i) in messages" :key="i">
        <div class="bubble" :class="m.from === 'bot' ? 'b1' : 'b2'">
          <span>{{ m.text }}</span>
          <IconHeart v-if="m.heart && !m.failed" class="ico-heart" />
        </div>
        <div v-if="full && m.from === 'bot' && m.failed" class="failops">
          <button class="failbtn" type="button" :disabled="sending" @click.stop="emit('retry')">
            重试
          </button>
          <button
            class="failbtn ghost"
            type="button"
            :disabled="sending"
            @click.stop="emit('rollback')"
          >
            撤回
          </button>
        </div>
      </template>

      <div v-if="full && !hasUserMsg" class="chat-empty">
        <div class="chat-empty-t">今天想聊点什么？</div>
        <button
          v-for="q in guides"
          :key="q"
          class="chat-empty-card"
          type="button"
          @click="onAction(q)"
        >
          <span class="chat-empty-dot"></span>{{ q }}
        </button>
      </div>
    </div>

    <div class="input">
      <input
        :value="modelValue"
        class="inp"
        type="text"
        :readonly="enterable"
        placeholder="输入你的问题..."
        @input="$emit('update:modelValue', $event.target.value)"
        @keyup.enter="$emit('send')"
      />
      <button class="send" type="button" @click="onAction()">
        <svg viewBox="0 0 24 24" fill="currentColor">
          <path d="M21 3L2.5 10.2l7.1 2.9L12.4 21z" />
        </svg>
      </button>
    </div>

    <div class="chips">
      <button
        v-for="c in chips"
        :key="c"
        class="chip"
        type="button"
        @click="onAction(c)"
      >
        {{ c }}
      </button>
    </div>

    <div v-if="full && historyOpen" class="hist-mask" @click.self="emit('close-history')">
      <div class="hist">
        <div class="hist-head">
          <span class="hist-title">聊天记录</span>
          <button class="hist-close" type="button" @click="emit('close-history')">×</button>
        </div>
        <div v-if="historyLoading" class="hist-tip">正在翻找以前的对话…</div>
        <div v-else-if="!sessions.length" class="hist-tip">还没有聊过的记录</div>
        <div v-else class="hist-list">
          <button
            v-for="s in sessions"
            :key="s.id"
            class="hist-item"
            :class="{ on: String(s.id) === String(sessionId) }"
            type="button"
            @click="emit('pick-session', s.id)"
          >
            <span class="hist-item-title">{{ s.title || '未命名对话' }}</span>
            <span class="hist-item-last">{{ s.last_message || '还没有消息' }}</span>
            <span class="hist-item-time">{{ timeText(s.last_message_time) }}</span>
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, nextTick, ref, watch } from 'vue'
import IconHeart from '@/components/icons/IconHeart.vue'
import chatPeach from '@/assets/bg/chat-peach.png'
import chatFlower from '@/assets/bg/chat-flower.png'

const props = defineProps({
  messages: { type: Array, required: true },
  chips: { type: Array, required: true },
  modelValue: { type: String, default: '' },
  full: { type: Boolean, default: false },
  enterable: { type: Boolean, default: false },
  sending: { type: Boolean, default: false },
  historyOpen: { type: Boolean, default: false },
  historyLoading: { type: Boolean, default: false },
  sessions: { type: Array, default: () => [] },
  sessionId: { type: [String, Number], default: '' },
})

const emit = defineEmits([
  'update:modelValue',
  'send',
  'enter',
  'new-session',
  'open-history',
  'close-history',
  'pick-session',
  'retry',
  'rollback',
])

function openHistory() {
  if (props.sending) return
  emit('open-history')
}

function timeText(value) {
  if (!value) return ''
  const d = new Date(value)
  if (Number.isNaN(d.getTime())) return ''
  const pad = (n) => String(n).padStart(2, '0')
  const now = new Date()
  const sameDay =
    d.getFullYear() === now.getFullYear() &&
    d.getMonth() === now.getMonth() &&
    d.getDate() === now.getDate()
  if (sameDay) return `${pad(d.getHours())}:${pad(d.getMinutes())}`
  return `${d.getMonth() + 1}-${pad(d.getDate())}`
}

const guides = ['说说今天的心情', '帮我挑一杯', '想低糖一点']

const hasUserMsg = computed(() => props.messages.some((m) => m.from === 'me'))

const listRef = ref(null)

function onClick() {
  if (props.enterable) emit('enter')
}

function onAction(chip) {
  if (props.enterable) {
    emit('enter')
    return
  }
  emit('send', chip)
}

watch(
  () => props.messages.length,
  () => {
    nextTick(() => {
      const el = listRef.value
      if (el) el.scrollTop = el.scrollHeight
    })
  },
)
</script>

<style scoped src="../../styles/components/pc/ChatPanel.css"></style>