import photo1 from '@/assets/prod/photo1.png'
import photo2 from '@/assets/prod/photo2.png'
import photo3 from '@/assets/prod/photo3.png'

export const ALL_CATEGORY = { id: 0, name: '全部', sort: 0 }

export const fallbackCategories = [
  { id: 1, name: '茶饮', sort: 1 },
  { id: 2, name: '甜品', sort: 2 },
  { id: 3, name: '低糖', sort: 3 },
]

export const fallbackProducts = [
  {
    id: 1,
    name: '焦糖奶茶',
    price: '22.00',
    cover: photo1,
    tagline: '香浓丝滑 · 暖心治愈',
    avg_score: '4.9',
    tag: '经典必喝',
    note: '添甜开心',
    category_ids: [1, 3],
  },
  {
    id: 2,
    name: '草莓奶油蛋糕',
    price: '28.00',
    cover: photo2,
    tagline: '鲜果酸甜 · 柔软如云',
    avg_score: '4.8',
    tag: '草莓控',
    note: '添甜开心',
    category_ids: [2],
  },
  {
    id: 3,
    name: '焦糖布丁',
    price: '18.00',
    cover: photo3,
    tagline: '焦糖香气 · 入口即化',
    avg_score: '4.7',
    tag: '幸福加倍',
    note: '添甜开心',
    category_ids: [2, 3],
  },
]

const CARD_LEFT = 381
const CARD_WIDTH = 193
const CARD_STEP = 189
const SLOT_COUNT = 3

export const MAX_CARDS = SLOT_COUNT

export const DEFAULT_TAG = '今日推荐'
export const DEFAULT_NOTE = '添甜开心'

function displayPrice(price) {
  const text = String(price ?? '')
  const num = Number(text)
  if (!Number.isFinite(num)) return text
  return num.toFixed(2)
}

export function toCardProduct(p) {
  return {
    id: p.id,
    photo: p.cover || p.image,
    tag: p.tag || (p.emotionTags && p.emotionTags.length ? p.emotionTags[0] : DEFAULT_TAG),
    name: p.name,
    desc: p.tagline || p.description || p.healingDesc || '',
    price: displayPrice(p.price),
    note: p.note || DEFAULT_NOTE,
  }
}

export function layoutProducts(list) {
  const n = list.length
  const offset = (SLOT_COUNT - n) * (CARD_STEP / 2)
  return list.map((p, i) => ({
    ...p,
    left: CARD_LEFT + offset + i * CARD_STEP,
    width: CARD_WIDTH,
  }))
}

export function filterByCategory(list, categoryId) {
  if (!categoryId) return list
  return list.filter((p) => (p.category_ids || []).includes(categoryId))
}
