<template>
  <div class="ct">
    <div class="ct-bg"></div>

    <div class="ct-head">
      <span class="ct-back" @click="router.back()"><van-icon name="arrow-left" /></span>
      <span class="ct-title m-hand">购物车</span>
      <span class="ct-daytag m-hand">Sweet <i>♥</i></span>
    </div>
    <img class="ct-peach" :src="peach" alt="" />

    <div v-if="items.length" class="ct-list">
      <div
        v-for="(it, i) in items"
        :key="it.id + '-' + it.spec"
        class="ct-card"
        :style="{ top: 344 + i * 244 + 'px' }"
      >
        <span class="ct-check" :class="{ on: it.checked }" @click="toggle(it.id, it.spec)">
          <van-icon v-if="it.checked" name="success" />
        </span>
        <div class="ct-photo" @click="goProduct(it.id)">
          <img v-if="it.photo" :src="it.photo" alt="" />
          <div v-else class="ct-photo-emo" :style="{ '--dot': it.dot }">
            <span v-for="n in 5" :key="n" class="ct-dot" :class="`d${n}`"></span>
          </div>
        </div>
        <div class="ct-info">
          <div class="ct-name m-hand" @click="goProduct(it.id)">{{ it.name }}</div>
          <div v-if="it.spec" class="ct-spec">{{ it.spec }}</div>
          <div class="ct-price m-price"><i>¥</i>{{ it.price }}</div>
        </div>
        <div class="ct-qty">
          <span class="ct-step" @click="changeQty(it.id, it.spec, -1)"><van-icon name="minus" /></span>
          <span class="ct-num m-num">{{ it.qty }}</span>
          <span class="ct-step" @click="changeQty(it.id, it.spec, 1)"><van-icon name="plus" /></span>
        </div>
        <span class="ct-del" @click="drop(it.id, it.spec)"><van-icon name="delete-o" /></span>
      </div>
    </div>

    <div v-else class="ct-empty">
      <img class="ct-empty-ic" :src="postcard" alt="" />
      <div class="ct-empty-t m-hand">购物车还是空的</div>
      <div class="ct-empty-sub">去挑一杯今天的甜吧</div>
      <span class="ct-empty-btn" @click="router.push('/products')">去逛逛</span>
    </div>

    <div v-if="items.length" class="ct-tip">
      <span class="ct-tip-ic">❀</span>
      <span class="m-hand">现做现取 · 到店约 8 分钟</span>
      <span class="ct-tip-heart">♥</span>
    </div>

    <div v-if="items.length" class="ct-bar">
      <span class="ct-all" @click="toggleAll">
        <span class="ct-check" :class="{ on: allChecked }">
          <van-icon v-if="allChecked" name="success" />
        </span>
        <b>全选</b>
      </span>
      <div class="ct-total">
        <div class="ct-total-lb">合计</div>
        <div class="ct-total-v m-price"><i>¥</i>{{ checkedTotal }}</div>
      </div>
      <span class="ct-pay" :class="{ off: !checkedCount }" @click="checkout">
        结算({{ checkedCount }})
      </span>
    </div>

    <div v-if="showCheckout" class="ct-mask" @click.self="closeCheckout">
      <div class="ct-sheet">
        <div class="ct-sheet-head">
          <span class="ct-sheet-title m-hand">确认订单</span>
          <span class="ct-sheet-close" @click="closeCheckout"><van-icon name="cross" /></span>
        </div>

        <div class="ct-sheet-lb">配送方式</div>
        <div class="ct-modes">
          <div class="ct-mode" :class="{ on: deliveryType === 1 }" @click="deliveryType = 1">
            <span class="ct-mode-ic">🏪</span>
            <div class="ct-mode-txt">
              <div class="ct-mode-t">到店自取</div>
              <div class="ct-mode-s">现做现取 · 约 8 分钟</div>
            </div>
            <span class="ct-mode-dot"></span>
          </div>
          <div class="ct-mode" :class="{ on: deliveryType === 2 }" @click="deliveryType = 2">
            <span class="ct-mode-ic">🛵</span>
            <div class="ct-mode-txt">
              <div class="ct-mode-t">送货上门</div>
              <div class="ct-mode-s">配送费 ¥{{ DELIVERY_FEE }}</div>
            </div>
            <span class="ct-mode-dot"></span>
          </div>
        </div>

        <div v-if="deliveryType === 2" class="ct-addr" @click="pickAddress">
          <span class="ct-addr-ic">📍</span>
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
            class="ct-time"
            :class="{ on: appointment === t.key }"
            @click="appointment = t.key"
          >{{ t.label }}</span>
        </div>

        <div class="ct-sheet-lb">备注</div>
        <textarea v-model="note" class="ct-note" maxlength="100" placeholder="口味偏好、放门口…（选填）"></textarea>

        <div class="ct-sheet-sum">
          <span class="ct-sheet-sum-lb">合计</span>
          <span class="ct-sheet-sum-v m-price">¥{{ totalPay }}</span>
        </div>
        <span class="ct-sheet-btn" :class="{ off: submitting }" @click="submitOrder">
          {{ submitting ? '提交中…' : '确认下单' }}
        </span>
      </div>
    </div>

    <div class="ct-homebar"></div>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { showSuccessToast, showToast } from 'vant'

import { useCart } from '@/composables/useCart'
import { getToken, clearSession } from '@/api/http'
import { createOrder } from '@/api/orders'
import { getAddresses } from '@/api/addresses'

import peach from '@/assets/deco/ol-peach.png'
import postcard from '@/assets/deco/postcard.png'

const router = useRouter()
const { items, allChecked, checkedCount, checkedTotal, toggle, toggleAll, changeQty, remove, clearChecked } = useCart()

const DELIVERY_FEE = 5
const ADDRESS_KEY = 'miyu-checkout-address'

const submitting = ref(false)
const showCheckout = ref(false)
const deliveryType = ref(1)
const appointment = ref('now')
const note = ref('')
const address = ref(null)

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
  showCheckout.value = true
}

function closeCheckout() {
  showCheckout.value = false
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