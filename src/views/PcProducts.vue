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

        <div class="page-title">
          <p class="pt-name">全部商品</p>
          <p class="pt-sub">严选好味，等你挑选</p>
        </div>

        <div class="list-filters">
          <CategoryFilters :filters="filters" inline @pick="pickFilter" />
        </div>

        <div class="list-grid">
          <ProductCard
            v-for="(p, idx) in products"
            :key="p.id"
            :photo="p.photo"
            :tag="p.tag"
            :name="p.name"
            :desc="p.desc"
            :price="p.price"
            :note="p.note"
            :left="colLeft(idx)"
            :width="cardWidth"
            :style="{ top: rowTop(idx) + 'px' }"
            @order="orderApp"
            @open="goDetail(p.id)"
          />
        </div>

        <img class="side-sticker" :src="stickerCol" alt="" />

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
import { useProductFilter } from '@/composables/useProductFilter'

import StageCanvas from '@/components/pc/StageCanvas.vue'
import SiteHeader from '@/components/pc/SiteHeader.vue'
import CategoryFilters from '@/components/pc/CategoryFilters.vue'
import ProductCard from '@/components/pc/ProductCard.vue'
import FeatureBar from '@/components/pc/FeatureBar.vue'
import NarrowHint from '@/components/pc/NarrowHint.vue'
import AppDownloadDialog from '@/components/pc/AppDownloadDialog.vue'

import stickerCol from '@/assets/deco/pc-sticker-col.png'

const router = useRouter()
const { scale, narrow } = useStageScale()
const { filters, products, pickFilter } = useProductFilter()
const qrOpen = ref(false)

const cardWidth = 200
const gap = 14
const cols = 4
const totalWidth = cols * cardWidth + (cols - 1) * gap

function colLeft(i) {
  const col = i % cols
  return (1024 - totalWidth) / 2 + col * (cardWidth + gap)
}

function rowTop(i) {
  const row = Math.floor(i / cols)
  return 208 + row * 230
}

function goNav(path) {
  router.push(path)
}

function goDetail(id) {
  router.push(`/pc/product/${id}`)
}

function orderApp() {
  ElMessage({ message: 'PC 端暂不支持下单，请使用手机 APP 下单', type: 'warning', plain: true })
  qrOpen.value = true
}
</script>

<style scoped src="../styles/views/PcProducts.css"></style>