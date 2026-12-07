<template>
  <div class="stage" :style="{ transform: `scale(${scale})` }">
    <img class="stage-bg" :src="baseBg" alt="" />
    <slot />
  </div>
</template>

<script setup>
import baseBg from '@/assets/bg/base.png'

defineProps({
  scale: { type: Number, default: 1 },
})
</script>

<style scoped src="../../styles/components/pc/StageCanvas.css"></style>
