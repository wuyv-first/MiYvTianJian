<template>
  <div class="pp" :class="{ 'pp-fail': loadError }">
    <div class="pp-hero-wrap">
      <img class="pp-hero-bg" :src="heroImg" alt="" />
      <img class="pp-hero" :src="heroImg" alt="" />
      <div class="pp-hero-mask"></div>
    </div>

    <span class="pp-icon-btn pp-back m-tap" @click="back"><van-icon name="arrow-left" /></span>
    <span class="pp-icon-btn pp-share m-tap" @click="share"><van-icon name="share-o" /></span>

    <div v-if="loadError" class="pp-error">
      <div class="pp-error-ic"><van-icon name="coffee-o" /></div>
      <div class="pp-error-title m-hand">这杯暂时没端上来</div>
      <div class="pp-error-sub">网络好像走神了，稍等一下再试试</div>
      <span class="pp-error-btn m-tap" :class="{ off: loadingProduct }" @click="loadProduct">
        <van-icon :name="loadingProduct ? 'replay' : 'refresh'" />
        {{ loadingProduct ? '重新加载中…' : '再试一次' }}
      </span>
      <span class="pp-error-back m-tap" @click="back">先回去逛逛</span>
    </div>

    <div v-if="!loadError" class="pp-sheet">
      <div class="pp-title-row">
        <div class="pp-name m-hand">{{ product.name }}</div>
        <div class="pp-price"><i>¥</i>{{ money(product.price) }}</div>
      </div>
      <p class="pp-desc">{{ product.desc || '现点现做，热饮暖胃，冷饮清甜，随你心情挑一杯。' }}</p>

      <div class="pp-tags">
        <span class="pp-tag"><van-icon name="flower-o" />添甜开心</span>
        <span class="pp-tag"><van-icon name="good-job-o" />治愈低落</span>
        <span class="pp-tag"><van-icon name="fire-o" />现煮茶底</span>
      </div>

      <div class="pp-block">
        <div class="pp-block-head">
          <div class="pp-block-title">选规格</div>
          <div class="pp-block-sub">口味随心意，一步就好</div>
        </div>
        <div class="pp-block-line"></div>

        <div class="pp-group">
          <div class="pp-g-head">
            <span class="pp-g-ic g1"><van-icon name="hot-o" /></span>
            <span class="pp-g-label">温度</span>
            <span class="pp-g-hint">单选</span>
          </div>
          <div class="pp-opts">
            <span
              v-for="o in temps"
              :key="o"
              class="pp-opt m-tap"
              :class="{ on: temp === o }"
              @click="temp = o"
            >{{ o }}</span>
          </div>
        </div>

        <div class="pp-group">
          <div class="pp-g-head">
            <span class="pp-g-ic g2"><van-icon name="smile-o" /></span>
            <span class="pp-g-label">甜度</span>
            <span class="pp-g-hint">单选</span>
          </div>
          <div class="pp-opts">
            <span
              v-for="o in sugars"
              :key="o"
              class="pp-opt m-tap"
              :class="{ on: sugar === o }"
              @click="sugar = o"
            >{{ o }}</span>
          </div>
        </div>

        <div class="pp-group">
          <div class="pp-g-head">
            <span class="pp-g-ic g3"><van-icon name="gift-o" /></span>
            <span class="pp-g-label">加料</span>
            <span class="pp-g-hint">单选</span>
          </div>
          <div class="pp-opts">
            <span
              v-for="o in adds"
              :key="o"
              class="pp-opt m-tap"
              :class="{ on: add === o }"
              @click="add = o"
            >{{ o }}</span>
          </div>
        </div>

        <div class="pp-group">
          <div class="pp-g-head">
            <span class="pp-g-ic g4"><van-icon name="edit" /></span>
            <span class="pp-g-label">备注</span>
            <span class="pp-g-hint">选填</span>
          </div>
          <div class="pp-remark">
            <div class="pp-remark-box">
              <input v-model="remark" class="pp-remark-input" maxlength="100" placeholder="想对店里说点什么…" />
              <div class="pp-remark-foot">
                <span>如少冰、少糖、过敏提醒等</span>
                <em>{{ remark.length }}/100</em>
              </div>
            </div>
          </div>
        </div>

        <div class="pp-sel">
          <span class="pp-sel-label">已选</span>
          <span class="pp-sel-val">{{ temp }}</span>
          <span class="pp-sel-dot">·</span>
          <span class="pp-sel-val">{{ sugar }}</span>
          <span class="pp-sel-dot">·</span>
          <span class="pp-sel-val">{{ add }}</span>
        </div>
      </div>

      <div class="pp-block pp-comments">
        <div class="pp-c-head">
          <div class="pp-c-title m-hand">商品评价</div>
          <div class="pp-c-sum" v-if="summary.total">
            <div class="pp-c-score">{{ summary.avgStar }}</div>
            <div class="pp-c-score-box">
              <div class="pp-c-stars">
                <span v-for="n in 5" :key="n" class="pp-c-star" :class="{ on: n <= Math.round(summary.avgStar) }">★</span>
              </div>
              <div class="pp-c-total">共 <b>{{ summary.total }}</b> 条评价</div>
            </div>
          </div>
        </div>

        <div v-if="summary.total" class="pp-c-dist">
          <div v-for="s in starDist" :key="s.star" class="pp-c-dist-row">
            <span class="pp-c-dist-label">{{ s.star }}星</span>
            <div class="pp-c-dist-bar">
              <i :style="{ width: s.percent + '%' }"></i>
            </div>
            <span class="pp-c-dist-num">{{ s.count }}</span>
          </div>
        </div>

        <div v-for="c in comments" :key="c.id" class="pp-c-card">
          <div class="pp-c-top">
            <div class="pp-c-user">
              <img v-if="c.avatar" class="pp-c-avatar" :src="c.avatar" alt="" />
              <span v-else class="pp-c-avatar pp-c-avatar-default"><van-icon name="user-o" /></span>
              <div class="pp-c-user-meta">
                <div class="pp-c-nick">{{ c.nickname }}</div>
                <div class="pp-c-time">{{ c.time }}</div>
              </div>
            </div>
            <div class="pp-c-stars">
              <span v-for="n in 5" :key="n" class="pp-c-star" :class="{ on: n <= c.star }">★</span>
            </div>
          </div>

          <div v-if="c.text" class="pp-c-text">{{ c.text }}</div>

          <div v-if="c.imgs.length" class="pp-c-imgs">
            <img v-for="(p, k) in c.imgs" :key="k" class="pp-c-img" :src="p" alt="" />
          </div>

          <div v-if="c.appends.length" class="pp-c-appends">
            <div v-for="(a, k) in c.appends" :key="a.id || k" class="pp-c-append">
              <div class="pp-c-append-head">
                <span class="pp-c-append-tag">追评</span>
                <span class="pp-c-append-time">{{ a.time }}</span>
              </div>
              <div v-if="a.text" class="pp-c-append-text">{{ a.text }}</div>
              <div v-if="a.imgs.length" class="pp-c-imgs">
                <img v-for="(p, n) in a.imgs" :key="n" class="pp-c-img" :src="p" alt="" />
              </div>
            </div>
          </div>

          <div v-if="c.reply" class="pp-c-reply">
            <div class="pp-c-reply-head">
              <span class="pp-c-reply-tag">商家回复</span>
              <span class="pp-c-reply-time">{{ c.replyTime }}</span>
            </div>
            <div class="pp-c-reply-text">{{ c.reply }}</div>
          </div>
        </div>

        <div v-if="!summary.total" class="pp-c-empty">
          <div class="pp-c-empty-ic"><van-icon name="comment-o" /></div>
          <div class="pp-c-empty-title m-hand">还没有人留下评价</div>
          <div class="pp-c-empty-sub">喝过之后，来告诉小蜜味道如何吧</div>
        </div>

        <div v-if="hasMore" class="pp-c-more m-tap" :class="{ off: loading }" @click="loadMore">
          <van-icon :name="loading ? 'replay' : 'arrow-down'" />
          {{ loading ? '加载中…' : '查看更多评价' }}
        </div>
      </div>
    </div>

    <div v-if="!loadError" class="pp-sheet-fade"></div>

    <div v-if="!loadError" class="pp-bar">
      <span class="pp-cart m-tap" @click="router.push('/cart')">
        <van-icon name="shopping-cart-o" />
        <em v-if="count">{{ count }}</em>
        <b>购物车</b>
      </span>
      <span class="pp-btn ghost m-tap" @click="addCart">加入购物车</span>
      <span class="pp-btn solid m-tap" @click="buy">立即下单 ¥{{ money(product.price) }}</span>
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { showSuccessToast, showToast } from 'vant'

import { useCart } from '@/composables/useCart'
import { useBack } from '@/composables/useBack'
import { getProduct } from '@/api/products'
import { getComments, getCommentSummary } from '@/api/comments'
import { money } from '@/utils/money'

import hero from '@/assets/deco/dp-hero-clean.png'
import photo1 from '@/assets/prod/photo1.png'
import photo2 from '@/assets/prod/photo2.png'
import photo3 from '@/assets/prod/photo3.png'
import photo4 from '@/assets/prod/photo4.png'
import photo5 from '@/assets/prod/photo5.png'
import photo6 from '@/assets/prod/photo6.png'

const NAME_PHOTOS = {
  桂花乌龙拿铁: photo1,
  海盐焦糖玛奇朵: photo2,
  草莓芝士冰沙: photo3,
  满杯百香果: photo4,
  港式丝袜奶茶: photo5,
  蜂蜜柚子茶: photo6,
}

const heroImg = computed(() => {
  const img = product.value?.image
  if (img) return img
  return NAME_PHOTOS[product.value?.name] || hero
})

const router = useRouter()
const back = useBack()
const route = useRoute()
const { count, add: addToCart } = useCart()

const product = ref({ id: 0, name: '', price: 0, image: '' })
const loadError = ref(false)
const loadingProduct = ref(false)
const temp = ref('温')
const sugar = ref('三分糖')
const add = ref('奶盖')
const remark = ref('')

const temps = ['热', '温', '冰']
const sugars = ['全糖', '三分糖', '无糖']
const adds = ['奶盖', '小芋圆']

const comments = ref([])
const summary = ref({ total: 0, avgStar: 0, starCounts: {} })
const pageNum = ref(1)
const pageSize = 5
const loading = ref(false)
const hasMore = computed(() => comments.value.length < summary.value.total)

const starDist = computed(() => {
  const counts = summary.value.starCounts || {}
  const total = summary.value.total || 0
  return [5, 4, 3, 2, 1].map((star) => {
    const cnt = Number(counts[star] || counts[String(star)] || 0)
    return { star, count: cnt, percent: total ? Math.round((cnt / total) * 100) : 0 }
  })
})

function formatTime(t) {
  if (!t) return ''
  const d = new Date(String(t).replace(' ', 'T'))
  if (Number.isNaN(d.getTime())) return String(t)
  const m = String(d.getMonth() + 1).padStart(2, '0')
  const day = String(d.getDate()).padStart(2, '0')
  const hh = String(d.getHours()).padStart(2, '0')
  const mm = String(d.getMinutes()).padStart(2, '0')
  return `${m}月${day}日 ${hh}:${mm}`
}

function splitImgs(v) {
  return (v || '').split(',').filter(Boolean)
}

function normalizeAppend(a) {
  return {
    id: a.id,
    text: a.content || '',
    time: formatTime(a.created_time || a.createdTime),
    imgs: splitImgs(a.images),
  }
}

function normalizeComment(c) {
  return {
    id: c.id,
    nickname: c.nickname || '顾客',
    avatar: c.avatar || '',
    star: c.star || 5,
    text: c.content || '',
    time: formatTime(c.created_time || c.createdTime),
    imgs: splitImgs(c.images),
    reply: c.merchant_reply || c.merchantReply || '',
    replyTime: formatTime(c.reply_time || c.replyTime),
    appends: (Array.isArray(c.appends) ? c.appends : []).map(normalizeAppend),
  }
}

async function loadSummary(productId) {
  try {
    const data = await getCommentSummary(productId)
    if (data) {
      summary.value = {
        total: Number(data.total || 0),
        avgStar: Number(data.avgStar || data.avg_star || 0),
        starCounts: data.starCounts || data.star_counts || {},
      }
    }
  } catch {
    summary.value = { total: 0, avgStar: 0, starCounts: {} }
  }
}

async function loadComments(productId, page = 1, append = false) {
  loading.value = true
  try {
    const data = await getComments({ productId, pageNum: page, pageSize })
    const rows = Array.isArray(data?.list) ? data.list : Array.isArray(data) ? data : []
    const mapped = rows.map(normalizeComment)
    comments.value = append ? [...comments.value, ...mapped] : mapped
    pageNum.value = page
  } catch {
    if (!append) comments.value = []
  } finally {
    loading.value = false
  }
}

function loadMore() {
  if (loading.value || !hasMore.value) return
  loadComments(product.value.id, pageNum.value + 1, true)
}

async function loadProduct() {
  if (loadingProduct.value) return
  loadingProduct.value = true
  loadError.value = false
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
    loadSummary(data.id)
    loadComments(data.id)
  } catch {
    product.value = { id: 0, name: '', price: 0, image: '' }
    loadError.value = true
  } finally {
    loadingProduct.value = false
  }
}

onMounted(loadProduct)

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