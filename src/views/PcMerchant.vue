<template>
  <div class="merchant">
    <aside class="m-sidebar">
      <div class="ms-brand">
        <svg viewBox="0 0 40 40" fill="none" stroke="currentColor" stroke-width="1.5">
          <path d="M8 10h12l2 16H10z" />
          <path d="M10 26h14" />
          <path d="M20 10V6" />
        </svg>
        <div>
          <p class="mb-name">蜜语甜间</p>
          <p class="mb-sub">商家管理后台</p>
        </div>
      </div>

      <nav class="ms-nav">
        <a
          v-for="m in menus"
          :key="m.key"
          class="ms-item"
          :class="{ on: active === m.key }"
          @click.prevent="active = m.key"
        >
          <svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.5" v-html="m.icon" />
          <span>{{ m.label }}</span>
          <em v-if="m.badge" class="ms-badge">{{ m.badge }}</em>
        </a>
      </nav>

      <div class="ms-foot">
        <div class="mf-user">
          <div class="avatar-sm">蜜</div>
          <div>
            <p class="mf-name">店长小蜜</p>
            <p class="mf-role">总店 · 管理员</p>
          </div>
        </div>
      </div>
    </aside>

    <main class="m-main">
      <header class="m-top">
        <div>
          <h2 class="mt-title">{{ menus.find((m) => m.key === active)?.label }}</h2>
          <p class="mt-sub">门店：蜜语甜间 · 中央路店</p>
        </div>
        <div class="mt-right">
          <div class="mt-search">
            <svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.5">
              <circle cx="9" cy="9" r="6" />
              <path d="M14 14l4 4" />
            </svg>
            <el-input v-model="keyword" placeholder="搜索订单、商品、会员…" />
          </div>
          <el-button class="mt-notify">
            <svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.5">
              <path d="M6 15l8 0 0-7a4 4 0 10-8 0z" />
              <path d="M10 18a2 2 0 002-2H8a2 2 0 002 2z" />
            </svg>
            <em class="dot">3</em>
          </el-button>
        </div>
      </header>

      <div class="m-content">
        <template v-if="active === 'dashboard'">
          <div class="kpi-row">
            <div v-for="k in kpis" :key="k.label" class="kpi" :style="{ '--kpi-accent': k.accent }">
              <p class="kpi-label">{{ k.label }}</p>
              <p class="kpi-value">{{ k.value }}</p>
              <p class="kpi-delta" :class="{ up: k.up }">
                <svg viewBox="0 0 12 12" fill="currentColor">
                  <path v-if="k.up" d="M6 2l4 5H2z" />
                  <path v-else d="M6 10L2 5h8z" />
                </svg>
                {{ k.delta }}
              </p>
            </div>
          </div>

          <div class="panel-row">
            <div class="panel panel--lg">
              <div class="panel-head">
                <h3>近 7 日销售趋势</h3>
                <span class="panel-sub">单位：元</span>
              </div>
              <div class="bar-chart">
                <div v-for="(bar, i) in chartData" :key="i" class="bar-col">
                  <div class="bar" :style="{ height: bar.h + '%' }">
                    <span class="bar-val">¥{{ bar.v }}</span>
                  </div>
                  <span class="bar-lbl">{{ bar.d }}</span>
                </div>
              </div>
            </div>

            <div class="panel">
              <div class="panel-head"><h3>今日热销 TOP</h3></div>
              <ul class="rank-list">
                <li v-for="(r, i) in ranking" :key="r.name" class="rank">
                  <span class="rk-no" :class="{ 'top': i < 3 }">{{ i + 1 }}</span>
                  <span class="rk-name">{{ r.name }}</span>
                  <span class="rk-count">{{ r.count }} 杯</span>
                </li>
              </ul>
            </div>
          </div>
        </template>

        <template v-else>
          <div class="placeholder">
            <svg viewBox="0 0 60 60" fill="none" stroke="currentColor" stroke-width="1.2">
              <rect x="8" y="12" width="44" height="36" rx="4" />
              <path d="M8 20h44" />
              <circle cx="16" cy="30" r="2" fill="currentColor" />
              <path d="M22 30h20" />
              <circle cx="16" cy="38" r="2" fill="currentColor" />
              <path d="M22 38h16" />
            </svg>
            <p>「{{ menus.find((m) => m.key === active)?.label }}」模块开发中</p>
            <span>先看看数据概览吧 👉</span>
          </div>
        </template>
      </div>
    </main>
  </div>
</template>

<script setup>
import { ref } from 'vue'

const active = ref('dashboard')
const keyword = ref('')

const menus = [
  { key: 'dashboard', label: '数据概览', badge: '', icon: '<rect x="2" y="2" width="7" height="7"/><rect x="11" y="2" width="7" height="7"/><rect x="2" y="11" width="7" height="7"/><rect x="11" y="11" width="7" height="7"/>' },
  { key: 'orders', label: '订单管理', badge: '3', icon: '<path d="M3 5h14l2 3v10H3z"/><path d="M3 10h16"/>' },
  { key: 'products', label: '商品管理', icon: '<rect x="3" y="3" width="14" height="14" rx="2"/><path d="M7 7h6M7 11h4"/>' },
  { key: 'members', label: '会员管理', icon: '<circle cx="10" cy="7" r="3"/><path d="M4 16c0-3 3-5 6-5s6 2 6 5"/>' },
  { key: 'coupons', label: '优惠券', icon: '<path d="M2 6a2 2 0 012-2h12a2 2 0 012 2v2a2 2 0 000 4v2a2 2 0 01-2 2H4a2 2 0 01-2-2v-2a2 2 0 000-4V6z"/>' },
  { key: 'finance', label: '财务对账', icon: '<path d="M3 6h14v10H3z"/><path d="M6 9h8M6 12h6"/>' },
  { key: 'settings', label: '门店设置', icon: '<circle cx="10" cy="10" r="2"/><path d="M10 2v3M10 15v3M2 10h3M15 10h3"/>' },
]

const kpis = [
  { label: '今日营业额', value: '¥ 8,642', delta: '+12.6%', up: true, accent: '#c04a3b' },
  { label: '今日订单数', value: '328', delta: '+8.3%', up: true, accent: '#b88a3a' },
  { label: '客单价', value: '¥ 26.4', delta: '-1.2%', up: false, accent: '#4a8a4a' },
  { label: '新增会员', value: '42', delta: '+24.5%', up: true, accent: '#4a6a8a' },
]

const chartData = [
  { d: '周一', h: 55, v: '5200' },
  { d: '周二', h: 42, v: '4100' },
  { d: '周三', h: 70, v: '6800' },
  { d: '周四', h: 62, v: '5900' },
  { d: '周五', h: 85, v: '8200' },
  { d: '周六', h: 100, v: '9800' },
  { d: '周日', h: 88, v: '8642' },
]

const ranking = [
  { name: '蜜语招牌奶茶', count: 68 },
  { name: '茉莉清茶', count: 52 },
  { name: '草莓奶霜', count: 45 },
  { name: '蜜桃乌龙', count: 38 },
  { name: '红豆双皮奶', count: 31 },
]
</script>

<style scoped src="../styles/views/PcMerchant.css"></style>