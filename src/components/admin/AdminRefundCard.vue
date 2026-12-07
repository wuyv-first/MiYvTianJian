<template>
  <section class="refund-card">
    <div class="card-head">
      <span class="card-title">退款待审 <b>{{ refunds.length }}</b></span>
      <span class="card-more">查看全部 ›</span>
    </div>
    <div class="refund-body">
      <div v-for="r in refunds" :key="r.id" class="refund-item">
        <div
          class="ri-thumb"
          :style="{ backgroundImage: `url(${r.img === 'p1' ? refundThumb1 : refundThumb2})` }"
        ></div>
        <div class="ri-mid">
          <div class="ri-name">{{ r.name }}</div>
          <div class="ri-no">×1 {{ r.no }}</div>
          <div class="ri-reason">{{ r.reason }}</div>
        </div>
        <div class="ri-right">
          <div class="ri-amt">¥{{ r.amount }}</div>
          <div class="ri-btns">
            <span class="ri-ghost" @click="$emit('audit', r, false)">驳回</span>
            <span
              class="ri-solid"
              :class="{ disabled: !r.canApprove }"
              :title="r.canApprove ? '' : '订单已制作完成，不可退款'"
              @click="r.canApprove && $emit('audit', r, true)"
            >通过</span>
          </div>
        </div>
      </div>
    </div>
    <div class="refund-tip" @click="$emit('open-service')">
      <span class="tip-ic">🔔</span>
      <span>{{ unread }} 条顾客消息待回复</span>
      <span class="tip-more">›</span>
    </div>
  </section>
</template>

<script setup>
import refundThumb1 from '@/assets/deco/h-photo1.png'
import refundThumb2 from '@/assets/deco/h-photo2.png'

defineProps({
  refunds: { type: Array, required: true },
  unread: { type: Number, default: 0 },
})

defineEmits(['audit', 'open-service'])
</script>

<style scoped src="../../styles/components/admin/AdminRefundCard.css"></style>