<template>
  <div class="sv">
    <div class="sv-bg"></div>

    <div class="sv-head">
      <span class="sv-back m-tap" @click="back"><van-icon name="arrow-left" /></span>
      <span class="sv-title m-hand">联系管理员</span>
    </div>

    <div class="sv-admin">
      <img class="sv-avatar" :src="avatar" alt="" />
      <div class="sv-admin-info">
        <div class="sv-admin-name m-hand">甜小蜜 · 店长</div>
        <div class="sv-admin-sub">
          <span class="sv-dot"></span>在线 · 通常 1 分钟内回复
        </div>
      </div>
      <span class="sv-admin-tag">官方</span>
    </div>

    <div class="sv-chat" ref="chatBox">
      <div class="sv-tip">今天 14:20 · 门店服务会话</div>
      <div v-if="messages.length" class="sv-fill"></div>
      <div
        v-for="m in messages"
        :key="m.id"
        class="sv-msg"
        :class="m.from === 'user' ? 'me' : 'other'"
      >
        <img v-if="m.from === 'admin'" class="sv-msg-av" :src="avatar" alt="" />
        <div class="sv-bubble-wrap">
          <div class="sv-bubble">{{ m.text }}</div>
          <div class="sv-time">{{ m.time }}</div>
        </div>
        <img v-if="m.from === 'user'" class="sv-msg-av me" :src="userAvatar" alt="" />
      </div>

      <div v-if="!messages.length" class="sv-empty">
        <div class="sv-empty-ic"><van-icon name="envelop-o" /></div>
        <div class="sv-empty-t m-hand">还没有对话哦</div>
        <div class="sv-empty-sub">有问题随时找店长，我们都在</div>
        <div class="sv-empty-note">
          <div class="sv-empty-note-row"><i>♥</i><span>少放糖、换配料，都可以直接说</span></div>
          <div class="sv-empty-note-row"><i>♥</i><span>配送慢或撒了杯，拍张照更快处理</span></div>
          <div class="sv-empty-note-row"><i>♥</i><span>营业时间 09:00 - 21:00，看到就回</span></div>
        </div>
      </div>
    </div>

    <div class="sv-quick">
      <span v-for="q in quicks" :key="q" class="sv-chip m-tap" @click="quickSend(q)">{{ q }}</span>
    </div>

    <div class="sv-inputbar">
      <input v-model="input" class="sv-input" maxlength="200" placeholder="说说遇到的问题…" @keydown.enter="send" />
      <span class="sv-send m-tap" @click="send"><van-icon name="guide-o" /></span>
    </div>
  </div>
</template>

<script setup>
import { computed, nextTick, onMounted, onUnmounted, ref, watch } from 'vue'
import { showSuccessToast } from 'vant'
import { useServiceStore } from '@/stores/service'
import { useBack } from '@/composables/useBack'

import avatar from '@/assets/deco/deer-avatar.png'
import userAvatar from '@/assets/deco/chat-user.png'

const back = useBack()
const store = useServiceStore()
const messages = computed(() => store.messages)
const input = ref('')
const chatBox = ref(null)
let timer = null

const quicks = ['少放了配料', '想改配送地址', '订单还没送到', '退款怎么处理']

async function send() {
  try {
    if (!(await store.send(input.value))) return
    input.value = ''
    await nextTick()
    scrollBottom()
    showSuccessToast('已发送给店长')
  } catch (e) {
    showSuccessToast(e.message || '发送失败')
  }
}
async function quickSend(t) {
  input.value = t
  await send()
}
function scrollBottom() {
  const el = chatBox.value
  if (!el) return
  if (el.scrollHeight > el.clientHeight + 4) {
    el.scrollTop = el.scrollHeight
    return
  }
  const doc = document.scrollingElement || document.documentElement
  window.scrollTo({ top: doc.scrollHeight, behavior: 'smooth' })
}

watch(
  () => messages.value.length,
  async () => {
    await nextTick()
    scrollBottom()
  },
)

onMounted(async () => {
  await store.load()
  await nextTick()
  scrollBottom()
  timer = setInterval(() => store.load(), 5000)
})

onUnmounted(() => {
  if (timer) clearInterval(timer)
})
</script>

<style scoped src="../../styles/views/app/AppService.css"></style>