import { request } from './http'

export function getHome(emotionTag) {
  return request('/home', { query: { emotion_tag: emotionTag } })
}