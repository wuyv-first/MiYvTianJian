import { request } from './http'

export function getComments({ productId, pageNum = 1, pageSize = 10 } = {}) {
  return request('/comments', {
    query: { product_id: productId, page_num: pageNum, page_size: pageSize },
  })
}

export function getCommentSummary(productId) {
  return request('/comments/summary', {
    query: { productId },
  })
}

export function getMyComments({ pageNum = 1, pageSize = 10 } = {}) {
  return request('/comments/mine', {
    query: { page_num: pageNum, page_size: pageSize },
  })
}

export function deleteComment(id) {
  return request(`/comments/${id}`, { method: 'DELETE' })
}

export function createComment({ order_item_id, star, content, emotion_tag, images = '', is_anonymous = 1 }) {
  return request('/comments/create', {
    method: 'POST',
    body: {
      order_item_id,
      star,
      content,
      emotion_tag,
      images,
      is_anonymous,
    },
  })
}

export function likeComment(id) {
  return request(`/comments/${id}/like`, { method: 'POST' })
}

export function unlikeComment(id) {
  return request(`/comments/${id}/like`, { method: 'DELETE' })
}

export function appendComment(id, { content = '', images = '' }) {
  return request(`/comments/${id}/append`, {
    method: 'POST',
    body: { content, images },
  })
}