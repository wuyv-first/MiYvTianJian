<template>
  <div class="pp">
    <div class="pp-bg"></div>

    <img class="pp-hero" :src="hero" alt="" />
    <span class="pp-back" @click="router.back()"><van-icon name="arrow-left" /></span>
    <span class="pp-share" @click="share"><van-icon name="share-o" /></span>

    <div class="pp-sheet">
      <div class="pp-title-row">
        <div class="pp-name m-hand">{{ product.name }}</div>
        <div class="pp-price m-price"><i>¥</i>{{ product.price }}</div>
      </div>
      <div class="pp-tagline">
        <span class="pp-tag-ic">❀</span> 情绪标签：添甜开心 · 治愈低落 <span class="pp-tag-heart">♥</span>
      </div>
      <div class="pp-divider"></div>

      <div class="pp-group">
        <div class="pp-g-head"><span class="pp-g-ic g1">🌡</span>温度</div>
        <div class="pp-opts">
          <span
            v-for="o in temps"
            :key="o"
            class="pp-opt"
            :class="{ on: temp === o }"
            @click="temp = o"
          >{{ o }}</span>
        </div>
      </div>

      <div class="pp-group">
        <div class="pp-g-head"><span class="pp-g-ic g2">🧋</span>甜度</div>
        <div class="pp-opts">
          <span
            v-for="o in sugars"
            :key="o"
            class="pp-opt"
            :class="{ on: sugar === o }"
            @click="sugar = o"
          >{{ o }}</span>
        </div>
      </div>

      <div class="pp-group">
        <div class="pp-g-head"><span class="pp-g-ic g3">🍧</span>加料</div>
        <div class="pp-opts">
          <span
            v-for="o in adds"
            :key="o"
            class="pp-opt"
            :class="{ on: add === o }"
            @click="add = o"
          >{{ o }}</span>
        </div>
      </div>

      <div class="pp-group">
        <div class="pp-g-head"><span class="pp-g-ic g4">🧺</span>备注</div>
        <div class="pp-remark">
          <input v-model="remark" class="pp-remark-input" maxlength="100" placeholder="想对店里说点什么…" />
          <div class="pp-remark-foot">
            <span>如少冰、少糖、过敏提醒等</span>
            <span>{{ remark.length }}/100</span>
          </div>
        </div>
      </div>
    </div>

    <div class="pp-bar">
      <span class="pp-cart" @click="router.push('/cart')">
        <van-icon name="shopping-cart-o" />
        <em v-if="count">{{ count }}</em>
        <b>购物车</b>
      </span>
      <span class="pp-btn ghost" @click="addCart">加入购物车</span>
      <span class="pp-btn solid" @click="buy">立即下单 ¥{{ product.price }}</span>
    </div>

    <div class="pp-homebar"></div>
  </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { showSuccessToast, showToast } from 'vant'

import { useCart } from '@/composables/useCart'
import { getProduct } from '@/api/products'

import hero from '@/assets/deco/dp-hero-clean.png'

const router = useRouter()
const route = useRoute()
const { count, add: addToCart } = useCart()

const product = ref({ id: 0, name: '', price: 0, image: '' })
const temp = ref('温')
const sugar = ref('三分糖')
const add = ref('奶盖')
const remark = ref('')

const temps = ['热', '温', '冰']
const sugars = ['全糖', '三分糖', '无糖']
const adds = ['奶盖', '小芋圆']

onMounted(async () => {
  try {
    const data = await getProduct(route.params.id)
    if (!data) throw new Error('not found')
    product.value = {
      id: data.id,
      name: data.name || '',
      price: Number(data.price ?? 0),
      image: data.image || '',
      desc: data.healing_desc || data.description || '',
    }
  } catch {
    showToast('商品不存在')
    router.replace('/products')
  }
})

function addCart() {
  addToCart(
    { id: product.value.id, name: product.value.name, price: product.value.price, photo: product.value.image },
    { 温度: temp.value, 甜度: sugar.value, 加料: add.value },
    1,
  )
  showToast('已加入购物车')
}
function buy() {
  addCart()
  showSuccessToast('已加入购物车，去结算吧')
  setTimeout(() => router.push('/cart'), 600)
}
function share() { showToast('已复制分享链接') }
</script>

<style scoped src="../../styles/views/app/AppProduct.css"></style>