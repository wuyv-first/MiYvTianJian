import { ref, computed, watch } from 'vue'

const KEY = 'miyu-theme'
const manual = ref(localStorage.getItem(KEY) || null)

function byClock() {
  const h = new Date().getHours()
  return h >= 21 || h < 6 ? 'night' : 'day'
}

function systemPrefersDark() {
  return typeof window !== 'undefined' && window.matchMedia('(prefers-color-scheme: dark)').matches
}

const theme = computed(() => {
  if (manual.value) return manual.value
  if (byClock() === 'night' || systemPrefersDark()) return 'night'
  return 'day'
})

watch(
  theme,
  (t) => {
    document.documentElement.dataset.theme = t
  },
  { immediate: true }
)

export function useTheme() {
  const setTheme = (t) => {
    manual.value = t || null
    if (t) localStorage.setItem(KEY, t)
    else localStorage.removeItem(KEY)
  }

  const toggle = () => setTheme(theme.value === 'day' ? 'night' : 'day')

  return { theme, setTheme, toggle }
}