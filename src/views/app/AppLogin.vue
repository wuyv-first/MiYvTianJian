<template>
  <div class="lg">
    <img class="lg-hero" :src="hero" alt="" />

    <div class="lg-card">
      <div class="lg-row">
        <span class="lg-prefix">+86</span>
        <span class="lg-sep"></span>
        <input v-model="phone" class="lg-input" type="tel" maxlength="11" placeholder="请输入手机号" />
      </div>
      <div class="lg-line"></div>
      <div class="lg-row">
        <input v-model="code" class="lg-input" type="tel" maxlength="6" placeholder="请输入验证码" />
        <span class="lg-code" @click="sendCode">{{ countdown > 0 ? countdown + 's' : '获取验证码' }}</span>
      </div>

      <button class="lg-main" @click="doLogin">
        <span class="lg-main-t">开始一段甜</span>
        <span class="lg-main-h">♥:</span>
      </button>

      <div class="lg-note">未注册的手机号将自动创建账号</div>
    </div>

    <div class="lg-wx">
      <span class="lg-wx-line"></span>
      <span class="lg-wx-t">微信登录</span>
      <span class="lg-wx-line"></span>
    </div>

    <div class="lg-agree">
      <span class="lg-check" :class="{ on: agreed }" @click="agreed = !agreed">
        <van-icon v-if="agreed" name="success" />
      </span>
      <div class="lg-agree-t">
        登录即同意<span class="lg-link">《用户协议》</span><br />
        与<span class="lg-link">《隐私政策》</span>
      </div>
    </div>

    <div class="lg-guest" @click="router.replace('/home')">
      <span class="m-hand">先随便逛逛</span>
      <span class="lg-heart">♥</span>
      <span class="lg-guest-underline"></span>
    </div>

    <div class="lg-homebar"></div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { showToast } from 'vant'

import { sendSmsCode, login } from '@/api/auth'
import hero from '@/assets/deco/lg-hero.png'

const router = useRouter()
const route = useRoute()
const phone = ref('')
const code = ref('')
const agreed = ref(false)
const countdown = ref(0)
const sending = ref(false)
const logging = ref(false)
let timer = null
async function sendCode() {
  if (!/^1\d{10}$/.test(phone.value)) return showToast('请输入正确的手机号')
  if (countdown.value > 0 || sending.value) return
  sending.value = true
  try {
    await sendSmsCode({ phone: phone.value, scene: 'LOGIN' })
    showToast('验证码已发送（固定 123456）')
    countdown.value = 60
    timer = setInterval(() => {
      countdown.value--
      if (countdown.value <= 0) clearInterval(timer)
    }, 1000)
  } catch (err) {
    showToast(err?.message || '验证码发送失败，请重试')
  } finally {
    sending.value = false
  }
}

async function doLogin() {
  if (!phone.value || !code.value) return showToast('请填写手机号和验证码')
  if (!agreed.value) return showToast('请先同意用户协议与隐私政策')
  if (logging.value) return
  logging.value = true
  try {
    await login({ phone: phone.value, code: code.value, source: 'app' })
    showToast('登录成功')
    const redirect = route.query.redirect
    setTimeout(() => router.replace(typeof redirect === 'string' && redirect ? redirect : '/home'), 400)
  } catch (err) {
    showToast(err?.message || '登录失败，请重试')
  } finally {
    logging.value = false
  }
}
</script>

<style scoped src="../../styles/views/app/AppLogin.css"></style>