<script setup>
import { computed, onMounted, ref, watch } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Plus, User, Lock } from '@element-plus/icons-vue'
import {
  adminLogin,
  adminLogout,
  auditAdminComment,
  auditRefund,
  clearAdminSession,
  completeOrder,
  countPendingComments,
  countUnreadMessages,
  createAdminCoupon,
  createAdminProduct,
  deleteAdminCoupon,
  deleteAdminProduct,
  getAdminStats,
  getAdminUser,
  getDashboard,
  listAdminComments,
  listAdminConversations,
  listAdminCoupons,
  listAdminCustomers,
  listAdminOrders,
  listAdminProducts,
  listAdminRefunds,
  listAdminUserMessages,
  markAdminUserMessagesRead,
  replyAdminComment,
  replyAdminMessage,
  setAdminToken,
  setAdminUser,
  shipOrder,
  toggleAdminProductStatus,
  toggleAdminCouponStatus,
  topAdminComment,
  updateAdminCoupon,
  updateAdminProduct,
  updateProductStock,
  uploadAdminProductImage,
  verifyAdminSession,
} from '@/api/admin'

import AdminSidebar from '@/components/admin/AdminSidebar.vue'
import AdminTopbar from '@/components/admin/AdminTopbar.vue'
import AdminKpiRow from '@/components/admin/AdminKpiRow.vue'
import AdminBoardCard from '@/components/admin/AdminBoardCard.vue'
import AdminRefundCard from '@/components/admin/AdminRefundCard.vue'
import AdminTrendCard from '@/components/admin/AdminTrendCard.vue'
import AdminChatDrawer from '@/components/admin/AdminChatDrawer.vue'

import { getCategories } from '@/api/products'

const logged = ref(false)
const booting = ref(true)
const loginForm = ref({ username: '', password: '' })
const loginFormRef = ref(null)
const logging = ref(false)
const loginRules = {
  username: [{ required: true, message: '请填写登录账号', trigger: 'blur' }],
  password: [{ required: true, message: '请填写登录密码', trigger: 'blur' }],
}
const adminUser = ref(getAdminUser())

const activeMenu = ref('dashboard')
const loading = ref(false)
const dashboard = ref(null)
const orders = ref([])
const refunds = ref([])
const messages = ref([])
const conversations = ref([])
const unread = ref(0)
const activeChatUser = ref(null)
const chatSending = ref(false)

const comments = ref([])
const commentTotal = ref(0)
const pendingComments = ref(0)
const commentFilter = ref({ status: '', star: '', keyword: '' })

const boardDate = ref(todayStr())
const boardOrders = ref([])
const statsDays = ref(7)
const statsData = ref(null)
const products = ref([])
const productTotal = ref(0)
const productFilter = ref({ keyword: '', lowStock: false })
const productLoading = ref(false)
const productDialog = ref(false)
const productSaving = ref(false)
const productEditingId = ref(null)
const productFormRef = ref(null)
const imageUploading = ref(false)
const uploadRef = ref(null)
const categoryOptions = ref([])
const productForm = ref({
  name: '',
  categoryId: null,
  price: 18,
  stock: 100,
  image: '',
  description: '',
  healingDesc: '',
  emotionTags: [],
  status: 1,
})
const productRules = {
  name: [{ required: true, message: '请填写商品名称', trigger: 'blur' }],
  categoryId: [{ required: true, message: '请选择商品分类', trigger: 'change' }],
  price: [{ required: true, message: '请填写商品售价', trigger: 'blur' }],
  stock: [{ required: true, message: '请填写商品库存', trigger: 'blur' }],
}
const emotionOptions = [
  { label: '治愈低落', value: 'low' },
  { label: '缓解压乏', value: 'tired' },
  { label: '抚平烦躁', value: 'anxious' },
  { label: '添甜开心', value: 'happy' },
  { label: '陪伴独处', value: 'lonely' },
  { label: '日常治愈', value: 'daily' },
]

const coupons = ref([])
const couponTotal = ref(0)
const couponDialog = ref(false)
const couponSaving = ref(false)
const couponEditingId = ref(null)
const couponFormRef = ref(null)
const couponForm = ref({
  name: '',
  thresholdAmount: 0,
  reduceAmount: 5,
  totalStock: 0,
  perUserLimit: 1,
  validRange: [],
  status: 1,
})
const customers = ref([])
const customerTotal = ref(0)

function pad2(n) {
  return n < 10 ? `0${n}` : String(n)
}

function todayStr() {
  const d = new Date()
  return `${d.getFullYear()}-${pad2(d.getMonth() + 1)}-${pad2(d.getDate())}`
}

const kpis = computed(() => {
  const d = dashboard.value || {}
  return [
    { label: '今日订单', value: String(d.today_order_count ?? 0), delta: `本月 ${d.month_order_count ?? 0} 单`, icon: 'Tickets', tone: 'amber', target: 'orders' },
    { label: '待处理退款', value: String(d.pending_refund_count ?? 0), delta: '待审核', icon: 'RefreshRight', tone: 'peach', target: 'refunds' },
    { label: '今日营收', value: `¥${Number(d.today_sales_amount ?? 0).toFixed(2)}`, delta: `本月 ¥${Number(d.month_sales_amount ?? 0).toFixed(2)}`, icon: 'Goods', tone: 'gold', target: 'stats' },
    { label: '低库存商品', value: String(d.low_stock_product_count ?? 0), delta: '需补货', icon: 'ChatDotRound', tone: 'rose', target: 'products' },
  ]
})

const trend = computed(() => {
  const s = statsData.value
  if (s) {
    return {
      revenue: `¥${Number(s.total_revenue ?? 0).toFixed(2)}`,
      orders: String(s.total_order_count ?? 0),
      avg: `¥${Number(s.avg_order_amount ?? 0).toFixed(1)}`,
    }
  }
  const d = dashboard.value || {}
  const sales = Number(d.today_sales_amount ?? 0)
  const count = Number(d.today_order_count ?? 0)
  return {
    revenue: `¥${sales.toFixed(2)}`,
    orders: String(count),
    avg: count > 0 ? `¥${(sales / count).toFixed(1)}` : '¥0.0',
  }
})

const statsDaily = computed(() => statsData.value?.daily || [])
const statsRank = computed(() => statsData.value?.product_rank || [])

const productRows = computed(() =>
  products.value.map((p) => ({
    ...p,
    priceText: Number(p.price ?? 0).toFixed(2),
    stockWarn: p.low_stock,
    statusText: p.status === 1 ? '上架中' : '已下架',
  })),
)

const couponRows = computed(() =>
  coupons.value.map((c) => ({
    ...c,
    amountText: `满${Number(c.threshold_amount ?? 0).toFixed(0)}减${Number(c.reduce_amount ?? 0).toFixed(0)}`,
    stockText: c.remain_stock < 0 ? '不限量' : `${c.remain_stock} / ${c.total_stock}`,
    limitText: `每人 ${c.per_user_limit ?? 1} 张`,
    validText: `${formatDay(c.valid_from)} ~ ${formatDay(c.valid_to)}`,
    statusText: c.status === 1 ? '进行中' : '已停用',
  })),
)

const customerRows = computed(() =>
  customers.value.map((c) => ({
    ...c,
    spendText: `¥${Number(c.total_spend ?? 0).toFixed(2)}`,
    lastText: c.last_order_time ? formatTimeFull(c.last_order_time) : '—',
    msgText: `${c.message_count ?? 0} 条`,
    unreadCount: Number(c.unread_count ?? 0),
  })),
)

function formatDay(t) {
  if (!t) return '—'
  return String(t).replace('T', ' ').slice(0, 10)
}

const boards = computed(() => {
  const pick = (status) => boardOrders.value.filter((o) => o.status === status)
  const toChip = (o) => ({
    code: o.order_no ? String(o.order_no).slice(-6) : String(o.id).slice(-6),
    name: (o.items || []).map((i) => i.product_name).join('、') || '订单商品',
    spec: `¥${Number(o.pay_amount ?? 0).toFixed(2)}`,
    time: formatTime(o.created_time),
    tag: '自取',
    id: o.id,
    status: o.status,
  })
  const paid = pick('PAID').map(toChip)
  const delivering = pick('DELIVERING').map(toChip)
  const completed = pick('COMPLETED').map(toChip)
  return [
    { key: 'paid', title: '待制作', count: paid.length, tone: 'amber', items: paid },
    { key: 'delivering', title: '待取餐', count: delivering.length, tone: 'peach', items: delivering },
    { key: 'completed', title: '已完成', count: completed.length, tone: 'rose', items: completed },
  ]
})

const badge = computed(() => unread.value)
const isService = computed(() => activeMenu.value === 'service')
const isDashboard = computed(() => activeMenu.value === 'dashboard')
const isOrders = computed(() => activeMenu.value === 'orders')
const isRefunds = computed(() => activeMenu.value === 'refunds')
const isReviews = computed(() => activeMenu.value === 'reviews')
const isProducts = computed(() => activeMenu.value === 'products')
const isCoupons = computed(() => activeMenu.value === 'coupons')
const isCustomers = computed(() => activeMenu.value === 'customers')
const isStats = computed(() => activeMenu.value === 'stats')

const COMMENT_STATUS_TEXT = {
  0: '待审核',
  1: '已通过',
  2: '已驳回',
}

const EMOTION_TEXT = {
  low: '低落',
  tired: '有点累',
  anxious: '焦虑',
  happy: '开心',
  lonely: '想被陪',
  daily: '日常',
}

const commentRows = computed(() =>
  comments.value.map((c) => ({
    ...c,
    statusText: COMMENT_STATUS_TEXT[c.status] || '未知',
    emotionText: EMOTION_TEXT[c.emotion_tag] || c.emotion_tag || '',
    starText: '★'.repeat(c.star || 0) + '☆'.repeat(5 - (c.star || 0)),
    timeText: formatTimeFull(c.created_time),
    replyText: c.merchant_reply || '',
    isPending: c.status === 0,
    isApproved: c.status === 1,
    isTopOn: c.is_top === 1,
  })),
)

const STATUS_TEXT = {
  PENDING: '待支付',
  PAID: '待制作',
  DELIVERING: '待取餐',
  COMPLETED: '已完成',
  CANCELLED: '已取消',
}

const REFUND_STATUS_TEXT = {
  APPLYING: '待审核',
  APPROVED: '已通过',
  REJECTED: '已驳回',
  SUCCESS: '已退款',
}

const orderRows = computed(() =>
  orders.value.map((o) => ({
    ...o,
    statusText: STATUS_TEXT[o.status] || o.status,
    itemsText: (o.items || []).map((i) => i.product_name).join('、') || '—',
    amountText: Number(o.pay_amount ?? 0).toFixed(2),
    timeText: formatTimeFull(o.created_time),
  })),
)

const refundTableRows = computed(() =>
  refunds.value.map((r) => ({
    ...r,
    statusText: REFUND_STATUS_TEXT[r.status] || r.status,
    orderStatusText: STATUS_TEXT[r.order_status] || r.order_status || '',
    canApprove: r.status === 'APPLYING' && r.order_status !== 'COMPLETED',
    amountText: Number(r.refund_amount ?? 0).toFixed(2),
    timeText: formatTimeFull(r.created_time),
  })),
)

function formatTimeFull(t) {
  if (!t) return ''
  return String(t).replace('T', ' ').slice(0, 16)
}

function formatTime(t) {
  if (!t) return ''
  const s = String(t).replace('T', ' ')
  return s.length >= 16 ? s.slice(11, 16) : s
}

function refundRows() {
  return refunds.value
    .filter((r) => r.status === 'APPLYING')
    .map((r, i) => ({
      id: r.id,
      name: r.reason || '退款申请',
      no: r.order_no || r.refund_no,
      reason: r.refund_type === 'GOODS' ? '商品退款' : '其他退款',
      amount: Number(r.refund_amount ?? 0).toFixed(2),
      orderStatus: r.order_status,
      canApprove: r.order_status !== 'COMPLETED',
      img: i % 2 === 0 ? 'p1' : 'p2',
    }))
}

const refundCards = computed(() => refundRows())

async function loadComments() {
  if (!logged.value) return
  try {
    const query = {
      pageNum: 1,
      pageSize: 50,
      status: commentFilter.value.status === '' ? undefined : Number(commentFilter.value.status),
      star: commentFilter.value.star === '' ? undefined : Number(commentFilter.value.star),
      keyword: commentFilter.value.keyword || undefined,
    }
    const page = await listAdminComments(query)
    comments.value = page?.list || []
    commentTotal.value = page?.total || 0
    pendingComments.value = await countPendingComments()
  } catch (e) {
    ElMessage.error(e.message || '评价加载失败')
  }
}

async function auditCommentRow(row, approve) {
  try {
    if (!approve) {
      const res = await ElMessageBox.prompt('请填写驳回原因（选填）', '评价审核', {
        confirmButtonText: '确认驳回',
        cancelButtonText: '再想想',
        inputPlaceholder: '可留空',
      })
      if (!res) return
    } else {
      await ElMessageBox.confirm('确认通过这条评价？通过后将展示在顾客端', '评价审核', {
        confirmButtonText: '确认通过',
        cancelButtonText: '再想想',
      })
    }
    await auditAdminComment(row.id, approve)
    ElMessage.success(approve ? '已通过' : '已驳回')
    await loadComments()
  } catch (e) {
    if (e === 'cancel' || e === 'close') return
    if (e && e.message) ElMessage.error(e.message)
  }
}

async function replyCommentRow(row) {
  try {
    const res = await ElMessageBox.prompt(row.replyText ? '修改回复内容' : '回复顾客评价', '商家回复', {
      confirmButtonText: '发送回复',
      cancelButtonText: '取消',
      inputValue: row.replyText,
      inputType: 'textarea',
      inputPlaceholder: '写下你的回应，顾客可以看到…',
      inputValidator: (v) => (v && v.trim() ? true : '回复内容不能为空'),
    })
    const text = (res.value || '').trim()
    if (!text) return
    await replyAdminComment(row.id, text)
    ElMessage.success('回复已保存')
    await loadComments()
  } catch (e) {
    if (e === 'cancel' || e === 'close') return
    if (e && e.message) ElMessage.error(e.message)
  }
}

async function topCommentRow(row) {
  try {
    await topAdminComment(row.id, !row.isTopOn)
    ElMessage.success(row.isTopOn ? '已取消置顶' : '已置顶')
    await loadComments()
  } catch (e) {
    ElMessage.error(e.message || '操作失败')
  }
}

async function loadAll() {
  if (!logged.value) return
  loading.value = true
  try {
    const [dash, boardPage, orderPage, refundPage, convList, unreadCount, stats] = await Promise.all([
      getDashboard(),
      listAdminOrders({ pageNum: 1, pageSize: 50, date: boardDate.value === 'all' ? undefined : boardDate.value }),
      listAdminOrders({ pageNum: 1, pageSize: 50 }),
      listAdminRefunds({ pageNum: 1, pageSize: 20 }),
      listAdminConversations(),
      countUnreadMessages(),
      getAdminStats({ days: statsDays.value }),
    ])
    dashboard.value = dash
    boardOrders.value = boardPage?.list || []
    orders.value = orderPage?.list || []
    refunds.value = refundPage?.list || []
    conversations.value = convList || []
    statsData.value = stats
    unread.value = Number(unreadCount || 0)
  } catch (e) {
    if (e?.code === 40101 || e?.code === 40102) {
      doLogout()
      ElMessage.warning('登录已失效，请重新登录')
      return
    }
    ElMessage.error(e.message || '加载失败')
  } finally {
    loading.value = false
  }
}

async function reloadBoard() {
  if (!logged.value) return
  try {
    const page = await listAdminOrders({
      pageNum: 1,
      pageSize: 50,
      date: boardDate.value === 'all' ? undefined : boardDate.value,
    })
    boardOrders.value = page?.list || []
  } catch (e) {
    ElMessage.error(e.message || '订单加载失败')
  }
}

async function reloadStats() {
  if (!logged.value) return
  try {
    statsData.value = await getAdminStats({ days: statsDays.value })
  } catch (e) {
    ElMessage.error(e.message || '报表加载失败')
  }
}

async function loadProducts() {
  if (!logged.value) return
  productLoading.value = true
  try {
    const page = await listAdminProducts({
      keyword: productFilter.value.keyword || undefined,
      lowStock: productFilter.value.lowStock || undefined,
      pageNum: 1,
      pageSize: 50,
    })
    products.value = page?.list || []
    productTotal.value = page?.total || 0
  } catch (e) {
    ElMessage.error(e.message || '商品加载失败')
  } finally {
    productLoading.value = false
  }
}

async function loadCategories() {
  if (categoryOptions.value.length) return
  try {
    categoryOptions.value = await getCategories()
  } catch (e) {
    ElMessage.error(e.message || '分类加载失败')
  }
}

async function openCreateProduct() {
  await loadCategories()
  productEditingId.value = null
  productForm.value = {
    name: '',
    categoryId: categoryOptions.value[0]?.id ?? null,
    price: 18,
    stock: 100,
    image: '',
    description: '',
    healingDesc: '',
    emotionTags: [],
    status: 1,
  }
  productDialog.value = true
}

async function openEditProduct(row) {
  await loadCategories()
  productEditingId.value = row.id
  productForm.value = {
    name: row.name || '',
    categoryId: row.category_id ?? null,
    price: Number(row.price ?? 0),
    stock: Number(row.stock ?? 0),
    image: row.image || '',
    description: row.description || '',
    healingDesc: row.healing_desc || '',
    emotionTags: row.emotion_tags ? String(row.emotion_tags).split(',').filter(Boolean) : [],
    status: row.status === 1 ? 1 : 0,
  }
  productDialog.value = true
}

function clearImage() {
  productForm.value.image = ''
  uploadRef.value?.clearFiles()
}

async function onPickImage(uploadFile) {
  const file = uploadFile?.raw
  if (!file) return
  if (!file.type.startsWith('image/')) {
    ElMessage.warning('请选择图片文件')
    uploadRef.value?.clearFiles()
    return
  }
  if (file.size > 10 * 1024 * 1024) {
    ElMessage.warning('图片大小不能超过 10MB')
    uploadRef.value?.clearFiles()
    return
  }
  imageUploading.value = true
  try {
    const data = await uploadAdminProductImage(file)
    productForm.value.image = data?.url || ''
    ElMessage.success('图片已上传')
  } catch (err) {
    ElMessage.error(err?.message || '图片上传失败')
  } finally {
    imageUploading.value = false
    uploadRef.value?.clearFiles()
  }
}

async function submitProduct() {
  if (!productFormRef.value) return
  if (imageUploading.value) {
    ElMessage.warning('图片正在上传，请稍候再保存')
    return
  }
  try {
    await productFormRef.value.validate()
  } catch {
    return
  }
  productSaving.value = true
  try {
    const payload = {
      name: productForm.value.name.trim(),
      category_id: productForm.value.categoryId,
      price: Number(productForm.value.price),
      stock: Number(productForm.value.stock),
      image: productForm.value.image || '',
      description: productForm.value.description || '',
      healing_desc: productForm.value.healingDesc || '',
      emotion_tags: productForm.value.emotionTags,
      status: productForm.value.status,
    }
    if (productEditingId.value) {
      await updateAdminProduct(productEditingId.value, payload)
      ElMessage.success('商品已更新')
    } else {
      await createAdminProduct(payload)
      ElMessage.success('商品已新增')
    }
    productDialog.value = false
    await loadProducts()
    dashboard.value = await getDashboard()
  } catch (e) {
    if (e && e.message) ElMessage.error(e.message)
  } finally {
    productSaving.value = false
  }
}

async function toggleProduct(row) {
  const online = row.status !== 1
  try {
    await toggleAdminProductStatus(row.id, online)
    ElMessage.success(online ? '商品已上架' : '商品已下架')
    await loadProducts()
    dashboard.value = await getDashboard()
  } catch (e) {
    if (e && e.message) ElMessage.error(e.message)
  }
}

async function removeProduct(row) {
  if (Number(row.sold_count ?? 0) > 0) {
    ElMessage.warning('已售商品不可删除，请改用下架')
    return
  }
  try {
    await ElMessageBox.confirm(`确认删除「${row.name}」？删除后不可恢复。`, '删除商品', {
      confirmButtonText: '删除',
      cancelButtonText: '取消',
      type: 'warning',
    })
    await deleteAdminProduct(row.id)
    ElMessage.success('商品已删除')
    await loadProducts()
    dashboard.value = await getDashboard()
  } catch (e) {
    if (e === 'cancel' || e === 'close') return
    if (e && e.message) ElMessage.error(e.message)
  }
}


async function editStock(row) {
  try {
    const res = await ElMessageBox.prompt(`${row.name} 的库存`, '调整库存', {
      confirmButtonText: '保存',
      cancelButtonText: '取消',
      inputValue: String(row.stock ?? 0),
      inputPattern: /^\d+$/,
      inputErrorMessage: '请输入非负整数',
    })
    const stock = Number(res.value)
    await updateProductStock(row.id, stock)
    ElMessage.success('库存已更新')
    await loadProducts()
    dashboard.value = await getDashboard()
  } catch (e) {
    if (e === 'cancel' || e === 'close') return
    if (e && e.message) ElMessage.error(e.message)
  }
}

async function loadCoupons() {
  if (!logged.value) return
  try {
    const page = await listAdminCoupons({ pageNum: 1, pageSize: 50 })
    coupons.value = page?.list || []
    couponTotal.value = page?.total || 0
  } catch (e) {
    ElMessage.error(e.message || '优惠券加载失败')
  }
}

const couponRules = {
  name: [
    { required: true, message: '请填写优惠券名称', trigger: 'blur' },
    { max: 50, message: '名称不能超过 50 个字符', trigger: 'blur' },
  ],
  reduceAmount: [{ required: true, message: '请填写减免金额', trigger: 'blur' }],
  validRange: [{ required: true, message: '请选择有效期', trigger: 'change' }],
}

function openCreateCoupon() {
  couponEditingId.value = null
  const now = new Date()
  const end = new Date(now.getTime() + 30 * 24 * 60 * 60 * 1000)
  couponForm.value = {
    name: '',
    thresholdAmount: 0,
    reduceAmount: 5,
    totalStock: 0,
    perUserLimit: 1,
    validRange: [now, end],
    status: 1,
  }
  couponDialog.value = true
}

function openEditCoupon(row) {
  couponEditingId.value = row.id
  couponForm.value = {
    name: row.name,
    thresholdAmount: Number(row.threshold_amount ?? 0),
    reduceAmount: Number(row.reduce_amount ?? 0),
    totalStock: Number(row.total_stock ?? 0),
    perUserLimit: Number(row.per_user_limit ?? 1),
    validRange: [
      row.valid_from ? new Date(String(row.valid_from).replace(' ', 'T')) : new Date(),
      row.valid_to ? new Date(String(row.valid_to).replace(' ', 'T')) : new Date(),
    ],
    status: row.status ?? 1,
  }
  couponDialog.value = true
}

function toBackendDateTime(date) {
  const d = new Date(date)
  const t = d.getTime() - d.getTimezoneOffset() * 60000
  return new Date(t).toISOString().slice(0, 19).replace('T', ' ')
}

async function submitCoupon() {
  if (!couponFormRef.value) return
  const valid = await couponFormRef.value.validate().catch(() => false)
  if (!valid) return
  const range = couponForm.value.validRange || []
  const payload = {
    name: couponForm.value.name.trim(),
    threshold_amount: Number(couponForm.value.thresholdAmount || 0),
    reduce_amount: Number(couponForm.value.reduceAmount || 0),
    total_stock: Number(couponForm.value.totalStock || 0),
    per_user_limit: Number(couponForm.value.perUserLimit || 1),
    valid_from: toBackendDateTime(range[0]),
    valid_to: toBackendDateTime(range[1]),
    status: couponForm.value.status,
  }
  couponSaving.value = true
  try {
    if (couponEditingId.value) {
      await updateAdminCoupon(couponEditingId.value, payload)
      ElMessage.success('优惠券已更新')
    } else {
      await createAdminCoupon(payload)
      ElMessage.success('优惠券已创建')
    }
    couponDialog.value = false
    await loadCoupons()
  } catch (e) {
    ElMessage.error(e.message || '保存失败')
  } finally {
    couponSaving.value = false
  }
}

async function toggleCoupon(row) {
  const online = row.status !== 1
  try {
    await toggleAdminCouponStatus(row.id, online)
    ElMessage.success(online ? '优惠券已上架' : '优惠券已下架')
    await loadCoupons()
  } catch (e) {
    ElMessage.error(e.message || '操作失败')
  }
}
async function removeCoupon(row) {
  try {
    await ElMessageBox.confirm(`确定删除优惠券「${row.name}」吗？删除后不可恢复。`, '删除确认', { type: 'warning', confirmButtonText: '删除', cancelButtonText: '取消' })
  } catch {
    return
  }
  try {
    await deleteAdminCoupon(row.id)
    ElMessage.success('优惠券已删除')
    await loadCoupons()
  } catch (e) {
    ElMessage.error(e.message || '删除失败')
  }
}
async function loadCustomers() {
  if (!logged.value) return
  try {
    const page = await listAdminCustomers({ pageNum: 1, pageSize: 50 })
    customers.value = page?.list || []
    customerTotal.value = page?.total || 0
  } catch (e) {
    ElMessage.error(e.message || '顾客加载失败')
  }
}

function onBoardDate(v) {
  boardDate.value = v
  reloadBoard()
}

function onRangeChange(v) {
  statsDays.value = v
  reloadStats()
}

function navigate(key) {
  activeMenu.value = key
}

async function doLogin() {
  if (logging.value) return
  if (loginFormRef.value) {
    try {
      await loginFormRef.value.validate()
    } catch {
      return
    }
  }
  logging.value = true
  try {
    const data = await adminLogin(loginForm.value)
    setAdminToken(data.access_token)
    const user = {
      userId: data.user_id,
      shopId: data.shop_id,
      username: data.username,
      realName: data.real_name,
      role: data.role,
    }
    setAdminUser(user)
    adminUser.value = user
    logged.value = true
    await loadAll()
    ElMessage.success('登录成功')
  } catch (e) {
    ElMessage.error(e.message || '登录失败')
  } finally {
    logging.value = false
  }
}

function doLogout() {
  clearAdminSession()
  adminUser.value = null
  logged.value = false
  orders.value = []
  refunds.value = []
  messages.value = []
  dashboard.value = null
}

async function openCustomerChat(row) {
  const userId = row?.user_id ?? row?.userId
  if (!userId) return
  activeChatUser.value = {
    userId,
    nickname: row.nickname || '顾客',
    avatar: row.avatar || '',
    phoneMask: row.phone_mask ?? row.phoneMask ?? '',
  }
  await loadCustomerMessages(userId)
}

async function loadCustomerMessages(userId) {
  try {
    await markAdminUserMessagesRead(userId)
    const list = await listAdminUserMessages(userId)
    messages.value = (list || []).map((m) => ({
      id: m.id,
      from: m.role === 'user' ? 'user' : 'admin',
      text: m.content,
      time: formatTime(m.created_time),
      handled: m.handled === 1,
      userId: m.user_id,
    }))
    unread.value = 0
    await loadCustomers()
    try {
      conversations.value = (await listAdminConversations()) || []
    } catch {
      /* 会话列表刷新失败不影响当前会话 */
    }
  } catch (e) {
    ElMessage.error(e.message || '消息加载失败')
  }
}

async function sendReply(text) {
  const t = (text ?? '').trim()
  if (!t) return
  if (!activeChatUser.value) {
    ElMessage.warning('请先选择要回复的顾客')
    return
  }
  chatSending.value = true
  try {
    await replyAdminMessage(activeChatUser.value.userId, t)
    ElMessage.success('回复已发送给顾客')
    await loadCustomerMessages(activeChatUser.value.userId)
  } catch (e) {
    ElMessage.error(e.message || '发送失败')
  } finally {
    chatSending.value = false
  }
}

async function closeCustomerChat() {
  activeChatUser.value = null
  messages.value = []
}

async function clearConversation() {
  if (!activeChatUser.value) return
  try {
    await markAdminUserMessagesRead(activeChatUser.value.userId)
    messages.value = messages.value.map((m) => ({ ...m, handled: true }))
    unread.value = 0
    await loadCustomers()
    ElMessage.success('该顾客的消息已标记为已处理')
  } catch (e) {
    ElMessage.error(e.message || '操作失败')
  }
}

async function openService() {
  activeMenu.value = 'service'
}

watch(activeMenu, async (v) => {
  if (v === 'reviews') {
    await loadComments()
    return
  }
  if (v === 'products') {
    await loadProducts()
    return
  }
  if (v === 'coupons') {
    await loadCoupons()
    return
  }
  if (v === 'customers') {
    await loadCustomers()
    return
  }
  if (v === 'stats') {
    await reloadStats()
    return
  }
})

async function auditRefundRow(row, pass) {
  try {
    let reason = ''
    const amount = row.amount ?? row.amountText ?? '0.00'
    if (!pass) {
      const res = await ElMessageBox.prompt('请填写驳回原因', '退款审核', {
        confirmButtonText: '确认驳回',
        cancelButtonText: '再想想',
        inputPlaceholder: '请输入驳回原因',
      })
      reason = (res.value || '').trim()
      if (!reason) {
        ElMessage.warning('请填写驳回原因')
        return
      }
    } else {
      if (row.canApprove === false) {
        ElMessage.warning('订单已制作完成，不可退款，只能驳回')
        return
      }
      await ElMessageBox.confirm(`确认通过？将自动退款 ¥${amount}`, '退款审核', {
        confirmButtonText: '确认',
        cancelButtonText: '再想想',
      })
    }
    await auditRefund(row.id, pass, reason)
    ElMessage.success(pass ? '已通过并完成退款' : '已驳回')
    await loadAll()
  } catch (e) {
    if (e === 'cancel' || e === 'close') return
    if (e && e.message) ElMessage.error(e.message)
  }
}

async function advance(item, fromKey) {
  try {
    if (fromKey === 'paid') {
      await shipOrder(item.id)
      ElMessage.success('已开始制作')
    } else if (fromKey === 'delivering') {
      await completeOrder(item.id)
      ElMessage.success('已标记完成')
    } else {
      return
    }
    await loadAll()
  } catch (e) {
    ElMessage.error(e.message || '操作失败')
  }
}

onMounted(async () => {
  const verified = await verifyAdminSession()
  booting.value = false
  if (!verified) {
    logged.value = false
    adminUser.value = null
    return
  }
  adminUser.value = verified
  logged.value = true
  await loadAll()
})

function onProfileUpdated(profile) {
  if (!profile) return
  adminUser.value = { ...adminUser.value, ...profile }
}
</script>

<template>
  <div v-if="booting" class="adm adm-boot">
    <span>正在验证身份…</span>
  </div>

  <div v-else-if="!logged" class="adm adm-login">
    <div class="login-box">
      <p class="login-title">蜜语甜间·商家后台</p>
      <p class="login-sub">甜 在 每 一 刻</p>
      <el-form ref="loginFormRef" :model="loginForm" :rules="loginRules" @submit.prevent="doLogin">
        <el-form-item prop="username">
          <el-input
            v-model="loginForm.username"
            placeholder="登录账号"
            size="large"
            :prefix-icon="User"
            clearable
          />
        </el-form-item>
        <el-form-item prop="password">
          <el-input
            v-model="loginForm.password"
            type="password"
            placeholder="登录密码"
            size="large"
            :prefix-icon="Lock"
            show-password
            @keyup.enter="doLogin"
          />
        </el-form-item>
        <el-button
          class="login-btn"
          type="primary"
          size="large"
          :loading="logging"
          @click="doLogin"
        >{{ logging ? '登录中…' : '登录' }}</el-button>
      </el-form>
      <p class="login-tip">仅限蜜语甜间授权商家账号登录</p>
    </div>
  </div>

  <div v-else class="adm">
    <AdminSidebar v-model:active-menu="activeMenu" :unread="unread" :role="adminUser?.role || 'OWNER'" />

    <main class="adm-main">
      <AdminTopbar
        :badge="badge"
        :admin-user="adminUser"
        @open-service="activeMenu = 'service'"
        @logout="doLogout"
        @profile-updated="onProfileUpdated"
      />

      <section v-if="isService" class="adm-body">
        <section class="adm-panel">
          <div class="panel-head">
            <span class="panel-title">顾客会话</span>
            <span class="panel-count">共 {{ conversations.length }} 位顾客 · {{ unread }} 条未读</span>
          </div>
          <div v-if="!conversations.length" class="conv-empty">暂无顾客消息</div>
          <div v-else class="conv-list">
            <div
              v-for="c in conversations"
              :key="c.user_id"
              class="conv-item"
              @click="openCustomerChat({ userId: c.user_id, nickname: c.nickname, avatar: c.avatar, phoneMask: c.phoneMask })"
            >
              <el-avatar :size="40" :src="c.avatar || ''">{{ (c.nickname || '顾')[0] }}</el-avatar>
              <div class="conv-main">
                <div class="conv-line1">
                  <span class="conv-name">{{ c.nickname || '顾客' }}</span>
                  <span class="conv-time">{{ formatTime(c.last_time) }}</span>
                </div>
                <div class="conv-line2">
                  <span class="conv-preview">{{ c.last_role === 'user' ? '' : '我：' }}{{ c.last_content || '' }}</span>
                  <el-badge v-if="c.unread_count" :value="c.unread_count" class="conv-badge" />
                </div>
              </div>
            </div>
          </div>
        </section>
      </section>

      <section v-else-if="isOrders" class="adm-body">
        <section class="adm-panel">
          <div class="panel-head">
            <span class="panel-title">订单管理</span>
            <span class="panel-count">共 {{ orderRows.length }} 单</span>
          </div>
          <el-table :data="orderRows" v-loading="loading" stripe style="width: 100%">
            <el-table-column prop="order_no" label="订单号" min-width="180" />
            <el-table-column prop="itemsText" label="商品" min-width="200" show-overflow-tooltip />
            <el-table-column prop="amountText" label="金额" width="110">
              <template #default="{ row }">¥{{ row.amountText }}</template>
            </el-table-column>
            <el-table-column prop="statusText" label="状态" width="100" />
            <el-table-column prop="timeText" label="下单时间" width="160" />
            <el-table-column label="操作" width="140" fixed="right">
              <template #default="{ row }">
                <el-button
                  v-if="row.status === 'PAID'"
                  size="small"
                  type="primary"
                  @click="advance(row, 'paid')"
                >开始制作</el-button>
                <el-button
                  v-else-if="row.status === 'DELIVERING'"
                  size="small"
                  type="primary"
                  @click="advance(row, 'delivering')"
                >完成出餐</el-button>
                <span v-else class="panel-dim">—</span>
              </template>
            </el-table-column>
          </el-table>
        </section>
      </section>

      <section v-else-if="isRefunds" class="adm-body">
        <section class="adm-panel">
          <div class="panel-head">
            <span class="panel-title">退款审核</span>
            <span class="panel-count">共 {{ refundTableRows.length }} 条</span>
          </div>
          <el-table :data="refundTableRows" v-loading="loading" stripe style="width: 100%">
            <el-table-column prop="order_no" label="订单号" min-width="180" />
            <el-table-column prop="reason" label="退款原因" min-width="160" show-overflow-tooltip />
            <el-table-column prop="amountText" label="退款金额" width="110">
              <template #default="{ row }">¥{{ row.amountText }}</template>
            </el-table-column>
            <el-table-column prop="statusText" label="退款状态" width="100" />
            <el-table-column prop="orderStatusText" label="订单状态" width="100" />
            <el-table-column prop="timeText" label="申请时间" width="160" />
            <el-table-column label="操作" width="190" fixed="right">
              <template #default="{ row }">
                <template v-if="row.status === 'APPLYING'">
                  <el-button size="small" @click="auditRefundRow(row, false)">驳回</el-button>
                  <el-button
                    size="small"
                    type="primary"
                    :disabled="!row.canApprove"
                    :title="row.canApprove ? '' : '订单已制作完成，不可退款'"
                    @click="auditRefundRow(row, true)"
                  >通过</el-button>
                </template>
                <span v-else class="panel-dim">已处理</span>
              </template>
            </el-table-column>
          </el-table>
        </section>
      </section>

      <section v-else-if="isReviews" class="adm-body">
        <section class="adm-panel">
          <div class="panel-head">
            <span class="panel-title">顾客评价</span>
            <span class="panel-count">共 {{ commentTotal }} 条 · 待审 {{ pendingComments }} 条</span>
          </div>

          <div class="review-filters">
            <el-select v-model="commentFilter.status" placeholder="全部状态" clearable size="small" style="width: 130px" @change="loadComments">
              <el-option label="待审核" value="0" />
              <el-option label="已通过" value="1" />
              <el-option label="已驳回" value="2" />
            </el-select>
            <el-select v-model="commentFilter.star" placeholder="全部星级" clearable size="small" style="width: 130px" @change="loadComments">
              <el-option v-for="s in 5" :key="s" :label="`${s} 星`" :value="String(s)" />
            </el-select>
            <el-input
              v-model="commentFilter.keyword"
              placeholder="搜索评价内容或顾客昵称"
              clearable
              size="small"
              style="width: 260px"
              @keyup.enter="loadComments"
              @clear="loadComments"
            />
            <el-button size="small" type="primary" @click="loadComments">查询</el-button>
          </div>

          <div v-if="commentRows.length" class="review-list">
            <div v-for="c in commentRows" :key="c.id" class="review-item">
              <div class="review-cover" :style="{ backgroundImage: `url(${c.product_image})` }"></div>
              <div class="review-main">
                <div class="review-top">
                  <span class="review-stars">{{ c.starText }}</span>
                  <span v-if="c.emotionText" class="review-emotion">{{ c.emotionText }}</span>
                  <span class="review-status" :class="`st-${c.status}`">{{ c.statusText }}</span>
                  <span v-if="c.isTopOn" class="review-top-flag">置顶</span>
                </div>
                <div class="review-content">{{ c.content || '（顾客未填写文字）' }}</div>
                <div class="review-meta">
                  <span>{{ c.nickname || c.user_mask }}</span>
                  <span>{{ c.product_name }}</span>
                  <span>{{ c.timeText }}</span>
                </div>
                <div v-if="c.replyText" class="review-reply">
                  <span class="reply-tag">商家回复</span>
                  <span>{{ c.replyText }}</span>
                </div>
              </div>
              <div class="review-ops">
                <el-button v-if="c.isPending" size="small" type="primary" @click="auditCommentRow(c, true)">通过</el-button>
                <el-button v-if="c.isPending" size="small" @click="auditCommentRow(c, false)">驳回</el-button>
                <el-button v-if="c.isApproved" size="small" @click="replyCommentRow(c)">
                  {{ c.replyText ? '改回复' : '回复' }}
                </el-button>
                <el-button v-if="c.isApproved" size="small" @click="topCommentRow(c)">
                  {{ c.isTopOn ? '取消置顶' : '置顶' }}
                </el-button>
              </div>
            </div>
          </div>
          <div v-else class="panel-dim" style="padding: 40px 0; text-align: center">暂无评价记录</div>
        </section>
      </section>

      <section v-else-if="isProducts" class="adm-body">
        <section class="adm-panel">
          <div class="panel-head">
            <span class="panel-title">商品管理</span>
            <div class="panel-ops">
              <span class="panel-count">共 {{ productTotal }} 款</span>
              <el-button size="small" type="primary" @click="openCreateProduct">新增商品</el-button>
            </div>
          </div>
          <div class="review-filters">
            <el-input
              v-model="productFilter.keyword"
              placeholder="搜索商品名称"
              clearable
              size="small"
              style="width: 220px"
              @keyup.enter="loadProducts"
              @clear="loadProducts"
            />
            <el-checkbox v-model="productFilter.lowStock" size="small" @change="loadProducts">仅看低库存</el-checkbox>
            <el-button size="small" type="primary" @click="loadProducts">查询</el-button>
          </div>

          <el-table :data="productRows" v-loading="productLoading" stripe style="width: 100%">
            <el-table-column label="商品" min-width="220">
              <template #default="{ row }">
                <div class="prod-cell">
                  <el-image class="prod-cover" :src="row.image" fit="cover" lazy>
                    <template #error>
                      <div class="prod-cover-empty">无图</div>
                    </template>
                  </el-image>
                  <div>
                    <div class="prod-name">{{ row.name }}</div>
                    <div class="panel-dim">{{ row.statusText }}</div>
                  </div>
                </div>
              </template>
            </el-table-column>
            <el-table-column prop="priceText" label="单价" width="100">
              <template #default="{ row }">¥{{ row.priceText }}</template>
            </el-table-column>
            <el-table-column label="库存" width="120">
              <template #default="{ row }">
                <span :class="{ 'stock-warn': row.stockWarn }">{{ row.stock }}</span>
              </template>
            </el-table-column>
            <el-table-column prop="sold_count" label="已售" width="90" />
            <el-table-column label="评分" width="90">
              <template #default="{ row }">{{ Number(row.score_avg ?? 0).toFixed(1) }}</template>
            </el-table-column>
            <el-table-column label="操作" width="300" fixed="right">
              <template #default="{ row }">
                <el-button size="small" @click="openEditProduct(row)">编辑</el-button>
                <el-button size="small" type="primary" plain @click="editStock(row)">库存</el-button>
                <el-button size="small" :type="row.status === 1 ? 'warning' : 'success'" @click="toggleProduct(row)">
                  {{ row.status === 1 ? '下架' : '上架' }}
                </el-button>
                <el-button
                  size="small"
                  type="danger"
                  plain
                  :disabled="Number(row.sold_count ?? 0) > 0"
                  :title="Number(row.sold_count ?? 0) > 0 ? '已售商品不可删除，请改用下架' : ''"
                  @click="removeProduct(row)"
                >删除</el-button>
              </template>
            </el-table-column>
          </el-table>
        </section>

        <el-dialog
          v-model="productDialog"
          :title="productEditingId ? '编辑商品' : '新增商品'"
          width="560px"
          append-to-body
        >
          <el-form ref="productFormRef" :model="productForm" :rules="productRules" label-width="90px">
            <el-form-item label="商品名称" prop="name">
              <el-input v-model="productForm.name" maxlength="100" show-word-limit placeholder="如：满杯百香果" />
            </el-form-item>
            <el-form-item label="所属分类" prop="categoryId">
              <el-select v-model="productForm.categoryId" placeholder="请选择分类" style="width: 100%">
                <el-option v-for="c in categoryOptions" :key="c.id" :label="c.name" :value="c.id" />
              </el-select>
            </el-form-item>
            <el-form-item label="售价" prop="price">
              <el-input-number v-model="productForm.price" :min="0.01" :precision="2" :step="1" controls-position="right" />
              <span class="panel-dim form-tip">元</span>
            </el-form-item>
            <el-form-item label="库存" prop="stock">
              <el-input-number v-model="productForm.stock" :min="0" :step="10" controls-position="right" />
              <span class="panel-dim form-tip">杯</span>
            </el-form-item>
            <el-form-item label="商品主图">
              <div class="img-field">
                <el-upload
                  ref="uploadRef"
                  class="img-uploader"
                  :show-file-list="false"
                  :auto-upload="false"
                  :disabled="imageUploading"
                  accept="image/*"
                  :on-change="onPickImage"
                >
                  <div v-if="productForm.image" class="img-preview">
                    <el-image class="img-preview-img" :src="productForm.image" fit="cover">
                      <template #error>
                        <div class="img-broken">图片失效</div>
                      </template>
                    </el-image>
                    <span class="img-mask">{{ imageUploading ? '上传中…' : '点击更换' }}</span>
                  </div>
                  <div v-else class="img-upload" :class="{ busy: imageUploading }">
                    <el-icon class="img-plus"><Plus /></el-icon>
                    <span class="img-hint">{{ imageUploading ? '上传中…' : '点击上传' }}</span>
                  </div>
                </el-upload>
                <div class="img-side">
                  <span class="panel-dim">支持 jpg/png/gif/webp，≤10MB</span>
                  <el-button v-if="productForm.image" link type="danger" size="small" @click="clearImage">移除图片</el-button>
                </div>
              </div>
            </el-form-item>
            <el-form-item label="治愈文案">
              <el-input v-model="productForm.healingDesc" maxlength="200" show-word-limit placeholder="如：阳光正好，值得被温柔对待" />
            </el-form-item>
            <el-form-item label="商品描述">
              <el-input v-model="productForm.description" type="textarea" :rows="2" maxlength="500" show-word-limit />
            </el-form-item>
            <el-form-item label="心情标签">
              <el-checkbox-group v-model="productForm.emotionTags">
                <el-checkbox v-for="t in emotionOptions" :key="t.value" :value="t.value" :label="t.value">{{ t.label }}</el-checkbox>
              </el-checkbox-group>
            </el-form-item>
            <el-form-item label="状态">
              <el-switch v-model="productForm.status" :active-value="1" :inactive-value="0" active-text="上架" inactive-text="下架" />
            </el-form-item>
          </el-form>
          <template #footer>
            <el-button @click="productDialog = false">取消</el-button>
            <el-button type="primary" :loading="productSaving" @click="submitProduct">保存</el-button>
          </template>
        </el-dialog>
      </section>

      <section v-else-if="isCoupons" class="adm-body">
        <section class="adm-panel">
          <div class="panel-head">
            <span class="panel-title">优惠券</span>
            <div class="panel-ops">
              <span class="panel-count">共 {{ couponTotal }} 张</span>
              <el-button size="small" type="primary" @click="openCreateCoupon">新建优惠券</el-button>
            </div>
          </div>
          <el-table :data="couponRows" stripe style="width: 100%">
            <el-table-column prop="name" label="优惠券" min-width="180" />
            <el-table-column prop="amountText" label="优惠内容" width="150" />
            <el-table-column prop="stockText" label="已领/总量" width="130" />
            <el-table-column prop="limitText" label="每人限领" width="110" />
            <el-table-column prop="validText" label="有效期" min-width="200" />
            <el-table-column label="状态" width="100">
              <template #default="{ row }">
                <el-tag :type="row.status === 1 ? 'success' : 'info'" size="small">{{ row.statusText }}</el-tag>
              </template>
            </el-table-column>
            <el-table-column label="操作" width="240" fixed="right">
              <template #default="{ row }">
                <el-button size="small" @click="openEditCoupon(row)">编辑</el-button>
                <el-button size="small" type="primary" @click="toggleCoupon(row)">
                  {{ row.status === 1 ? '下架' : '上架' }}
                </el-button>
                <el-button size="small" type="danger" @click="removeCoupon(row)">删除</el-button>
              </template>
            </el-table-column>
          </el-table>
        </section>

        <el-dialog
          v-model="couponDialog"
          :title="couponEditingId ? '编辑优惠券' : '新建优惠券'"
          width="520px"
          append-to-body
        >
          <el-form ref="couponFormRef" :model="couponForm" :rules="couponRules" label-width="100px">
            <el-form-item label="券名称" prop="name">
              <el-input v-model="couponForm.name" maxlength="50" show-word-limit placeholder="如：满30减10" />
            </el-form-item>
            <el-form-item label="使用门槛">
              <el-input-number v-model="couponForm.thresholdAmount" :min="0" :precision="2" :step="10" controls-position="right" />
              <span class="panel-dim form-tip">元，0 表示无门槛</span>
            </el-form-item>
            <el-form-item label="减免金额" prop="reduceAmount">
              <el-input-number v-model="couponForm.reduceAmount" :min="0.01" :precision="2" :step="1" controls-position="right" />
              <span class="panel-dim form-tip">元</span>
            </el-form-item>
            <el-form-item label="发放总量">
              <el-input-number v-model="couponForm.totalStock" :min="0" :step="50" controls-position="right" />
              <span class="panel-dim form-tip">张，0 表示不限量</span>
            </el-form-item>
            <el-form-item label="每人限领">
              <el-input-number v-model="couponForm.perUserLimit" :min="1" :max="99" controls-position="right" />
              <span class="panel-dim form-tip">张</span>
            </el-form-item>
            <el-form-item label="有效期" prop="validRange">
              <el-date-picker
                v-model="couponForm.validRange"
                type="datetimerange"
                range-separator="至"
                start-placeholder="生效时间"
                end-placeholder="失效时间"
              />
            </el-form-item>
            <el-form-item label="状态">
              <el-switch v-model="couponForm.status" :active-value="1" :inactive-value="0" active-text="上架" inactive-text="下架" />
            </el-form-item>
          </el-form>
          <template #footer>
            <el-button @click="couponDialog = false">取消</el-button>
            <el-button type="primary" :loading="couponSaving" @click="submitCoupon">保存</el-button>
          </template>
        </el-dialog>
      </section>

      <section v-else-if="isCustomers" class="adm-body">
        <section class="adm-panel">
          <div class="panel-head">
            <span class="panel-title">顾客档案</span>
            <span class="panel-count">共 {{ customerTotal }} 位 · 点击行查看该顾客消息</span>
          </div>
          <el-table :data="customerRows" stripe style="width: 100%" @row-click="openCustomerChat">
            <el-table-column label="顾客" min-width="200">
              <template #default="{ row }">
                <div class="prod-cell">
                  <div class="cust-avatar" :style="row.avatar ? { backgroundImage: `url(${row.avatar})` } : {}">
                    <span v-if="!row.avatar">{{ (row.nickname || '客')[0] }}</span>
                  </div>
                  <div>
                    <div class="prod-name">{{ row.nickname }}</div>
                    <div class="panel-dim">{{ row.phone_mask || '—' }}</div>
                  </div>
                </div>
              </template>
            </el-table-column>
            <el-table-column prop="order_count" label="订单数" width="100" />
            <el-table-column prop="spendText" label="累计消费" width="130" />
            <el-table-column prop="lastText" label="最近下单" width="160" />
            <el-table-column label="顾客消息" width="150">
              <template #default="{ row }">
                <span class="cust-msg">
                  {{ row.msgText }}
                  <el-badge v-if="row.unreadCount" :value="row.unreadCount" class="cust-msg-badge" />
                </span>
              </template>
            </el-table-column>
            <el-table-column label="操作" width="120" fixed="right">
              <template #default="{ row }">
                <el-button size="small" type="primary" plain @click.stop="openCustomerChat(row)">查看消息</el-button>
              </template>
            </el-table-column>
          </el-table>
        </section>
      </section>

      <section v-else-if="isStats" class="adm-body">
        <section class="adm-panel">
          <div class="panel-head">
            <span class="panel-title">数据报表</span>
            <span class="panel-count">近 {{ statsDays }} 天</span>
          </div>

          <div class="stats-kpis">
            <div class="stats-kpi">
              <div class="ts-label">总营业额</div>
              <div class="ts-value">¥{{ Number(statsData?.total_revenue ?? 0).toFixed(2) }}</div>
            </div>
            <div class="stats-kpi">
              <div class="ts-label">订单总数</div>
              <div class="ts-value">{{ statsData?.total_order_count ?? 0 }}</div>
            </div>
            <div class="stats-kpi">
              <div class="ts-label">客单价</div>
              <div class="ts-value">¥{{ Number(statsData?.avg_order_amount ?? 0).toFixed(1) }}</div>
            </div>
          </div>

          <AdminTrendCard
            :trend="trend"
            :daily="statsDaily"
            :range="statsDays"
            @range-change="onRangeChange"
          />

          <div class="rank-block">
            <div class="panel-head" style="margin-bottom: 10px">
              <span class="panel-title" style="font-size: 14px">热销商品 TOP</span>
            </div>
            <div v-if="statsRank.length" class="rank-list">
              <div v-for="(r, i) in statsRank" :key="r.name" class="rank-item">
                <span class="rank-no" :class="`top-${i + 1}`">{{ i + 1 }}</span>
                <span class="rank-name">{{ r.name }}</span>
                <span class="rank-qty">{{ r.quantity }} 份</span>
                <span class="rank-amt">¥{{ Number(r.amount ?? 0).toFixed(2) }}</span>
              </div>
            </div>
            <div v-else class="panel-dim" style="padding: 24px 0; text-align: center">暂无销售数据</div>
          </div>
        </section>
      </section>

      <section v-else class="adm-body">
        <AdminKpiRow :kpis="kpis" @navigate="navigate" />

        <div class="main-grid">
          <AdminBoardCard
            :boards="boards"
            :model-value="boardDate"
            @update:model-value="onBoardDate"
            @advance="advance"
          />
          <AdminRefundCard
            :refunds="refundCards"
            :unread="unread"
            @audit="auditRefundRow"
            @open-service="activeMenu = 'service'"
          />
        </div>

        <AdminTrendCard
          :trend="trend"
          :daily="statsDaily"
          :range="statsDays"
          @range-change="onRangeChange"
        />
      </section>

      <div class="adm-foot">
        <span>{{ adminUser?.realName || adminUser?.username }} · {{ adminUser?.role }}</span>
        <span class="adm-logout" @click="doLogout">退出登录</span>
      </div>
    </main>

    <AdminChatDrawer
      :user="activeChatUser"
      :messages="messages"
      :sending="chatSending"
      @close="closeCustomerChat"
      @send="sendReply"
      @clear="clearConversation"
    />
  </div>
</template>

<style src="../styles/views/AdminMerchant.css"></style>