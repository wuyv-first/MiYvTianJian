<template>
  <article class="card" :style="{ left: left + 'px', width: width + 'px' }" @click="$emit('open')">
    <div class="card-photo">
      <img :src="photo" :alt="name" />
      <span class="tag">
        {{ tag }}
        <IconHeart class="tag-heart" />
      </span>
    </div>

    <h4 class="card-name">{{ name }}</h4>
    <p class="card-desc">{{ desc }}</p>

    <p class="card-price">
      <span class="cur">¥</span>
      <span class="num">{{ price }}</span>
      <span class="dot">·</span>
      <span class="note">{{ note }}</span>
    </p>

    <button class="order" type="button" @click.stop="$emit('order')">
      <svg class="ico-lock" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
        <rect x="5" y="10.5" width="14" height="9.5" rx="2" />
        <path d="M8 10.5V7.5a4 4 0 018 0v3" />
      </svg>
      <span>请用 APP 下单</span>
    </button>
  </article>
</template>

<script setup>
import IconHeart from '@/components/icons/IconHeart.vue'

defineProps({
  photo: { type: String, required: true },
  tag: { type: String, required: true },
  name: { type: String, required: true },
  desc: { type: String, required: true },
  price: { type: String, required: true },
  note: { type: String, required: true },
  left: { type: Number, required: true },
  width: { type: Number, required: true },
})

defineEmits(['order', 'open'])
</script>

<style scoped src="../../styles/components/pc/ProductCard.css"></style>