<template>
  <div class="op">
    <div class="op-bg"></div>

    <div class="op-head">
      <span class="op-back m-tap" @click="back"><van-icon name="arrow-left" /></span>
      <span class="op-title m-hand">我的订单</span>
    </div>

    <div class="op-tabs">
      <span
        v-for="(t, i) in tabs"
        :key="t.label"
        class="op-tab m-tap"
        :class="{ on: active === i }"
        @click="pick(i)"
      >{{ t.label }}</span>
    </div>

    <div class="op-list">
    <div
      v-for="o in shown"
      :key="o.id"
      class="op-card"
    >
      <div class="op-card-top">
        <span class="op-pin"><van-icon name="location-o" /></span>
        <span class="op-shop">蜜语甜间·天河店</span>
        <span class="op-tag">自取</span>
        <span class="op-state" :class="{ red: o.raw === 'PENDING' }">{{ o.state }}</span>
      </div>
      <div class="op-card-mid m-tap" @click="goDetail(o.id)">
        <div class="op-photos"><img v-if="o.image" :src="o.image" alt="" /><img v-else :src="photos" alt="" /></div>
        <div class="op-info">
          <div class="op-item">{{ o.title }}</div>
          <div class="op-sub">下单时间：{{ o.time }}</div>
        </div>
      </div>
      <div class="op-card-bot">
        <div class="op-pay">实付 <b class="m-price">¥{{ money(o.pay) }}</b></div>
        <div class="op-btns">
          <span class="op-btn ghost m-tap" @click="ghostAct(o)">{{ o.ghost }}</span>
          <span class="op-btn m-tap" :class="o.state === '待支付' ? 'pay' : 'solid'" @click="mainAct(o)">{{ o.main }}</span>
        </div>
      </div>
    </div>
    </div>

    <div class="op-empty" v-if="!shown.length">
      <img class="op-empty-ic" :src="bearEmpty" alt="" />
      <div class="op-empty-t m-hand">还没有相关订单</div>
      <div class="op-empty-sub">去挑一杯甜甜的吧 <span class="op-heart">♥</span></div>
      <span class="op-empty-btn m-tap" @click="go('/products')">去逛逛</span>
      <div class="op-empty-note">
        <div class="op-empty-note-t m-hand">Sweet Time</div>
        <div class="op-empty-note-s">慢慢挑，喜欢的都还来得及</div>
      </div>
    </div>

    <div v-if="shown.length" class="op-foot">
      <img class="op-sakura" :src="sakura" alt="" />
      <div class="op-timetag m-hand">Sweet<br />Time <i>♥</i></div>
    </div>

    <nav class="op-tabbar">
      <div class="op-tabitem m-tap" @click="go('/home')"><van-icon name="wap-home-o" /><span>首页</span></div>
      <div class="op-tabitem m-tap" @click="go('/chat')"><van-icon name="chat-o" /><span>蜜语</span></div>
      <div class="op-tabitem m-tap" @click="go('/products')"><van-icon name="shop-o" /><span>商品</span></div>
      <div class="op-tabitem on"><van-icon name="orders-o" /><span>订单</span></div>
      <div class="op-tabitem m-tap" @click="go('/mine')"><van-icon name="user-o" /><span>我的</span></div>
    </nav>
  </div>
</template>

<script setup>
import { computed, onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { showToast, showConfirmDialog, showSuccessToast } from 'vant'

import { getOrders, getOrder, cancelOrder, payOrder, confirmOrder } from '@/api/orders'
import { getToken, clearSession } from '@/api/http'
import { useCart } from '@/composables/useCart'
import { useBack } from '@/composables/useBack'
import { money } from '@/utils/money'

import photos from '@/assets/deco/ol-photos.png'
import sakura from '@/assets/deco/h-sakura.png'
import bearEmpty from '@/assets/deco/bear-empty-cup.png'

const router = useRouter()
const route = useRoute()
const back = useBack()
const { add } = useCart()
const active = ref(0)
const orders = ref([])
const loading = ref(false)

const tabs = [
  { label: '全部', value: undefined },
  { label: '待支付', value: 'PENDING' },
  { label: '制作中', value: 'PAID' },
  { label: '待取餐', value: 'DELIVERING' },
  { label: '已完成', value: 'COMPLETED' },
  { label: '待评价', value: 'PENDING_COMMENT' },
]

const STATUS_TEXT = {
  PENDING: '待支付',
  PAID: '制作中',
  DELIVERING: '待取餐',
  COMPLETED: '已完成',
  CANCELLED: '已取消',
}

function formatTime(t) {
  if (!t) return ''
  const d = new Date(t)
  if (Number.isNaN(d.getTime())) return String(t)
  const m = String(d.getMonth() + 1).padStart(2, '0')
  const day = String(d.getDate()).padStart(2, '0')
  const hh = String(d.getHours()).padStart(2, '0')
  const mm = String(d.getMinutes()).padStart(2, '0')
  return `${m}月${day}日 ${hh}:${mm}`
}

function mapOrder(o) {
  const first = (o.items && o.items[0]) || {}
  const count = (o.items || []).reduce((s, it) => s + (it.quantity || 0), 0)
  const title = o.items && o.items.length
    ? `${first.product_name || ''}${o.items.length > 1 ? ` 等 ${count} 件` : ` ×${first.quantity || 1}`}`
    : '暂无商品'
  const state = STATUS_TEXT[o.status] || o.status
  const items = o.items || []
  const hasPending = items.some((it) => it.commented === 0)
  const canComment = o.status === 'COMPLETED' && hasPending
  return {
    id: o.id,
    raw: o.status,
    state,
    title,
    image: first.product_image || '',
    time: formatTime(o.created_time),
    pay: Number(o.pay_amount ?? 0),
    pickup_code: (o.order_no || '').slice(-4),
    canComment,
    ghost: o.status === 'PENDING' ? '取消订单' : o.status === 'COMPLETED' ? '再来一单' : '申请退款',
    main: o.status === 'PENDING' ? '去支付' : o.status === 'DELIVERING' ? '确认收货' : canComment ? '去评价' : '查看详情',
    canRefund: ['PAID', 'DELIVERING', 'COMPLETED'].includes(o.status)
      && !['APPLYING', 'APPROVED', 'SUCCESS'].includes(o.refund_status),
  }
}

const shown = computed(() => orders.value)

async function load() {
  loading.value = true
  try {
    const data = await getOrders({ status: tabs[active.value].value, pageNum: 1, pageSize: 20 })
    const rows = Array.isArray(data?.list) ? data.list : []
    orders.value = rows.map(mapOrder)
  } catch (err) {
    orders.value = []
    if (err?.code === 40101) {
      clearSession()
      showToast('请先登录')
      router.push('/login')
    } else {
      showToast(err?.message || '订单加载失败')
    }
  } finally {
    loading.value = false
  }
}

function pick(i) {
  if (active.value === i) return
  active.value = i
  load()
}

watch(
  () => route.query.tab,
  (tab) => {
    if (!tab) return
    const i = tabs.findIndex((t) => t.value === tab)
    if (i >= 0 && i !== active.value) {
      active.value = i
      load()
    }
  },
)

function go(path) { router.push(path) }
function goDetail(id) { router.push(`/order/${id}`) }
function ghostAct(o) {
  if (o.raw === 'PENDING') return doCancel(o)
  if (o.raw === 'COMPLETED') return reorder(o)
  goDetail(o.id)
}

async function reorder(o) {
  try {
    const detail = await getOrder(o.id)
    const list = detail?.items || []
    if (!list.length) return showToast('这单没有可再次购买的商品')
    list.forEach((it) => {
      add(
        {
          id: it.product_id,
          name: it.product_name,
          price: Number(it.unit_price ?? 0),
          photo: it.product_image || '',
        },
        { text: specText(it.spec_snapshot) },
        it.quantity || 1,
      )
    })
    showSuccessToast('已加入购物车')
    setTimeout(() => router.push('/cart'), 600)
  } catch (err) {
    showToast(err?.message || '操作失败')
  }
}

function specText(spec) {
  if (!spec) return ''
  if (typeof spec === 'object') return spec.text || Object.values(spec).join(' / ')
  try {
    const obj = JSON.parse(spec)
    if (obj && typeof obj === 'object') return obj.text || Object.values(obj).join(' / ')
    return String(spec)
  } catch {
    return String(spec)
  }
}

async function doCancel(o) {
  try {
    await showConfirmDialog({ title: '取消订单', message: '确定要取消这笔订单吗？' })
  } catch {
    return
  }
  try {
    await cancelOrder(o.id, '用户取消')
    showSuccessToast('订单已取消')
    await load()
  } catch (err) {
    showToast(err?.message || '取消失败')
  }
}

async function doPay(o) {
  try {
    await payOrder({ orderId: o.id, channel: 'WECHAT' })
    showSuccessToast('支付成功')
    const i = orders.value.findIndex((x) => x.id === o.id)
    if (i >= 0) {
      const st = STATUS_TEXT.PAID
      orders.value[i] = {
        ...orders.value[i],
        raw: 'PAID',
        state: st,
        ghost: '查看详情',
        main: '去取餐',
      }
    }
    if (tabs[active.value].value === 'PENDING') {
      active.value = 2
    }
    await load()
  } catch (err) {
    showToast(err?.message || '支付失败')
  }
}
function mainAct(o) {
  if (o.raw === 'PENDING') return doPay(o)
  if (o.raw === 'DELIVERING') return doConfirm(o)
  if (o.canComment) return router.push(`/review/${o.id}`)
  router.push(`/order/${o.id}`)
}

async function doConfirm(o) {
  try {
    await showConfirmDialog({ title: '确认收货', message: '请确认已收到商品，确认后订单完成' })
  } catch {
    return
  }
  try {
    await confirmOrder(o.id)
    showSuccessToast('已确认收货')
    await load()
  } catch (err) {
    showToast(err?.message || '确认收货失败')
  }
}

onMounted(() => {
  if (!getToken()) {
    showToast('请先登录')
    return router.push('/login')
  }
  const tab = route.query.tab
  if (tab) {
    const i = tabs.findIndex((t) => t.value === tab)
    if (i >= 0) active.value = i
  }
  load()
})
</script>

<style scoped src="../../styles/views/app/AppOrders.css"></style>