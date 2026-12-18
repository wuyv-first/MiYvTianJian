<template>
  <div class="lg">
    <img class="lg-hero" :src="hero" alt="" />

    <div class="lg-night-brand">
      <div class="lg-night-title m-hand">蜜语甜间</div>
      <div class="lg-night-sub m-hand">今晚也想被甜一下 <span class="lg-night-heart">♥</span></div>
    </div>

    <div class="lg-body">
      <div class="lg-card">
        <div class="lg-row">
          <span class="lg-prefix">+86</span>
          <span class="lg-sep"></span>
          <input v-model="phone" class="lg-input" type="tel" maxlength="11" placeholder="请输入手机号" />
        </div>
        <div class="lg-line"></div>
        <div class="lg-row">
          <input v-model="code" class="lg-input" type="tel" maxlength="6" placeholder="请输入验证码" />
          <span class="lg-code m-tap" @click="sendCode">{{ countdown > 0 ? countdown + 's' : '获取验证码' }}</span>
        </div>

        <button class="lg-main m-tap" @click="doLogin">
          <span class="lg-main-t">开始一段甜</span>
          <span class="lg-main-h">♥</span>
        </button>

        <div class="lg-note">未注册的手机号将自动创建账号</div>
      </div>

      <div class="lg-wx">
        <span class="lg-wx-line"></span>
        <span class="lg-wx-t">微信登录</span>
        <span class="lg-wx-line"></span>
      </div>

      <div class="lg-agree">
        <span class="lg-check m-tap" :class="{ on: agreed }" @click="agreed = !agreed">
          <van-icon v-if="agreed" name="success" />
          <i v-else class="lg-check-ghost">✓</i>
        </span>
        <div class="lg-agree-t">
          登录即同意<span class="lg-link">《用户协议》</span>与<span class="lg-link">《隐私政策》</span>
        </div>
      </div>

      <div class="lg-guest m-tap" @click="router.replace('/home')">
        <span class="m-hand">先随便逛逛</span>
        <span class="lg-heart">♥</span>
        <span class="lg-guest-underline"></span>
      </div>
    </div>
  </div>
</template>

<script setup>
import { onUnmounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { showToast } from 'vant'

import { login, sendSmsCode } from '@/api/auth'

import hero from '@/assets/deco/lg-hero.png'

const route = useRoute()
const router = useRouter()

const phone = ref('')
const code = ref('')
const countdown = ref(0)
const agreed = ref(false)
const loading = ref(false)

let timer = null

function startCountdown() {
  countdown.value = 60
  if (timer) clearInterval(timer)
  timer = setInterval(() => {
    countdown.value -= 1
    if (countdown.value <= 0) {
      clearInterval(timer)
      timer = null
    }
  }, 1000)
}

async function sendCode() {
  if (countdown.value > 0) return
  if (!/^1\d{10}$/.test(phone.value)) {
    showToast('请输入正确的手机号')
    return
  }
  try {
    await sendSmsCode({ phone: phone.value, scene: 'login' })
    showToast('验证码已发送')
    startCountdown()
  } catch (e) {
    showToast(e?.message || '验证码发送失败')
  }
}

async function doLogin() {
  if (loading.value) return
  if (!/^1\d{10}$/.test(phone.value)) {
    showToast('请输入正确的手机号')
    return
  }
  if (!/^\d{4,6}$/.test(code.value)) {
    showToast('请输入验证码')
    return
  }
  if (!agreed.value) {
    showToast('请先阅读并同意用户协议与隐私政策')
    return
  }
  loading.value = true
  try {
    await login({ phone: phone.value, code: code.value, source: 'app' })
    showToast('登录成功')
    const redirect = route.query.redirect
    if (typeof redirect === 'string' && redirect) {
      router.replace(redirect)
      return
    }
    router.replace('/home')
  } catch (e) {
    showToast(e?.message || '登录失败')
  } finally {
    loading.value = false
  }
}

onUnmounted(() => {
  if (timer) clearInterval(timer)
})
</script>

<style scoped src="../../styles/views/app/AppLogin.css"></style>