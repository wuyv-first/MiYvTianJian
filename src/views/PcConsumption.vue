<template>
  <div class="page">
    <div v-if="!narrow" class="viewport">
      <StageCanvas :scale="scale">
        <SiteHeader
          :brand="brand"
          :navs="navs"
          active-path="/pc/me"
          :lifted="true"
          @nav="goNav"
          @open-qr="qrOpen = true"
        />

        <div class="page-title">
          <p class="pt-name">消费账单</p>
          <p class="pt-sub">每一杯的甜蜜，都被好好记着</p>
        </div>

        <div class="sum-row">
          <div class="sum-card main">
            <span class="sum-ico">
              <svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.5">
                <path d="M3 6h14v10H3z" />
                <path d="M3 9h14" />
                <circle cx="7" cy="13" r="1" fill="currentColor" stroke="none" />
              </svg>
            </span>
            <span class="sum-text">
              <span class="sum-num">¥ {{ summary.total_spend }}</span>
              <span class="sum-lbl">历史消费总支出</span>
            </span>
          </div>
          <div class="sum-card">
            <span class="sum-ico">
              <svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.5">
                <rect x="4" y="6" width="12" height="11" rx="2" />
                <path d="M7 4h6v3H7z" />
              </svg>
            </span>
            <span class="sum-text">
              <span class="sum-num small">{{ summary.total_orders }}</span>
              <span class="sum-lbl">有效订单</span>
            </span>
          </div>
          <div class="sum-card">
            <span class="sum-ico">
              <svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.5">
                <path d="M5 5h8l1 10H4z" />
                <path d="M13 8h2a2 2 0 010 4h-1" />
              </svg>
            </span>
            <span class="sum-text">
              <span class="sum-num small">{{ summary.total_cups }}</span>
              <span class="sum-lbl">累计杯数</span>
            </span>
          </div>
          <div class="sum-card">
            <span class="sum-ico">
              <svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.5">
                <circle cx="7" cy="8" r="3" />
                <path d="M2 17c0-3 2.5-5 5-5s5 2 5 5" />
                <path d="M14 7h4M16 5v4" />
              </svg>
            </span>
            <span class="sum-text">
              <span class="sum-num small">{{ summary.total_products }}</span>
              <span class="sum-lbl">品类数</span>
            </span>
          </div>
        </div>

        <div class="tabs">
          <span
            v-for="t in tabs"
            :key="t.key"
            class="tab"
            :class="{ on: activeTab === t.key }"
            @click="activeTab = t.key"
          >{{ t.label }}</span>
        </div>

        <div class="panel">
          <div v-if="activeTab === 'product'">
            <div class="prod-row" v-for="p in products" :key="p.product_id">
              <img v-if="p.product_image" class="prod-img" :src="p.product_image" alt="" />
              <div v-else class="prod-img"></div>
              <div class="prod-info">
                <p class="prod-name">{{ p.product_name }}</p>
                <p class="prod-meta">共 {{ p.total_quantity }} 杯</p>
              </div>
              <div class="bar-wrap">
                <div class="bar-fill" :style="{ width: p.percent + '%' }"></div>
              </div>
              <span class="prod-amt">¥ {{ p.total_amount }}</span>
            </div>
            <div v-if="products.length === 0" class="empty">
              <img class="empty-art" :src="emptyBear" alt="" />
              <p>还没有消费记录</p>
              <span class="empty-sub">去挑一杯甜甜的吧</span>
            </div>
          </div>

          <div v-else>
            <div class="day-card" v-for="d in daily" :key="d.date">
              <div class="day-head">
                <span class="day-date">{{ d.date }}</span>
                <span class="day-week">{{ d.week }}</span>
                <span class="day-total">¥ {{ d.total_amount }}</span>
              </div>
              <div class="day-items">
                <div class="day-item" v-for="it in d.items" :key="it.product_id">
                  <span class="day-item-name">{{ it.product_name }}</span>
                  <span class="day-item-qty">× {{ it.quantity }}</span>
                  <span class="day-item-amt">¥ {{ it.amount }}</span>
                </div>
              </div>
            </div>
            <div v-if="daily.length === 0" class="empty">
              <img class="empty-art" :src="emptyBear" alt="" />
              <p>还没有消费记录</p>
              <span class="empty-sub">去挑一杯甜甜的吧</span>
            </div>
          </div>
        </div>

        <FeatureBar :features="features" />
      </StageCanvas>
    </div>

    <NarrowHint v-else />
    <AppDownloadDialog v-model="qrOpen" />
  </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'

import { brand, navs } from '@/data/site'
import { features } from '@/data/features'
import { getConsumptionSummary, getConsumptionProducts, getConsumptionDaily } from '@/api/consumption'

import emptyBear from '@/assets/deco/bear-empty-cup.png'

import { useStageScale } from '@/composables/useStageScale'

import StageCanvas from '@/components/pc/StageCanvas.vue'
import SiteHeader from '@/components/pc/SiteHeader.vue'
import FeatureBar from '@/components/pc/FeatureBar.vue'
import NarrowHint from '@/components/pc/NarrowHint.vue'
import AppDownloadDialog from '@/components/pc/AppDownloadDialog.vue'

const router = useRouter()
const { scale, narrow } = useStageScale()
const qrOpen = ref(false)

const tabs = [
  { key: 'product', label: '按商品' },
  { key: 'daily', label: '按日期' },
]
const activeTab = ref('product')

const summary = ref({ total_spend: '0.00', total_orders: 0, total_cups: 0, total_products: 0 })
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
    percent: max > 0 ? Math.max(6, Math.round((Number(r.total_amount ?? 0) / max) * 100)) : 6,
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
      total_products: Number(s?.total_products ?? 0),
    }
  } catch {
    summary.value = { total_spend: '0.00', total_orders: 0, total_cups: 0, total_products: 0 }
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

onMounted(load)

function goNav(path) {
  router.push(path)
}
</script>

<style scoped src="../styles/views/PcConsumption.css"></style>