import { request } from './http'

export function getAvailableCoupons() {
  return request('/coupons')
}

export function getMyCoupons() {
  return request('/coupons/mine')
}

export function getExpiredCoupons() {
  return request('/coupons/expired')
}

export function claimCoupon(id) {
  return request(`/coupons/${id}/claim`, { method: 'POST' })
}