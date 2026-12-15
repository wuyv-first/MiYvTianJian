<template>
  <div class="ec">
    <div class="ec-bg"></div>

    <div class="ec-head">
      <span class="ec-back m-tap" @click="back"><van-icon name="arrow-left" /></span>
      <span class="ec-title m-hand">情绪日历</span>
      <span class="ec-daytag m-hand">Sweet <i>♥</i></span>
    </div>
    <img class="ec-sakura" :src="sakura" alt="" />

    <div class="ec-month">
      <span class="ec-arrow m-tap" @click="shift(-1)">‹</span>
      <span class="ec-month-txt m-hand">{{ year }} 年 {{ month }} 月</span>
      <span class="ec-arrow m-tap" @click="shift(1)">›</span>
    </div>

    <div class="ec-week">
      <span v-for="w in weeks" :key="w">{{ w }}</span>
    </div>

    <div class="ec-grid">
      <div
        v-for="(d, i) in cells"
        :key="i"
        class="ec-cell m-tap"
        :class="{ empty: !d.day, today: d.day === today.day, on: d.mood }"
        :style="d.mood ? { background: moodColor[d.mood].bg } : {}"
        @click="d.day && openDay(d)"
      >
        <span class="ec-day">{{ d.day || '' }}</span>
        <span v-if="d.mood" class="ec-mood">{{ moodColor[d.mood].icon }}</span>
      </div>
    </div>

    <div class="ec-legend">
      <span v-for="m in moods" :key="m.key" class="ec-lg">
        <i :style="{ background: moodColor[m.key].bg }">{{ moodColor[m.key].icon }}</i>{{ m.label }}
      </span>
    </div>

    <div class="ec-sum">
      <div class="ec-sum-head">
        <span class="m-hand">本月小结</span>
        <span class="ec-sum-tag">偏甜的一个月 <i>♥</i></span>
      </div>
      <div class="ec-sum-txt">
        这个月你记录了 <b>{{ recorded }}</b> 天心情，其中 <b>{{ sweetDays }}</b> 天偏甜，
        喝过 <b>26</b> 杯甜饮。小蜜会一直陪你，把日子过成喜欢的样子。
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, ref } from 'vue'
import { useRouter } from 'vue-router'
import { showToast } from 'vant'

import { useBack } from '@/composables/useBack'

import sakura from '@/assets/deco/sakura-cluster.png'

const router = useRouter()
const back = useBack()

const weeks = ['一', '二', '三', '四', '五', '六', '日']
const moods = [
  { key: 'sweet', label: '甜蜜' },
  { key: 'happy', label: '开心' },
  { key: 'calm', label: '治愈' },
  { key: 'low', label: '低落' },
]
const moodColor = {
  sweet: { bg: 'var(--ec-sweet)', icon: '♥' },
  happy: { bg: 'var(--ec-happy)', icon: '☺' },
  calm: { bg: 'var(--ec-calm)', icon: '🌿' },
  low: { bg: 'var(--ec-low)', icon: '☁' },
}

const today = { day: 20 }
const year = ref(2026)
const month = ref(5)

const moodMap = {
  3: 'happy',
  5: 'calm',
  8: 'sweet',
  11: 'low',
  13: 'happy',
  16: 'sweet',
  18: 'sweet',
  19: 'calm',
  20: 'sweet',
}

const cells = computed(() => {
  const first = new Date(year.value, month.value - 1, 1).getDay()
  const offset = first === 0 ? 6 : first - 1
  const days = new Date(year.value, month.value, 0).getDate()
  const out = []
  for (let i = 0; i < offset; i++) out.push({ day: 0 })
  for (let d = 1; d <= days; d++) out.push({ day: d, mood: moodMap[d] || null })
  return out
})

const recorded = computed(() => cells.value.filter((c) => c.mood).length)
const sweetDays = computed(() => cells.value.filter((c) => c.mood === 'sweet').length)

function shift(n) {
  let m = month.value + n
  let y = year.value
  if (m > 12) { m = 1; y += 1 }
  if (m < 1) { m = 12; y -= 1 }
  month.value = m
  year.value = y
}
function openDay(d) {
  const m = d.mood ? moodColor[d.mood].icon : '—'
  showToast(`${month.value}月${d.day}日 · ${m}`)
}
</script>

<style scoped src="../../styles/views/app/AppEmotion.css"></style>