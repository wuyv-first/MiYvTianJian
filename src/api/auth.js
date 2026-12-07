import { request, setToken, setRefreshToken, clearSession, getRefreshToken } from './http'

export function sendSmsCode({ phone, scene }) {
  return request('/auth/sms-code', { method: 'POST', body: { phone, scene } })
}

export function login({ phone, code, source = 'pc' }) {
  return request('/auth/login', { method: 'POST', body: { phone, code, source } }).then(
    persistSession,
  )
}

export function loginByWechat({ ticket }) {
  return request('/auth/login/wechat', { method: 'POST', body: { ticket } }).then(persistSession)
}

export function refreshAccessToken(refreshToken = getRefreshToken()) {
  return request('/auth/refresh', { method: 'POST', body: { refresh_token: refreshToken } }).then(
    (data) => {
      if (data?.access_token) setToken(data.access_token)
      return data
    },
  )
}

export function logout() {
  return request('/auth/logout', { method: 'POST' }).finally(clearSession)
}

export function getMe() {
  return request('/users/me')
}

export function getUserStats() {
  return request('/users/me/stats')
}

export function updateMe({ nickname, avatar } = {}) {
  return request('/users/me', { method: 'PATCH', body: { nickname, avatar } })
}

function persistSession(data) {
  if (data?.access_token) setToken(data.access_token)
  if (data?.refresh_token) setRefreshToken(data.refresh_token)
  return data
}