import photo1 from '@/assets/prod/photo1.png'
import photo2 from '@/assets/prod/photo2.png'
import photo3 from '@/assets/prod/photo3.png'
import photo4 from '@/assets/prod/photo4.png'
import photo5 from '@/assets/prod/photo5.png'
import photo6 from '@/assets/prod/photo6.png'

export const ALL_CATEGORY = { id: 0, name: '全部', sort: 0 }

export const fallbackCategories = [
  { id: 1, name: '招牌特调', sort: 1 },
  { id: 2, name: '果茶冰品', sort: 2 },
  { id: 3, name: '暖心热饮', sort: 3 },
  { id: 4, name: '轻食小食', sort: 4 },
]

export const fallbackProducts = [
  {
    id: 1,
    name: '桂花乌龙拿铁',
    price: '22.00',
    cover: photo1,
    tagline: '慢下来，这一杯只为你',
    avg_score: '4.80',
    tag: '经典必喝',
    note: '添甜开心',
    category_ids: [1],
  },
  {
    id: 2,
    name: '海盐焦糖玛奇朵',
    price: '24.00',
    cover: photo2,
    tagline: '生活有点苦，来杯甜的',
    avg_score: '4.60',
    tag: '咸甜交织',
    note: '添甜开心',
    category_ids: [1],
  },
  {
    id: 3,
    name: '草莓芝士冰沙',
    price: '27.00',
    cover: photo3,
    tagline: '甜到心窝里的快乐',
    avg_score: '4.90',
    tag: '草莓控',
    note: '添甜开心',
    category_ids: [2],
  },
  {
    id: 4,
    name: '满杯百香果',
    price: '18.00',
    cover: photo4,
    tagline: '阳光正好，值得被温柔对待',
    avg_score: '4.50',
    tag: '酸甜解腻',
    note: '添甜开心',
    category_ids: [2],
  },
  {
    id: 5,
    name: '港式丝袜奶茶',
    price: '20.00',
    cover: photo5,
    tagline: '这一口，是家的味道',
    avg_score: '4.70',
    tag: '港味经典',
    note: '添甜开心',
    category_ids: [3],
  },
  {
    id: 6,
    name: '蜂蜜柚子茶',
    price: '19.00',
    cover: photo6,
    tagline: '照顾好自己，才能照顾好爱你的人',
    avg_score: '4.60',
    tag: '温润养生',
    note: '添甜开心',
    category_ids: [3],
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