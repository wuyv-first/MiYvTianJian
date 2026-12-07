<template>
  <PhoneStage :design-width="1152" :design-height="2047">
    <RouterView />
  </PhoneStage>
</template>

<script setup>
import { RouterView } from 'vue-router'
import PhoneStage from '@/components/app/PhoneStage.vue'
</script>