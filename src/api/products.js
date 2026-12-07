import { request } from './http'

export async function getCategories() {
  const data = await request('/categories')
  if (Array.isArray(data)) return data
  if (Array.isArray(data?.list)) return data.list
  return data && typeof data === 'object' ? [data] : []
}

export function getProducts({ categoryId, emotionTag, keyword, pageNum = 1, pageSize = 10 } = {}) {
  return request('/products', {
    query: {
      category_id: categoryId,
      emotion_tag: emotionTag,
      keyword,
      page_num: pageNum,
      page_size: Math.min(pageSize, 50),
    },
  })
}

export function getProduct(productId) {
  return request(`/products/${productId}`)
}
