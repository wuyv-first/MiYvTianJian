<template>
  <div class="phone-root">
    <div class="phone-wrap">
      <div ref="stageRef" class="phone-stage" :style="{ height: stageHeight, transform: `scale(${scale})` }">
        <slot />
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, onBeforeUnmount } from 'vue'

const props = defineProps({
  designWidth: { type: Number, default: 1152 },
  designHeight: { type: Number, default: 2047 },
})

const stageRef = ref(null)
const scale = ref(1)
const stageHeight = ref('auto')

function fit() {
  const vw = document.documentElement.clientWidth || window.innerWidth
  const vh = document.documentElement.clientHeight || window.innerHeight
  const s = vw / props.designWidth
  scale.value = s
  stageHeight.value = `${Math.round(vh / s)}px`
}

onMounted(() => {
  fit()
  window.addEventListener('resize', fit)
  window.addEventListener('orientationchange', fit)
})

onBeforeUnmount(() => {
  window.removeEventListener('resize', fit)
  window.removeEventListener('orientationchange', fit)
})
</script>

<style scoped src="../../styles/components/app/PhoneStage.css"></style>