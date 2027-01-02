<template>
  <div class="cs">
    <div class="cs-bg"></div>

    <div class="cs-head">
      <span class="cs-back m-tap" @click="back"><van-icon name="arrow-left" /></span>
      <span class="cs-title m-hand">消费账单</span>
    </div>
    <div class="cs-sub">每一杯的甜蜜，都被好好记着 ♥</div>

    <div class="cs-sum">
      <div class="cs-sum-main">
        <div class="cs-sum-lbl">历史消费总支出</div>
        <div class="cs-sum-num">¥ {{ summary.total_spend }}</div>
      </div>
      <div class="cs-sum-side">
        <div class="cs-sum-mini">
          <span class="cs-mini-lbl">有效订单</span>
          <span class="cs-mini-num">{{ summary.total_orders }}</span>
        </div>
        <div class="cs-sum-mini">
          <span class="cs-mini-lbl">累计杯数</span>
          <span class="cs-mini-num">{{ summary.total_cups }}</span>
        </div>
      </div>
    </div>

    <div class="cs-tabs">
      <span
        v-for="t in tabs"
        :key="t.key"
        class="cs-tab m-tap"
        :class="{ on: activeTab === t.key }"
        @click="activeTab = t.key"
      >{{ t.label }}</span>
    </div>

    <div class="cs-list">
      <template v-if="activeTab === 'product'">
        <div class="cs-prod" v-for="p in products" :key="p.product_id">
          <img v-if="p.product_image" class="cs-prod-img" :src="p.product_image" alt="" />
          <div v-else class="cs-prod-img"></div>
          <div class="cs-prod-info">
            <div class="cs-prod-name">{{ p.product_name }}</div>
            <div class="cs-prod-meta">共 {{ p.total_quantity }} 杯</div>
          </div>
          <div class="cs-prod-bar">
            <div class="cs-prod-fill" :style="{ width: p.percent + '%' }"></div>
          </div>
          <span class="cs-prod-amt">¥ {{ p.total_amount }}</span>
        </div>
        <div v-if="products.length === 0" class="cs-empty">
          <img class="cs-empty-ic" :src="bearEmpty" alt="" />
          <div class="cs-empty-t m-hand">还没有消费记录</div>
          <div class="cs-empty-sub">去挑一杯甜甜的吧 ♥</div>
          <span class="cs-empty-btn m-tap" @click="go('/products')">去逛逛</span>
        </div>
      </template>

      <template v-else>
        <div class="cs-day" v-for="d in daily" :key="d.date">
          <div class="cs-day-head">
            <span class="cs-day-date">{{ d.date }}</span>
            <span class="cs-day-week">{{ d.week }}</span>
            <span class="cs-day-total">¥ {{ d.total_amount }}</span>
          </div>
          <div class="cs-day-items">
            <div class="cs-day-item" v-for="it in d.items" :key="it.product_id">
              <span class="cs-day-item-name">{{ it.product_name }}</span>
              <span class="cs-day-item-qty">× {{ it.quantity }}</span>
              <span class="cs-day-item-amt">¥ {{ it.amount }}</span>
            </div>
          </div>
        </div>
        <div v-if="daily.length === 0" class="cs-empty">
          <img class="cs-empty-ic" :src="bearEmpty" alt="" />
          <div class="cs-empty-t m-hand">还没有消费记录</div>
          <div class="cs-empty-sub">去挑一杯甜甜的吧 ♥</div>
          <span class="cs-empty-btn m-tap" @click="go('/products')">去逛逛</span>
        </div>
      </template>
    </div>

    <nav class="cs-tabbar">
      <div class="cs-tabitem m-tap" @click="go('/home')"><van-icon name="wap-home-o" /><span>首页</span></div>
      <div class="cs-tabitem m-tap" @click="go('/chat')"><van-icon name="chat-o" /><span>蜜语</span></div>
      <div class="cs-tabitem m-tap" @click="go('/products')"><van-icon name="shop-o" /><span>商品</span></div>
      <div class="cs-tabitem m-tap" @click="go('/orders')"><van-icon name="orders-o" /><span>订单</span></div>
      <div class="cs-tabitem on"><van-icon name="user-o" /><span>我的</span></div>
    </nav>
  </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'

import { getConsumptionSummary, getConsumptionProducts, getConsumptionDaily } from '@/api/consumption'
import { getToken } from '@/api/http'
import { useBack } from '@/composables/useBack'

import bearEmpty from '@/assets/deco/bear-empty-cup.png'

const router = useRouter()
const back = useBack()

const tabs = [
  { key: 'product', label: '按商品' },
  { key: 'daily', label: '按日期' },
]
const activeTab = ref('product')

const summary = ref({ total_spend: '0.00', total_orders: 0, total_cups: 0 })
const products = ref([])
const daily = ref([])

const WEEK = ['周日', '周一', '周二', '周三', '周四', '周五', '周六']

function money(v) {
  return Number(v ?? 0).toFixed(2)
}

function buildProducts(rows) {
  const list = Array.isArray(rows) ? rows : []
  const max = list.reduce((m, r) => Math.max(m, Number(r.total_amount ?? 0)), 0)
  return list.map((r) => ({
    product_id: r.product_id,
    product_name: r.product_name || '',
    product_image: r.product_image || '',
    total_quantity: Number(r.total_quantity ?? 0),
    total_amount: money(r.total_amount),
    percent: max > 0 ? Math.max(8, Math.round((Number(r.total_amount ?? 0) / max) * 100)) : 8,
  }))
}

function buildDaily(rows) {
  return (Array.isArray(rows) ? rows : []).map((d) => {
    const dt = new Date(d.date + 'T00:00:00')
    return {
      date: d.date,
      week: Number.isNaN(dt.getTime()) ? '' : WEEK[dt.getDay()],
      total_amount: money(d.total_amount),
      items: (d.items || []).map((it) => ({
        product_id: it.product_id,
        product_name: it.product_name || '',
        quantity: Number(it.quantity ?? 0),
        amount: money(it.amount),
      })),
    }
  })
}

async function load() {
  try {
    const s = await getConsumptionSummary()
    summary.value = {
      total_spend: money(s?.total_spend),
      total_orders: Number(s?.total_orders ?? 0),
      total_cups: Number(s?.total_cups ?? 0),
    }
  } catch {
    summary.value = { total_spend: '0.00', total_orders: 0, total_cups: 0 }
  }
  try {
    products.value = buildProducts(await getConsumptionProducts())
  } catch {
    products.value = []
  }
  try {
    daily.value = buildDaily(await getConsumptionDaily())
  } catch {
    daily.value = []
  }
}

onMounted(() => {
  if (!getToken()) return
  load()
})

function go(path) {
  router.push(path)
}
</script>

<style scoped src="../../styles/views/app/AppConsumption.css"></style>