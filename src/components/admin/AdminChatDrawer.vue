<template>
  <el-drawer
    :model-value="!!user"
    direction="rtl"
    size="420px"
    :with-header="false"
    :destroy-on-close="true"
    @close="$emit('close')"
  >
    <div v-if="user" class="chat-drawer">
      <div class="chat-head">
        <el-avatar :size="42" :src="user.avatar || ''">{{ (user.nickname || '顾')[0] }}</el-avatar>
        <div class="chat-head-info">
          <div class="chat-name">{{ user.nickname || '顾客' }}</div>
          <div class="chat-sub">{{ user.phoneMask || '顾客消息会话' }}</div>
        </div>
        <el-button text class="chat-clear" @click="$emit('clear')">全部已处理</el-button>
      </div>

      <div class="chat-body">
        <div
          v-for="m in messages"
          :key="m.id"
          class="chat-row"
          :class="m.from === 'user' ? 'other' : 'me'"
        >
          <div class="chat-bubble">{{ m.text }}</div>
          <div class="chat-meta">
            <span>{{ m.time }}</span>
            <span v-if="m.from === 'user' && !m.handled" class="chat-flag">待回复</span>
          </div>
        </div>
        <div v-if="!messages.length" class="chat-empty">暂无消息，可主动给该顾客发送消息</div>
      </div>

      <div class="chat-input">
        <el-input
          v-model="draft"
          type="textarea"
          :rows="2"
          resize="none"
          placeholder="回复该顾客…"
          @keyup.enter.prevent="submit"
        />
        <el-button type="primary" :loading="sending" @click="submit">发送</el-button>
      </div>
    </div>
  </el-drawer>
</template>

<script setup>
import { ref, watch } from 'vue'

const props = defineProps({
  user: { type: Object, default: null },
  messages: { type: Array, default: () => [] },
  sending: { type: Boolean, default: false },
})

const emit = defineEmits(['close', 'send', 'clear'])

const draft = ref('')

watch(
  () => props.user?.userId,
  () => {
    draft.value = ''
  },
)

function submit() {
  const text = draft.value.trim()
  if (!text) return
  emit('send', text)
  draft.value = ''
}
</script>

<style scoped src="../../styles/components/admin/AdminChatDrawer.css"></style>