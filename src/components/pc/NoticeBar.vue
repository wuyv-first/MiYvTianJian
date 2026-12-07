<template>
  <div class="notice">
    <svg class="ico-laptop" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6">
      <rect x="3" y="5" width="18" height="11" rx="1.6" />
      <path d="M1.5 19h21" />
    </svg>
    <span class="notice-text">PC 端仅支持浏览与对话，下单请使用手机 APP</span>
    <button class="notice-close" type="button" @click="$emit('close')">
      <IconClose />
    </button>
  </div>
</template>

<script setup>
import IconClose from '@/components/icons/IconClose.vue'

defineEmits(['close'])
</script>

<style scoped src="../../styles/components/pc/NoticeBar.css"></style>
