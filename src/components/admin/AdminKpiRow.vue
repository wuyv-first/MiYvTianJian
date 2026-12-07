<template>
  <div class="kpi-row">
    <div
      v-for="k in kpis"
      :key="k.label"
      class="kpi"
      :class="[k.tone, { clickable: !!k.target }]"
      @click="k.target && $emit('navigate', k.target)"
    >
      <div class="kpi-ic"><el-icon><component :is="iconMap[k.icon]" /></el-icon></div>
      <div class="kpi-txt">
        <div class="kpi-label">{{ k.label }}</div>
        <div class="kpi-value">{{ k.value }}</div>
        <div class="kpi-delta">↑ {{ k.delta }}</div>
      </div>
      <span v-if="k.target" class="kpi-go">›</span>
    </div>
  </div>
</template>

<script setup>
import { adminIconMap as iconMap } from '@/data/admin'

defineProps({
  kpis: { type: Array, required: true },
})

defineEmits(['navigate'])
</script>

<style scoped src="../../styles/components/admin/AdminKpiRow.css"></style>