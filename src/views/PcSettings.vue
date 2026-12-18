<template>
  <div class="page">
    <div v-if="!narrow" class="viewport">
      <StageCanvas :scale="scale">
        <SiteHeader
          :brand="brand"
          :navs="navs"
          active-path="/pc/me"
          :lifted="true"
          @nav="goNav"
          @open-qr="qrOpen = true"
        />

        <div class="page-title">
          <p class="pt-name">个人设置</p>
          <p class="pt-sub">把喜欢的样子，都留给自己</p>
        </div>

        <div class="set-profile">
          <div class="avatar" @click="pickAvatar">
            <img v-if="user.avatar" :src="user.avatar" alt="" />
            <svg v-else viewBox="0 0 40 40" fill="none" stroke="currentColor" stroke-width="1.2">
              <circle cx="20" cy="16" r="7" />
              <path d="M7 34c0-7 6-12 13-12s13 5 13 12" />
            </svg>
            <span class="avatar-mask">更换</span>
          </div>
          <div class="p-info">
            <p class="p-name">{{ user.nickname || '蜜语访客' }}</p>
            <p class="p-phone">{{ user.phone_mask || '未绑定手机号' }}</p>
            <p class="p-id">ID: MIYU{{ user.id || '-' }}</p>
          </div>
          <el-button class="btn-edit" @click="openNick">修改昵称</el-button>
        </div>

        <div class="set-body">
          <div class="set-col">
            <p class="col-title">账号与安全</p>
            <div class="info-row">
              <span class="ir-label">登录手机号</span>
              <span class="ir-value">{{ user.phone_mask || '未绑定' }}</span>
            </div>
            <div class="info-row">
              <span class="ir-label">登录方式</span>
              <span class="ir-value">手机号 + 短信验证码</span>
            </div>
            <div class="info-row">
              <span class="ir-label">账号状态</span>
              <span class="ir-value ok">正常使用中</span>
            </div>
            <p class="col-tip">免密登录，无需设置密码；更换手机号请联系店长。</p>
          </div>

          <div class="set-col">
            <p class="col-title">口味偏好</p>
            <div class="pref-group">
              <span class="pref-label">默认甜度</span>
              <div class="pref-chips">
                <span
                  v-for="o in sugars"
                  :key="o"
                  class="chip"
                  :class="{ on: sweetPref === o }"
                  @click="setSweet(o)"
                >{{ o }}</span>
              </div>
            </div>
            <div class="pref-group">
              <span class="pref-label">默认冰度</span>
              <div class="pref-chips">
                <span
                  v-for="o in ices"
                  :key="o"
                  class="chip"
                  :class="{ on: icePref === o }"
                  @click="setIce(o)"
                >{{ o }}</span>
              </div>
            </div>
            <p class="col-tip">设置后，手机端点单会默认选中你偏爱的口味。</p>
          </div>

          <div class="set-col">
            <p class="col-title">蜜语与隐私</p>
            <div class="switch-row">
              <div class="sw-main">
                <span class="sw-title">保存聊天记录</span>
                <span class="sw-sub">下次进入还能接着聊</span>
              </div>
              <el-switch
                :model-value="saveChat"
                class="sw"
                @update:model-value="toggleSaveChat"
              />
            </div>
            <div class="switch-row clickable" @click="clearLocalChat">
              <div class="sw-main">
                <span class="sw-title">清除本机聊天缓存</span>
                <span class="sw-sub">只影响当前这台电脑</span>
              </div>
              <span class="row-arrow">›</span>
            </div>
            <div class="switch-row theme-row">
              <div class="sw-main">
                <span class="sw-title">外观主题</span>
              </div>
              <div class="theme-seg">
                <span
                  v-for="t in themeOptions"
                  :key="t.key"
                  class="seg-item"
                  :class="{ on: themeMode === t.key }"
                  @click="setMode(t.key)"
                >{{ t.label }}</span>
              </div>
            </div>
          </div>
        </div>

        <div class="set-foot">
          <div class="set-links">
            <div class="link" @click="router.push('/pc/about')">
              <span class="l-ico" style="background: #fde9d8; color: #c07d3a">
                <svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.5">
                  <circle cx="10" cy="10" r="8" />
                  <path d="M10 6v5M10 14v.5" />
                </svg>
              </span>
              <span class="l-lbl">关于蜜语甜间</span>
            </div>
            <div class="link" @click="goService">
              <span class="l-ico" style="background: #e2e9f4; color: #4a6a8a">
                <svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.5">
                  <path d="M4 6h12v8H8l-4 4V6z" />
                </svg>
              </span>
              <span class="l-lbl">联系店长</span>
            </div>
            <div v-if="adminSession" class="link" @click="router.push('/admin')">
              <span class="l-ico" style="background: #efe4d8; color: #8a5a48">
                <svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.5">
                  <path d="M4 8h12l-1 9H5z" />
                  <path d="M7 8V6a3 3 0 016 0v2" />
                </svg>
              </span>
              <span class="l-lbl">商家管理后台</span>
            </div>
          </div>

          <el-button class="btn-logout" @click="doLogout">退出登录</el-button>
        </div>

        <FeatureBar :features="features" />
      </StageCanvas>
    </div>

    <NarrowHint v-else />
    <AppDownloadDialog v-model="qrOpen" />
    <input ref="fileInput" type="file" accept="image/*" class="file-input" @change="onAvatarPick" />
  </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'

import { brand, navs } from '@/data/site'
import { features } from '@/data/features'
import { getMe, updateMe, logout } from '@/api/auth'
import { isAdminOwner, verifyAdminSession } from '@/api/admin'
import { isLoggedIn, clearSession, uploadFile } from '@/api/http'
import { useTheme } from '@/composables/useTheme'
import { clearChatState } from '@/composables/useChat'

import { useStageScale } from '@/composables/useStageScale'

import StageCanvas from '@/components/pc/StageCanvas.vue'
import SiteHeader from '@/components/pc/SiteHeader.vue'
import FeatureBar from '@/components/pc/FeatureBar.vue'
import NarrowHint from '@/components/pc/NarrowHint.vue'
import AppDownloadDialog from '@/components/pc/AppDownloadDialog.vue'

const router = useRouter()
const { scale, narrow } = useStageScale()
const { setTheme } = useTheme()
const qrOpen = ref(false)

const user = ref({ id: 0, nickname: '', avatar: '', phone_mask: '' })
const sweetPref = ref('')
const icePref = ref('')
const saveChat = ref(true)

const sugars = ['全糖', '三分糖', '无糖']
const ices = ['热', '温', '冰']

const themeMode = ref(localStorage.getItem('miyu-theme') || 'auto')
const adminSession = ref(false)

const themeOptions = [
  { key: 'day', label: '白天' },
  { key: 'night', label: '夜间' },
  { key: 'auto', label: '自动' },
]

const fileInput = ref(null)

onMounted(async () => {
  if (!isLoggedIn()) {
    clearSession()
    ElMessage.warning('请先登录')
    router.replace('/pc/login?redirect=/pc/settings')
    return
  }
  if (isAdminOwner()) {
    adminSession.value = !!(await verifyAdminSession())
  } else {
    adminSession.value = false
  }
  try {
    const me = await getMe()
    user.value = {
      id: me?.id || 0,
      nickname: me?.nickname || '',
      avatar: me?.avatar || '',
      phone_mask: me?.phone_mask || '',
    }
    sweetPref.value = me?.sweet_pref || ''
    icePref.value = me?.ice_pref || ''
    saveChat.value = me?.save_chat !== 0
  } catch (err) {
    if (err?.code === 40101 || err?.code === 40102) {
      clearSession()
      router.replace('/pc/login?redirect=/pc/settings')
      return
    }
    ElMessage.error(err?.message || '资料加载失败')
  }
})

function goNav(path) { router.push(path) }

function goService() {
  ElMessage.info('请前往手机 APP 联系店长')
}

async function setSweet(o) {
  const prev = sweetPref.value
  sweetPref.value = o
  try {
    await updateMe({ sweet_pref: o })
    ElMessage.success(`默认甜度已设为${o}`)
  } catch (err) {
    sweetPref.value = prev
    ElMessage.error(err?.message || '保存失败')
  }
}

async function setIce(o) {
  const prev = icePref.value
  icePref.value = o
  try {
    await updateMe({ ice_pref: o })
    ElMessage.success(`默认冰度已设为${o}`)
  } catch (err) {
    icePref.value = prev
    ElMessage.error(err?.message || '保存失败')
  }
}

async function toggleSaveChat(next) {
  const prev = saveChat.value
  saveChat.value = next
  try {
    await updateMe({ save_chat: next ? 1 : 0 })
    ElMessage.success(next ? '已开启保存聊天记录' : '已关闭保存聊天记录')
  } catch (err) {
    saveChat.value = prev
    ElMessage.error(err?.message || '保存失败')
  }
}

async function clearLocalChat() {
  try {
    await ElMessageBox.confirm('将删除这台电脑上的蜜语对话缓存，删除后无法恢复。', '清除聊天缓存', {
      confirmButtonText: '清除',
      cancelButtonText: '取消',
      type: 'warning',
    })
  } catch { return }
  clearChatState('pc')
  ElMessage.success('本机聊天缓存已清除')
}

function setMode(key) {
  themeMode.value = key
  setTheme(key === 'auto' ? null : key)
  ElMessage.success(`已切换到${key === 'day' ? '白天' : key === 'night' ? '夜间' : '跟随系统'}模式`)
}

async function openNick() {
  try {
    const { value } = await ElMessageBox.prompt('请输入新的昵称（1-20 个字）', '修改昵称', {
      confirmButtonText: '保存',
      cancelButtonText: '取消',
      inputValue: user.value.nickname || '',
      inputPattern: /^.{1,20}$/,
      inputErrorMessage: '昵称需为 1-20 个字',
    })
    const name = (value || '').trim()
    if (!name || name === user.value.nickname) return
    await updateMe({ nickname: name })
    user.value.nickname = name
    localStorage.setItem('miyu_nickname', name)
    ElMessage.success('昵称已更新')
  } catch (err) {
    if (err !== 'cancel' && err !== 'close' && err?.message) {
      ElMessage.error(err.message)
    }
  }
}

function pickAvatar() {
  fileInput.value?.click()
}

async function onAvatarPick(e) {
  const file = e.target.files?.[0]
  e.target.value = ''
  if (!file) return
  if (file.size > 5 * 1024 * 1024) {
    ElMessage.warning('头像请不要超过 5MB')
    return
  }
  try {
    const data = await uploadFile('/upload/image', file)
    if (!data?.url) throw new Error('上传失败')
    await updateMe({ avatar: data.url })
    user.value.avatar = data.url
    ElMessage.success('头像已更新')
  } catch (err) {
    ElMessage.error(err?.message || '头像上传失败')
  }
}

async function doLogout() {
  try {
    await ElMessageBox.confirm('确定要退出登录吗？', '提示', {
      confirmButtonText: '退出',
      cancelButtonText: '取消',
      type: 'warning',
    })
  } catch { return }
  try { await logout() } catch { clearSession() }
  localStorage.removeItem('miyu_nickname')
  clearChatState('pc')
  ElMessage.success('已退出登录')
  router.push('/pc')
}
</script>

<style scoped src="../styles/views/PcSettings.css"></style>