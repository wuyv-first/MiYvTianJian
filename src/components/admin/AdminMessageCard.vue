<template>
  <section class="msg-card">
    <div class="card-head">
      <span class="card-title">顾客消息 <b>{{ unread }}</b></span>
      <span class="card-more" @click="$emit('clear')">清空会话 ›</span>
    </div>

    <div class="msg-chat">
      <div
        v-for="m in messages"
        :key="m.id"
        class="msg-row"
        :class="m.from === 'user' ? 'other' : 'me'"
      >
        <div class="msg-av">{{ m.from === 'user' ? '鹿' : '甜' }}</div>
        <div class="msg-main">
          <div class="msg-meta">
            <span class="msg-who">{{ m.from === 'user' ? '小鹿' : '甜小蜜' }}</span>
            <span class="msg-time">{{ m.time }}</span>
            <span v-if="m.from === 'user' && !m.handled" class="msg-flag">待回复</span>
          </div>
          <div class="msg-bubble">{{ m.text }}</div>
          <div v-if="m.from === 'user' && !m.handled" class="msg-ops">
            <span class="msg-op" @click="$emit('mark-handled', m.id)">标记已处理</span>
          </div>
        </div>
      </div>

      <div v-if="!messages.length" class="msg-empty">暂无顾客消息</div>
    </div>

    <div class="msg-input">
      <el-input
        :model-value="replyText"
        placeholder="回复顾客，例如：已经帮你重新做一杯啦～"
        @update:model-value="$emit('update:replyText', $event)"
        @keyup.enter="$emit('reply')"
      />
      <el-button type="primary" @click="$emit('reply')">发送回复</el-button>
    </div>
  </section>
</template>

<script setup>
defineProps({
  messages: { type: Array, required: true },
  unread: { type: Number, default: 0 },
  replyText: { type: String, default: '' },
})

defineEmits(['reply', 'clear', 'mark-handled', 'update:replyText'])
</script>

<style scoped src="../../styles/components/admin/AdminMessageCard.css"></style>