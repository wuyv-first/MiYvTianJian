import { request, setToken, setRefreshToken, clearSession, getRefreshToken } from './http'
import { clearAdminSession, setAdminToken, setAdminUser } from './admin'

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
  return request('/auth/logout', { method: 'POST' }).finally(() => {
    clearSession()
    clearAdminSession()
  })
}

export function getMe() {
  return request('/users/me')
}

export function getUserStats() {
  return request('/users/me/stats')
}

export function updateMe({ nickname, avatar, sweet_pref, ice_pref, save_chat } = {}) {
  const body = {}
  if (nickname !== undefined) body.nickname = nickname
  if (avatar !== undefined) body.avatar = avatar
  if (sweet_pref !== undefined) body.sweet_pref = sweet_pref
  if (ice_pref !== undefined) body.ice_pref = ice_pref
  if (save_chat !== undefined) body.save_chat = save_chat
  return request('/users/me', { method: 'PATCH', body })
}

function persistSession(data) {
  if (data?.access_token) setToken(data.access_token)
  if (data?.refresh_token) setRefreshToken(data.refresh_token)
  if (data?.admin_access_token) {
    setAdminToken(data.admin_access_token)
    setAdminUser({
      userId: data.admin_user_id,
      shopId: data.admin_shop_id,
      username: data.admin_username,
      realName: data.admin_real_name,
      role: data.admin_role,
    })
  } else {
    clearAdminSession()
  }
  return data
}