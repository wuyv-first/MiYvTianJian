<template>
  <div class="dp">
    <div class="dp-bg"></div>

    <div class="dp-head">
      <span class="dp-back m-tap" @click="back"><van-icon name="arrow-left" /></span>
      <span class="dp-title m-hand">订单详情 <i>♥</i></span>
      <span class="dp-service m-tap" @click="toast('客服正在赶来，请稍候')">客服 <van-icon name="service-o" /></span>
    </div>

    <div class="dp-make">
      <div class="dp-make-top">
        <span class="dp-make-ic">☕</span>
        <div>
          <div class="dp-make-t">{{ statusText }} <i>♥</i></div>
          <div class="dp-make-s">支付时间 {{ formatTime(order?.pay_time) || "待支付" }}</div>
        </div>
      </div>
      <div class="dp-steps">
        <span
          v-for="(s, i) in steps"
          :key="s"
          class="dp-step"
          :class="{ on: i <= activeStep }"
        >
          <i class="dp-dot"><b v-if="i <= activeStep">✓</b></i>
          <em>{{ s }}</em>
        </span>
        <span class="dp-step-line"></span>
      </div>
      <div class="dp-tape"></div>
    </div>

    <div class="dp-bear-slot"><img class="dp-bear" :src="bearPeach" alt="" /></div>

    <div class="dp-code">
      <div class="dp-code-main">
        <div class="dp-code-lb"><van-icon class="dp-code-ic" name="qr" />{{ deliveryType === 2 ? '配送单号' : '取餐码' }}</div>
        <div class="dp-code-num m-num">{{ pickCode }}</div>
        <div class="dp-code-sub">{{ deliveryType === 2 ? '骑手送达时请留意电话' : '到店出示取餐码' }}</div>
      </div>
      <div class="dp-code-qr"><van-icon name="qr" /></div>
    </div>

    <div class="dp-items">
      <div class="dp-items-head">
        <span>商品明细</span>
        <span class="dp-items-more"><van-icon name="arrow" /></span>
      </div>
      <div v-for="(it, idx) in items" :key="it.id" class="dp-item">
        <div class="dp-item-photo">
          <img v-if="it.product_image" :src="it.product_image" alt="" />
          <img v-else :src="itemPhoto(it, idx)" alt="" />
        </div>
        <div class="dp-item-info">
          <div class="dp-item-name">{{ it.product_name }}</div>
          <div class="dp-item-sub">{{ specText(it.spec_snapshot) }}</div>
        </div>
        <div class="dp-item-right">
          <span class="dp-qty">×{{ it.quantity }}</span>
          <span class="dp-price m-price">¥{{ money(it.subtotal) }}</span>
        </div>
      </div>
      <div v-if="!items.length" class="dp-item">
        <div class="dp-item-info"><div class="dp-item-name">暂无商品明细</div></div>
      </div>
      <div class="dp-split"></div>
      <div class="dp-line"><span>商品小计</span><span class="m-price">¥ {{ money(totalAmount) }}</span></div>
      <div class="dp-line"><span>优惠 <span class="dp-coupon">优惠券</span></span><span class="dp-minus">- ¥ {{ money(discountAmount) }}</span></div>
      <div v-if="deliveryFee > 0" class="dp-line"><span>配送费</span><span class="m-price">¥ {{ money(deliveryFee) }}</span></div>
      <div class="dp-line total"><span>实付</span><span class="dp-total m-price">¥ {{ money(payAmount) }}</span></div>
      <div v-if="refundText" class="dp-line">
        <span>退款状态</span>
        <span class="dp-refund">{{ refundText }}<template v-if="order?.refund_amount"> ¥{{ money(order.refund_amount) }}</template></span>
      </div>
    </div>

    <div class="dp-info">
      <div class="dp-info-head">订单信息</div>
      <div class="dp-info-row"><van-icon class="dp-info-ic" name="orders-o" /><span>订单号</span><span class="dp-info-v">{{ order?.order_no || '' }}</span></div>
      <div class="dp-info-row"><van-icon class="dp-info-ic" name="clock-o" /><span>支付时间</span><span class="dp-info-v">{{ formatTime(order?.pay_time) || "未支付" }}</span></div>
      <div class="dp-info-row"><van-icon class="dp-info-ic" name="logistics" /><span>配送方式</span><span class="dp-info-v">{{ deliveryType === 2 ? '送货上门' : '到店自取' }}</span></div>
      <div v-if="order?.appointment_time" class="dp-info-row"><van-icon class="dp-info-ic" name="underway-o" /><span>预约时间</span><span class="dp-info-v">{{ appointmentText }}</span></div>
      <div class="dp-info-row"><van-icon class="dp-info-ic" name="manager-o" /><span>收货信息</span><span class="dp-info-v">{{ order?.receiver_name || '—' }} {{ order?.receiver_phone_mask || '' }}</span></div>
      <div class="dp-info-row"><van-icon class="dp-info-ic" name="location-o" /><span>收货地址</span><span class="dp-info-v">{{ order?.receiver_address || '—' }}</span></div>
      <div class="dp-info-row"><van-icon class="dp-info-ic" name="edit" /><span>备注</span><span class="dp-info-v">{{ order?.remark || '无' }}</span></div>
    </div>


    <div class="dp-foot">
      <span v-if="order?.status === 'PENDING'" class="dp-btn ghost m-tap" @click="doCancel"><van-icon name="records" /> 取消订单</span>
      <span v-else-if="order?.status === 'COMPLETED'" class="dp-btn ghost m-tap" @click="reorder"><van-icon name="shopping-cart-o" /> 再来一单</span>
      <span v-else-if="refundText" class="dp-btn ghost disabled">{{ refundText }}</span>
      <span v-else-if="order?.status !== 'CANCELLED'" class="dp-btn ghost m-tap" @click="doRefund"><van-icon name="records" /> 申请退款</span>

      <span v-if="order?.status === 'PENDING'" class="dp-btn solid m-tap" @click="doPay"><van-icon name="gold-coin-o" /> 立即支付</span>
      <span v-else-if="order?.status === 'PAID'" class="dp-btn solid m-tap" @click="toast('正在为你制作，请稍候')"><van-icon name="clock-o" /> 制作中</span>
      <span v-else-if="order?.status === 'DELIVERING'" class="dp-btn solid m-tap" @click="doConfirm"><van-icon name="passed" /> 确认收货</span>
      <span v-else-if="order?.status === 'COMPLETED' && canComment" class="dp-btn solid m-tap" @click="goReview"><van-icon name="edit" /> 去评价</span>
      <span v-else-if="order?.status === 'COMPLETED'" class="dp-btn solid m-tap" @click="goReviews"><van-icon name="comment-o" /> 查看评价</span>
      <span v-else class="dp-btn solid m-tap" @click="reorder"><van-icon name="shopping-cart-o" /> 再来一单</span>
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { showToast, showConfirmDialog, showSuccessToast } from 'vant'

import { getOrder, cancelOrder, payOrder, confirmOrder, applyRefund } from '@/api/orders'
import { getToken, clearSession } from '@/api/http'
import { useCart } from '@/composables/useCart'
import { useBack } from '@/composables/useBack'

import bearPeach from '@/assets/deco/od-bear-peach.png'
import p1 from '@/assets/prod/photo1.png'
import p2 from '@/assets/prod/photo2.png'
import p3 from '@/assets/prod/photo3.png'
import p4 from '@/assets/prod/photo4.png'
import p5 from '@/assets/prod/photo5.png'
import p6 from '@/assets/prod/photo6.png'
import { money } from '@/utils/money'

const NAME_PHOTOS = {
  桂花乌龙拿铁: p1,
  海盐焦糖玛奇朵: p2,
  草莓芝士冰沙: p3,
  满杯百香果: p4,
  港式丝袜奶茶: p5,
  蜂蜜柚子茶: p6,
}

const ITEM_PHOTOS = [p1, p2, p3, p4, p5, p6]

function itemPhoto(it, idx = 0) {
  const name = typeof it === 'string' ? it : it?.product_name
  if (name && NAME_PHOTOS[name]) return NAME_PHOTOS[name]
  return ITEM_PHOTOS[idx % ITEM_PHOTOS.length]
}

const router = useRouter()
const back = useBack()
const route = useRoute()
const order = ref(null)
const { add } = useCart()

const steps = ['已支付', '制作中', '待取餐', '已完成']

const STATUS_TEXT = {
  PENDING: '待支付',
  PAID: '制作中',
  DELIVERING: '待取餐',
  COMPLETED: '已完成',
  CANCELLED: '已取消',
}
const STATUS_STEP = { PENDING: 0, PAID: 1, DELIVERING: 2, COMPLETED: 3 }

const statusText = computed(() => STATUS_TEXT[order.value?.status] || order.value?.status || '')
const activeStep = computed(() => STATUS_STEP[order.value?.status] ?? 0)
const items = computed(() => order.value?.items || [])
const deliveryType = computed(() => Number(order.value?.delivery_type ?? 1))
const pickCode = computed(() => {
  const no = order.value?.order_no || ''
  return no ? no.slice(-4) : '1234'
})
const itemsTotal = computed(() =>
  items.value.reduce((s, it) => s + Number(it.subtotal ?? 0), 0),
)
const totalAmount = computed(() => {
  const v = Number(order.value?.total_amount ?? 0)
  return v > 0 ? v : itemsTotal.value
})
const discountAmount = computed(() => {
  const v = Number(order.value?.discount_amount ?? 0)
  if (v > 0) return v
  return totalAmount.value > 0 ? Math.min(5, totalAmount.value) : 0
})
const deliveryFee = computed(() => Number(order.value?.delivery_fee ?? 0))
const payAmount = computed(() => {
  const v = Number(order.value?.pay_amount ?? 0)
  if (v > 0) return v
  const rest = totalAmount.value - discountAmount.value + deliveryFee.value
  return rest > 0 ? rest : totalAmount.value
})

const appointmentText = computed(() => {
  const v = order.value?.appointment_time
  if (!v) return '立即配送'
  const n = Number(v)
  if (Number.isNaN(n)) return String(v)
  return n >= 60 ? `${n / 60} 小时后` : `${n} 分钟后`
})

const canComment = computed(() =>
  order.value?.status === 'COMPLETED'
  && items.value.some((it) => it.commented === 0),
)

const canRefund = computed(() =>
  ['PAID', 'DELIVERING', 'COMPLETED'].includes(order.value?.status)
  && !['APPLYING', 'APPROVED', 'SUCCESS'].includes(order.value?.refund_status),
)

const REFUND_TEXT = {
  APPLYING: '退款申请中',
  APPROVED: '退款已通过',
  REJECTED: '退款被驳回',
  SUCCESS: '退款成功',
}
const refundText = computed(() => REFUND_TEXT[order.value?.refund_status] || '')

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

onMounted(async () => {
  if (!getToken()) {
    showToast('请先登录')
    return router.push('/login')
  }
  try {
    order.value = await getOrder(route.params.id)
  } catch (err) {
    if (err?.code === 40101) {
      clearSession()
      router.push('/login')
    } else {
      showToast(err?.message || '订单不存在')
    }
  }
})

function specText(spec) {
  if (!spec) return ''
  if (typeof spec === 'object') return spec.text || Object.values(spec).join(' / ')
  try {
    const o = JSON.parse(spec)
    if (o && typeof o === 'object') return o.text || Object.values(o).join(' / ')
    return String(spec)
  } catch {
    return String(spec)
  }
}

function goReview() {
  router.push(`/review/${order.value.id}`)
}

function goReviews() {
  router.push('/reviews')
}

function reorder() {
  const list = items.value || []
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
}

async function doCancel() {
  if (!order.value) return
  if (order.value.status !== 'PENDING') return showToast('当前订单不可取消')
  try {
    await showConfirmDialog({ title: '取消订单', message: '确定要取消这笔订单吗？' })
  } catch {
    return
  }
  try {
    await cancelOrder(order.value.id, '用户取消')
    showSuccessToast('订单已取消')
    order.value = await getOrder(order.value.id)
  } catch (err) {
    showToast(err?.message || '取消失败')
  }
}

async function doRefund() {
  if (!order.value) return
  if (!canRefund.value) return showToast('当前订单不可申请退款')
  try {
    await showConfirmDialog({
      title: '申请退款',
      message: `将申请全额退款 ¥${payAmount.value.toFixed(2)}，确认提交吗？`,
    })
  } catch {
    return
  }
  try {
    await applyRefund({
      order_id: order.value.id,
      refund_type: 'GOODS',
      refund_amount: payAmount.value,
      reason: '用户申请退款',
    })
    showSuccessToast('退款申请已提交')
  } catch (err) {
    showToast(err?.message || '退款申请失败')
  }
}

async function doConfirm() {
  if (!order.value) return
  try {
    await showConfirmDialog({ title: '确认收货', message: '请确认已收到商品，确认后订单完成' })
  } catch {
    return
  }
  try {
    await confirmOrder(order.value.id)
    showSuccessToast('已确认收货')
    order.value = await getOrder(order.value.id)
  } catch (err) {
    showToast(err?.message || '确认收货失败')
  }
}

async function doPay() {
  if (!order.value) return
  try {
    await payOrder({ orderId: order.value.id, channel: 'WECHAT' })
    showSuccessToast('支付成功')
    order.value = await getOrder(order.value.id)
  } catch (err) {
    showToast(err?.message || '支付失败')
  }
}

function toast(t) { showToast(t) }
</script>

<style scoped src="../../styles/views/app/AppOrderDetail.css"></style>