<template>
  <div class="cp">
    <div class="cp-bg"></div>

    <div class="cp-back" @click="router.back()"><van-icon name="arrow-left" /></div>
    <div class="cp-title m-hand">蜜语<span class="cp-title-heart">♥</span></div>
    <img class="cp-deer" :src="deer" alt="" />

    <div class="cp-banner">
      <span class="cp-banner-ic">❀</span>
      <span class="m-hand">今天也在，慢慢说就好</span>
      <span class="cp-banner-heart">♥</span>
    </div>
    <img class="cp-bearhead" :src="bearHead" alt="" />

    <div ref="chatBox" class="cp-chat">
      <div v-for="(m, i) in messages" :key="i" class="cp-msg" :class="m.from === 'bot' ? 'bot' : 'me'">
        <img v-if="m.from === 'bot'" class="cp-av" :src="girl" alt="" />
        <div class="cp-msg-main">
          <div class="cp-bubble" :class="m.from === 'bot' ? 'ai' : 'user'">
            <span v-if="m.text">{{ m.text }}</span>
            <span v-else class="cp-typing"><i></i><i></i><i></i></span>
            <span v-if="m.from === 'bot' && m.heart" class="cp-heart"> ♥</span>
          </div>
          <div
            v-for="p in m.products || []"
            :key="p.id"
            class="cp-prod"
            @click="goProduct(p.id)"
          >
            <div class="cp-prod-photo">
              <img v-if="p.image" :src="p.image" alt="" />
              <img v-else :src="drink" alt="" />
            </div>
            <div class="cp-prod-info">
              <div class="cp-prod-name">{{ p.name }}</div>
              <div class="cp-prod-price m-price">¥{{ p.price }}</div>
              <div class="cp-prod-note">{{ p.healing_desc || p.description || '一杯温柔，给今天的你' }} <span class="cp-heart">♥</span></div>
            </div>
            <span class="cp-prod-cart"><van-icon name="shopping-cart-o" /></span>
          </div>
        </div>
        <img v-if="m.from === 'me'" class="cp-av" :src="user" alt="" />
      </div>
    </div>

    <div class="cp-quick r1">
      <span v-for="c in chips" :key="c" class="cp-chip" @click="quick(c)">{{ c }}</span>
    </div>
    <div class="cp-quick r2">
      <span
        v-for="e in emotions"
        :key="e"
        class="cp-chip"
        :class="{ on: pick === e }"
        @click="quick(e)"
      >{{ e }}</span>
    </div>

    <div class="cp-inputbar">
      <span class="cp-plus" @click="tool('更多')"><van-icon name="plus" /></span>
      <input v-model="draft" class="cp-input" placeholder="说点什么..." @keydown.enter="send()" />
      <span class="cp-send" :class="{ busy: sending }" @click="send()"><van-icon name="guide-o" /></span>
    </div>

    <div class="cp-tools">
      <span @click="tool('相册')"><van-icon name="photo-o" /><em>相册</em></span>
      <span @click="tool('语音')"><van-icon name="volume-o" /><em>语音</em></span>
      <span @click="tool('推荐')"><van-icon name="like-o" /><em>推荐</em></span>
      <span @click="tool('表情')"><van-icon name="smile-o" /><em>表情</em></span>
    </div>

    <nav class="cp-tabbar">
      <div class="cp-tabitem" @click="go('/home')"><van-icon name="wap-home-o" /><span>首页</span></div>
      <div class="cp-tabitem on"><van-icon name="chat-o" /><span>蜜语</span></div>
      <div class="cp-tabitem" @click="go('/products')"><van-icon name="shop-o" /><span>商品</span></div>
      <div class="cp-tabitem" @click="go('/orders')"><van-icon name="orders-o" /><span>订单</span></div>
      <div class="cp-tabitem" @click="go('/mine')"><van-icon name="user-o" /><span>我的</span></div>
    </nav>
  </div>
</template>

<script setup>
import { nextTick, onMounted, ref, watch } from 'vue'
import { useRouter } from 'vue-router'
import { showToast } from 'vant'

import { useChat } from '@/composables/useChat'

import deer from '@/assets/deco/chat-deer.png'
import bearHead from '@/assets/deco/chat-bearheart.png'
import girl from '@/assets/deco/chat-girl.png'
import user from '@/assets/deco/chat-user.png'
import drink from '@/assets/deco/chat-drink.png'

const router = useRouter()
const { messages, draft, chips, send, sending } = useChat({
  source: 'app',
  notify: (message) => showToast(message),
})

const chatBox = ref(null)
const pick = ref('')
const emotions = ['治愈低落', '缓解压力', '抚平烦躁', '不想说话']

function scrollBottom() {
  const el = chatBox.value
  if (el) el.scrollTop = el.scrollHeight
}

watch(
  () => messages.value.length,
  async () => {
    await nextTick()
    scrollBottom()
  },
)

watch(
  () => messages.value[messages.value.length - 1]?.text,
  async () => {
    await nextTick()
    scrollBottom()
  },
)

async function quick(text) {
  pick.value = text
  await send(text)
}
function tool(name) {
  showToast(`${name}功能开发中`)
}
function go(path) {
  router.push(path)
}
function goProduct(id) {
  router.push(`/product/${id}`)
}

onMounted(scrollBottom)
</script>

<style scoped src="../../styles/views/app/AppChat.css"></style>