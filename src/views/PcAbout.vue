<template>
  <div class="page">
    <div v-if="!narrow" class="viewport">
      <StageCanvas :scale="scale">
        <SiteHeader
          :brand="brand"
          :navs="navs"
          active-path="/pc/about"
          :lifted="true"
          @nav="goNav"
          @open-qr="qrOpen = true"
        />

        <div class="page-title">
          <p class="pt-name">关于我们</p>
          <p class="pt-sub">一杯甜，一段温柔时光</p>
        </div>

        <div class="about-card">
          <p class="ac-quote">生活有点甜，好在有蜜语</p>
          <p class="ac-desc">
            蜜语甜间创立于 2021 年，是一家专注于手作茶饮与甜品的温暖小馆。
            我们相信，甜不只是味道，更是被认真对待的心情。
          </p>

          <div class="ac-points">
            <div v-for="p in points" :key="p.title" class="point">
              <span class="p-ico" :style="{ background: p.bg, color: p.color }">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" v-html="p.svg" />
              </span>
              <div>
                <p class="p-title">{{ p.title }}</p>
                <p class="p-desc">{{ p.desc }}</p>
              </div>
            </div>
          </div>

          <div class="ac-contact">
            <span>中央路店 · 每日 09:00 - 22:00</span>
            <span class="ac-tel">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                <path d="M6 3h3l2 5-2.5 1.5a12 12 0 006 6L16 13l5 2v3a2 2 0 01-2.2 2A17 17 0 013 4.2 2 2 0 012-2z" />
              </svg>
              400-826-1234
            </span>
          </div>
        </div>

        <div class="about-side">
          <div class="side-photo">
            <img :src="heroArt" alt="蜜语甜间" />
          </div>
          <div class="side-stats">
            <div v-for="s in stats" :key="s.label" class="s-item">
              <span class="s-num">{{ s.num }}</span>
              <span class="s-lbl">{{ s.label }}</span>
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

import { brand, navs } from '@/data/site'
import { features } from '@/data/features'
import heroArt from '@/assets/deco/hero-art.png'

import { useStageScale } from '@/composables/useStageScale'

import StageCanvas from '@/components/pc/StageCanvas.vue'
import SiteHeader from '@/components/pc/SiteHeader.vue'
import FeatureBar from '@/components/pc/FeatureBar.vue'
import NarrowHint from '@/components/pc/NarrowHint.vue'
import AppDownloadDialog from '@/components/pc/AppDownloadDialog.vue'

const router = useRouter()
const { scale, narrow } = useStageScale()
const qrOpen = ref(false)

const points = [
  {
    title: '手作现萃',
    desc: '每一杯都现点现做，不预制、不将就',
    bg: '#fde9d8',
    color: '#c07d3a',
    svg: '<path d="M6 8h9l1 10H7z"/><path d="M15 10h2a2 2 0 010 4h-2"/><path d="M9 4v2M12 3v3"/>',
  },
  {
    title: '严选食材',
    desc: '鲜果、鲜奶与当季茶叶，源头可溯',
    bg: '#e8f4e8',
    color: '#4a8a4a',
    svg: '<path d="M12 20c6-3 8-7 8-12-5 0-8 3-8 3s-3 6 0 9z"/><path d="M12 20c0-5-2-8-5-9"/>',
  },
  {
    title: '温柔陪伴',
    desc: '蜜语智能陪聊，记录你的每个心情',
    bg: '#fde2dd',
    color: '#b0453a',
    svg: '<path d="M12 20s-7-4.4-7-9.6A4 4 0 0112 7a4 4 0 017 3.4c0 5.2-7 9.6-7 9.6z"/>',
  },
]

const stats = [
  { num: '2021', label: '品牌创立' },
  { num: '12', label: '门店数量' },
  { num: '36万+', label: '甜蜜顾客' },
  { num: '4.9', label: '平均评分' },
]

function goNav(path) {
  if (router.currentRoute.value.path !== path) router.push(path)
}
</script>

<style scoped src="../styles/views/PcAbout.css"></style>