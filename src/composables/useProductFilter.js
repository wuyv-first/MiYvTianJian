import { computed, onMounted, ref } from 'vue'
import { getCategories, getProducts } from '@/api/products'
import {
  MAX_CARDS,
  fallbackCategories,
  fallbackProducts,
  filterByCategory,
  layoutProducts,
  toCardProduct,
} from '@/data/products'

export function useProductFilter() {
  const categories = ref([...fallbackCategories])
  const activeCategoryId = ref(0)
  const sourceProducts = ref([...fallbackProducts])
  const usingFallback = ref(true)
  const loading = ref(false)
  const failed = ref(false)

  const filters = computed(() => {
    const all = { id: 0, label: '全部', active: activeCategoryId.value === 0 }
    const rest = categories.value.map((c) => ({
      id: c.id,
      label: c.name,
      active: activeCategoryId.value === c.id,
    }))
    return [all, ...rest]
  })

  const products = computed(() => {
    const list = usingFallback.value
      ? filterByCategory(sourceProducts.value, activeCategoryId.value)
      : sourceProducts.value.filter((p) => {
          if (!activeCategoryId.value) return true
          const cid = p.category_id ?? p.categoryId
          return String(cid) === String(activeCategoryId.value)
        })
    return layoutProducts(list.slice(0, MAX_CARDS).map(toCardProduct))
  })

  async function loadCategories() {
    try {
      const list = await getCategories()
      if (Array.isArray(list) && list.length) {
        categories.value = list
          .filter((c) => c && typeof c.id !== 'undefined')
          .sort((a, b) => (a.sort_no ?? a.sort ?? 0) - (b.sort_no ?? b.sort ?? 0))
      }
    } catch {
      categories.value = [...fallbackCategories]
    }
  }

  async function loadProducts(categoryId = activeCategoryId.value) {
    loading.value = true
    failed.value = false
    try {
      const data = await getProducts({ pageNum: 1, pageSize: 50 })
      sourceProducts.value = Array.isArray(data?.list) ? data.list : []
      usingFallback.value = false
    } catch {
      failed.value = true
      sourceProducts.value = [...fallbackProducts]
      usingFallback.value = true
    } finally {
      loading.value = false
    }
  }

  async function pickFilter(id) {
    if (activeCategoryId.value === id) return
    activeCategoryId.value = id
    await loadProducts(id)
  }

  onMounted(async () => {
    await loadCategories()
    await loadProducts(0)
  })

  return { activeCategoryId, filters, products, loading, failed, pickFilter, loadProducts }
}