<template>
  <div class="phone-root">
    <div class="phone-wrap" :style="{ height: wrapHeight }">
      <div ref="stageRef" class="phone-stage" :style="{ transform: `scale(${scale})` }">
        <slot />
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onBeforeUnmount, nextTick } from 'vue'

const DESIGN_WIDTH = 1152

const stageRef = ref(null)
const scale = ref(1)
const contentHeight = ref(2047)

function fitWidth() {
  const vw = document.documentElement.clientWidth || window.innerWidth
  scale.value = vw / DESIGN_WIDTH
}

function measure() {
  if (!stageRef.value) return
  const h = stageRef.value.scrollHeight
  if (h && Math.abs(h - contentHeight.value) > 1) contentHeight.value = h
}

const wrapHeight = computed(() => `${Math.round(contentHeight.value * scale.value)}px`)

let ro = null
let rafId = 0

function scheduleMeasure() {
  cancelAnimationFrame(rafId)
  rafId = requestAnimationFrame(() => {
    measure()
    setTimeout(measure, 120)
  })
}

onMounted(async () => {
  fitWidth()
  await nextTick()
  measure()
  window.addEventListener('resize', fitWidth)
  ro = new ResizeObserver(scheduleMeasure)
  if (stageRef.value) ro.observe(stageRef.value)
  window.addEventListener('load', scheduleMeasure)
  document.fonts?.ready?.then(scheduleMeasure)
})

onBeforeUnmount(() => {
  window.removeEventListener('resize', fitWidth)
  window.removeEventListener('load', scheduleMeasure)
  cancelAnimationFrame(rafId)
  ro?.disconnect()
})
</script>

<style scoped src="../../styles/components/app/PhoneStage.css"></style>
