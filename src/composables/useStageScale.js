import { onBeforeUnmount, onMounted, ref } from 'vue'

export const STAGE_WIDTH = 1024
export const STAGE_HEIGHT = 576

export function useStageScale() {
  const scale = ref(1)
  const narrow = ref(false)

  function fit() {
    const w = window.innerWidth
    const h = window.innerHeight
    narrow.value = w < STAGE_WIDTH
    scale.value = Math.min(w / STAGE_WIDTH, h / STAGE_HEIGHT)
  }

  onMounted(() => {
    fit()
    window.addEventListener('resize', fit)
  })

  onBeforeUnmount(() => {
    window.removeEventListener('resize', fit)
  })

  return { scale, narrow }
}