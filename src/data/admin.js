import {
  Bell,
  Search,
  ArrowDown,
  Odometer,
  Tickets,
  Goods,
  ChatDotRound,
  RefreshRight,
  Star,
  Setting,
  ChatLineSquare,
  DataLine,
  Discount,
  User,
} from '@element-plus/icons-vue'

export const adminMenus = [
  { key: 'dashboard', icon: 'Odometer', label: '工作台' },
  { key: 'orders', icon: 'Tickets', label: '订单' },
  { key: 'products', icon: 'Goods', label: '商品' },
  { key: 'reviews', icon: 'Star', label: '评价' },
  { key: 'refunds', icon: 'RefreshRight', label: '退款' },
  { key: 'service', icon: 'ChatLineSquare', label: '顾客消息' },
  { key: 'stats', icon: 'DataLine', label: '数据报表' },
  { key: 'coupons', icon: 'Discount', label: '优惠券' },
  { key: 'customers', icon: 'User', label: '顾客档案' },
]

export const adminIconMap = {
  Odometer,
  Tickets,
  Goods,
  ChatDotRound,
  RefreshRight,
  Star,
  Setting,
  Bell,
  ChatLineSquare,
  Search,
  ArrowDown,
  DataLine,
  Discount,
  User,
}

export function createKpis() {
  return [
    { label: '今日订单', value: '128', delta: '+12% 较昨日', icon: 'Tickets', tone: 'amber' },
    { label: '待处理', value: '6', delta: '+50% 较昨日', icon: 'RefreshRight', tone: 'peach' },
    { label: '今日营收', value: '¥2,860', delta: '+18% 较昨日', icon: 'Goods', tone: 'gold' },
    { label: '待审评价', value: '3', delta: '+50% 较昨日', icon: 'ChatDotRound', tone: 'rose' },
  ]
}

export function createBoards() {
  return [
    {
      key: 'wait',
      title: '待制作',
      count: 4,
      tone: 'amber',
      items: [
        { code: 'A032', name: '蜜桃乌龙奶盖', spec: '冰 · 少糖', time: '14:28', tag: '自取' },
        { code: 'A033', name: '芝士草莓奶茶', spec: '冰 · 三分糖', time: '14:35', tag: '自取' },
        { code: 'A034', name: '焦糖波波奶茶', spec: '热 · 少糖', time: '14:42', tag: '自取' },
        { code: 'A035', name: '杨枝甘露', spec: '冰 · 正常糖', time: '14:48', tag: '自取' },
      ],
    },
    {
      key: 'making',
      title: '制作中',
      count: 3,
      tone: 'peach',
      items: [
        { code: 'B012', name: '抹茶红豆拿铁', spec: '热 · 少糖', time: '14:20', tag: '自取' },
        { code: 'B013', name: '焦糖布丁奶茶', spec: '冰 · 三分糖', time: '14:26', tag: '自取' },
        { code: 'B014', name: '芋泥波波奶绿', spec: '热 · 正常糖', time: '14:33', tag: '自取' },
      ],
    },
    {
      key: 'pickup',
      title: '待取餐',
      count: 3,
      tone: 'rose',
      items: [
        { code: 'C021', name: '芒果绵绵冰', spec: '冰 · 少糖', time: '14:15', tag: '自取' },
        { code: 'C022', name: '珍珠奶茶', spec: '冰 · 三分糖', time: '14:18', tag: '自取' },
        { code: 'C023', name: '巧克力脆脆冰', spec: '冰 · 少糖', time: '14:21', tag: '自取' },
      ],
    },
  ]
}

export function createRefunds() {
  return [
    { id: 501, name: '蜜桃乌龙奶盖', no: '#DD202408260001', reason: '口味不合', amount: 22, img: 'p1' },
    { id: 502, name: '芝士草莓奶茶', no: '#DD202408260002', reason: '口味不合', amount: 22, img: 'p2' },
  ]
}

export function createTrend() {
  return {
    revenue: '¥2,860',
    orders: '128',
    avg: '¥22.3',
  }
}