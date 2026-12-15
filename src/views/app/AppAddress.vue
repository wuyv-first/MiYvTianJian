<template>
  <div class="ad">
    <div class="ad-bg"></div>

    <div class="ad-head">
      <span class="ad-back m-tap" @click="back"><van-icon name="arrow-left" /></span>
      <span class="ad-title m-hand">{{ selectMode ? '选择地址' : '收货地址' }}</span>
      <span class="ad-daytag m-hand">Sweet <i>♥</i></span>
    </div>
    <img class="ad-peach" :src="peach" alt="" />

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
      <img class="ad-empty-ic" :src="peachBig" alt="" />
      <div class="m-hand">还没有收货地址哦</div>
      <div class="ad-empty-sub">添加一个，让甜蜜准时送到</div>
    </div>

    <div class="ad-add m-tap" @click="openAdd"><van-icon name="plus" /> 新增收货地址</div>

    <van-popup v-model:show="showForm" round position="bottom" :style="{ paddingBottom: '24px' }">
      <div class="ad-form">
        <div class="ad-form-title m-hand">{{ editingId ? '编辑地址' : '新增地址' }}</div>
        <van-field v-model="form.receiver_name" label="收货人" placeholder="请输入收货人姓名" maxlength="32" />
        <van-field v-model="form.phone" label="手机号" placeholder="请输入手机号" type="tel" maxlength="11" />
        <van-field v-model="form.region" label="地区" placeholder="如：杭州市西湖区" maxlength="128" />
        <van-field v-model="form.detail" label="详细地址" placeholder="街道、门牌号" type="textarea" rows="2" maxlength="255" />
        <van-field label="设为默认">
          <template #input>
            <van-switch v-model="form.is_default" :active-value="1" :inactive-value="0" size="22" />
          </template>
        </van-field>
        <div class="ad-form-ops">
          <van-button round block type="default" @click="showForm = false">取消</van-button>
          <van-button round block type="primary" :loading="saving" @click="submit">保存</van-button>
        </div>
      </div>
    </van-popup>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { showToast, showSuccessToast, showConfirmDialog } from 'vant'

import { getAddresses, deleteAddress, updateAddress, createAddress } from '@/api/addresses'
import { getToken, clearSession } from '@/api/http'
import { useBack } from '@/composables/useBack'

import peach from '@/assets/deco/peach-big.png'
import peachBig from '@/assets/deco/peach-fruit.png'

const ADDRESS_KEY = 'miyu-checkout-address'

const router = useRouter()
const back = useBack()
const route = useRoute()

const list = ref([])
const showForm = ref(false)
const saving = ref(false)
const editingId = ref(null)
const form = ref({ receiver_name: '', phone: '', region: '', detail: '', is_default: 0 })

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

function openAdd() {
  editingId.value = null
  form.value = { receiver_name: '', phone: '', region: '', detail: '', is_default: list.value.length ? 0 : 1 }
  showForm.value = true
}

function edit(a) {
  editingId.value = a.id
  form.value = { receiver_name: a.name, phone: a.phone, region: a.region, detail: a.detail, is_default: a.isDefault ? 1 : 0 }
  showForm.value = true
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