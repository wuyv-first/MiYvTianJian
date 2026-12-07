<template>
  <div class="hero" :class="{ lifted }">
    <p class="hero-line" :style="{ left: '132px', top: '95px' }">{{ hero.lines[0] }}</p>
    <IconHeart class="hero-heart" />
    <p class="hero-line" :style="{ left: '232px', top: '138px' }">{{ hero.lines[1] }}</p>
    <p class="hero-sub">{{ hero.sub }}</p>
    <svg class="hero-wave" viewBox="0 0 330 10" fill="none" stroke="currentColor" stroke-width="1.2">
      <path d="M2 6c14-5 26 4 40 0s26 4 40 0 26 4 40 0 26 4 40 0 26 4 40 0 26 4 40 0 26 4 40 0 26 4 40 0" />
    </svg>
  </div>
</template>

<script setup>
import IconHeart from '@/components/icons/IconHeart.vue'

defineProps({
  hero: { type: Object, required: true },
  lifted: { type: Boolean, default: false },
})
</script>

<style scoped src="../../styles/components/pc/HeroBlock.css"></style>
