<template>
  <div class="ec">
    <div class="ec-bg"></div>

    <div class="ec-head">
      <span class="ec-back m-tap" @click="back"><van-icon name="arrow-left" /></span>
      <span class="ec-title m-hand">情绪日历</span>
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
        :class="{ empty: !d.day, today: d.key === todayKey, on: d.mood || d.note }"
        :style="d.mood ? { background: moodColor[d.mood].bg } : {}"
        @click="d.day && openDay(d)"
      >
        <span class="ec-day">{{ d.day || '' }}</span>
        <span v-if="d.mood" class="ec-mood">{{ moodColor[d.mood].icon }}</span>
        <span v-else-if="d.note" class="ec-note-dot"></span>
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
        这个月你记录了 <b>{{ recorded }}</b> 天心情，其中 <b>{{ sweetDays }}</b> 天偏甜。
        小蜜会一直陪你，把日子过成喜欢的样子。
      </div>
    </div>

    <div ref="noteRef" class="ec-note">
      <div class="ec-note-tape"></div>
      <div class="ec-note-head m-hand">{{ noteTitle }}</div>
      <div class="ec-note-line"></div>

      <div class="ec-mood-pick">
        <span
          v-for="m in moods"
          :key="m.key"
          class="ec-mood-opt"
          :class="{ on: draftMood === m.key }"
          :style="{ background: moodColor[m.key].bg }"
          @click="draftMood = m.key"
        >
          <i>{{ moodColor[m.key].icon }}</i>{{ m.label }}
        </span>
      </div>

      <textarea
        v-model="draftText"
        class="ec-note-input"
        maxlength="60"
        rows="3"
        :placeholder="notePlaceholder"
      ></textarea>

      <div class="ec-note-foot">
        <span class="ec-note-tip">{{ draftText.length }}/60 · 哪怕只是一句也好</span>
        <div class="ec-note-btn m-tap" @click="saveNote"><span>记一笔</span><i>♥</i></div>
      </div>
    </div>

    <van-popup v-model:show="dayOpen" round position="bottom" :style="{ paddingBottom: '24px' }">
      <div class="ec-sheet">
        <div class="ec-sheet-title m-hand">{{ dayTitle }}</div>
        <div class="ec-sheet-mood">
          <span
            v-if="dayView.mood"
            class="ec-sheet-chip"
            :style="{ background: moodColor[dayView.mood].bg }"
          >
            {{ moodColor[dayView.mood].icon }} {{ moodLabel(dayView.mood) }}
          </span>
          <span v-else class="ec-sheet-chip empty">这天没有记录心情</span>
        </div>
        <div class="ec-sheet-txt">{{ dayView.text || '这天还没有写下心情，去下面的小卡片补一句吧。' }}</div>
        <div class="ec-sheet-ops">
          <van-button round block type="default" @click="dayOpen = false">关闭</van-button>
          <van-button round block type="primary" @click="editDay">写这天</van-button>
        </div>
      </div>
    </van-popup>
  </div>
</template>

<script setup>
import { computed, nextTick, ref, watch } from 'vue'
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
  calm: { bg: 'var(--ec-calm)', icon: '❀' },
  low: { bg: 'var(--ec-low)', icon: '☁' },
}

const now = new Date()
const todayKey = dateKey(now.getFullYear(), now.getMonth() + 1, now.getDate())
const year = ref(now.getFullYear())
const month = ref(now.getMonth() + 1)

function pad2(n) {
  return n < 10 ? `0${n}` : `${n}`
}

function dateKey(y, m, d) {
  return `${y}-${pad2(m)}-${pad2(d)}`
}

function keyToParts(key) {
  const [y, m, d] = key.split('-').map(Number)
  return { y, m, d }
}

const seedItems = [
  { offset: -17, mood: 'happy', text: '今天试了新出的桃桃奶盖，第一口就被甜到了。' },
  { offset: -15, mood: 'calm', text: '下雨的午后，坐在窗边慢慢喝一杯，心里安静下来。' },
  { offset: -12, mood: 'sweet', text: '收到朋友寄来的小礼物，开心得想转圈圈。' },
  { offset: -9, mood: 'low', text: '有点累，喝一杯温热的，抱抱自己。' },
  { offset: -7, mood: 'happy', text: '和好久没见的人聊了很久，笑到停不下来。' },
  { offset: -4, mood: 'sweet', text: '给自己点了杯三分糖，甜度刚刚好。' },
  { offset: -2, mood: 'sweet', text: '今天做的事都被夸了，值得奖励一杯。' },
  { offset: -1, mood: 'calm', text: '把房间收拾干净，心情也跟着亮起来。' },
  { offset: 0, mood: 'sweet', text: '今天有点累，但喝到甜的就缓过来了。' },
]

const STORE_KEY = 'miyu-emotion-notes'

function buildSeed() {
  const acc = {}
  seedItems.forEach((it) => {
    const dt = new Date(now.getFullYear(), now.getMonth(), now.getDate() + it.offset)
    if (dt.getMonth() !== now.getMonth()) return
    acc[dateKey(dt.getFullYear(), dt.getMonth() + 1, dt.getDate())] = {
      mood: it.mood,
      text: it.text,
    }
  })
  return acc
}

function readStore() {
  try {
    const raw = JSON.parse(localStorage.getItem(STORE_KEY) || 'null')
    if (!raw || typeof raw !== 'object') return null
    const out = {}
    let migrated = false
    const y = now.getFullYear()
    const m = now.getMonth() + 1
    Object.keys(raw).forEach((k) => {
      const v = raw[k]
      if (!v || typeof v !== 'object') return
      if (/^\d{4}-\d{2}-\d{2}$/.test(k)) {
        out[k] = v
      } else if (/^\d{1,2}$/.test(k)) {
        out[dateKey(y, m, Number(k))] = v
        migrated = true
      }
    })
    if (!Object.keys(out).length) return null
    if (migrated) {
      try {
        localStorage.setItem(STORE_KEY, JSON.stringify(out))
      } catch (e) {
        /* 迁移写回失败时仍以内存数据为准 */
      }
    }
    return out
  } catch (e) {
    /* 忽略脏数据，回落到种子数据 */
  }
  return null
}

const notes = ref(readStore() || buildSeed())

watch(
  notes,
  (v) => {
    try {
      localStorage.setItem(STORE_KEY, JSON.stringify(v))
    } catch (e) {
      /* 存储不可用时不影响页面使用 */
    }
  },
  { deep: true }
)

const editingKey = ref(todayKey)
const draftMood = ref(notes.value[todayKey]?.mood || 'sweet')
const draftText = ref(notes.value[todayKey]?.text || '')
const dayOpen = ref(false)
const dayView = ref({ key: '', mood: null, text: '' })
const noteRef = ref(null)

const editingParts = computed(() => keyToParts(editingKey.value))

const noteTitle = computed(() => {
  if (editingKey.value === todayKey) return '写一句今天的心情'
  const p = editingParts.value
  return `写一句 ${p.m} 月 ${p.d} 日的心情`
})

const notePlaceholder = computed(() => {
  if (editingKey.value === todayKey) return '今天过得怎么样？写一句留给自己吧'
  const p = editingParts.value
  return `${p.m} 月 ${p.d} 日那天，发生了什么？`
})

const dayTitle = computed(() => {
  if (!dayView.value.key) return ''
  const p = keyToParts(dayView.value.key)
  return `${p.m} 月 ${p.d} 日`
})

function moodLabel(key) {
  const m = moods.find((x) => x.key === key)
  return m ? m.label : ''
}

const cells = computed(() => {
  const first = new Date(year.value, month.value - 1, 1).getDay()
  const offset = first === 0 ? 6 : first - 1
  const days = new Date(year.value, month.value, 0).getDate()
  const out = []
  for (let i = 0; i < offset; i++) out.push({ day: 0, key: '' })
  for (let d = 1; d <= days; d++) {
    const key = dateKey(year.value, month.value, d)
    const n = notes.value[key]
    out.push({ day: d, key, mood: n?.mood || null, note: n?.text || '' })
  }
  return out
})

const monthPrefix = computed(() => `${year.value}-${pad2(month.value)}`)

const monthNotes = computed(() =>
  Object.keys(notes.value)
    .filter((k) => k.startsWith(monthPrefix.value))
    .map((k) => notes.value[k])
)

const recorded = computed(() => monthNotes.value.filter((n) => n.mood).length)
const sweetDays = computed(() => monthNotes.value.filter((n) => n.mood === 'sweet').length)

function shift(n) {
  let m = month.value + n
  let y = year.value
  if (m > 12) { m = 1; y += 1 }
  if (m < 1) { m = 12; y -= 1 }
  month.value = m
  year.value = y
}
function openDay(d) {
  const n = notes.value[d.key] || {}
  dayView.value = { key: d.key, mood: n.mood || null, text: n.text || '' }
  dayOpen.value = true
}

function editDay() {
  const key = dayView.value.key
  dayOpen.value = false
  editingKey.value = key
  draftMood.value = dayView.value.mood || 'sweet'
  draftText.value = dayView.value.text || ''
  nextTick(() => {
    noteRef.value?.scrollIntoView({ behavior: 'smooth', block: 'center' })
    noteRef.value?.querySelector('.ec-note-input')?.focus()
  })
}

function saveNote() {
  const text = draftText.value.trim()
  if (!text) {
    showToast('先写一句心情吧')
    return
  }
  notes.value = {
    ...notes.value,
    [editingKey.value]: { mood: draftMood.value, text },
  }
  draftText.value = text
  const p = editingParts.value
  showToast(`${p.m} 月 ${p.d} 日的心情已经记下了 ♥`)
}
</script>

<style scoped src="../../styles/views/app/AppEmotion.css"></style>