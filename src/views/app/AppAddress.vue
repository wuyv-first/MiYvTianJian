<template>
  <div class="ad">
    <div class="ad-bg"></div>

    <div class="ad-head">
      <span class="ad-back m-tap" @click="back"><van-icon name="arrow-left" /></span>
      <span class="ad-title m-hand">{{ selectMode ? '选择地址' : '收货地址' }}</span>
    </div>

    <div class="ad-list">
      <div
        v-for="a in list"
        :key="a.id"
        class="ad-card m-tap"
        :class="{ on: a.isDefault }"
        @click="choose(a)"
      >
        <div class="ad-card-tape"></div>
        <div class="ad-radio" :class="{ on: a.isDefault }"></div>
        <div class="ad-info">
          <div class="ad-line1">
            <span class="ad-name m-hand">{{ a.name }}</span>
            <span class="ad-phone">{{ a.phone }}</span>
            <span v-if="a.isDefault" class="ad-badge">默认</span>
          </div>
          <div class="ad-detail">{{ a.region }} {{ a.detail }}</div>
        </div>
        <div class="ad-ops">
          <span class="ad-op m-tap" @click.stop="setDefault(a)"><van-icon name="passed" /> 设为默认</span>
          <span class="ad-op m-tap" @click.stop="edit(a)"><van-icon name="edit" /> 编辑</span>
          <span class="ad-op del m-tap" @click.stop="remove(a)"><van-icon name="delete-o" /> 删除</span>
        </div>
      </div>
    </div>

    <div v-if="!list.length" class="ad-empty">
      <img class="ad-empty-ic" :src="bearCup" alt="" />
      <div class="m-hand">还没有收货地址哦</div>
      <div class="ad-empty-sub">添加一个，让甜蜜准时送到</div>
      <div class="ad-tipcard">
        <div class="ad-tipcard-t m-hand">常用地址提示</div>
        <div class="ad-tipcard-line"></div>
        <ul class="ad-tipcard-list">
          <li>填写楼栋与门牌，甜饮才能准点送到</li>
          <li>设为默认后，下单会自动选中它</li>
          <li>临时换地点时，可在下单页再改一次</li>
        </ul>
      </div>
    </div>

    <div class="ad-add m-tap" @click="openAdd"><van-icon name="plus" /> 新增收货地址</div>

    <div v-if="showForm" class="ad-mask" @click.self="closeForm">
      <div ref="sheetRef" class="ad-sheet" :style="{ height: sheetHeight ? sheetHeight + 'px' : 'auto' }">
        <div
          class="ad-grip m-tap"
          @click="toggleSheetHeight"
          @mousedown.prevent="onGripDown"
          @touchstart.prevent="onGripDown"
        >
          <span class="ad-grip-bar"></span>
        </div>

        <div class="ad-sheet-head">
          <span class="ad-sheet-title m-hand">{{ editingId ? '编辑地址' : '新增地址' }}</span>
          <span class="ad-sheet-close m-tap" @click="closeForm"><van-icon name="cross" /></span>
        </div>

        <div class="ad-sheet-body">
          <div class="ad-field">
            <span class="ad-field-lb">收货人</span>
            <input v-model="form.receiver_name" class="ad-field-in" placeholder="请输入收货人姓名" maxlength="32" />
          </div>
          <div class="ad-field">
            <span class="ad-field-lb">手机号</span>
            <input v-model="form.phone" class="ad-field-in" placeholder="请输入手机号" type="tel" maxlength="11" />
          </div>
          <div class="ad-field">
            <span class="ad-field-lb">地区</span>
            <input v-model="form.region" class="ad-field-in" placeholder="如：杭州市西湖区" maxlength="128" />
          </div>
          <div class="ad-field col">
            <span class="ad-field-lb">详细地址</span>
            <textarea v-model="form.detail" class="ad-field-ta" placeholder="街道、门牌号" rows="3" maxlength="255"></textarea>
          </div>
          <div class="ad-field row">
            <span class="ad-field-lb">设为默认</span>
            <span class="ad-switch m-tap" :class="{ on: form.is_default === 1 }" @click="toggleDefault"><i></i></span>
          </div>
        </div>

        <div class="ad-sheet-foot">
          <span class="ad-sheet-btn ghost m-tap" @click="closeForm">取消</span>
          <span class="ad-sheet-btn m-tap" :class="{ off: saving }" @click="submit">
            {{ saving ? '保存中…' : '保存' }}
          </span>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { showToast, showSuccessToast, showConfirmDialog } from 'vant'

import { getAddresses, deleteAddress, updateAddress, createAddress } from '@/api/addresses'
import { getToken, clearSession } from '@/api/http'
import { useBack } from '@/composables/useBack'

import bearCup from '@/assets/deco/bear-cup.png'

const ADDRESS_KEY = 'miyu-checkout-address'

const router = useRouter()
const back = useBack()
const route = useRoute()

const list = ref([])
const showForm = ref(false)
const saving = ref(false)
const editingId = ref(null)
const form = ref({ receiver_name: '', phone: '', region: '', detail: '', is_default: 0 })

const sheetRef = ref(null)
const sheetHeight = ref(0)

const SHEET_MAX_RATIO = 0.9
const SHEET_MIN_RATIO = 0.5

let dragStartY = 0
let dragStartHeight = 0
let dragging = false
let dragMoved = false
let suppressToggle = false

function stageHeightPx() {
  const el = document.querySelector('.phone-stage')
  return el ? el.clientHeight : 1400
}

function clampSheet(h) {
  const stage = stageHeightPx()
  return Math.min(stage * SHEET_MAX_RATIO, Math.max(stage * SHEET_MIN_RATIO, h))
}

function applySheetHeight() {
  sheetHeight.value = 0
  requestAnimationFrame(() => {
    const el = sheetRef.value
    if (!el) return
    const stage = stageHeightPx()
    const natural = el.scrollHeight
    const h = clampSheet(Math.min(natural + 8, stage * SHEET_MAX_RATIO))
    sheetHeight.value = Math.round(h)
  })
}

function toggleSheetHeight() {
  if (suppressToggle) {
    suppressToggle = false
    return
  }
  const stage = stageHeightPx()
  const expanded = sheetHeight.value > stage * 0.7
  sheetHeight.value = Math.round(clampSheet(stage * (expanded ? 0.62 : 0.9)))
}

function onGripDown(e) {
  dragging = true
  dragMoved = false
  const point = e.touches ? e.touches[0] : e
  dragStartY = point.clientY
  dragStartHeight = sheetHeight.value
  window.addEventListener('mousemove', onGripMove)
  window.addEventListener('mouseup', onGripUp)
  window.addEventListener('touchmove', onGripMove, { passive: false })
  window.addEventListener('touchend', onGripUp)
}

function onGripMove(e) {
  if (!dragging) return
  const point = e.touches ? e.touches[0] : e
  const scale = (document.documentElement.clientWidth || window.innerWidth) / 1152
  const delta = (dragStartY - point.clientY) / (scale || 1)
  if (Math.abs(point.clientY - dragStartY) > 4) dragMoved = true
  sheetHeight.value = Math.round(clampSheet(dragStartHeight + delta))
  if (e.cancelable) e.preventDefault()
}

function onGripUp() {
  if (dragging && dragMoved) suppressToggle = true
  dragging = false
  dragMoved = false
  window.removeEventListener('mousemove', onGripMove)
  window.removeEventListener('mouseup', onGripUp)
  window.removeEventListener('touchmove', onGripMove)
  window.removeEventListener('touchend', onGripUp)
}

function closeForm() {
  showForm.value = false
  onGripUp()
}

const selectMode = computed(() => route.query.mode === 'select')

function mapAddress(a) {
  return {
    id: a.id,
    name: a.receiver_name || '',
    phone: a.phone_mask || a.phone || '',
    region: a.region || '',
    detail: a.detail || '',
    isDefault: a.is_default === 1,
  }
}

async function load() {
  try {
    const data = await getAddresses()
    list.value = (Array.isArray(data) ? data : []).map(mapAddress)
  } catch (err) {
    list.value = []
    if (err?.code === 40101) {
      clearSession()
      showToast('请先登录')
      router.push('/login')
    } else {
      showToast(err?.message || '地址加载失败')
    }
  }
}

async function setDefault(a) {
  try {
    await updateAddress(a.id, { is_default: 1 })
    showToast('已设为默认地址')
    await load()
  } catch (err) {
    showToast(err?.message || '设置失败')
  }
}

function choose(a) {
  if (selectMode.value) {
    sessionStorage.setItem(ADDRESS_KEY, JSON.stringify(a))
    showSuccessToast(`已选择「${a.region}」`)
    setTimeout(() => router.back(), 500)
    return
  }
  list.value.forEach((x) => (x.isDefault = x.id === a.id))
  showSuccessToast(`已使用「${a.region}」`)
}

async function remove(a) {
  try {
    await showConfirmDialog({ title: '提示', message: '确定删除这个地址吗？', confirmButtonText: '删除', cancelButtonText: '取消' })
  } catch {
    return
  }
  try {
    await deleteAddress(a.id)
    showToast('地址已删除')
    await load()
  } catch (err) {
    showToast(err?.message || '删除失败')
  }
}

function toggleDefault() {
  form.value.is_default = form.value.is_default === 1 ? 0 : 1
}

function openAdd() {
  editingId.value = null
  form.value = { receiver_name: '', phone: '', region: '', detail: '', is_default: list.value.length ? 0 : 1 }
  showForm.value = true
  applySheetHeight()
}

function edit(a) {
  editingId.value = a.id
  form.value = { receiver_name: a.name, phone: a.phone, region: a.region, detail: a.detail, is_default: a.isDefault ? 1 : 0 }
  showForm.value = true
  applySheetHeight()
}

async function submit() {
  if (!form.value.receiver_name || !form.value.phone || !form.value.region || !form.value.detail) {
    return showToast('请填写完整信息')
  }
  if (saving.value) return
  saving.value = true
  try {
    const payload = { ...form.value }
    if (editingId.value) {
      await updateAddress(editingId.value, payload)
    } else {
      await createAddress(payload)
    }
    showForm.value = false
    onGripUp()
    showSuccessToast(editingId.value ? '已保存' : '已添加')
    await load()
  } catch (err) {
    showToast(err?.message || '保存失败')
  } finally {
    saving.value = false
  }
}

onMounted(() => {
  if (!getToken()) {
    showToast('请先登录')
    return router.push('/login')
  }
  load()
})
</script>

<style scoped src="../../styles/views/app/AppAddress.css"></style>