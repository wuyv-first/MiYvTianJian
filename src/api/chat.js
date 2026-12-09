import { ApiError, errorText, getToken, newIdempotencyKey, parseJson, request } from './http'

const BASE_URL = import.meta.env.VITE_API_BASE_URL || '/api/v1'

function parseEventChunk(raw) {
  let event = 'message'
  let id = null
  const dataLines = []
  raw.split('\n').forEach((line) => {
    if (line.startsWith('event:')) event = line.slice(6).trim()
    else if (line.startsWith('id:')) id = line.slice(3).trim()
    else if (line.startsWith('data:')) dataLines.push(line.slice(5).trim())
  })
  if (!dataLines.length) return null
  let data = null
  try {
    data = parseJson(dataLines.join('\n'))
  } catch {
    return null
  }
  return { event, id, data }
}

async function streamOnce({ sessionId, content, source, afterSeq, idempotencyKey, signal, onEvent }) {
  const headers = {
    'Content-Type': 'application/json',
    Accept: 'text/event-stream',
    'Idempotency-Key': idempotencyKey,
  }
  const token = getToken()
  if (token) headers.Authorization = `Bearer ${token}`
  if (afterSeq) headers.after_seq = String(afterSeq)

  let res
  try {
    res = await fetch(`${BASE_URL}/ai/chat`, {
      method: 'POST',
      headers,
      body: JSON.stringify({ session_id: sessionId, content, source }),
      signal,
    })
  } catch (err) {
    if (err.name === 'AbortError') throw err
    throw new ApiError(-1, '网络异常，请检查网络后重试')
  }

  const contentType = res.headers.get('content-type') || ''
  if (!contentType.includes('text/event-stream')) {
    let payload = null
    try {
      payload = await res.json()
    } catch {
      throw new ApiError(-2, '服务返回格式异常')
    }
    const code = payload?.code
    throw new ApiError(code ?? -2, payload?.message || errorText(code), payload?.data)
  }

  const sidHeader = res.headers.get('x-session-id')
  const reader = res.body.getReader()
  const decoder = new TextDecoder('utf-8')
  let buffer = ''
  let lastSeq = afterSeq || 0
  let sessionIdValue = sidHeader ? Number(sidHeader) : 0
  let retry = null
  let failure = null

  const handle = (chunk) => {
    const parsed = parseEventChunk(chunk)
    if (!parsed) return
    const seq = Number(parsed.id)
    if (Number.isFinite(seq) && seq > 0) lastSeq = seq
    if (parsed.event === 'retry') {
      retry = { afterSeq: parsed.data?.after_seq, restart: Boolean(parsed.data?.restart) }
      return
    }
    if (parsed.event === 'error') {
      failure = { code: parsed.data?.code, retryable: Boolean(parsed.data?.retryable) }
    }
    if (parsed.event === 'session' && parsed.data?.id != null) {
      sessionIdValue = String(parsed.data.id)
    }
    if (parsed.data?.session_id != null) sessionIdValue = String(parsed.data.session_id)
    onEvent?.(parsed.event, parsed.data, lastSeq)
  }

  while (true) {
    const { done, value } = await reader.read()
    if (done) break
    buffer += decoder.decode(value, { stream: true }).replace(/\r\n/g, '\n')

    let sepIndex = buffer.indexOf('\n\n')
    while (sepIndex !== -1) {
      handle(buffer.slice(0, sepIndex))
      buffer = buffer.slice(sepIndex + 2)
      if (retry || failure) {
        reader.cancel().catch(() => {})
        return { retry, failure, lastSeq, sessionId: sessionIdValue }
      }
      sepIndex = buffer.indexOf('\n\n')
    }
  }

  if (buffer.trim()) handle(buffer)

  return { retry, failure, lastSeq, sessionId: sessionIdValue }
}

export async function sendChatMessage({
  sessionId = 0,
  content,
  source = 'pc',
  afterSeq,
  signal,
  onEvent,
}) {
  const idempotencyKey = newIdempotencyKey()
  let seq = afterSeq
  let attempts = 0

  while (attempts < 3) {
    const result = await streamOnce({
      sessionId,
      content,
      source,
      afterSeq: seq,
      idempotencyKey,
      signal,
      onEvent,
    })

    if (result.sessionId) sessionId = result.sessionId

    if (result.failure) {
      if (result.failure.retryable && attempts < 2) {
        attempts += 1
        seq = result.lastSeq
        continue
      }
      throw new ApiError(result.failure.code ?? -3, errorText(result.failure.code), result.failure)
    }

    if (!result.retry) return { sessionId }

    attempts += 1
    if (result.retry.restart) {
      onEvent?.('restart', { after_seq: 0 }, result.lastSeq)
      seq = undefined
    } else {
      seq = result.retry.afterSeq ?? result.lastSeq
    }
  }

  return { sessionId }
}

export function listChatMessages(sessionId) {
  return request(`/ai/sessions/${sessionId}/messages`)
}

export function listChatSessions({ pageNum = 1, pageSize = 20 } = {}) {
  return request('/ai/sessions', { query: { pageNum, pageSize } })
}