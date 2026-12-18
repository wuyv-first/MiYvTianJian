import { request, uploadFile } from './http'

const ADMIN_TOKEN_KEY = 'miyu_admin_token'
const ADMIN_USER_KEY = 'miyu_admin_user'

export function getAdminToken() {
  return localStorage.getItem(ADMIN_TOKEN_KEY) || ''
}

export function setAdminToken(token) {
  if (token) localStorage.setItem(ADMIN_TOKEN_KEY, token)
  else localStorage.removeItem(ADMIN_TOKEN_KEY)
}

export function getAdminUser() {
  try {
    const raw = localStorage.getItem(ADMIN_USER_KEY)
    return raw ? JSON.parse(raw) : null
  } catch (e) {
    return null
  }
}

export function setAdminUser(user) {
  if (user) localStorage.setItem(ADMIN_USER_KEY, JSON.stringify(user))
  else localStorage.removeItem(ADMIN_USER_KEY)
}

export function clearAdminSession() {
  localStorage.removeItem(ADMIN_TOKEN_KEY)
  localStorage.removeItem(ADMIN_USER_KEY)
}

export const ADMIN_ROLES = ['OWNER']

export function isAdminOwner() {
  const user = getAdminUser()
  return !!getAdminToken() && !!user && ADMIN_ROLES.includes(user.role)
}

export async function verifyAdminSession() {
  if (!getAdminToken()) {
    clearAdminSession()
    return null
  }
  try {
    const data = await adminRequest('/admin/me')
    const user = {
      userId: data.user_id ?? data.userId,
      shopId: data.shop_id ?? data.shopId,
      username: data.username,
      realName: data.real_name ?? data.realName,
      role: data.role,
    }
    if (!user.role) {
      clearAdminSession()
      return null
    }
    setAdminUser(user)
    return user
  } catch {
    clearAdminSession()
    return null
  }
}

async function adminRequest(path, options = {}) {
  const token = getAdminToken()
  try {
    return await request(path, {
      ...options,
      headers: token ? { Authorization: `Bearer ${token}` } : {},
    })
  } catch (e) {
    if (e?.code === 40101 || e?.code === 40102) clearAdminSession()
    throw e
  }
}

export function adminLogin({ username, password }) {
  return request('/admin/auth/login', {
    method: 'POST',
    body: { username, password },
  })
}

export function getAdminProfile() {
  return adminRequest('/admin/me')
}

export function updateAdminProfile(realName) {
  return adminRequest('/admin/me', { method: 'PUT', body: { real_name: realName } })
}

export function updateAdminPassword(oldPassword, newPassword) {
  return adminRequest('/admin/me/password', {
    method: 'PUT',
    body: { old_password: oldPassword, new_password: newPassword },
  })
}

export async function adminLogout() {
  const token = getAdminToken()
  try {
    await request('/admin/auth/logout', {
      method: 'POST',
      headers: token ? { Authorization: `Bearer ${token}` } : {},
    })
  } finally {
    clearAdminSession()
  }
}

export function getDashboard() {
  return adminRequest('/admin/dashboard')
}

export function listAdminOrders({ status, keyword, date, pageNum = 1, pageSize = 10 } = {}) {
  return adminRequest('/admin/orders', { query: { status, keyword, date, pageNum, pageSize } })
}

export function getAdminOrder(orderId) {
  return adminRequest(`/admin/orders/${orderId}`)
}

export function shipOrder(orderId) {
  return adminRequest(`/admin/orders/${orderId}/ship`, { method: 'POST' })
}

export function completeOrder(orderId) {
  return adminRequest(`/admin/orders/${orderId}/complete`, { method: 'POST' })
}

export function listAdminRefunds({ status, pageNum = 1, pageSize = 10 } = {}) {
  return adminRequest('/admin/refunds', { query: { status, pageNum, pageSize } })
}

export function auditRefund(refundId, approve, rejectReason) {
  return adminRequest(`/admin/refunds/${refundId}/audit`, {
    method: 'POST',
    query: { approve, rejectReason },
  })
}

export function listAdminComments({ status, star, keyword, pageNum = 1, pageSize = 10 } = {}) {
  return adminRequest('/admin/comments', { query: { status, star, keyword, pageNum, pageSize } })
}

export function countPendingComments() {
  return adminRequest('/admin/comments/pending-count')
}

export function auditAdminComment(commentId, approve) {
  return adminRequest(`/admin/comments/${commentId}/audit`, { method: 'POST', query: { approve } })
}

export function replyAdminComment(commentId, reply) {
  return adminRequest(`/admin/comments/${commentId}/reply`, { method: 'POST', body: { reply } })
}

export function topAdminComment(commentId, top) {
  return adminRequest(`/admin/comments/${commentId}/top`, { method: 'POST', query: { top } })
}

export function listAdminMessages() {
  return adminRequest('/admin/messages')
}

export function listAdminConversations() {
  return adminRequest('/admin/messages/conversations')
}

export function listAdminUserMessages(userId) {
  return adminRequest(`/admin/messages/user/${userId}`)
}

export function markAdminUserMessagesRead(userId) {
  return adminRequest(`/admin/messages/user/${userId}/read`, { method: 'POST' })
}

export function replyAdminMessage(userId, content) {
  return adminRequest('/admin/messages/reply', {
    method: 'POST',
    body: { user_id: userId, content },
  })
}

export function countUnreadMessages() {
  return adminRequest('/admin/messages/unread')
}

export function markMessagesRead() {
  return adminRequest('/admin/messages/read', { method: 'POST' })
}

export function listAdminProducts({ keyword, status, lowStock, threshold, pageNum = 1, pageSize = 10 } = {}) {
  return adminRequest('/admin/products', {
    query: { keyword, status, lowStock, threshold, pageNum, pageSize },
  })
}

export function createAdminProduct(payload) {
  return adminRequest('/admin/products', { method: 'POST', body: payload })
}

export function updateAdminProduct(productId, payload) {
  return adminRequest(`/admin/products/${productId}`, { method: 'PUT', body: payload })
}

export function toggleAdminProductStatus(productId, online) {
  return adminRequest(`/admin/products/${productId}/status`, {
    method: 'POST',
    query: { online },
  })
}

export function deleteAdminProduct(productId) {
  return adminRequest(`/admin/products/${productId}`, { method: 'DELETE' })
}

export function uploadAdminProductImage(file) {
  return uploadFile('/upload/image', file, {
    query: { dir: 'products' },
    token: getAdminToken(),
  })
}

export function updateProductStock(productId, stock) {
  return adminRequest(`/admin/products/${productId}/stock`, {
    method: 'POST',
    query: { stock },
  })
}

export function listAdminCoupons({ pageNum = 1, pageSize = 10 } = {}) {
  return adminRequest('/admin/coupons', { query: { pageNum, pageSize } })
}

export function createAdminCoupon(payload) {
  return adminRequest('/admin/coupons', { method: 'POST', body: payload })
}

export function updateAdminCoupon(couponId, payload) {
  return adminRequest(`/admin/coupons/${couponId}`, { method: 'PUT', body: payload })
}

export function toggleAdminCouponStatus(couponId, online) {
  return adminRequest(`/admin/coupons/${couponId}/status`, { method: 'POST', query: { online } })
}

export function deleteAdminCoupon(couponId) {
  return adminRequest(`/admin/coupons/${couponId}`, { method: 'DELETE' })
}

export function listAdminCustomers({ pageNum = 1, pageSize = 10 } = {}) {
  return adminRequest('/admin/customers', { query: { pageNum, pageSize } })
}

export function getAdminStats({ days = 7 } = {}) {
  return adminRequest('/admin/stats', { query: { days } })
}