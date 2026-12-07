<template>
  <div class="hp">
    <div class="hp-bg"></div>

    <img class="hp-logo" :src="logoImg" alt="" />
    <div class="hp-brand m-hand">蜜语甜间</div>
    <div class="hp-brand-sub">一杯温柔 · 一份甜蜜 · 与你相伴</div>
    <div class="hp-tool t1"><van-icon name="flower-o" /></div>
    <div class="hp-tool t2"><van-icon name="chat-o" /></div>

    <div class="hp-title m-hand">
      <div class="hp-title-l1">今天想被</div>
      <div class="hp-title-l2">怎么治愈？</div>
    </div>
    <div class="hp-title-sub m-hand">挑一个心情，我们替你调一杯 <span class="hp-heart">♡</span></div>
    <div class="hp-squiggle"></div>
    <img class="hp-hero-art" :src="heroArt" alt="" />

    <button
      v-for="(em, i) in emotions"
      :key="em.code"
      class="hp-chip"
      :class="[`c${i}`, { on: active === em.code }]"
      @click="pick(em.code)"
    >
      <van-icon :name="em.icon" />
      <span>{{ em.label }}</span>
    </button>

    <div class="hp-note">
      <div class="hp-note-txt m-hand">生活很甜<br />你也很棒</div>
    </div>

    <div class="hp-sec-title">
      <span class="hp-sec-leaf"><van-icon name="flower-o" /></span>
      <span class="m-hand">为你调的一杯</span>
      <span class="hp-sec-squiggle"></span>
    </div>

    <div v-if="rec" class="hp-rec-card" @click="goProduct(rec.id)">
      <div class="hp-rec-photo"><img v-if="rec.image" :src="rec.image" alt="" /><img v-else :src="photo1" alt="" /></div>
      <div class="hp-rec-name">{{ rec.name }} <span class="hp-rec-peach">🍑</span></div>
      <div class="hp-rec-desc">{{ rec.healing_desc || rec.description || "" }}</div>
      <div class="hp-rec-line m-hand">一口蜜桃，一口温柔 <span class="hp-heart">♡</span></div>
      <div class="hp-rec-price m-price"><i>¥</i>{{ rec.price }}</div>
      <button class="hp-rec-btn" @click.stop="goProduct(rec.id)">
        <span class="hp-btn-heart">♥</span> 去看看
      </button>
      <div class="hp-rec-tape"></div>
    </div>

    <div class="hp-rec-note m-hand">把温柔<br />喝进心里</div>
    <img class="hp-rec-sakura" :src="sakura" alt="" />

    <div class="hp-sec-title hot">
      <span class="hp-sec-leaf">❀</span>
      <span class="m-hand">人气甜品</span>
      <span class="hp-heart-sm">♡</span>
      <span class="hp-hot-more" @click="go('/products')">查看更多 <van-icon name="arrow" /></span>
    </div>

    <div v-if="hot[0]" class="hp-hot-card left" @click="goProduct(hot[0].id)">
      <div class="hp-hot-photo"><img v-if="hot[0].image" :src="hot[0].image" alt="" /><img v-else :src="photo2" alt="" /></div>
      <div class="hp-hot-name">{{ hot[0].name }}</div>
      <div class="hp-hot-desc">{{ hot[0].healing_desc || hot[0].description || "" }}</div>
      <div class="hp-hot-price m-price"><i>¥</i>{{ hot[0].price }}</div>
      <span class="hp-hot-btn">去看看</span>
      <img class="hp-hot-sakura" :src="sakuraCard" alt="" />
    </div>

    <div v-if="hot[1]" class="hp-hot-card right" @click="goProduct(hot[1].id)">
      <div class="hp-hot-photo"><img v-if="hot[1].image" :src="hot[1].image" alt="" /><img v-else :src="photo3" alt="" /></div>
      <div class="hp-hot-name">{{ hot[1].name }}</div>
      <div class="hp-hot-desc">{{ hot[1].healing_desc || hot[1].description || "" }}</div>
      <div class="hp-hot-price m-price"><i>¥</i>{{ hot[1].price }}</div>
      <span class="hp-hot-btn">去看看</span>
      <img class="hp-hot-heart" :src="heart" alt="" />
    </div>

    <img class="hp-rabbit" :src="rabbit" alt="" />
    <img class="hp-foot-sakura" :src="sakura" alt="" />
    <img class="hp-foot-heart" :src="heartSm" alt="" />
    <img class="hp-foot-note" :src="note" alt="" />
    <img class="hp-bear" :src="bear" alt="" />

    <nav class="hp-tabbar">
      <div class="hp-tab on" @click="go('/home')">
        <van-icon name="wap-home-o" />
        <span>首页</span>
      </div>
      <div class="hp-tab" @click="go('/chat')">
        <van-icon name="chat-o" />
        <span>蜜语</span>
      </div>
      <div class="hp-tab" @click="go('/products')">
        <van-icon name="shop-o" />
        <span>商品</span>
      </div>
      <div class="hp-tab" @click="go('/orders')">
        <van-icon name="orders-o" />
        <span>订单</span>
      </div>
      <div class="hp-tab" @click="go('/mine')">
        <van-icon name="user-o" />
        <span>我的</span>
      </div>
    </nav>
  </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'

import { EMOTIONS } from '@/constants/emotion'
import { getHome } from '@/api/home'

import logoImg from '@/assets/deco/h-logo.png'
import heroArt from '@/assets/deco/h-hero.png'
import photo1 from '@/assets/deco/h-photo1.png'
import photo2 from '@/assets/deco/h-photo2.png'
import photo3 from '@/assets/deco/h-photo3.png'
import rabbit from '@/assets/deco/h-rabbit.png'
import bear from '@/assets/deco/h-bear.png'
import sakura from '@/assets/deco/h-sakura.png'
import note from '@/assets/deco/h-note.png'
import heart from '@/assets/deco/h-heart.png'
import heartSm from '@/assets/deco/h-heart-sm.png'
import sakuraCard from '@/assets/deco/h-sakura-card.png'

const router = useRouter()
const active = ref('low')
const emotions = EMOTIONS

const rec = ref(null)
const hot = ref([])

function pick(code) {
  active.value = code
  load()
}
function go(path) { router.push(path) }
function goProduct(id) { router.push(`/product/${id}`) }

async function load() {
  try {
    const data = await getHome(active.value)
    const list = Array.isArray(data?.hot_products) ? data.hot_products : []
    rec.value = data?.recommend || list[0] || null
    const hotList = list.filter((p) => p && p.id !== rec.value?.id)
    hot.value = hotList.slice(0, 2)
  } catch {
    rec.value = null
    hot.value = []
  }
}

onMounted(load)
</script>

<style scoped src="../../styles/views/app/AppHome.css"></style>
