<template>
  <div class="page">
    <div v-if="!narrow" class="viewport">
      <StageCanvas :scale="scale">
        <SiteHeader
          :brand="brand"
          :navs="navs"
          active-path="/pc"
          @nav="goNav"
          @open-qr="qrOpen = true"
        />

        <div class="onboard">
          <div class="ob-left">
            <p class="ob-title">遇见更好的自己</p>
            <p class="ob-sub">温柔陪你记录日常的小确幸</p>

            <div class="steps">
              <div v-for="(step, idx) in steps" :key="step.key" class="step" :class="{ on: idx === currentStep, done: idx < currentStep }">
                <span class="s-num">{{ idx + 1 }}</span>
                <div class="s-body">
                  <p class="s-name">{{ step.label }}</p>
                  <p class="s-desc">{{ step.desc }}</p>
                </div>
                <span v-if="idx < steps.length - 1" class="s-line" />
              </div>
            </div>

            <div class="ob-actions">
              <button class="btn-ghost" type="button" @click="router.push('/pc')">跳过，直接进入</button>
            </div>
          </div>

          <div class="ob-right">
            <div class="form-card">
              <template v-if="currentStep === 0">
                <p class="fc-title">你好，请告诉我怎么称呼你</p>
                <input v-model="nickname" class="fc-input" type="text" maxlength="12" placeholder="最多 12 个字" />
                <button class="btn-primary" type="button" :disabled="!nickname.trim()" @click="nextStep">下一步</button>
              </template>

              <template v-else-if="currentStep === 1">
                <p class="fc-title">你今天的心情是？</p>
                <div class="emotion-grid">
                  <button
                    v-for="e in emotions"
                    :key="e.label"
                    class="emo-btn"
                    :class="{ on: emotion === e.label }"
                    type="button"
                    :style="{ '--emo-bg': e.bg }"
                    @click="emotion = e.label"
                  >
                    <span class="emo-ico" :style="{ background: e.bg }">{{ e.ico }}</span>
                    <span class="emo-lbl">{{ e.label }}</span>
                  </button>
                </div>
                <button class="btn-primary" type="button" :disabled="!emotion" @click="nextStep">下一步</button>
              </template>

              <template v-else>
                <p class="fc-title">建档完成 ✨</p>
                <p class="fc-desc">你好，{{ nickname || '蜜语朋友' }}！<br />我会陪你度过每一个甜蜜的日子。</p>
                <button class="btn-primary" type="button" @click="finish">开始体验</button>
              </template>
            </div>
          </div>
        </div>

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
import { ElMessage } from 'element-plus'

import { brand, navs } from '@/data/site'
import { features } from '@/data/features'

import { useStageScale } from '@/composables/useStageScale'

import StageCanvas from '@/components/pc/StageCanvas.vue'
import SiteHeader from '@/components/pc/SiteHeader.vue'
import FeatureBar from '@/components/pc/FeatureBar.vue'
import NarrowHint from '@/components/pc/NarrowHint.vue'
import AppDownloadDialog from '@/components/pc/AppDownloadDialog.vue'

const router = useRouter()
const { scale, narrow } = useStageScale()
const qrOpen = ref(false)

const nickname = ref('')
const emotion = ref('')
const currentStep = ref(0)

const steps = [
  { key: 'nickname', label: '起个昵称', desc: '让我记住你' },
  { key: 'mood', label: '今天心情', desc: '告诉我你的状态' },
  { key: 'done', label: '开始陪伴', desc: '甜蜜旅程启程' },
]

const emotions = [
  { label: '开心', ico: '😊', bg: '#fde9d8' },
  { label: '平静', ico: '😊', bg: '#e2e9f4' },
  { label: '温暖', ico: '☕', bg: '#fef3d6' },
  { label: '治愈', ico: '🌿', bg: '#e8f4e8' },
  { label: '怀念', ico: '📖', bg: '#efe4d8' },
  { label: '期待', ico: '✨', bg: '#fde2dd' },
]

function goNav(path) { router.push(path) }
function nextStep() { currentStep.value++ }
function finish() {
  localStorage.setItem('miyu_nickname', nickname.value || '')
  ElMessage.success('欢迎加入蜜语甜间')
  router.push('/pc')
}
</script>

<style scoped src="../styles/views/PcOnboarding.css"></style>
