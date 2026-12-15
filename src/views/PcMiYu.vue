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
          full
          @send="send"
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

const { messages, draft, chips, send, restore } = useChat({
  source: 'pc',
  persist: true,
  requireAuth: true,
  onUnauthorized: () => requireLogin(),
})
const qrOpen = ref(false)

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