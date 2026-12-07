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
          <p class="pt-name">我的订单</p>
          <p class="pt-sub">甜蜜回味，尽在掌中</p>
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

        <div class="order-list">
          <div class="order-card" v-for="o in filteredOrders" :key="o.id">
            <div class="o-head">
              <span class="o-no">订单号 {{ o.id }}</span>
              <span class="o-time">{{ o.time }}</span>
              <span class="o-status" :class="'status-' + o.status">{{ o.statusLabel }}</span>
            </div>
            <div class="o-body">
              <div class="o-items">
                <div class="o-item" v-for="item in o.items" :key="item.name">
                  <img :src="item.photo" class="o-photo" />
                  <div class="o-info">
                    <p class="o-iname">{{ item.name }}</p>
                    <p class="o-iprice">¥ {{ item.price }} × {{ item.qty }}</p>
                  </div>
                </div>
              </div>
              <div class="o-total">
                <p class="o-tlabel">合计</p>
                <p class="o-tvalue">¥ {{ o.total }}</p>
              </div>
            </div>
            <div class="o-foot">
              <el-button v-if="o.status === 'done'" class="btn-o btn-ghost" @click="reorder(o)">再来一单</el-button>
              <el-button v-if="o.status === 'paid'" class="btn-o btn-ghost" @click="refund(o)">申请退款</el-button>
              <el-button v-if="o.status === 'done'" class="btn-o btn-ghost" @click="review(o)">发表评价</el-button>
            </div>
          </div>

          <div v-if="filteredOrders.length === 0" class="empty">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.4">
              <circle cx="12" cy="12" r="9" />
              <path d="M8 15s1.5-2 4-2 4 2 4 2" />
              <circle cx="9" cy="10" r="1" fill="currentColor" />
              <circle cx="15" cy="10" r="1" fill="currentColor" />
            </svg>
            <p>暂无订单记录</p>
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
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'

import { brand, navs } from '@/data/site'
import { features } from '@/data/features'
import { getOrders } from '@/api/orders'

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
  { key: 'all', label: '全部' },
  { key: 'pending', label: '待支付' },
  { key: 'paid', label: '进行中' },
  { key: 'done', label: '已完成' },
  { key: 'refund', label: '退款/售后' },
]
const activeTab = ref('all')

const STATUS_MAP = {
  PENDING: { key: 'pending', label: '待支付' },
  PAID: { key: 'paid', label: '已支付' },
  DELIVERING: { key: 'paid', label: '待取餐' },
  COMPLETED: { key: 'done', label: '已完成' },
  CANCELLED: { key: 'cancelled', label: '已取消' },
}

const orders = ref([])

function mapOrder(o) {
  const st = STATUS_MAP[o.status] || { key: 'pending', label: o.status || '' }
  return {
    id: o.order_no || o.id,
    time: String(o.created_time || '').replace('T', ' ').slice(0, 16),
    status: st.key,
    statusLabel: st.label,
    items: (o.items || []).map((it) => ({
      photo: it.product_image || '',
      name: it.product_name || '',
      price: Number(it.unit_price ?? 0).toFixed(2),
      qty: it.quantity ?? 1,
    })),
    total: Number(o.pay_amount ?? 0).toFixed(2),
  }
}

async function load() {
  try {
    const data = await getOrders({ pageNum: 1, pageSize: 20 })
    orders.value = (Array.isArray(data?.list) ? data.list : []).map(mapOrder)
  } catch {
    orders.value = []
  }
}

onMounted(load)

const filteredOrders = computed(() =>
  activeTab.value === 'all' ? orders.value : orders.value.filter((o) => o.status === activeTab.value),
)

function goNav(path) {
  router.push(path)
}

function reorder(o) { ElMessage.info(`PC 端暂不支持下单，请使用 APP 下单「${o.id}」同款`) }
function refund(o) { ElMessage.warning(`退款需使用手机 APP 提交，订单 ${o.id}`); qrOpen.value = true }
function review(o) { ElMessage.info(`发表评价请使用手机 APP`) }
</script>

<style scoped src="../styles/views/PcOrders.css"></style>