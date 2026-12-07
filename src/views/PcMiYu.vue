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
import { ref } from 'vue'
import { useRouter } from 'vue-router'

import { brand, navs } from '@/data/site'
import { features } from '@/data/features'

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
const { messages, draft, chips, send } = useChat()
const qrOpen = ref(false)

function goNav(path) {
  if (router.currentRoute.value.path !== path) router.push(path)
}
</script>

<style scoped src="../styles/views/PcMiYu.css"></style>
