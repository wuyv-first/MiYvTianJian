<template>
  <div class="mp">
    <div class="mp-bg"></div>

    <div class="mp-body">
    <div class="mp-card">
      <div class="mp-card-tape"></div>
      <div class="mp-gear m-tap" @click="go('/settings')"><van-icon name="setting-o" /></div>
      <img class="mp-branch" :src="branch" alt="" />
      <div class="mp-profile">
        <div class="mp-avatar-wrap">
          <img class="mp-avatar" :src="deerAvatar" alt="" />
        </div>
        <div class="mp-pinfo">
          <div class="mp-name m-hand">{{ user?.nickname || "蜜友" }}</div>
          <div class="mp-tag">陪你喝过的第 <b>{{ stats.cups }}</b> 杯 <span class="mp-tag-heart">♥</span></div>
        </div>
      </div>
      <div class="mp-stats">
        <div class="mp-stat m-tap" @click="go('/orders?tab=COMPLETED')"><div class="mp-stat-n m-num">{{ stats.cups }}</div><div class="mp-stat-l">杯饮过</div></div>
        <div class="mp-stat m-tap" @click="go('/reviews')"><div class="mp-stat-n m-num">{{ stats.comments }}</div><div class="mp-stat-l">条蜜语</div></div>
        <div class="mp-stat m-tap" @click="go('/coupons')"><div class="mp-stat-n m-num">{{ stats.coupons }}</div><div class="mp-stat-l">张券</div></div>
        <div class="mp-stat m-tap" @click="go('/orders?tab=PENDING_COMMENT')"><div class="mp-stat-n m-num">{{ stats.pendingComments }}</div><div class="mp-stat-l">待评价</div></div>
      </div>
    </div>

    <div class="mp-menu">
      <div class="mp-menu-row">
        <div class="mp-menu-item m-tap" @click="go('/orders')">
          <span class="mp-ic i1"><van-icon name="orders-o" /></span><span>我的订单</span>
        </div>
        <div class="mp-menu-item m-tap" @click="go('/consumption')">
          <span class="mp-ic i4"><van-icon name="bill-o" /></span><span>消费账单</span>
        </div>
      </div>
      <div class="mp-menu-row">
        <div class="mp-menu-item m-tap" @click="go('/cart')">
          <span class="mp-ic i2"><van-icon name="shopping-cart-o" /></span><span>购物车</span>
        </div>
        <div class="mp-menu-item m-tap" @click="go('/coupons')">
          <span class="mp-ic i2"><van-icon name="coupon-o" /></span><span>优惠券</span>
        </div>
      </div>
      <div class="mp-menu-row">
        <div class="mp-menu-item m-tap" @click="go('/address')">
          <span class="mp-ic i3"><van-icon name="location-o" /></span><span>收货地址</span>
        </div>
        <div class="mp-menu-item m-tap" @click="go('/reviews')">
          <span class="mp-ic i4"><van-icon name="comment-o" /></span><span>我的评价</span>
        </div>
      </div>
      <div class="mp-menu-row">
        <div class="mp-menu-item m-tap" @click="go('/emotion')">
          <span class="mp-ic i5"><van-icon name="calendar-o" /></span><span>情绪日历</span>
        </div>
        <div class="mp-menu-item m-tap" @click="go('/service')">
          <span class="mp-ic i6"><van-icon name="service-o" /></span><span>联系管理员</span>
        </div>
      </div>
      <div class="mp-menu-row">
        <div class="mp-menu-item m-tap" @click="go('/products')">
          <span class="mp-ic i1"><van-icon name="shop-o" /></span><span>去挑一杯</span>
        </div>
      </div>
    </div>

    <div class="mp-mood">
      <div class="mp-mood-head">
        <span class="m-hand">本月情绪小结</span>
        <span class="mp-mood-more m-tap" @click="go('/emotion')">查看更多 <van-icon name="arrow" /></span>
      </div>
      <div class="mp-mood-txt m-hand">偏甜的一个月 <span class="mp-pink">♥</span></div>
      <div class="mp-chart-wrap">
        <svg class="mp-chart" viewBox="0 0 940 200" preserveAspectRatio="none">
          <path d="M20 150 C 140 150, 180 90, 300 95 S 430 60, 520 52 S 660 34, 780 26"
                fill="none" stroke="#d97a72" stroke-width="4" stroke-linecap="round" />
          <circle cx="70" cy="146" r="9" fill="#f0a58f" />
          <circle cx="330" cy="88" r="9" fill="#f0a58f" />
          <circle cx="560" cy="48" r="9" fill="#e8917f" />
        </svg>
        <div class="mp-mood-lbs">
          <span class="mp-mood-lb">开心</span>
          <span class="mp-mood-lb">治愈</span>
          <span class="mp-mood-lb">甜蜜 <span class="mp-pink">♥</span></span>
        </div>
      </div>
      <div class="mp-mood-foot">
        <img class="mp-deer-sm" :src="deerSm" alt="" />
        <div class="mp-mood-note m-hand">生活很甜<br />你也是 <span class="mp-pink">♥</span></div>
      </div>
    </div>

    <div class="mp-banner">
      <div class="mp-banner-txt m-hand">生活很甜，<br />你也是</div>
      <img class="mp-cup" :src="cup" alt="" />
      <div class="mp-banner-side m-hand">一口甜蜜，<br />收藏每一个温柔的日常 <span class="mp-pink">♥</span></div>
      <div class="mp-banner-tape"></div>
    </div>

    <div class="mp-logout m-tap" @click="doLogout">
      <span class="mp-logout-ic">⏻</span>
      <span class="mp-logout-t">退出登录</span>
    </div>
    </div>

    <nav class="mp-tabbar">
      <div class="mp-tab m-tap" @click="go('/home')">
        <van-icon name="wap-home-o" /><span>首页</span>
      </div>
      <div class="mp-tab m-tap" @click="go('/chat')">
        <van-icon name="chat-o" /><span>蜜语</span>
      </div>
      <div class="mp-tab m-tap" @click="go('/products')">
        <van-icon name="shop-o" /><span>商品</span>
      </div>
      <div class="mp-tab m-tap" @click="go('/orders')">
        <van-icon name="orders-o" /><span>订单</span>
      </div>
      <div class="mp-tab on">
        <van-icon name="user-o" /><span>我的</span>
      </div>
    </nav>
  </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { showConfirmDialog, showSuccessToast } from 'vant'

import { clearChatState } from '@/composables/useChat'
import { logout, getMe, getUserStats } from '@/api/auth'
import { clearSession, getToken } from '@/api/http'

import deerAvatar from '@/assets/deco/mine-deer.png'
import deerSm from '@/assets/deco/mine-deer-sm.png'
import cup from '@/assets/deco/mine-cup.png'
import branch from '@/assets/deco/mine-branch.png'

const router = useRouter()
const user = ref(null)
const stats = ref({ cups: 0, comments: 0, coupons: 0, pendingComments: 0 })

onMounted(async () => {
  if (!getToken()) return
  try {
    user.value = await getMe()
  } catch (err) {
    if (err?.code === 40101) {
      clearSession()
      router.push('/login')
    }
  }
  try {
    const s = await getUserStats()
    stats.value = {
      cups: Number(s?.cups ?? 0),
      comments: Number(s?.comments ?? 0),
      coupons: Number(s?.coupons ?? 0),
      pendingComments: Number(s?.pending_comments ?? s?.pendingComments ?? 0),
    }
  } catch {
    stats.value = { cups: 0, comments: 0, coupons: 0, pendingComments: 0 }
  }
})

function go(path) { router.push(path) }

async function doLogout() {
  try {
    await showConfirmDialog({
      title: '提示',
      message: '确定要退出登录吗？',
      confirmButtonText: '退出',
      cancelButtonText: '取消',
    })
  } catch {
    return
  }
  try { await logout() } catch { clearSession() }
  localStorage.removeItem('miyu_nickname')
  clearChatState('app')
  showSuccessToast('已退出登录')
  setTimeout(() => router.replace('/login'), 600)
}
</script>

<style scoped src="../../styles/views/app/AppMine.css"></style>