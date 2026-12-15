<template>
  <div class="hp">
    <div class="hp-bg"></div>

    <div class="hp-head">
      <img class="hp-logo" :src="logoImg" alt="" />
      <div class="hp-brand-block">
        <div class="hp-brand m-hand">蜜语甜间</div>
        <div class="hp-brand-sub">一杯温柔 · 一份甜蜜 · 与你相伴</div>
      </div>
      <div class="hp-tools">
        <div class="hp-tool m-tap" @click="go('/emotion')"><van-icon name="flower-o" /></div>
        <div class="hp-tool m-tap" @click="go('/chat')"><van-icon name="chat-o" /></div>
      </div>
    </div>

    <div class="hp-hero">
      <div class="hp-title m-hand">
        <div class="hp-title-l1">今天想被</div>
        <div class="hp-title-l2">怎么治愈？</div>
      </div>
      <div class="hp-title-sub m-hand">挑一个心情，我们替你调一杯 <span class="hp-heart">♡</span></div>
      <div class="hp-squiggle"></div>
      <img class="hp-hero-art" :src="heroArt" alt="" />
    </div>

    <div class="hp-chips">
      <button
        v-for="(em, i) in emotions"
        :key="em.code"
        class="hp-chip m-tap"
        :class="[`c${i}`, { on: active === em.code }]"
        @click="pick(em.code)"
      >
        <van-icon :name="em.icon" />
        <span>{{ em.label }}</span>
      </button>
      <div class="hp-note">
        <div class="hp-note-txt m-hand">生活很甜<br />你也很棒</div>
      </div>
    </div>

    <div class="hp-sec-title">
      <span class="hp-sec-leaf"><van-icon name="flower-o" /></span>
      <span class="m-hand">为你调的一杯</span>
      <span class="hp-sec-squiggle"></span>
    </div>

    <div v-if="rec" class="hp-rec-card m-tap" @click="goProduct(rec.id)">
      <div class="hp-rec-photo"><img v-if="rec.image" :src="rec.image" alt="" /><img v-else :src="photo1" alt="" /></div>
      <div class="hp-rec-main">
        <div class="hp-rec-name">{{ rec.name }} <span class="hp-rec-peach">🍑</span></div>
        <div class="hp-rec-desc">{{ rec.healing_desc || rec.description || "" }}</div>
        <div class="hp-rec-line m-hand">一口蜜桃，一口温柔 <span class="hp-heart">♡</span></div>
        <div class="hp-rec-bot">
          <div class="hp-rec-price m-price"><i>¥</i>{{ rec.price }}</div>
          <button class="hp-rec-btn m-tap" @click.stop="goProduct(rec.id)">
            <span class="hp-btn-heart">♥</span> 去看看
          </button>
        </div>
      </div>
      <div class="hp-rec-tape"></div>
    </div>

    <div class="hp-rec-foot">
      <img class="hp-rec-sakura" :src="sakura" alt="" />
      <div class="hp-rec-note m-hand">把温柔<br />喝进心里</div>
    </div>

    <div class="hp-sec-title hot">
      <span class="hp-sec-leaf">❀</span>
      <span class="m-hand">人气甜品</span>
      <span class="hp-heart-sm">♡</span>
      <span class="hp-hot-more m-tap" @click="go('/products')">查看更多 <van-icon name="arrow" /></span>
    </div>

    <div class="hp-hot-list">
      <div v-if="hot[0]" class="hp-hot-card m-tap" @click="goProduct(hot[0].id)">
        <div class="hp-hot-photo"><img v-if="hot[0].image" :src="hot[0].image" alt="" /><img v-else :src="photo2" alt="" /></div>
        <div class="hp-hot-main">
          <div class="hp-hot-name">{{ hot[0].name }}</div>
          <div class="hp-hot-desc">{{ hot[0].healing_desc || hot[0].description || "" }}</div>
          <div class="hp-hot-bot">
            <div class="hp-hot-price m-price"><i>¥</i>{{ hot[0].price }}</div>
            <span class="hp-hot-btn m-tap">去看看</span>
          </div>
        </div>
        <img class="hp-hot-sakura" :src="sakuraCard" alt="" />
      </div>

      <div v-if="hot[1]" class="hp-hot-card m-tap" @click="goProduct(hot[1].id)">
        <div class="hp-hot-photo"><img v-if="hot[1].image" :src="hot[1].image" alt="" /><img v-else :src="photo3" alt="" /></div>
        <div class="hp-hot-main">
          <div class="hp-hot-name">{{ hot[1].name }}</div>
          <div class="hp-hot-desc">{{ hot[1].healing_desc || hot[1].description || "" }}</div>
          <div class="hp-hot-bot">
            <div class="hp-hot-price m-price"><i>¥</i>{{ hot[1].price }}</div>
            <span class="hp-hot-btn m-tap">去看看</span>
          </div>
        </div>
        <img class="hp-hot-heart" :src="heart" alt="" />
      </div>
    </div>

    <div class="hp-foot">
      <img class="hp-rabbit" :src="rabbit" alt="" />
      <img class="hp-foot-sakura" :src="sakura" alt="" />
      <img class="hp-foot-heart" :src="heartSm" alt="" />
      <img class="hp-foot-note" :src="note" alt="" />
      <img class="hp-bear" :src="bear" alt="" />
    </div>

    <nav class="hp-tabbar">
      <div class="hp-tab on m-tap" @click="go('/home')">
        <van-icon name="wap-home-o" />
        <span>首页</span>
      </div>
      <div class="hp-tab m-tap" @click="go('/chat')">
        <van-icon name="chat-o" />
        <span>蜜语</span>
      </div>
      <div class="hp-tab m-tap" @click="go('/products')">
        <van-icon name="shop-o" />
        <span>商品</span>
      </div>
      <div class="hp-tab m-tap" @click="go('/orders')">
        <van-icon name="orders-o" />
        <span>订单</span>
      </div>
      <div class="hp-tab m-tap" @click="go('/mine')">
        <van-icon name="user-o" />
        <span>我的</span>
      </div>
    </nav>
  </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'

import { getHome } from '@/api/home'
import { getProducts } from '@/api/products'
import { fallbackProducts } from '@/data/products'

import logoImg from '@/assets/deco/h-logo.png'
import heroArt from '@/assets/deco/h-hero.png'
import sakura from '@/assets/deco/h-sakura.png'
import sakuraCard from '@/assets/deco/h-sakura-card.png'
import heart from '@/assets/deco/h-heart.png'
import rabbit from '@/assets/deco/h-rabbit.png'
import heartSm from '@/assets/deco/h-heart-sm.png'
import note from '@/assets/deco/h-note.png'
import bear from '@/assets/deco/h-bear.png'
import photo1 from '@/assets/deco/h-photo1.png'
import photo2 from '@/assets/deco/h-photo2.png'
import photo3 from '@/assets/deco/h-photo3.png'

const router = useRouter()

const emotionIcons = {
  low: 'good-job-o',
  tired: 'clock-o',
  anxious: 'flower-o',
  happy: 'smile-o',
  lonely: 'chat-o',
  daily: 'star-o',
}

const emotions = ref([
  { code: 'low', label: '治愈低落', icon: emotionIcons.low },
  { code: 'tired', label: '缓解疲乏', icon: emotionIcons.tired },
  { code: 'anxious', label: '抚平烦躁', icon: emotionIcons.anxious },
  { code: 'happy', label: '添甜开心', icon: emotionIcons.happy },
  { code: 'lonely', label: '陪伴独处', icon: emotionIcons.lonely },
  { code: 'daily', label: '日常治愈', icon: emotionIcons.daily },
])

const active = ref('')

function normalizeProduct(p) {
  const num = Number(p?.price)
  return {
    id: p?.id,
    name: p?.name || '',
    price: Number.isFinite(num) ? num.toFixed(2) : String(p?.price ?? ''),
    image: p?.cover || p?.image || '',
    healing_desc: p?.tagline || p?.healing_desc || p?.description || '',
    description: p?.description || '',
  }
}

const rec = ref({
  id: fallbackProducts[0].id,
  name: fallbackProducts[0].name,
  price: fallbackProducts[0].price,
  image: fallbackProducts[0].cover,
  healing_desc: fallbackProducts[0].tagline,
  description: fallbackProducts[0].tagline,
})

const hot = ref([
  normalizeProduct(fallbackProducts[1]),
  normalizeProduct(fallbackProducts[2]),
])

async function loadHome(emotionTag) {
  try {
    const data = await getHome(emotionTag)
    if (data?.recommend) rec.value = normalizeProduct(data.recommend)
    if (Array.isArray(data?.emotion_tags) && data.emotion_tags.length) {
      emotions.value = data.emotion_tags.map((t) => ({
        code: t.code,
        label: t.label,
        icon: emotionIcons[t.code] || 'flower-o',
      }))
    }
  } catch {
    rec.value = {
      id: fallbackProducts[0].id,
      name: fallbackProducts[0].name,
      price: fallbackProducts[0].price,
      image: fallbackProducts[0].cover,
      healing_desc: fallbackProducts[0].tagline,
      description: fallbackProducts[0].tagline,
    }
  }
}

async function loadHot() {
  try {
    const data = await getProducts({ pageNum: 1, pageSize: 4 })
    const rows = Array.isArray(data?.list) ? data.list : []
    if (rows.length) {
      hot.value = rows.slice(0, 2).map((p) => normalizeProduct(p))
    }
  } catch {
    hot.value = [
      normalizeProduct(fallbackProducts[1]),
      normalizeProduct(fallbackProducts[2]),
    ]
  }
}

async function pick(code) {
  active.value = active.value === code ? '' : code
  await loadHome(active.value || undefined)
}

function go(path) {
  router.push(path)
}

function goProduct(id) {
  if (id === undefined || id === null) return
  router.push(`/product/${id}`)
}

onMounted(() => {
  loadHome()
  loadHot()
})
</script>

<style scoped src="../../styles/views/app/AppHome.css"></style>