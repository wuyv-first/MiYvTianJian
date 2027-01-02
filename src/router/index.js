import { createRouter, createWebHistory } from 'vue-router'
import AppLayout from '@/layouts/AppLayout.vue'
import { ADMIN_ROLES, verifyAdminSession } from '@/api/admin'

const routes = [
  { path: '/pc', name: 'pc', component: () => import('@/views/PcDay.vue') },
  { path: '/pc/products', name: 'pc-products', component: () => import('@/views/PcProducts.vue') },
  { path: '/pc/miyu', name: 'pc-miyu', component: () => import('@/views/PcMiYu.vue') },
  { path: '/pc/product/:id', name: 'pc-product', component: () => import('@/views/PcDetail.vue') },
  { path: '/pc/about', name: 'pc-about', component: () => import('@/views/PcAbout.vue') },
  { path: '/pc/me', name: 'pc-me', component: () => import('@/views/PcMe.vue') },
  { path: '/pc/settings', name: 'pc-settings', component: () => import('@/views/PcSettings.vue') },
  { path: '/pc/orders', name: 'pc-orders', component: () => import('@/views/PcOrders.vue') },
  { path: '/pc/consumption', name: 'pc-consumption', component: () => import('@/views/PcConsumption.vue') },
  { path: '/pc/login', name: 'pc-login', component: () => import('@/views/PcLogin.vue') },
  { path: '/pc/onboarding', name: 'pc-onboarding', component: () => import('@/views/PcOnboarding.vue') },
  { path: '/pc/merchant', redirect: '/admin' },
  { path: '/admin', name: 'admin', component: () => import('@/views/AdminMerchant.vue') },

  {
    path: '/',
    component: AppLayout,
    children: [
      { path: '', redirect: '/home' },
      { path: 'login', name: 'login', component: () => import('@/views/app/AppLogin.vue') },
      { path: 'home', name: 'home', component: () => import('@/views/app/AppHome.vue') },
      { path: 'chat', name: 'chat', component: () => import('@/views/app/AppChat.vue') },
      { path: 'products', name: 'products', component: () => import('@/views/app/AppProducts.vue') },
      { path: 'orders', name: 'orders', component: () => import('@/views/app/AppOrders.vue') },
      { path: 'consumption', name: 'consumption', component: () => import('@/views/app/AppConsumption.vue') },
      { path: 'cart', name: 'cart', component: () => import('@/views/app/AppCart.vue') },
      { path: 'mine', name: 'mine', component: () => import('@/views/app/AppMine.vue') },
      { path: 'settings', name: 'settings', component: () => import('@/views/app/AppSettings.vue') },
      { path: 'product/:id', name: 'product', component: () => import('@/views/app/AppProduct.vue') },
      { path: 'order/:id', name: 'order-detail', component: () => import('@/views/app/AppOrderDetail.vue') },
      { path: 'coupons', name: 'coupons', component: () => import('@/views/app/AppCoupons.vue') },
      { path: 'address', name: 'address', component: () => import('@/views/app/AppAddress.vue') },
      { path: 'reviews', name: 'reviews', component: () => import('@/views/app/AppReviews.vue') },
      { path: 'review/:id', name: 'review-write', component: () => import('@/views/app/AppReviewWrite.vue') },
      { path: 'service', name: 'service', component: () => import('@/views/app/AppService.vue') },
      { path: 'emotion', name: 'emotion', component: () => import('@/views/app/AppEmotion.vue') },
    ],
  },
]

const router = createRouter({
  history: createWebHistory(),
  routes,
  scrollBehavior() {
    return { top: 0 }
  },
})

router.beforeEach(async (to) => {
  if (to.path !== '/admin') return true
  const user = await verifyAdminSession()
  if (user && ADMIN_ROLES.includes(user.role)) return true
  return { path: '/pc/me', replace: true }
})

export default router