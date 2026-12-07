import { computed, ref } from 'vue'

const KEY = 'miyu-app-cart'

function readStore() {
  try {
    const raw = localStorage.getItem(KEY)
    const list = raw ? JSON.parse(raw) : []
    return Array.isArray(list) ? list : []
  } catch {
    return []
  }
}

const items = ref(readStore())

function persist() {
  localStorage.setItem(KEY, JSON.stringify(items.value))
}

export function useCart() {
  const count = computed(() => items.value.reduce((sum, it) => sum + it.qty, 0))

  const total = computed(() =>
    items.value.reduce((sum, it) => sum + Number(it.price) * it.qty, 0)
  )

  const allChecked = computed(() => items.value.length > 0 && items.value.every((it) => it.checked))

  const checkedCount = computed(() =>
    items.value.filter((it) => it.checked).reduce((sum, it) => sum + it.qty, 0)
  )

  const checkedTotal = computed(() =>
    items.value
      .filter((it) => it.checked)
      .reduce((sum, it) => sum + Number(it.price) * it.qty, 0)
  )

  function add(product, spec = {}, qty = 1) {
    const specText = Object.values(spec).filter(Boolean).join(' / ')
    const same = items.value.find((it) => it.id === product.id && it.spec === specText)
    if (same) {
      same.qty += qty
    } else {
      items.value.push({
        id: product.id,
        name: product.name,
        price: product.price,
        photo: product.photo,
        dot: product.dot,
        spec: specText,
        qty,
        checked: true,
      })
    }
    persist()
    return count.value
  }

  function remove(id, spec) {
    items.value = items.value.filter((it) => !(it.id === id && it.spec === spec))
    persist()
  }

  function changeQty(id, spec, delta) {
    const target = items.value.find((it) => it.id === id && it.spec === spec)
    if (!target) return
    const next = target.qty + delta
    if (next <= 0) return remove(id, spec)
    target.qty = next
    persist()
  }

  function toggle(id, spec) {
    const target = items.value.find((it) => it.id === id && it.spec === spec)
    if (!target) return
    target.checked = !target.checked
    persist()
  }

  function toggleAll() {
    const next = !allChecked.value
    items.value.forEach((it) => {
      it.checked = next
    })
    persist()
  }

  function clearChecked() {
    items.value = items.value.filter((it) => !it.checked)
    persist()
  }


  return {
    items,
    count,
    total,
    allChecked,
    checkedCount,
    checkedTotal,
    add,
    remove,
    changeQty,
    toggle,
    toggleAll,
    clearChecked,
  }
}
