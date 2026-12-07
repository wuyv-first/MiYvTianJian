<template>
  <section class="trend-card">
    <div class="trend-head">
      <span class="card-title">营业趋势</span>
      <div class="trend-ops">
        <el-radio-group v-model="chartType" size="small">
          <el-radio-button value="line">折线</el-radio-button>
          <el-radio-button value="bar">柱状</el-radio-button>
        </el-radio-group>
        <el-select
          :model-value="range"
          size="small"
          style="width: 96px"
          @update:model-value="$emit('range-change', $event)"
        >
          <el-option label="近 7 天" :value="7" />
          <el-option label="近 14 天" :value="14" />
          <el-option label="近 30 天" :value="30" />
        </el-select>
      </div>
    </div>
    <div class="trend-body">
      <div class="trend-stats">
        <div class="ts-item">
          <div class="ts-label">营业额</div>
          <div class="ts-value">{{ trend.revenue }}</div>
          <div class="ts-delta">近 {{ range }} 天累计</div>
        </div>
        <div class="ts-item">
          <div class="ts-label">订单量</div>
          <div class="ts-value">{{ trend.orders }}</div>
          <div class="ts-delta">近 {{ range }} 天累计</div>
        </div>
        <div class="ts-item">
          <div class="ts-label">客单价</div>
          <div class="ts-value">{{ trend.avg }}</div>
          <div class="ts-delta">平均每单</div>
        </div>
      </div>
      <div class="trend-chart-wrap">
        <span class="trend-chart-tag">{{ chartType === 'line' ? '营业额（元）' : '营业额（元）' }}</span>
        <div ref="chartRef" class="trend-chart"></div>
      </div>
    </div>
    <div class="trend-note">
      <span class="note-ic">♥</span>
      <span>用甜点<br />记录每一份美好</span>
    </div>
  </section>
</template>

<script setup>
import { onMounted, onUnmounted, ref, watch } from 'vue'
import * as echarts from 'echarts'

const props = defineProps({
  trend: { type: Object, required: true },
  daily: { type: Array, default: () => [] },
  range: { type: Number, default: 7 },
})

defineEmits(['range-change'])

const chartRef = ref(null)
const chartType = ref('line')
let chart = null

function render() {
  if (!chartRef.value) return
  if (!chart) chart = echarts.init(chartRef.value)

  const points = props.daily || []
  const labels = points.map((p) => (p.date ? String(p.date).slice(5) : ''))
  const revenue = points.map((p) => Number(p.revenue ?? 0))
  const orders = points.map((p) => Number(p.order_count ?? 0))

  const isLine = chartType.value === 'line'
  const maxRevenue = Math.max(...revenue, 0)

  chart.setOption({
    grid: { left: 8, right: 8, top: 16, bottom: 22, containLabel: true },
    tooltip: {
      trigger: 'axis',
      formatter: (params) => {
        const p = params[0]
        const idx = p.dataIndex
        return `${labels[idx]}<br/>营业额 ¥${revenue[idx].toFixed(2)}<br/>订单 ${orders[idx]} 单`
      },
    },
    legend: { show: false },
    xAxis: {
      type: 'category',
      boundaryGap: !isLine,
      data: labels,
      axisLine: { lineStyle: { color: '#eaddd0' } },
      axisTick: { show: false },
      axisLabel: { color: '#a08a76', fontSize: 10, interval: 'auto' },
    },
    yAxis: {
      type: 'value',
      splitLine: { lineStyle: { color: '#f4ece2' } },
      axisLabel: { color: '#a08a76', fontSize: 10 },
    },
    series: [
      {
        name: '营业额',
        type: chartType.value,
        smooth: true,
        symbol: 'circle',
        symbolSize: 6,
        barMaxWidth: 22,
        itemStyle: {
          color: isLine
            ? '#e0697a'
            : new echarts.graphic.LinearGradient(0, 0, 0, 1, [
                { offset: 0, color: '#f09aa6' },
                { offset: 1, color: '#e0697a' },
              ]),
          borderRadius: isLine ? 0 : [6, 6, 0, 0],
        },
        lineStyle: { width: 2, color: '#e0697a' },
        areaStyle: isLine
          ? {
              color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
                { offset: 0, color: 'rgba(232, 140, 150, 0.42)' },
                { offset: 1, color: 'rgba(232, 140, 150, 0.02)' },
              ]),
            }
          : undefined,
        data: revenue,
        markPoint: isLine && maxRevenue > 0
          ? {
              symbol: 'circle',
              symbolSize: 7,
              itemStyle: { color: '#c9553f' },
              label: {
                show: true,
                position: 'top',
                color: '#c9553f',
                fontSize: 11,
                formatter: `¥${maxRevenue.toFixed(0)}`,
              },
              data: [{ coord: [labels[revenue.indexOf(maxRevenue)], maxRevenue] }],
            }
          : undefined,
      },
    ],
  }, true)
}

function handleResize() {
  chart?.resize()
}

onMounted(() => {
  render()
  window.addEventListener('resize', handleResize)
})

onUnmounted(() => {
  window.removeEventListener('resize', handleResize)
  if (chart) chart.dispose()
  chart = null
})

watch([() => props.trend, () => props.daily, chartType], render, { deep: true })
</script>

<style scoped src="../../styles/components/admin/AdminTrendCard.css"></style>