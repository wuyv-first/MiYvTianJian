<template>
  <div class="cp">
    <div class="cp-bg"></div>

    <div class="cp-head">
      <span class="cp-back m-tap" @click="back"><van-icon name="arrow-left" /></span>
      <span class="cp-title m-hand">我的甜券</span>
      <span class="cp-daytag m-hand">Sweet <i>♥</i></span>
    </div>
    <img class="cp-peach" :src="peach" alt="" />

    <div class="cp-tabs">
      <span
        v-for="(t, i) in tabs"
        :key="t"
        class="cp-tab m-tap"
        :class="{ on: active === i }"
        @click="switchTab(i)"
      >{{ t }}</span>
    </div>

    <div class="cp-list">
      <div
        v-for="c in list"
        :key="c.id"
        class="cp-card"
        :class="{ off: c.received && active === 0, invalid: !c.valid, dead: c.expired }"
      >
        <div class="cp-left">
          <div class="cp-amt"><i>¥</i>{{ c.valid ? c.amount : '—' }}</div>
          <div class="cp-min">
            {{ !c.valid ? '券信息已失效' : c.min > 0 ? `满 ${c.min} 可用` : '无门槛' }}
          </div>
        </div>
        <div class="cp-notch top"></div>
        <div class="cp-notch bot"></div>
        <div class="cp-dash"></div>
        <div class="cp-mid">
          <div class="cp-name m-hand">{{ c.name || '未知甜券' }}</div>
          <div class="cp-exp">{{ c.expired ? '已过期' : `有效期至 ${c.expire || '—'}` }}</div>
          <div class="cp-tagline">甜间限定 · 单笔订单限用一张</div>
        </div>
        <div class="cp-right">
          <span
            v-if="c.expired"
            class="cp-get m-tap done disabled"
          >已失效</span>
          <span
            v-else
            class="cp-get m-tap"
            :class="{ done: c.received && active === 0 }"
            @click="receive(c)"
          >
            {{ c.received ? '去使用' : '领取' }}
          </span>
        </div>
      </div>

      <div v-if="!list.length" class="cp-empty">
        <img class="cp-post" :src="postcard" alt="" />
        <span class="m-hand">
          {{ active === 2 ? '还没有过期的甜券哦' : '暂时没有甜券，明天再来看看吧' }}
        </span>
      </div>
    </div>

    <div class="cp-tip">
      <img class="cp-post" :src="postcard" alt="" />
      <span class="m-hand">甜券每天更新，记得来领哦</span>
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { showSuccessToast, showToast } from 'vant'

import { getAvailableCoupons, getMyCoupons, getExpiredCoupons, claimCoupon } from '@/api/coupons'
import { getToken } from '@/api/http'
import { useBack } from '@/composables/useBack'

import peach from '@/assets/deco/ol-peach.png'
import postcard from '@/assets/deco/postcard.png'

const router = useRouter()
const back = useBack()
const tabs = ['可领券', '我的券', '已过期']
const active = ref(0)

const available = ref([])
const mine = ref([])
const expired = ref([])

function formatDate(t) {
  if (!t) return ''
  const d = new Date(t)
  if (Number.isNaN(d.getTime())) return String(t)
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`
}

function mapCoupon(c, received = false, isExpired = false) {
  const amount = c.reduce_amount == null ? null : Number(c.reduce_amount)
  const min = c.threshold_amount == null ? null : Number(c.threshold_amount)
  return {
    id: c.id,
    amount,
    min,
    name: c.name || '',
    expire: formatDate(c.valid_to),
    received,
    expired: isExpired,
    valid: amount !== null && !!c.name,
    group: received ? 1 : 0,
  }
}

async function loadAvailable() {
  try {
    const data = await getAvailableCoupons()
    const mineIds = new Set(mine.value.map((m) => m.id))
    available.value = (Array.isArray(data) ? data : []).map((c) => mapCoupon(c, mineIds.has(c.id)))
  } catch {
    available.value = []
  }
}

async function loadMine() {
  try {
    const data = await getMyCoupons()
    mine.value = (Array.isArray(data) ? data : []).map((c) => mapCoupon(c, true))
  } catch {
    mine.value = []
  }
}

async function loadExpired() {
  if (!getToken()) {
    expired.value = []
    return
  }
  try {
    const data = await getExpiredCoupons()
    expired.value = (Array.isArray(data) ? data : []).map((c) => mapCoupon(c, true, true))
  } catch {
    expired.value = []
  }
}

async function receive(c) {
  if (c.expired) return
  if (c.received) return router.push('/home')
  if (!getToken()) {
    showToast('请先登录')
    return router.push('/login')
  }
  try {
    await claimCoupon(c.id)
    showSuccessToast('已放入我的甜券')
    await loadMine()
    await loadAvailable()
  } catch (err) {
    showToast(err?.message || '领券失败')
  }
}

const list = computed(() => {
  if (active.value === 1) return mine.value
  if (active.value === 2) return expired.value
  return available.value
})

function switchTab(i) {
  active.value = i
  if (i === 1) loadMine()
  if (i === 2) loadExpired()
}

onMounted(async () => {
  if (getToken()) {
    await loadMine()
    await loadExpired()
  }
  await loadAvailable()
})
</script>

<style scoped src="../../styles/views/app/AppCoupons.css"></style>