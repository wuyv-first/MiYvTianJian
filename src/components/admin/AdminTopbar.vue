<template>
  <header class="adm-top">
    <div class="adm-search">
      <el-icon><Search /></el-icon>
      <el-input v-model="keyword" placeholder="搜索订单号/商品名/顾客手机号" />
    </div>
    <div class="adm-top-right">
      <el-badge v-if="badge > 0" :value="badge" :max="9" class="bell-badge">
        <el-icon class="bell" @click="$emit('open-service')"><Bell /></el-icon>
      </el-badge>
      <el-icon v-else class="bell" @click="$emit('open-service')"><Bell /></el-icon>
      <div class="adm-user" @click="menuVisible = !menuVisible">
        <div class="adm-avatar">{{ avatarText }}</div>
        <span>{{ displayName }}</span>
        <el-icon class="caret" :class="{ 'is-open': menuVisible }"><ArrowDown /></el-icon>
      </div>
    </div>

    <div v-if="menuVisible" class="adm-mask" @click="menuVisible = false"></div>
    <transition name="adm-drop">
      <div v-if="menuVisible" class="adm-dropdown">
        <div class="adm-drop-head">
          <div class="adm-avatar lg">{{ avatarText }}</div>
          <div class="adm-drop-meta">
            <div class="adm-drop-name">{{ displayName }}</div>
            <div class="adm-drop-role">{{ roleText }}</div>
          </div>
        </div>
        <div class="adm-drop-list">
          <div class="adm-drop-item" @click="openProfile">
            <el-icon><User /></el-icon>
            <span>个人信息</span>
          </div>
          <div class="adm-drop-item" @click="openPassword">
            <el-icon><Lock /></el-icon>
            <span>修改密码</span>
          </div>
          <div class="adm-drop-item danger" @click="onLogout">
            <el-icon><SwitchButton /></el-icon>
            <span>退出登录</span>
          </div>
        </div>
      </div>
    </transition>

    <el-dialog v-model="profileVisible" title="个人信息" width="440px" append-to-body>
      <el-form label-width="88px" class="adm-profile-form">
        <el-form-item label="用户名">
          <el-input :model-value="profile.username" disabled />
        </el-form-item>
        <el-form-item label="姓名">
          <el-input v-model="profileForm.realName" maxlength="32" placeholder="请输入姓名" />
        </el-form-item>
        <el-form-item label="角色">
          <el-input :model-value="roleText" disabled />
        </el-form-item>
        <el-form-item label="所属店铺">
          <el-input :model-value="profile.shopId ? `#${profile.shopId}` : '-'" disabled />
        </el-form-item>
        <el-form-item label="最近登录">
          <el-input :model-value="formatTime(profile.lastLoginTime)" disabled />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="profileVisible = false">取消</el-button>
        <el-button type="primary" :loading="savingProfile" @click="saveProfile">保存</el-button>
      </template>
    </el-dialog>

    <el-dialog v-model="passwordVisible" title="修改密码" width="440px" append-to-body>
      <el-form label-width="88px" class="adm-profile-form">
        <el-form-item label="原密码">
          <el-input v-model="pwdForm.oldPassword" type="password" show-password placeholder="请输入原密码" />
        </el-form-item>
        <el-form-item label="新密码">
          <el-input v-model="pwdForm.newPassword" type="password" show-password placeholder="6-32 位字符" />
        </el-form-item>
        <el-form-item label="确认密码">
          <el-input v-model="pwdForm.confirmPassword" type="password" show-password placeholder="请再次输入新密码" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="passwordVisible = false">取消</el-button>
        <el-button type="primary" :loading="savingPwd" @click="savePassword">确定修改</el-button>
      </template>
    </el-dialog>
  </header>
</template>

<script setup>
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { ElMessage } from 'element-plus'
import { Bell, Search, ArrowDown, User, Lock, SwitchButton } from '@element-plus/icons-vue'
import { getAdminProfile, updateAdminProfile, updateAdminPassword } from '@/api/admin'

const keyword = ref('')
const menuVisible = ref(false)

const profileVisible = ref(false)
const passwordVisible = ref(false)
const savingProfile = ref(false)
const savingPwd = ref(false)

const profile = ref({})
const profileForm = ref({ realName: '' })
const pwdForm = ref({ oldPassword: '', newPassword: '', confirmPassword: '' })

const props = defineProps({
  badge: { type: Number, default: 0 },
  adminUser: { type: Object, default: null },
})

const emit = defineEmits(['open-service', 'logout', 'profile-updated'])

const displayName = computed(
  () => profile.value.realName || props.adminUser?.realName || props.adminUser?.username || '管理员',
)

const avatarText = computed(() => {
  const name = displayName.value
  return name ? name.slice(0, 1) : '管'
})

const ROLE_TEXT = {
  OWNER: '店主',
  MANAGER: '店长',
  ADMIN: '管理员',
  STAFF: '店员',
}

const roleText = computed(() => {
  const role = profile.value.role || props.adminUser?.role
  return ROLE_TEXT[role] || role || '-'
})

function formatTime(value) {
  if (!value) return '-'
  const d = new Date(value)
  if (Number.isNaN(d.getTime())) return String(value)
  const pad = (n) => String(n).padStart(2, '0')
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}`
}

function toProfile(data) {
  return {
    userId: data.user_id,
    shopId: data.shop_id,
    username: data.username,
    realName: data.real_name,
    role: data.role,
    status: data.status,
    lastLoginTime: data.last_login_time,
    createdTime: data.created_time,
  }
}

async function loadProfile() {
  try {
    profile.value = toProfile(await getAdminProfile())
    profileForm.value.realName = profile.value.realName || ''
  } catch (e) {
    if (e?.code === 40101 || e?.code === 40102) return
  }
}

function openProfile() {
  menuVisible.value = false
  profileForm.value.realName = profile.value.realName || props.adminUser?.realName || ''
  profileVisible.value = true
  if (!profile.value.userId) loadProfile()
}

function openPassword() {
  menuVisible.value = false
  pwdForm.value = { oldPassword: '', newPassword: '', confirmPassword: '' }
  passwordVisible.value = true
}

async function saveProfile() {
  const name = (profileForm.value.realName || '').trim()
  if (!name) {
    ElMessage.warning('请输入姓名')
    return
  }
  savingProfile.value = true
  try {
    profile.value = toProfile(await updateAdminProfile(name))
    ElMessage.success('个人信息已更新')
    profileVisible.value = false
    emit('profile-updated', profile.value)
  } catch (e) {
    ElMessage.error(e.message || '保存失败')
  } finally {
    savingProfile.value = false
  }
}

async function savePassword() {
  const { oldPassword, newPassword, confirmPassword } = pwdForm.value
  if (!oldPassword) {
    ElMessage.warning('请输入原密码')
    return
  }
  if (!newPassword || newPassword.length < 6) {
    ElMessage.warning('新密码长度不能少于6位')
    return
  }
  if (newPassword !== confirmPassword) {
    ElMessage.warning('两次输入的新密码不一致')
    return
  }
  savingPwd.value = true
  try {
    await updateAdminPassword(oldPassword, newPassword)
    ElMessage.success('密码修改成功，请重新登录')
    passwordVisible.value = false
    emit('logout')
  } catch (e) {
    ElMessage.error(e.message || '修改失败')
  } finally {
    savingPwd.value = false
  }
}

function onLogout() {
  menuVisible.value = false
  emit('logout')
}

function onDocClick(e) {
  if (!e.target.closest('.adm-user') && !e.target.closest('.adm-dropdown')) {
    menuVisible.value = false
  }
}

onMounted(() => {
  loadProfile()
  document.addEventListener('click', onDocClick)
})

onBeforeUnmount(() => {
  document.removeEventListener('click', onDocClick)
})
</script>

<style scoped src="../../styles/components/admin/AdminTopbar.css"></style>