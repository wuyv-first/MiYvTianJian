import { useRouter } from 'vue-router'

const FALLBACK = {
  settings: '/mine',
  coupons: '/mine',
  address: '/mine',
  reviews: '/mine',
  'review-write': '/reviews',
  service: '/mine',
  emotion: '/mine',
  cart: '/mine',
  products: '/home',
  product: '/products',
  'order-detail': '/orders',
  orders: '/mine',
  chat: '/home',
  login: '/home',
}

export function useBack(fallback) {
  const router = useRouter()

  return function back() {
    const prev = window.history.state && window.history.state.back
    if (prev) {
      router.back()
      return
    }
    const target = fallback || FALLBACK[router.currentRoute.value.name] || '/home'
    router.replace(target)
  }
}