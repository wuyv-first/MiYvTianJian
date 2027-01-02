<template>
  <div class="page">
    <div v-if="!narrow" class="viewport">
      <StageCanvas :scale="scale">
        <SiteHeader
          :brand="brand"
          :navs="navs"
          active-path="/pc/me"
          :lifted="true"
          @nav="goNav"
          @open-qr="qrOpen = true"
        />

        <div class="me-head">
          <div class="avatar">
            <svg viewBox="0 0 40 40" fill="none" stroke="currentColor" stroke-width="1.2">
              <circle cx="20" cy="16" r="7" />
              <path d="M7 34c0-7 6-12 13-12s13 5 13 12" />
            </svg>
          </div>
          <div class="m-info">
            <p class="m-name">
              {{ nickname || '蜜语访客' }}
              <span class="m-level">甜蜜会员</span>
            </p>
            <p class="m-id">ID: MIYU{{ uid }}</p>
          </div>
          <div class="m-stats">
            <div class="stat"><span class="s-num">{{ stats.orders }}</span><span class="s-lbl">订单</span></div>
            <div class="stat"><span class="s-num">{{ stats.comments }}</span><span class="s-lbl">评价</span></div>
            <div class="stat"><span class="s-num">{{ stats.coupons }}</span><span class="s-lbl">优惠券</span></div>
            <div class="stat"><span class="s-num">{{ stats.points }}</span><span class="s-lbl">积分</span></div>
          </div>
        </div>

        <div class="me-body">
          <div class="me-col">
            <div class="col-title">快捷入口</div>
            <div class="entry-grid">
              <a v-for="e in quickEntries" :key="e.label" class="entry" @click.prevent="onEntry(e)">
                <span class="e-ico" :style="{ background: e.bg, color: e.color }">
                  <svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.5" v-html="e.svg" />
                </span>
                <span class="e-lbl">{{ e.label }}</span>
              </a>
            </div>
          </div>

          <div class="me-col">
            <div class="col-title">账号设置</div>
            <ul class="setting-list">
              <li v-for="s in settings" :key="s.label" class="setting-row" @click="onSetting(s)">
                <span class="s-label">{{ s.label }}</span>
                <span class="s-arrow">›</span>
              </li>
            </ul>
          </div>
        </div>

        <div class="logout-row">
          <el-button class="btn-logout" @click="doLogout">退出登录</el-button>
        </div>

        <FeatureBar :features="features" />
      </StageCanvas>
    </div>

    <NarrowHint v-else />
    <AppDownloadDialog v-model="qrOpen" />
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'

import { brand, navs } from '@/data/site'
import { features } from '@/data/features'
import { logout, getMe, getUserStats } from '@/api/auth'
import { isAdminOwner, verifyAdminSession } from '@/api/admin'

import { useStageScale } from '@/composables/useStageScale'
import { clearSession } from '@/api/http'

import StageCanvas from '@/components/pc/StageCanvas.vue'
import SiteHeader from '@/components/pc/SiteHeader.vue'
import FeatureBar from '@/components/pc/FeatureBar.vue'
import NarrowHint from '@/components/pc/NarrowHint.vue'
import AppDownloadDialog from '@/components/pc/AppDownloadDialog.vue'

const router = useRouter()
const { scale, narrow } = useStageScale()
const qrOpen = ref(false)

const nickname = ref('')
const uid = ref(0)
const stats = ref({ orders: 0, comments: 0, coupons: 0, points: 0 })
const ownerVerified = ref(false)

onMounted(async () => {
  if (isAdminOwner()) {
    ownerVerified.value = !!(await verifyAdminSession())
  } else {
    ownerVerified.value = false
  }
  try {
    const me = await getMe()
    nickname.value = me?.nickname || ''
    uid.value = me?.id || 0
    if (me?.nickname) localStorage.setItem('miyu_nickname', me.nickname)
  } catch {
    nickname.value = localStorage.getItem('miyu_nickname') || ''
  }
  try {
    const s = await getUserStats()
    stats.value.orders = Number(s?.orders ?? 0)
    stats.value.comments = Number(s?.comments ?? 0)
    stats.value.coupons = Number(s?.coupons ?? 0)
    stats.value.points = Number(s?.cups ?? 0)
  } catch {}
})

const quickEntries = [
  { label: '我的订单', path: '/pc/orders', bg: '#fbe6dc', color: '#b0453a', svg: '<rect x="4" y="6" width="12" height="11" rx="2" fill="none" stroke="currentColor" stroke-width="1.5"/><path d="M7 4h6v3H7z" fill="none" stroke="currentColor" stroke-width="1.5"/><path d="M7 11h6M7 14h4" stroke="currentColor" stroke-width="1.5"/>' },
  { label: '消费账单', path: '/pc/consumption', bg: '#fbe6dc', color: '#b0453a', svg: '<path d="M4 4h12v13H4z" fill="none" stroke="currentColor" stroke-width="1.5"/><path d="M7 8h6M7 11h6M7 14h4" stroke="currentColor" stroke-width="1.3"/>' },
  { label: '收货地址', bg: '#fbe6dc', color: '#b0453a', svg: '<path d="M10 2C6.6 2 4 4.6 4 8c0 5 6 12 6 12s6-7 6-12c0-3.4-2.6-6-6-6zm0 8a2 2 0 110-4 2 2 0 010 4z" fill="none" stroke="currentColor" stroke-width="1.5"/>' },
  { label: '优惠券', bg: '#fbe6dc', color: '#b0453a', svg: '<path d="M3 9a3 3 0 013-3h12a3 3 0 013 3v2a2 2 0 000 4v2a3 3 0 01-3 3H6a3 3 0 01-3-3v-2a2 2 0 000-4V9z" fill="none" stroke="currentColor" stroke-width="1.5"/><path d="M7 10v4" stroke="currentColor" stroke-width="1.2" stroke-dasharray="2 2"/>' },
  { label: '我的评价', bg: '#fbe6dc', color: '#b0453a', svg: '<path d="M5 5h10v10H5l-3 3z" fill="none" stroke="currentColor" stroke-width="1.5"/><path d="M8 9h4M8 12h3" stroke="currentColor" stroke-width="1.5"/>' },
  { label: '智能陪聊', path: '/pc/miyu', bg: '#fbe6dc', color: '#b0453a', svg: '<path d="M4 6h12v8H8l-4 4V6z" fill="none" stroke="currentColor" stroke-width="1.5"/><circle cx="8" cy="10" r="1" fill="currentColor"/><circle cx="11" cy="10" r="1" fill="currentColor"/><circle cx="14" cy="10" r="1" fill="currentColor"/>' },
  { label: '会员中心', bg: '#fbe6dc', color: '#b0453a', svg: '<path d="M6 3l3 6 6-6-1.5 14H7.5z" fill="none" stroke="currentColor" stroke-width="1.5"/><path d="M6 17h12" stroke="currentColor" stroke-width="1.5"/>' },
]

const settings = computed(() => {
  const base = [
    { label: '个人设置', key: 'settings', path: '/pc/settings' },
    { label: '账号安全', key: 'security' },
    { label: '消息通知', key: 'notify' },
    { label: '关于蜜语甜间', key: 'about', path: '/pc/about' },
  ]
  if (ownerVerified.value) {
    base.push({ label: '商家管理后台', key: 'merchant', path: '/admin' })
  }
  base.push({ label: '意见反馈', key: 'feedback' })
  return base
})

function goNav(path) { router.push(path) }
function onEntry(e) {
  if (e.path) {
    router.push(e.path)
    return
  }
  ElMessage.info(`「${e.label}」功能请前往手机 APP 使用`)
}
function onSetting(s) {
  if (s.path) {
    router.push(s.path)
    return
  }
  ElMessage.info(`「${s.label}」敬请期待`)
}

async function doLogout() {
  try {
    await ElMessageBox.confirm('确定要退出登录吗？', '提示', { confirmButtonText: '退出', cancelButtonText: '取消', type: 'warning' })
  } catch { return }
  try { await logout() } catch { clearSession() }
  ElMessage.success('已退出登录')
  router.push('/pc')
}
</script>

<style scoped src="../styles/views/PcMe.css"></style>