<template>
  <div class="st">
    <div class="st-bg"></div>

    <div class="st-head">
      <span class="st-back m-tap" @click="back"><van-icon name="arrow-left" /></span>
      <span class="st-title m-hand">个人设置</span>
      <span class="st-daytag m-hand">Sweet <i>♥</i></span>
    </div>

    <img class="st-peach" :src="peach" alt="" />

    <div class="st-body">
      <div class="st-card st-profile">
        <div class="st-card-tape"></div>
        <div class="st-avatar m-tap" @click="pickAvatar">
          <img v-if="user.avatar" :src="user.avatar" alt="" />
          <img v-else :src="deerAvatar" alt="" />
          <span class="st-avatar-badge"><van-icon name="photograph" /></span>
        </div>
        <div class="st-pinfo">
          <div class="st-name-row">
            <span class="st-name m-hand">{{ user.nickname || '蜜友' }}</span>
            <span class="st-pill m-tap" @click="openNick"><van-icon name="edit" /> 修改昵称</span>
          </div>
          <div class="st-phone">
            <van-icon name="phone-o" />
            <span>{{ user.phone_mask || '未绑定手机号' }}</span>
          </div>
          <div class="st-id">ID: MIYU{{ user.id || '-' }}</div>
        </div>
      </div>

      <div class="st-card st-sec">
        <div class="st-block-head">
          <span class="st-ic i1"><van-icon name="shield-o" /></span>
          <span class="st-block-title m-hand">账号与安全</span>
          <span class="st-block-hint">免密登录</span>
        </div>
        <div class="st-row">
          <div class="st-row-main">
            <span class="st-row-title">登录手机号</span>
            <span class="st-row-sub">当前账号绑定的手机号</span>
          </div>
          <span class="st-row-value">{{ user.phone_mask || '未绑定' }}</span>
        </div>
        <div class="st-row">
          <div class="st-row-main">
            <span class="st-row-title">登录方式</span>
            <span class="st-row-sub">手机号 + 短信验证码</span>
          </div>
          <span class="st-row-value">免密登录</span>
        </div>
        <p class="st-hint">需要更换手机号或注销账号？请联系店长协助处理。</p>
      </div>

      <div class="st-card st-sec">
        <div class="st-block-head">
          <span class="st-ic i2"><van-icon name="smile-o" /></span>
          <span class="st-block-title m-hand">口味偏好</span>
          <span class="st-block-hint">点单时默认选中</span>
        </div>
        <div class="st-group">
          <span class="st-label">甜度</span>
          <div class="st-chips">
            <span
              v-for="o in sugars"
              :key="o"
              class="st-chip m-tap"
              :class="{ on: sweetPref === o }"
              @click="setSweet(o)"
            >{{ o }}</span>
          </div>
        </div>
        <div class="st-group">
          <span class="st-label">冰度</span>
          <div class="st-chips">
            <span
              v-for="o in ices"
              :key="o"
              class="st-chip m-tap"
              :class="{ on: icePref === o }"
              @click="setIce(o)"
            >{{ o }}</span>
          </div>
        </div>
      </div>

      <div class="st-card st-sec">
        <div class="st-block-head">
          <span class="st-ic i3"><van-icon name="chat-o" /></span>
          <span class="st-block-title m-hand">蜜语与隐私</span>
        </div>
        <div class="st-row">
          <div class="st-row-main">
            <span class="st-row-title">保存聊天记录</span>
            <span class="st-row-sub">开启后下次进来还能接着聊</span>
          </div>
          <span class="st-switch m-tap" :class="{ on: saveChat }" @click="toggleSaveChat"><i></i></span>
        </div>
        <div class="st-row st-row--click m-tap" @click="clearLocalChat">
          <div class="st-row-main">
            <span class="st-row-title">清除本机聊天记录</span>
            <span class="st-row-sub">只清除这台设备上的缓存</span>
          </div>
          <span class="st-row-arrow">›</span>
        </div>
      </div>

      <div class="st-card st-sec">
        <div class="st-block-head">
          <span class="st-ic i4"><van-icon name="brush-o" /></span>
          <span class="st-block-title m-hand">外观主题</span>
        </div>
        <div class="st-seg">
          <span
            v-for="t in themeOptions"
            :key="t.key"
            class="st-seg-item m-tap"
            :class="{ on: themeMode === t.key }"
            @click="setMode(t.key)"
          >{{ t.label }}</span>
        </div>
      </div>

      <div class="st-links">
        <span class="st-link m-tap" @click="router.push('/service')">
          <van-icon name="chat-o" /> 联系店长
        </span>
        <span class="st-link m-tap" @click="showAbout">
          <van-icon name="info-o" /> 关于蜜语
        </span>
      </div>

      <div class="st-logout m-tap" @click="doLogout">
        <span class="st-logout-ic">⏻</span>
        <span class="st-logout-t">退出登录</span>
      </div>
    </div>

    <div class="st-homebar"></div>

    <input ref="fileInput" type="file" accept="image/*" class="st-file" @change="onAvatarPick" />

    <van-popup v-model:show="nickOpen" round position="bottom" :style="{ paddingBottom: '24px' }">
      <div class="st-form">
        <div class="st-form-title m-hand">修改昵称</div>
        <van-field
          v-model="nickDraft"
          label="昵称"
          placeholder="1-20 个字，让我记住你"
          maxlength="20"
          show-word-limit
        />
        <div class="st-form-ops">
          <van-button round block type="default" @click="nickOpen = false">取消</van-button>
          <van-button round block type="primary" :loading="savingNick" @click="saveNick">保存</van-button>
        </div>
      </div>
    </van-popup>
  </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { showConfirmDialog, showSuccessToast, showToast, showDialog } from 'vant'

import { getMe, updateMe, logout } from '@/api/auth'
import { isLoggedIn, clearSession, uploadFile } from '@/api/http'
import { useTheme } from '@/composables/useTheme'
import { clearChatState } from '@/composables/useChat'
import { useBack } from '@/composables/useBack'

import peach from '@/assets/deco/peach-big.png'
import deerAvatar from '@/assets/deco/deer-avatar.png'

const router = useRouter()
const back = useBack()
const { setTheme } = useTheme()

const user = ref({ id: 0, nickname: '', avatar: '', phone_mask: '' })
const sweetPref = ref('')
const icePref = ref('')
const saveChat = ref(true)

const sugars = ['全糖', '三分糖', '无糖']
const ices = ['热', '温', '冰']

const themeOptions = [
  { key: 'day', label: '白天' },
  { key: 'night', label: '夜间' },
  { key: 'auto', label: '跟随系统' },
]
const themeMode = ref(localStorage.getItem('miyu-theme') || 'auto')

const fileInput = ref(null)
const nickOpen = ref(false)
const nickDraft = ref('')
const savingNick = ref(false)

onMounted(async () => {
  if (!isLoggedIn()) {
    clearSession()
    showToast('请先登录')
    router.replace('/login?redirect=/settings')
    return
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
      router.replace('/login?redirect=/settings')
      return
    }
    showToast(err?.message || '资料加载失败')
  }
})

async function setSweet(o) {
  const prev = sweetPref.value
  sweetPref.value = o
  try {
    await updateMe({ sweet_pref: o })
    showSuccessToast(`默认甜度已设为${o}`)
  } catch (err) {
    sweetPref.value = prev
    showToast(err?.message || '保存失败')
  }
}

async function setIce(o) {
  const prev = icePref.value
  icePref.value = o
  try {
    await updateMe({ ice_pref: o })
    showSuccessToast(`默认冰度已设为${o}`)
  } catch (err) {
    icePref.value = prev
    showToast(err?.message || '保存失败')
  }
}

async function toggleSaveChat() {
  const next = !saveChat.value
  saveChat.value = next
  try {
    await updateMe({ save_chat: next ? 1 : 0 })
    showToast(next ? '已开启保存聊天记录' : '已关闭保存聊天记录')
  } catch (err) {
    saveChat.value = !next
    showToast(err?.message || '保存失败')
  }
}

async function clearLocalChat() {
  try {
    await showConfirmDialog({
      title: '清除聊天记录',
      message: '将删除这台设备上的蜜语对话缓存，删除后无法恢复。',
      confirmButtonText: '清除',
      cancelButtonText: '取消',
    })
  } catch {
    return
  }
  clearChatState('app')
  showSuccessToast('本机聊天记录已清除')
}

function setMode(key) {
  themeMode.value = key
  setTheme(key === 'auto' ? null : key)
  showToast(`已切换到${themeOptions.find((t) => t.key === key)?.label}`)
}

function openNick() {
  nickDraft.value = user.value.nickname || ''
  nickOpen.value = true
}

async function saveNick() {
  const name = nickDraft.value.trim()
  if (!name) {
    showToast('昵称不能为空')
    return
  }
  if (name === user.value.nickname) {
    nickOpen.value = false
    return
  }
  savingNick.value = true
  try {
    await updateMe({ nickname: name })
    user.value.nickname = name
    localStorage.setItem('miyu_nickname', name)
    nickOpen.value = false
    showSuccessToast('昵称已更新')
  } catch (err) {
    showToast(err?.message || '保存失败')
  } finally {
    savingNick.value = false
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
    showToast('头像请不要超过 5MB')
    return
  }
  try {
    const data = await uploadFile('/upload/image', file)
    if (!data?.url) throw new Error('上传失败')
    await updateMe({ avatar: data.url })
    user.value.avatar = data.url
    showSuccessToast('头像已更新')
  } catch (err) {
    showToast(err?.message || '头像上传失败')
  }
}

function showAbout() {
  showDialog({
    title: '蜜语甜间',
    message: '创立于 2021 年的手作茶饮与甜品小馆。\n生活有点甜，好在有蜜语。\n中央路店 · 每日 09:00 - 22:00',
    confirmButtonText: '知道啦',
  })
}

async function doLogout() {
  try {
    await showConfirmDialog({
      title: '提示',
      message: '确定要退出登录吗？',
      confirmButtonText: '退出',
      cancelButtonText: '取消',
    })
  } catch {
    return
  }
  try { await logout() } catch { clearSession() }
  localStorage.removeItem('miyu_nickname')
  clearChatState('app')
  showSuccessToast('已退出登录')
  setTimeout(() => router.replace('/login'), 600)
}
</script>

<style scoped src="../../styles/views/app/AppSettings.css"></style>