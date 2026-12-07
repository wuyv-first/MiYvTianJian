import { request } from './http'

export function listServiceMessages() {
  return request('/service-messages')
}

export function sendServiceMessage(content) {
  return request('/service-messages', { method: 'POST', body: { content } })
}

export function markServiceMessagesRead() {
  return request('/service-messages/read', { method: 'POST' })
}