<template>
  <div class="page">
    <div v-if="!narrow" class="viewport">
      <StageCanvas :scale="scale">
        <SiteHeader
          :brand="brand"
          :navs="navs"
          active-path="/pc/products"
          :lifted="true"
          @nav="goNav"
          @open-qr="qrOpen = true"
        />

        <el-button class="back" text @click="router.push('/pc/products')">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M15 5l-7 7 7 7" />
          </svg>
          <span>返回列表</span>
        </el-button>

        <div class="detail-photo">
          <img :src="product.photo" :alt="product.name" />
          <span class="d-tag">
            {{ product.tag }}
          </span>
        </div>

        <div class="detail-info">
          <h2 class="d-name">{{ product.name }}</h2>
          <p class="d-desc">{{ product.desc }}</p>

          <p class="d-price">
            <span class="cur">¥</span>
            <span class="num">{{ product.price }}</span>
          </p>

          <div class="d-meta">
            <span class="meta-item">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                <circle cx="12" cy="12" r="10" />
                <path d="M12 6v6l4 2" />
              </svg>
              <span>现萃现做</span>
            </span>
            <span class="meta-item">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                <path d="M12 2l3 7h7l-5.5 4 2 7-6.5-4.5-6.5 4.5 2-7L2 9h7z" />
              </svg>
              <span>好评推荐</span>
            </span>
            <span class="meta-item">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                <path d="M12 21s-7-5.5-7-11a4 4 0 017-2.6A4 4 0 0119 10c0 5.5-7 11-7 11z" />
              </svg>
              <span>甜蜜口感</span>
            </span>
          </div>

          <div class="d-spec">
            <p class="spec-row"><span class="spec-k">规格</span><span class="spec-v">{{ product.spec }}</span></p>
            <p class="spec-row"><span class="spec-k">甜度</span><span class="spec-v">标准 / 三分 / 无糖</span></p>
            <p class="spec-row"><span class="spec-k">温度</span><span class="spec-v">热饮 / 常温 / 少冰</span></p>
          </div>

          <div class="d-review">
            <p class="review-head">
              <span class="review-score">4.9</span>
              <span class="review-star">★★★★★</span>
              <span class="review-count">128 条评价</span>
            </p>
            <p class="review-quote">“焦糖香很足，三分糖刚刚好，喝完心情都变甜了。”</p>
          </div>

          <div class="d-actions">
            <el-button class="btn-primary" @click="orderApp">
              请用 APP 下单
            </el-button>
            <el-button class="btn-secondary" @click="orderApp">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                <path d="M6 6L18 18M6 18l12-12" />
                <circle cx="6" cy="6" r="2" />
                <circle cx="18" cy="18" r="2" />
              </svg>
              分享给 TA
            </el-button>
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
import { onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'

import { brand, navs } from '@/data/site'
import { features } from '@/data/features'
import { fallbackProducts as productList } from '@/data/products'
import { getProduct } from '@/api/products'

import { useStageScale } from '@/composables/useStageScale'

import StageCanvas from '@/components/pc/StageCanvas.vue'
import SiteHeader from '@/components/pc/SiteHeader.vue'
import FeatureBar from '@/components/pc/FeatureBar.vue'
import NarrowHint from '@/components/pc/NarrowHint.vue'
import AppDownloadDialog from '@/components/pc/AppDownloadDialog.vue'

const route = useRoute()
const router = useRouter()
const { scale, narrow } = useStageScale()
const qrOpen = ref(false)

const product = ref({
  id: route.params.id,
  name: '',
  desc: '',
  price: '0.00',
  photo: '',
  tag: '今日推荐',
  spec: '中杯 500ml',
})

function mapProduct(p) {
  return {
    id: p.id,
    name: p.name || '',
    desc: p.healing_desc || p.description || '',
    price: Number(p.price ?? 0).toFixed(2),
    photo: p.image || p.cover || '',
    tag: '今日推荐',
    spec: p.spec || '中杯 500ml',
  }
}

onMounted(async () => {
  try {
    const data = await getProduct(route.params.id)
    if (!data) throw new Error('not found')
    product.value = mapProduct(data)
  } catch {
    const fallback = productList.find((p) => Number(p.id) === Number(route.params.id))
    if (fallback) product.value = mapProduct(fallback)
  }
})

function goNav(path) {
  router.push(path)
}

function orderApp() {
  ElMessage({ message: 'PC 端暂不支持下单，请使用手机 APP 下单', type: 'warning', plain: true })
  qrOpen.value = true
}
</script>

<style scoped src="../styles/views/PcDetail.css"></style>