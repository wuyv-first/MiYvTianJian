const BASE_URL = import.meta.env.VITE_API_BASE_URL || '/api/v1'
const TOKEN_KEY = 'miyu_token'
const REFRESH_KEY = 'miyu_refresh_token'

export class ApiError extends Error {
  constructor(code, message, data) {
    super(message)
    this.name = 'ApiError'
    this.code = code
    this.data = data
  }
}

const ERROR_TEXT = {
  40001: '参数有误，请检查后重试',
  40002: '验证码错误或已过期',
  40003: '微信凭证无效',
  40004: '渠道验签失败',
  40101: '登录已失效，请重新登录',
  40102: '登录已失效，请重新登录',
  40301: '当前终端不支持该操作，请使用手机 APP',
  40302: '暂无权限',
  40303: '内容不存在',
  40401: '内容不存在',
  40901: '请求已提交，请勿重复操作',
  40902: '状态已变化，请刷新后重试',
  40903: '超出可退额度',
  40904: '该明细已评价',
  40905: '订单当前不可支付',
  40906: '口令已使用或过期',
  40907: '优惠券已领完或已下架',
  40908: '优惠券不可用',
  40909: '该券已领取',
  42201: '内容未通过审核，请调整后再试',
  42901: '操作过于频繁，请稍后再试',
  50001: '服务繁忙，请稍后重试',
  50301: 'AI 暂时休息中，稍后再聊',
}

export function errorText(code) {
  return ERROR_TEXT[code] || '请求失败，请稍后重试'
}

export function getToken() {
  return localStorage.getItem(TOKEN_KEY) || ''
}

export function setToken(token) {
  if (token) localStorage.setItem(TOKEN_KEY, token)
  else localStorage.removeItem(TOKEN_KEY)
}

export function getRefreshToken() {
  return localStorage.getItem(REFRESH_KEY) || ''
}

export function isLoggedIn() {
  const token = getToken()
  if (!token) return false
  const parts = token.split('.')
  if (parts.length !== 3) return false
  try {
    const raw = parts[1].replace(/-/g, '+').replace(/_/g, '/')
    const padded = raw + '='.repeat((4 - (raw.length % 4)) % 4)
    const bin = atob(padded)
    const bytes = Uint8Array.from(bin, (c) => c.charCodeAt(0))
    const payload = JSON.parse(new TextDecoder().decode(bytes))
    if (typeof payload.exp === 'number' && payload.exp * 1000 <= Date.now()) return false
    return true
  } catch {
    return false
  }
}

export function setRefreshToken(token) {
  if (token) localStorage.setItem(REFRESH_KEY, token)
  else localStorage.removeItem(REFRESH_KEY)
}

export function clearSession() {
  localStorage.removeItem(TOKEN_KEY)
  localStorage.removeItem(REFRESH_KEY)
}

export function newIdempotencyKey() {
  if (typeof crypto !== 'undefined' && crypto.randomUUID) return crypto.randomUUID()
  return `${Date.now()}-${Math.random().toString(16).slice(2)}`
}

const SIGN_SECRET = import.meta.env.VITE_API_SIGN_SECRET || ''

function newNonce() {
  const bytes = new Uint8Array(8)
  if (typeof crypto !== 'undefined' && crypto.getRandomValues) crypto.getRandomValues(bytes)
  return Array.from(bytes, (b) => (b % 16).toString(16)).join('')
}

async function sha256Hex(text) {
  if (typeof crypto === 'undefined' || !crypto.subtle) return ''
  const buf = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(text))
  return Array.from(new Uint8Array(buf), (b) => b.toString(16).padStart(2, '0')).join('')
}

async function hmacSha256Hex(secret, text) {
  if (typeof crypto === 'undefined' || !crypto.subtle) return ''
  const key = await crypto.subtle.importKey(
    'raw',
    new TextEncoder().encode(secret),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign'],
  )
  const sig = await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(text))
  return Array.from(new Uint8Array(sig), (b) => b.toString(16).padStart(2, '0')).join('')
}

export async function signHeaders(method, path, body) {
  if (!SIGN_SECRET) return {}
  const timestamp = Date.now()
  const nonce = newNonce()
  const bodyDigest = await sha256Hex(body === undefined ? '' : JSON.stringify(body))
  const signBase = method.toUpperCase() + path + timestamp + nonce + bodyDigest
  const sign = await hmacSha256Hex(SIGN_SECRET, signBase)
  if (!sign) return {}
  return { 'X-Timestamp': String(timestamp), 'X-Nonce': nonce, 'X-Sign': sign }
}

export function buildQuery(query) {
  const params = new URLSearchParams()
  Object.entries(query || {}).forEach(([key, value]) => {
    if (value !== undefined && value !== null && value !== '') params.append(key, value)
  })
  const text = params.toString()
  return text ? `?${text}` : ''
}

export function parseJson(text) {
  return JSON.parse(
    text.replace(/([:,\[])\s*(-?\d{16,})(?=[,}\]\s])/g, (m, pre, num) => pre + "\u0022" + num + "\u0022"),
  )
}

export async function request(
  path,
  { method = 'GET', query, body, headers = {}, signed = false, signal } = {},
) {
  const token = getToken()
  const finalHeaders = { 'Content-Type': 'application/json', ...headers }
  if (token && !finalHeaders.Authorization) finalHeaders.Authorization = `Bearer ${token}`
  if (signed) Object.assign(finalHeaders, await signHeaders(method, path, body))

  let res
  try {
    res = await fetch(`${BASE_URL}${path}${buildQuery(query)}`, {
      method,
      headers: finalHeaders,
      body: body === undefined ? undefined : JSON.stringify(body),
      signal,
    })
  } catch (err) {
    if (err.name === 'AbortError') throw err
    throw new ApiError(-1, '网络异常，请检查网络后重试')
  }

  let payload
  try {
    payload = parseJson(await res.text())
  } catch {
    throw new ApiError(-2, '服务返回格式异常')
  }

  if (!payload || typeof payload.code === 'undefined') {
    throw new ApiError(-2, '服务返回格式异常')
  }

  if (payload.code !== 200) {
    throw new ApiError(payload.code, payload.message || errorText(payload.code), payload.data)
  }

  return payload.data
}
export async function uploadFile(path, file, { field = 'file', query, token: tokenOverride } = {}) {
  const token = tokenOverride !== undefined ? tokenOverride : getToken()
  const form = new FormData()
  form.append(field, file)

  let res
  try {
    res = await fetch(`${BASE_URL}${path}${buildQuery(query)}`, {
      method: 'POST',
      headers: token ? { Authorization: `Bearer ${token}` } : {},
      body: form,
    })
  } catch (err) {
    throw new ApiError(-1, '网络异常，请检查网络后重试')
  }

  let payload
  try {
    payload = parseJson(await res.text())
  } catch {
    throw new ApiError(-2, '服务返回格式异常')
  }

  if (!payload || typeof payload.code === 'undefined') {
    throw new ApiError(-2, '服务返回格式异常')
  }

  if (payload.code !== 200) {
    throw new ApiError(payload.code, payload.message || errorText(payload.code), payload.data)
  }

  return payload.data
}