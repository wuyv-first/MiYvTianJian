<template>
  <div class="page">
    <div v-if="!narrow" class="viewport">
      <StageCanvas :scale="scale">
        <SiteHeader
          :brand="brand"
          :navs="navs"
          active-path="/pc"
          @nav="goNav"
          @open-qr="qrOpen = true"
        />

        <div class="login-hero">
          <p class="title">欢迎来到蜜语甜间</p>
          <p class="subtitle">每一口甜蜜，都是生活的温柔奖励</p>
          <svg class="wave" viewBox="0 0 330 10" fill="none" stroke="currentColor" stroke-width="1.2">
            <path d="M2 6c14-5 26 4 40 0s26 4 40 0 26 4 40 0 26 4 40 0 26 4 40 0 26 4 40 0 26 4 40 0 26 4 40 0" />
          </svg>

          <div class="login-pick">
            <p class="pick-head">今日推荐</p>
            <div class="pick-row">
              <span class="pick-name">桂花乌龙拿铁</span>
              <span class="pick-note">慢下来 · 这一杯只为你</span>
              <span class="pick-price">¥22.00</span>
            </div>
            <div class="pick-row">
              <span class="pick-name">草莓芝士冰沙</span>
              <span class="pick-note">甜到心窝 · 快乐加倍</span>
              <span class="pick-price">¥27.00</span>
            </div>
            <p class="pick-foot">登录后可在 APP 内下单，门店现做现取</p>
          </div>
        </div>

        <div class="login-card">
          <div class="card-head">
            <p class="card-title">账号登录</p>
            <p class="card-tip">使用手机号登录，PC 端暂不支持下单</p>
          </div>

          <el-form class="form" @submit.prevent="doLogin">
            <label class="field">
              <span class="f-label">手机号</span>
              <el-input
                v-model="phone"
                class="f-input"
                type="tel"
                inputmode="numeric"
                placeholder="请输入 11 位手机号"
                clearable
                @input="onPhoneInput"
              />
            </label>

            <label class="field">
              <span class="f-label">验证码</span>
              <div class="f-row">
                <el-input
                  v-model="code"
                  class="f-input f-input--row"
                  type="text"
                  maxlength="6"
                  placeholder="请输入验证码"
                />
                <el-button class="btn-code" :disabled="counting > 0" @click="sendCode">
                  {{ counting > 0 ? `${counting}s 后重试` : '获取验证码' }}
                </el-button>
              </div>
            </label>

            <el-button class="btn-submit" native-type="submit" :disabled="loading">
              {{ loading ? '登录中…' : '登 录' }}
            </el-button>

            <p class="agreement">登录即表示同意 <a href="#">《用户协议》</a> 和 <a href="#">《隐私政策》</a></p>
          </el-form>
        </div>

        <FeatureBar :features="features" />
      </StageCanvas>
    </div>

    <NarrowHint v-else />
    <AppDownloadDialog v-model="qrOpen" />
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'

import { brand, navs } from '@/data/site'
import { features } from '@/data/features'
import { login, sendSmsCode } from '@/api/auth'

import { useStageScale } from '@/composables/useStageScale'
import StageCanvas from '@/components/pc/StageCanvas.vue'
import SiteHeader from '@/components/pc/SiteHeader.vue'
import FeatureBar from '@/components/pc/FeatureBar.vue'
import NarrowHint from '@/components/pc/NarrowHint.vue'
import AppDownloadDialog from '@/components/pc/AppDownloadDialog.vue'

const route = useRoute()
const router = useRouter()
const { scale, narrow } = useStageScale()
const qrOpen = ref(false)

const phone = ref('')
const code = ref('')
const loading = ref(false)
const counting = ref(0)

function onPhoneInput(value) {
  const raw = String(value ?? '')
  if (/[^\d]/.test(raw)) {
    ElMessage.warning({ message: '手机号只能输入数字，已移除非法字符', grouping: true })
  }
  phone.value = raw.replace(/[^\d]/g, '').slice(0, 11)
}

function goNav(path) {
  router.push(path)
}

async function sendCode() {
  if (!/^1\d{10}$/.test(phone.value)) {
    ElMessage.warning('请输入正确的手机号')
    return
  }
  try {
    await sendSmsCode({ phone: phone.value, scene: 'login' })
    ElMessage.success('验证码已发送')
    counting.value = 60
    const t = setInterval(() => {
      counting.value -= 1
      if (counting.value <= 0) clearInterval(t)
    }, 1000)
  } catch (e) {
    ElMessage.error(e.message || '发送失败')
  }
}

async function doLogin() {
  if (!/^1\d{10}$/.test(phone.value)) return ElMessage.warning('请输入正确的手机号')
  if (!/^\d{4,6}$/.test(code.value)) return ElMessage.warning('请输入验证码')
  loading.value = true
  try {
    await login({ phone: phone.value, code: code.value, source: 'pc' })
    ElMessage.success('登录成功')
    const redirect = route.query.redirect
    if (typeof redirect === 'string' && redirect) {
      router.replace(redirect)
      return
    }
    router.push(localStorage.getItem('miyu_nickname') ? '/pc/me' : '/pc/onboarding')
  } catch (e) {
    ElMessage.error(e.message || '登录失败')
  } finally {
    loading.value = false
  }
}
</script>

<style scoped src="../styles/views/PcLogin.css"></style>