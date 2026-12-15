<template>
  <div class="pr">
    <div class="pr-bg"></div>

    <div class="pr-head">
      <div class="pr-back m-tap" @click="back"><van-icon name="arrow-left" /></div>
      <div class="pr-title-block">
        <div class="pr-title m-hand">商品小铺</div>
        <div class="pr-sub">挑一杯今天的甜 · 现做现取</div>
      </div>
      <div class="pr-cart m-tap" @click="go('/cart')">
        <van-icon name="shopping-cart-o" />
        <em v-if="count">{{ count }}</em>
      </div>
      <div class="pr-daytag m-hand">Sweet <i>♥</i></div>
    </div>
    <img class="pr-peach" :src="peach" alt="" />

    <div class="pr-tabs">
      <span
        v-for="c in cats"
        :key="c.key"
        class="pr-tab m-tap"
        :class="{ on: active === c.key }"
        @click="active = c.key"
      >
        {{ c.label }}
        <em v-if="c.key !== 'all'">{{ countOf(c.key) }}</em>
      </span>
    </div>

    <div class="pr-list">
      <div
        v-for="p in shown"
        :key="p.id"
        class="pr-card m-tap"
        @click="open(p)"
      >
        <div class="pr-photo">
          <img v-if="p.photo" :src="p.photo" alt="" />
          <div v-else class="pr-photo-emo" :style="{ '--dot': p.dot }">
            <span v-for="n in 5" :key="n" class="pr-dot" :class="`d${n}`"></span>
          </div>
          <span v-if="p.badge" class="pr-badge">{{ p.badge }}</span>
        </div>
        <div class="pr-main">
          <div class="pr-name">{{ p.name }}</div>
          <div class="pr-desc">{{ p.desc }}</div>
          <div class="pr-bot">
            <div class="pr-price m-price"><i>¥</i>{{ p.price }}</div>
            <span class="pr-add m-tap" @click.stop="add(p)"><van-icon name="plus" /></span>
          </div>
        </div>
      </div>
    </div>

    <div v-if="!shown.length" class="pr-empty">
      <img class="pr-empty-ic" :src="postcard" alt="" />
      <div class="m-hand">这个分类还在准备中</div>
      <div class="pr-empty-sub">小蜜正在调配方，稍后再来看看</div>
    </div>

    <div v-if="shown.length && shown.length <= 4" class="pr-sparse">
      <img class="pr-sparse-ic" :src="cupSticker" alt="" />
      <div class="pr-sparse-txt m-hand">每一份小料都是现煮现做<br />加进杯里，才是完整的一杯 <span class="pr-heart">♥</span></div>
    </div>

    <div class="pr-tip">
      <span class="pr-tip-ic">❀</span>
      <span class="m-hand">全部现做现取 · 到店约 8 分钟</span>
      <span class="pr-tip-heart">♥</span>
    </div>

    <div class="pr-foot">
      <div class="pr-foot-note m-hand">生活很甜<br />你也很棒 <span class="pr-heart">♥</span></div>
      <img class="pr-foot-peach" :src="footPeach" alt="" />
    </div>

    <nav class="pr-tabbar">
      <div class="pr-tabitem m-tap" @click="go('/home')"><van-icon name="wap-home-o" /><span>首页</span></div>
      <div class="pr-tabitem m-tap" @click="go('/chat')"><van-icon name="chat-o" /><span>蜜语</span></div>
      <div class="pr-tabitem on"><van-icon name="shop-o" /><span>商品</span></div>
      <div class="pr-tabitem m-tap" @click="go('/orders')"><van-icon name="orders-o" /><span>订单</span></div>
      <div class="pr-tabitem m-tap" @click="go('/mine')"><van-icon name="user-o" /><span>我的</span></div>
    </nav>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { showToast } from 'vant'

import { useCart } from '@/composables/useCart'
import { useBack } from '@/composables/useBack'
import { getCategories, getProducts } from '@/api/products'
import { fallbackCategories, fallbackProducts } from '@/data/products'

import peach from '@/assets/deco/ol-peach.png'
import postcard from '@/assets/deco/postcard.png'
import footPeach from '@/assets/deco/hero-art.png'
import cupSticker from '@/assets/deco/cup-sticker.png'

const router = useRouter()
const back = useBack()
const { add: addToCart, count } = useCart()
const active = ref('all')

const cats = ref([{ key: 'all', label: '全部' }])
const list = ref([])

const shown = computed(() =>
  active.value === 'all' ? list.value : list.value.filter((p) => p.cats.includes(active.value))
)

function countOf(key) {
  return list.value.filter((p) => p.cats.includes(key)).length
}
function go(path) { router.push(path) }
function open(p) { router.push(`/product/${p.id}`) }
function add(p) {
  addToCart(p, {}, 1)
  showToast(`已加入购物车 · ${p.name}`)
}

function mapProduct(p) {
  const ids = Array.isArray(p.category_ids)
    ? p.category_ids
    : p.category_id !== undefined && p.category_id !== null
      ? [p.category_id]
      : []
  return {
    id: p.id,
    cats: ids,
    name: p.name,
    desc: p.healing_desc || p.description || '',
    price: Number(p.price ?? 0),
    photo: p.image || '',
    dot: '#f0c9a8',
    badge: '',
  }
}

function mapFallbackProduct(p) {
  const ids = Array.isArray(p.category_ids)
    ? p.category_ids
    : p.category_id !== undefined && p.category_id !== null
      ? [p.category_id]
      : []
  return {
    id: p.id,
    cats: ids,
    name: p.name,
    desc: p.tagline || '',
    price: Number(p.price ?? 0),
    photo: p.cover || '',
    dot: '#f0c9a8',
    badge: p.tag || '',
  }
}

async function loadCategories() {
  try {
    const data = await getCategories()
    const rows = Array.isArray(data) ? data : []
    const mapped = rows
      .filter((c) => c && c.id !== undefined)
      .sort((a, b) => (a.sort_no ?? 0) - (b.sort_no ?? 0))
      .map((c) => ({ key: c.id, label: c.name }))
    cats.value = [{ key: 'all', label: '全部' }, ...(mapped.length ? mapped : fallbackCategoryTabs())]
  } catch {
    cats.value = [{ key: 'all', label: '全部' }, ...fallbackCategoryTabs()]
  }
}

function fallbackCategoryTabs() {
  return fallbackCategories.map((c) => ({ key: c.id, label: c.name }))
}

async function loadProducts() {
  try {
    const data = await getProducts({ pageNum: 1, pageSize: 50 })
    const rows = Array.isArray(data?.list) ? data.list : []
    list.value = rows.length ? rows.map(mapProduct) : fallbackProducts.map(mapFallbackProduct)
  } catch {
    list.value = fallbackProducts.map(mapFallbackProduct)
    showToast('网络开小差了，先看看推荐款')
  }
}

onMounted(async () => {
  await loadCategories()
  await loadProducts()
})
</script>

<style scoped src="../../styles/views/app/AppProducts.css"></style>