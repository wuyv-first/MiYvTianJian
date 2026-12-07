import { request } from './http'

export function createOrder(payload) {
  return request('/orders', { method: 'POST', body: payload })
}

export function getOrders({ status, pageNum = 1, pageSize = 10 } = {}) {
  return request('/orders', { query: { status, page_num: pageNum, page_size: pageSize } })
}

export function getOrder(orderId) {
  return request(`/orders/${orderId}`)
}

export function payOrder({ orderId, channel }) {
  return request('/orders/pay', { method: 'POST', body: { order_id: orderId, channel } })
}

export function cancelOrder(orderId, reason) {
  return request(`/orders/${orderId}/cancel`, { method: 'POST', query: { reason } })
}

export function confirmOrder(orderId) {
  return request(`/orders/${orderId}/confirm`, { method: 'POST' })
}

export function applyRefund(payload) {
  return request('/refunds', { method: 'POST', body: payload })
}