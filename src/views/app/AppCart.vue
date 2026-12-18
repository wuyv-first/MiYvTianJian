<template>
  <div class="ct">
    <div class="ct-bg"></div>

    <div class="ct-head">
      <span class="ct-back m-tap" @click="back"><van-icon name="arrow-left" /></span>
      <span class="ct-title m-hand">购物车</span>
    </div>

    <div v-if="items.length" class="ct-list">
      <div
        v-for="it in items"
        :key="it.id + '-' + it.spec"
        class="ct-card"
      >
        <span class="ct-check m-tap" :class="{ on: it.checked }" @click="toggle(it.id, it.spec)">
          <van-icon v-if="it.checked" name="success" />
        </span>
        <div class="ct-photo m-tap" @click="goProduct(it.id)">
          <img v-if="photoOf(it)" :src="photoOf(it)" alt="" />
          <div v-else class="ct-photo-emo" :style="{ '--dot': it.dot }">
            <span v-for="n in 5" :key="n" class="ct-dot" :class="`d${n}`"></span>
          </div>
        </div>
        <div class="ct-info">
          <div class="ct-name m-hand" @click="goProduct(it.id)">{{ it.name }}</div>
          <div v-if="it.spec" class="ct-spec">{{ it.spec }}</div>
          <div class="ct-bot">
            <div class="ct-price m-price"><i>¥</i>{{ money(it.price) }}</div>
            <div class="ct-qty">
              <span class="ct-step m-tap" @click="changeQty(it.id, it.spec, -1)"><van-icon name="minus" /></span>
              <span class="ct-num m-num">{{ it.qty }}</span>
              <span class="ct-step m-tap" @click="changeQty(it.id, it.spec, 1)"><van-icon name="plus" /></span>
            </div>
          </div>
        </div>
        <span class="ct-del m-tap" @click="drop(it.id, it.spec)"><van-icon name="delete-o" /></span>
      </div>
    </div>

    <div v-else class="ct-empty">
      <img class="ct-empty-ic" :src="emptyBear" alt="" />
      <div class="ct-empty-t m-hand">购物车还是空的</div>
      <div class="ct-empty-sub">去挑一杯今天的甜吧</div>
      <span class="ct-empty-btn m-tap" @click="router.push('/products')">去逛逛</span>
    </div>

    <div v-if="items.length" class="ct-tip">
      <span class="ct-tip-ic">❀</span>
      <span class="m-hand">现做现取 · 到店约 8 分钟</span>
      <span class="ct-tip-heart">♥</span>
    </div>

    <div v-if="items.length" class="ct-bar">
      <span class="ct-all m-tap" @click="toggleAll">
        <span class="ct-check" :class="{ on: allChecked }">
          <van-icon v-if="allChecked" name="success" />
        </span>
        <b>全选</b>
      </span>
      <div class="ct-total">
        <div class="ct-total-lb">合计</div>
        <div class="ct-total-v m-price"><i>¥</i>{{ money(checkedTotal) }}</div>
      </div>
      <span class="ct-pay m-tap" :class="{ off: !checkedCount }" @click="checkout">
        结算({{ checkedCount }})
      </span>
    </div>

    <div v-if="showCheckout" class="ct-mask" @click.self="closeCheckout">
      <div ref="sheetRef" class="ct-sheet" :style="{ height: sheetHeight ? sheetHeight + 'px' : 'auto' }">
        <div
          class="ct-grip m-tap"
          @click="toggleSheetHeight"
          @mousedown.prevent="onGripDown"
          @touchstart.prevent="onGripDown"
        >
          <span class="ct-grip-bar"></span>
        </div>
        <div class="ct-sheet-head">
          <span class="ct-sheet-title m-hand">确认订单</span>
          <span class="ct-sheet-close m-tap" @click="closeCheckout"><van-icon name="cross" /></span>
        </div>

        <div class="ct-sheet-body">
        <div class="ct-sheet-lb">配送方式</div>
        <div class="ct-modes">
          <div class="ct-mode m-tap" :class="{ on: deliveryType === 1 }" @click="deliveryType = 1">
            <span class="ct-mode-ic">🏪</span>
            <div class="ct-mode-txt">
              <div class="ct-mode-t">到店自取</div>
              <div class="ct-mode-s">现做现取 · 约 8 分钟</div>
            </div>
            <span class="ct-mode-dot"></span>
          </div>
          <div class="ct-mode m-tap" :class="{ on: deliveryType === 2 }" @click="deliveryType = 2">
            <span class="ct-mode-ic">🛵</span>
            <div class="ct-mode-txt">
              <div class="ct-mode-t">送货上门</div>
              <div class="ct-mode-s">配送费 ¥{{ DELIVERY_FEE }}</div>
            </div>
            <span class="ct-mode-dot"></span>
          </div>
        </div>

        <div v-if="deliveryType === 2" class="ct-addr m-tap" @click="pickAddress">
          <span class="ct-addr-ic"><van-icon name="location-o" /></span>
          <div class="ct-addr-info">
            <template v-if="address">
              <div class="ct-addr-line">
                <b class="m-hand">{{ address.name }}</b>
                <span>{{ address.phone }}</span>
                <span v-if="address.isDefault" class="ct-addr-badge">默认</span>
              </div>
              <div class="ct-addr-detail">{{ address.region }} {{ address.detail }}</div>
            </template>
            <div v-else class="ct-addr-empty">还没有收货地址，点此去添加</div>
          </div>
          <van-icon class="ct-addr-arrow" name="arrow" />
        </div>

        <div class="ct-sheet-lb">预约时间</div>
        <div class="ct-times">
          <span
            v-for="t in timeOptions"
            :key="t.key"
            class="ct-time m-tap"
            :class="{ on: appointment === t.key }"
            @click="appointment = t.key"
          >{{ t.label }}</span>
        </div>

        <div class="ct-sheet-lb">备注</div>
        <textarea v-model="note" class="ct-note" maxlength="100" placeholder="口味偏好、放门口…（选填）"></textarea>
        </div>

        <div class="ct-sheet-foot">
        <div class="ct-sheet-sum">
          <span class="ct-sheet-sum-lb">合计</span>
          <span class="ct-sheet-sum-v m-price">¥{{ money(totalPay) }}</span>
        </div>
        <span class="ct-sheet-btn m-tap" :class="{ off: submitting }" @click="submitOrder">
          {{ submitting ? '提交中…' : '确认下单' }}
        </span>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { showSuccessToast, showToast } from 'vant'

import { useCart } from '@/composables/useCart'
import { useBack } from '@/composables/useBack'
import { getToken, clearSession } from '@/api/http'
import { createOrder } from '@/api/orders'
import { getAddresses } from '@/api/addresses'
import { money } from '@/utils/money'

import emptyBear from '@/assets/deco/bear-cart.png'
import p1 from '@/assets/prod/photo1.png'
import p2 from '@/assets/prod/photo2.png'
import p3 from '@/assets/prod/photo3.png'
import p4 from '@/assets/prod/photo4.png'
import p5 from '@/assets/prod/photo5.png'
import p6 from '@/assets/prod/photo6.png'

const NAME_PHOTOS = {
  桂花乌龙拿铁: p1,
  海盐焦糖玛奇朵: p2,
  草莓芝士冰沙: p3,
  满杯百香果: p4,
  港式丝袜奶茶: p5,
  蜂蜜柚子茶: p6,
}

function photoOf(it) {
  return it?.photo || NAME_PHOTOS[it?.name] || ''
}

const router = useRouter()
const back = useBack()
const { items, allChecked, checkedCount, checkedTotal, toggle, toggleAll, changeQty, remove, clearChecked } = useCart()

const DELIVERY_FEE = 5
const ADDRESS_KEY = 'miyu-checkout-address'

const submitting = ref(false)
const showCheckout = ref(false)
const deliveryType = ref(1)
const appointment = ref('now')
const note = ref('')
const address = ref(null)
const sheetHeight = ref(0)
const sheetRef = ref(null)

const SHEET_MAX_RATIO = 0.9
const SHEET_MIN_RATIO = 0.45

let dragStartY = 0
let dragStartHeight = 0
let dragging = false
let dragMoved = false
let suppressToggle = false

function stageHeightPx() {
  const el = document.querySelector('.phone-stage')
  return el ? el.clientHeight : 1400
}

function clampSheet(h) {
  const stage = stageHeightPx()
  return Math.min(stage * SHEET_MAX_RATIO, Math.max(stage * SHEET_MIN_RATIO, h))
}

function applySheetHeight() {
  sheetHeight.value = 0
  requestAnimationFrame(() => {
    const el = sheetRef.value
    if (!el) return
    const stage = stageHeightPx()
    const natural = el.scrollHeight
    const h = clampSheet(Math.min(natural + 8, stage * SHEET_MAX_RATIO))
    sheetHeight.value = Math.round(h)
  })
}

function toggleSheetHeight() {
  if (suppressToggle) {
    suppressToggle = false
    return
  }
  const stage = stageHeightPx()
  const expanded = sheetHeight.value > stage * 0.7
  sheetHeight.value = Math.round(clampSheet(stage * (expanded ? 0.55 : 0.9)))
}

function onGripDown(e) {
  dragging = true
  dragMoved = false
  const point = e.touches ? e.touches[0] : e
  dragStartY = point.clientY
  dragStartHeight = sheetHeight.value
  window.addEventListener('mousemove', onGripMove)
  window.addEventListener('mouseup', onGripUp)
  window.addEventListener('touchmove', onGripMove, { passive: false })
  window.addEventListener('touchend', onGripUp)
}

function onGripMove(e) {
  if (!dragging) return
  const point = e.touches ? e.touches[0] : e
  const scale = (document.documentElement.clientWidth || window.innerWidth) / 1152
  const delta = (dragStartY - point.clientY) / (scale || 1)
  if (Math.abs(point.clientY - dragStartY) > 4) dragMoved = true
  sheetHeight.value = Math.round(clampSheet(dragStartHeight + delta))
  if (e.cancelable) e.preventDefault()
}

function onGripUp() {
  if (dragging && dragMoved) suppressToggle = true
  dragging = false
  dragMoved = false
  window.removeEventListener('mousemove', onGripMove)
  window.removeEventListener('mouseup', onGripUp)
  window.removeEventListener('touchmove', onGripMove)
  window.removeEventListener('touchend', onGripUp)
}

const timeOptions = [
  { key: 'now', label: '立即' },
  { key: '15', label: '15 分钟后' },
  { key: '30', label: '30 分钟后' },
  { key: '60', label: '1 小时后' },
]

const totalPay = computed(() => {
  const base = Number(checkedTotal.value) || 0
  const fee = deliveryType.value === 2 ? DELIVERY_FEE : 0
  return (base + fee).toFixed(2)
})

function mapAddress(a) {
  return {
    id: a.id,
    name: a.receiver_name || '',
    phone: a.phone_mask || a.phone || '',
    region: a.region || '',
    detail: a.detail || '',
    isDefault: a.is_default === 1,
  }
}

function readSavedAddress() {
  try {
    const raw = sessionStorage.getItem(ADDRESS_KEY)
    if (!raw) return null
    return JSON.parse(raw)
  } catch {
    return null
  }
}

async function loadDefaultAddress() {
  try {
    const list = await getAddresses()
    if (Array.isArray(list) && list.length) {
      const def = list.find((a) => a.is_default === 1) || list[0]
      address.value = mapAddress(def)
    }
  } catch { /* 无地址时忽略 */ }
}

function goProduct(id) { router.push(`/product/${id}`) }
function drop(id, spec) {
  remove(id, spec)
  showToast('已移出购物车')
}

async function checkout() {
  if (!checkedCount.value) return showToast('请先选择要结算的商品')
  if (submitting.value) return
  if (!getToken()) {
    showToast('请先登录')
    return router.push('/login')
  }
  if (!address.value) {
    address.value = readSavedAddress()
    if (!address.value) await loadDefaultAddress()
  }
  applySheetHeight()
  showCheckout.value = true
}

function closeCheckout() {
  showCheckout.value = false
  onGripUp()
}

function pickAddress() {
  router.push({ path: '/address', query: { mode: 'select' } })
}

async function submitOrder() {
  if (submitting.value) return
  if (deliveryType.value === 2 && !address.value) {
    showToast('请先选择收货地址')
    return
  }
  submitting.value = true
  try {
    const checkedItems = items.value.filter((it) => it.checked)
    const payload = {
      delivery_type: deliveryType.value,
      address_id: deliveryType.value === 2 && address.value ? address.value.id : undefined,
      receiver_name: deliveryType.value === 2 && address.value ? address.value.name : '',
      receiver_phone: '',
      receiver_address: deliveryType.value === 2 && address.value
        ? `${address.value.region} ${address.value.detail}`
        : '',
      appointment_time: appointment.value === 'now' ? '' : appointment.value,
      remark: note.value,
      items: checkedItems.map((it) => ({
        product_id: it.id,
        product_spec: JSON.stringify({ text: it.spec || '' }),
        quantity: it.qty,
      })),
    }

    const order = await createOrder(payload)
    sessionStorage.removeItem(ADDRESS_KEY)
    showCheckout.value = false
    clearChecked()
    showSuccessToast('下单成功！')
    setTimeout(() => router.push(`/order/${order.id}`), 700)
  } catch (err) {
    if (err?.code === 40101) {
      clearSession()
      showToast('登录已失效，请重新登录')
      router.push('/login')
    } else {
      showToast(err?.message || '下单失败')
    }
  } finally {
    submitting.value = false
  }
}

onMounted(() => {
  const saved = readSavedAddress()
  if (saved) address.value = saved
})
</script>

<style scoped src="../../styles/views/app/AppCart.css"></style>