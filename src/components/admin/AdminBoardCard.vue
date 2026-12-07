<template>
  <section class="board-card">
    <div class="card-head">
      <span class="card-title">订单看板</span>
      <el-dropdown trigger="click" @command="onPick">
        <span class="card-pill">{{ dateLabel }} ▾</span>
        <template #dropdown>
          <el-dropdown-menu>
            <el-dropdown-item command="today">今天</el-dropdown-item>
            <el-dropdown-item command="yesterday">昨天</el-dropdown-item>
            <el-dropdown-item command="day-before">前天</el-dropdown-item>
            <el-dropdown-item command="all">全部</el-dropdown-item>
            <el-dropdown-item command="custom" divided>选择日期…</el-dropdown-item>
          </el-dropdown-menu>
        </template>
      </el-dropdown>
    </div>
    <div class="board-cols">
      <div v-for="b in boards" :key="b.key" class="board-col" :class="b.tone">
        <div class="col-head">
          <span class="col-ic">{{ b.tone === 'amber' ? '🍮' : b.tone === 'peach' ? '🍨' : '🧋' }}</span>
          <span class="col-title">{{ b.title }}（{{ b.count }}）</span>
        </div>
        <div class="col-body">
          <div
            v-for="o in b.items"
            :key="o.code"
            class="order-chip"
            @click="$emit('advance', o, b.key)"
          >
            <div class="chip-top">
              <span class="chip-code">{{ o.code }}</span>
              <span class="chip-tag">{{ o.tag }}</span>
            </div>
            <div class="chip-name">{{ o.name }}</div>
            <div class="chip-foot">
              <span class="chip-spec">{{ o.spec }}</span>
              <span class="chip-time">◷ {{ o.time }}</span>
            </div>
          </div>
          <div v-if="!b.items.length" class="col-empty">暂无订单</div>
        </div>
      </div>
    </div>

    <el-dialog v-model="pickerVisible" title="选择日期" width="320px" append-to-body>
      <el-date-picker
        v-model="pickedDate"
        type="date"
        placeholder="选择日期"
        value-format="YYYY-MM-DD"
        style="width: 100%"
      />
      <template #footer>
        <el-button size="small" @click="pickerVisible = false">取消</el-button>
        <el-button size="small" type="primary" @click="confirmCustom">确定</el-button>
      </template>
    </el-dialog>
  </section>
</template>

<script setup>
import { computed, ref } from 'vue'

const props = defineProps({
  boards: { type: Array, required: true },
  modelValue: { type: String, default: '' },
})

const emit = defineEmits(['advance', 'update:modelValue'])

const pickerVisible = ref(false)
const pickedDate = ref('')

const dateLabel = computed(() => {
  const v = props.modelValue
  if (!v) return '今天'
  if (v === 'all') return '全部'
  const today = new Date()
  const fmt = (d) => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`
  const todayStr = fmt(today)
  const yest = new Date(today.getTime() - 86400000)
  const before = new Date(today.getTime() - 86400000 * 2)
  if (v === todayStr) return '今天'
  if (v === fmt(yest)) return '昨天'
  if (v === fmt(before)) return '前天'
  return v.slice(5)
})

function pad(n) {
  return n < 10 ? `0${n}` : String(n)
}

function dateStr(offsetDays) {
  const d = new Date()
  d.setDate(d.getDate() - offsetDays)
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`
}

function onPick(cmd) {
  if (cmd === 'custom') {
    pickedDate.value = props.modelValue && props.modelValue !== 'all' ? props.modelValue : dateStr(0)
    pickerVisible.value = true
    return
  }
  if (cmd === 'today') emit('update:modelValue', dateStr(0))
  else if (cmd === 'yesterday') emit('update:modelValue', dateStr(1))
  else if (cmd === 'day-before') emit('update:modelValue', dateStr(2))
  else emit('update:modelValue', 'all')
}

function confirmCustom() {
  if (!pickedDate.value) {
    pickerVisible.value = false
    return
  }
  emit('update:modelValue', pickedDate.value)
  pickerVisible.value = false
}
</script>

<style scoped src="../../styles/components/admin/AdminBoardCard.css"></style>