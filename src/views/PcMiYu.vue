<template>
  <div class="page">
    <div v-if="!narrow" class="viewport">
      <StageCanvas :scale="scale">
        <SiteHeader
          :brand="brand"
          :navs="navs"
          active-path="/pc/miyu"
          :lifted="true"
          @nav="goNav"
          @open-qr="qrOpen = true"
        />

        <ChatPanel
          v-model="draft"
          :messages="messages"
          :chips="chips"
          :sending="sending"
          :session-id="sessionId"
          :history-open="historyOpen"
          :history-loading="historyLoading"
          :sessions="sessions"
          full
          @send="send"
          @new-session="startNew"
          @open-history="openHistory"
          @close-history="historyOpen = false"
          @pick-session="pickSession"
          @retry="doRetry"
          @rollback="doRollback"
        />

        <FeatureBar :features="features" />
      </StageCanvas>
    </div>

    <NarrowHint v-else />
    <AppDownloadDialog v-model="qrOpen" />
  </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'

import { brand, navs } from '@/data/site'
import { features } from '@/data/features'

import { isLoggedIn, clearSession } from '@/api/http'
import { listChatSessions } from '@/api/chat'
import { useStageScale } from '@/composables/useStageScale'
import { useChat } from '@/composables/useChat'

import StageCanvas from '@/components/pc/StageCanvas.vue'
import SiteHeader from '@/components/pc/SiteHeader.vue'
import ChatPanel from '@/components/pc/ChatPanel.vue'
import FeatureBar from '@/components/pc/FeatureBar.vue'
import NarrowHint from '@/components/pc/NarrowHint.vue'
import AppDownloadDialog from '@/components/pc/AppDownloadDialog.vue'

const router = useRouter()
const { scale, narrow } = useStageScale()

function requireLogin() {
  ElMessage({ message: '请先登录后再聊', type: 'info', plain: true })
  router.push({ path: '/pc/login', query: { redirect: '/pc/miyu' } })
}

const {
  messages,
  draft,
  chips,
  send,
  sending,
  sessionId,
  restore,
  retry,
  rollback,
  newSession,
  switchSession,
} = useChat({
  source: 'pc',
  persist: true,
  requireAuth: true,
  onUnauthorized: () => requireLogin(),
})
const qrOpen = ref(false)

const historyOpen = ref(false)
const historyLoading = ref(false)
const sessions = ref([])

function tip(message) {
  ElMessage({ message, type: 'info', plain: true })
}

async function openHistory() {
  if (sending.value) {
    tip('小蜜正在回复，稍等一下')
    return
  }
  historyOpen.value = true
  historyLoading.value = true
  try {
    const list = await listChatSessions({ pageNum: 1, pageSize: 30 })
    sessions.value = Array.isArray(list) ? list : []
  } catch (err) {
    sessions.value = []
    if (err?.code === 40101 || err?.code === 40102) {
      clearSession()
      requireLogin()
    } else {
      tip(err?.message || '记录加载失败，请稍后重试')
    }
  } finally {
    historyLoading.value = false
  }
}

async function pickSession(id) {
  if (sending.value) {
    tip('小蜜正在回复，稍等一下')
    return
  }
  const ok = await switchSession(id)
  if (!ok) return
  historyOpen.value = false
}

function startNew() {
  if (sending.value) {
    tip('小蜜正在回复，稍等一下')
    return
  }
  if (messages.value.length <= 1 && !sessionId.value) {
    tip('已经是新的对话了')
    return
  }
  newSession()
  tip('已开始新对话')
}

async function doRetry() {
  const result = await retry()
  if (result === 'waiting') {
    tip('小蜜还在慢慢回，稍等一会儿再看')
    return
  }
  if (!result) {
    tip('重试没成功，稍后再试试吧')
    return
  }
  tip(result === 'recovered' ? '回复已经找回来了' : '已重新发送')
}

function doRollback() {
  const text = rollback()
  if (text === false) {
    tip(sending.value ? '等小蜜回完再撤回吧' : '这条已经撤不回了')
    return
  }
  tip(text ? '已撤回，可以重新编辑再发' : '已撤回这条提问')
}

onMounted(async () => {
  if (!isLoggedIn()) {
    clearSession()
    requireLogin()
    return
  }
  await restore()
})

function goNav(path) {
  if (router.currentRoute.value.path !== path) router.push(path)
}
</script>

<style scoped src="../styles/views/PcMiYu.css"></style>