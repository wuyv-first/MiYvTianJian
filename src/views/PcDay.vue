<template>
  <div class="page">
    <div v-if="!narrow" class="viewport">
      <StageCanvas :scale="scale">
        <SiteHeader
          :brand="brand"
          :navs="navs"
          :active-path="activePath"
          :lifted="true"
          @nav="goNav"
          @open-qr="qrOpen = true"
        />

        <HeroBlock :hero="hero" :lifted="true" />

        <ChatPanel
          v-model="draft"
          :messages="messages"
          :chips="chips"
          enterable
          @send="send"
          @enter="goNav('/pc/miyu')"
        />

        <SectionTitle />
        <CategoryFilters :filters="filters" @pick="pickFilter" />

        <ProductCard
          v-for="p in products"
          :key="p.id"
          :photo="p.photo"
          :tag="p.tag"
          :name="p.name"
          :desc="p.desc"
          :price="p.price"
          :note="p.note"
          :left="p.left"
          :width="p.width"
          @order="orderApp"
          @open="goDetail(p.id)"
        />

        <div v-if="!products.length" class="empty-cards">
          <span class="empty-icon">🍃</span>
          <p class="empty-text">{{ loading ? '正在为你挑选…' : '这个分类还没有上新，换个口味看看吧' }}</p>
        </div>

        <FeatureBar :features="features" />
      </StageCanvas>
    </div>

    <NarrowHint v-else />

    <AppDownloadDialog v-model="qrOpen" />
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'

import { getHome } from '@/api/home'
import { brand, hero as defaultHero, navs } from '@/data/site'
import { features } from '@/data/features'

import { useStageScale } from '@/composables/useStageScale'
import { useChat } from '@/composables/useChat'
import { useProductFilter } from '@/composables/useProductFilter'

import StageCanvas from '@/components/pc/StageCanvas.vue'
import SiteHeader from '@/components/pc/SiteHeader.vue'
import HeroBlock from '@/components/pc/HeroBlock.vue'
import ChatPanel from '@/components/pc/ChatPanel.vue'
import SectionTitle from '@/components/pc/SectionTitle.vue'
import CategoryFilters from '@/components/pc/CategoryFilters.vue'
import ProductCard from '@/components/pc/ProductCard.vue'
import FeatureBar from '@/components/pc/FeatureBar.vue'
import NarrowHint from '@/components/pc/NarrowHint.vue'
import AppDownloadDialog from '@/components/pc/AppDownloadDialog.vue'

const route = useRoute()
const router = useRouter()

const { scale, narrow } = useStageScale()
const { messages, draft, chips, send } = useChat()
const { filters, products, pickFilter, loading } = useProductFilter()

const hero = ref(defaultHero)
const qrOpen = ref(false)

onMounted(async () => {
  ElMessage({ message: 'PC 端仅支持浏览与对话，下单请使用手机 APP', type: 'info', plain: true })
  try {
    const data = await getHome()
    if (data?.greeting) {
      hero.value = { ...defaultHero, sub: data.greeting }
    }
  } catch {
    hero.value = defaultHero
  }
})

const activePath = computed(() => {
  const hit = navs.find((n) => route.path === n.path)
  return hit ? hit.path : '/pc'
})

function goNav(path) {
  if (route.path !== path) router.push(path)
}

function goDetail(id) {
  router.push(`/pc/product/${id}`)
}

function orderApp() {
  ElMessage({ message: 'PC 端暂不支持下单，请使用手机 APP 下单', type: 'warning', plain: true })
  qrOpen.value = true
}
</script>

<style scoped src="../styles/views/PcDay.css"></style>