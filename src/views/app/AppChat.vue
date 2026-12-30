<template>
  <div class="cp">
    <div class="cp-bg"></div>

    <div class="cp-back m-tap" @click="back"><van-icon name="arrow-left" /></div>
    <div class="cp-title m-hand">蜜语<span class="cp-title-heart">♥</span></div>

    <div class="cp-topops">
      <div class="cp-topbtn m-tap" @click="startNew">
        <van-icon name="add-o" />
        <em>新对话</em>
      </div>
      <div class="cp-topbtn m-tap" @click="openHistory">
        <van-icon name="clock-o" />
        <em>历史</em>
      </div>
    </div>

    <div class="cp-banner">
      <span class="cp-banner-ic">❀</span>
      <span class="m-hand">今天也在，慢慢说就好</span>
      <span class="cp-banner-heart">♥</span>
    </div>

    <div ref="chatBox" class="cp-chat">
      <div v-for="(m, i) in messages" :key="i" class="cp-msg" :class="m.from === 'bot' ? 'bot' : 'me'">
        <img v-if="m.from === 'bot'" class="cp-av" :src="deer" alt="" />
        <div class="cp-msg-main">
          <div v-if="m.image" class="cp-img m-tap" @click="preview(m.image)">
            <img :src="m.image" alt="" @error="onImgError($event)" />
          </div>
          <div v-if="m.text || m.from === 'bot'" class="cp-bubble" :class="m.from === 'bot' ? 'ai' : 'user'">
            <span v-if="m.text">{{ m.text }}</span>
            <span v-else class="cp-typing"><i></i><i></i><i></i></span>
            <span v-if="m.from === 'bot' && m.heart && !m.failed" class="cp-heart"> ♥</span>
          </div>
          <div v-if="m.from === 'bot' && m.failed" class="cp-failops">
            <span class="cp-failbtn m-tap" :class="{ busy: sending }" @click="doRetry">
              <van-icon name="replay" />重试
            </span>
            <span class="cp-failbtn ghost m-tap" :class="{ busy: sending }" @click="doRollback">
              <van-icon name="back-top" />撤回
            </span>
          </div>
          <div
            v-for="p in m.products || []"
            :key="p.id"
            class="cp-prod m-tap"
            @click="goProduct(p.id)"
          >
            <div class="cp-prod-photo">
              <img v-if="p.image" :src="p.image" alt="" />
              <img v-else :src="drink" alt="" />
            </div>
            <div class="cp-prod-info">
              <div class="cp-prod-name">{{ p.name }}</div>
              <div class="cp-prod-price m-price">¥{{ money(p.price) }}</div>
              <div class="cp-prod-note">{{ p.healing_desc || p.description || '一杯温柔，给今天的你' }} <span class="cp-heart">♥</span></div>
            </div>
            <span class="cp-prod-cart"><van-icon name="shopping-cart-o" /></span>
          </div>
        </div>
        <img v-if="m.from === 'me'" class="cp-av" :src="user" alt="" />
      </div>

      <div v-if="showGuide" class="cp-guide">
        <div class="cp-guide-title m-hand">今天想聊点什么？</div>
        <div class="cp-guide-sub">说说心情、口味或者今天的天气，我都在听</div>
        <div class="cp-guide-list">
          <div v-for="g in guideCards" :key="g.t" class="cp-guide-card m-tap" @click="quick(g.q)">
            <span class="cp-guide-ic">{{ g.ic }}</span>
            <span class="cp-guide-txt">{{ g.t }}</span>
          </div>
        </div>
        <img v-if="showGuide" class="cp-guide-bear" :src="bearHead" alt="" />
      </div>
    </div>

    <div v-if="!pending" class="cp-quick r1">
      <span v-for="c in chips" :key="c" class="cp-chip m-tap" @click="quick(c)">{{ c }}</span>
    </div>
    <div v-if="!pending" class="cp-quick r2">
      <span
        v-for="e in emotions"
        :key="e"
        class="cp-chip m-tap"
        :class="{ on: pick === e }"
        @click="quick(e)"
      >{{ e }}</span>
    </div>

    <div v-if="pending" class="cp-attach">
      <div class="cp-attach-item">
        <img :src="pending.url" alt="" @error="onImgError($event)" />
        <span v-if="pending.status === 'uploading'" class="cp-attach-mask">
          <van-loading size="30" color="#fdf3e7" />
        </span>
        <span v-else class="cp-attach-del m-tap" @click="clearPending">×</span>
      </div>
      <div class="cp-attach-tip">
        {{ pending.status === 'uploading' ? '图片上传中，稍等一下…' : '图片准备好了，发送时会一起发出' }}
      </div>
    </div>

    <div class="cp-inputbar">
      <span class="cp-plus m-tap" @click="tool('更多')"><van-icon name="plus" /></span>
      <input
        v-model="draft"
        class="cp-input"
        :placeholder="pending ? '说说这张图片…' : '说点什么...'"
        @keydown.enter="submit()"
      />
      <span class="cp-send m-tap" :class="{ busy: sending }" @click="submit()"><van-icon name="guide-o" /></span>
    </div>

    <div class="cp-tools">
      <van-uploader
        class="cp-uploader"
        :after-read="afterRead"
        :max-size="10 * 1024 * 1024"
        :preview-image="false"
        :disabled="uploading"
        accept="image/*"
        @oversize="onOversize"
      >
        <span class="cp-tool-btn m-tap" :class="{ busy: uploading }">
          <van-loading v-if="uploading" size="36" />
          <van-icon v-else name="photo-o" />
          <em>{{ uploading ? '上传中' : '相册' }}</em>
        </span>
      </van-uploader>
      <span class="m-tap" @click="tool('语音')"><van-icon name="volume-o" /><em>语音</em></span>
      <span class="m-tap" @click="tool('推荐')"><van-icon name="like-o" /><em>推荐</em></span>
      <span class="m-tap" @click="tool('表情')"><van-icon name="smile-o" /><em>表情</em></span>
    </div>

    <div v-if="historyOpen" class="cp-hist-mask" @click.self="historyOpen = false">
      <div class="cp-hist">
        <div class="cp-hist-head">
          <span class="m-hand">聊天记录</span>
          <span class="cp-hist-close m-tap" @click="historyOpen = false">×</span>
        </div>
        <div v-if="historyLoading" class="cp-hist-tip">正在翻找以前的对话…</div>
        <div v-else-if="!sessions.length" class="cp-hist-tip">还没有聊过的记录</div>
        <div v-else class="cp-hist-list">
          <div
            v-for="s in sessions"
            :key="s.id"
            class="cp-hist-item m-tap"
            :class="{ on: String(s.id) === String(sessionId) }"
            @click="pickSession(s.id)"
          >
            <div class="cp-hist-title">{{ s.title || '未命名对话' }}</div>
            <div class="cp-hist-last">{{ s.last_message || '还没有消息' }}</div>
            <div class="cp-hist-time">{{ timeText(s.last_message_time) }}</div>
          </div>
        </div>
      </div>
    </div>

    <nav class="cp-tabbar">
      <div class="cp-tabitem m-tap" @click="go('/home')"><van-icon name="wap-home-o" /><span>首页</span></div>
      <div class="cp-tabitem on"><van-icon name="chat-o" /><span>蜜语</span></div>
      <div class="cp-tabitem m-tap" @click="go('/products')"><van-icon name="shop-o" /><span>商品</span></div>
      <div class="cp-tabitem m-tap" @click="go('/orders')"><van-icon name="orders-o" /><span>订单</span></div>
      <div class="cp-tabitem m-tap" @click="go('/mine')"><van-icon name="user-o" /><span>我的</span></div>
    </nav>
  </div>
</template>

<script setup>
import { computed, nextTick, onMounted, ref, watch } from 'vue'
import { useRouter } from 'vue-router'
import { showToast, showImagePreview } from 'vant'

import { useChat } from '@/composables/useChat'
import { useBack } from '@/composables/useBack'
import { uploadFile, isLoggedIn, clearSession } from '@/api/http'
import { listChatSessions } from '@/api/chat'
import { money } from '@/utils/money'

import deer from '@/assets/deco/chat-deer.png'
import bearHead from '@/assets/deco/chat-bearheart.png'
import user from '@/assets/deco/chat-user.png'
import drink from '@/assets/deco/chat-drink.png'

const router = useRouter()
const back = useBack()
const { messages, draft, chips, send, sending, restore, sessionId, retry, rollback, newSession, switchSession } = useChat({
  source: 'app',
  requireAuth: true,
  persist: true,
  notify: (message) => showToast(message),
  onUnauthorized: () => requireLogin(),
})

const chatBox = ref(null)
const uploading = ref(false)
const pending = ref(null)
const pick = ref('')
const emotions = ['治愈低落', '缓解压力', '抚平烦躁', '不想说话']

const historyOpen = ref(false)
const historyLoading = ref(false)
const sessions = ref([])

function timeText(value) {
  if (!value) return ''
  const d = new Date(value)
  if (Number.isNaN(d.getTime())) return ''
  const pad = (n) => String(n).padStart(2, '0')
  const now = new Date()
  const sameDay =
    d.getFullYear() === now.getFullYear() &&
    d.getMonth() === now.getMonth() &&
    d.getDate() === now.getDate()
  if (sameDay) return `${pad(d.getHours())}:${pad(d.getMinutes())}`
  return `${d.getMonth() + 1}-${pad(d.getDate())}`
}

async function openHistory() {
  if (sending.value) {
    showToast('小蜜正在回复，稍等一下')
    return
  }
  historyOpen.value = true
  historyLoading.value = true
  try {
    const list = await listChatSessions({ pageNum: 1, pageSize: 30 })
    sessions.value = Array.isArray(list) ? list : []
  } catch (err) {
    sessions.value = []
    if (err?.code === 40101 || err?.code === 40102) {
      clearSession()
      requireLogin()
    } else {
      showToast(err?.message || '记录加载失败，请稍后重试')
    }
  } finally {
    historyLoading.value = false
  }
}

async function pickSession(id) {
  if (sending.value) {
    showToast('小蜜正在回复，稍等一下')
    return
  }
  const ok = await switchSession(id)
  if (!ok) return
  historyOpen.value = false
  await nextTick()
  scrollBottom()
}

async function startNew() {
  if (sending.value) {
    showToast('小蜜正在回复，稍等一下')
    return
  }
  if (messages.value.length <= 1 && !sessionId.value) {
    showToast('已经是新的对话了')
    return
  }
  newSession()
  pending.value = null
  pick.value = ''
  await nextTick()
  scrollBottom()
  showToast('已开始新对话')
}

async function doRetry() {
  const result = await retry()
  if (result === 'waiting') {
    showToast('小蜜还在慢慢回，稍等一会儿再看')
    return
  }
  if (!result) {
    showToast('重试没成功，稍后再试试吧')
    return
  }
  await nextTick()
  scrollBottom()
  showToast(result === 'recovered' ? '回复已经找回来了' : '已重新发送')
}

function doRollback() {
  const text = rollback()
  if (text === false) {
    showToast(sending.value ? '等小蜜回完再撤回吧' : '这条已经撤不回了')
    return
  }
  pick.value = ''
  showToast(text ? '已撤回，可以重新编辑再发' : '已撤回这条提问')
}

const showGuide = computed(() => messages.value.length <= 1)

const guideCards = [
  { ic: '☺', t: '说说今天的心情', q: '今天有点累，想喝点甜的' },
  { ic: '❀', t: '帮我挑一杯', q: '推荐一款适合现在的饮品吧' },
  { ic: '♥', t: '想低糖一点', q: '有没有低糖又好喝的？' },
]

let loginTimer = null
function requireLogin() {
  showToast('请先登录后再聊')
  if (loginTimer) return
  loginTimer = setTimeout(() => {
    loginTimer = null
    router.push({ path: '/login', query: { redirect: '/chat' } })
  }, 900)
}

function scrollBottom() {
  const el = chatBox.value
  if (!el) return
  if (el.scrollHeight > el.clientHeight + 4) {
    el.scrollTop = el.scrollHeight
    return
  }
  const doc = document.scrollingElement || document.documentElement
  window.scrollTo({ top: doc.scrollHeight, behavior: 'smooth' })
}

watch(
  () => messages.value.length,
  async () => {
    await nextTick()
    scrollBottom()
  },
)

watch(
  () => messages.value[messages.value.length - 1]?.text,
  async () => {
    await nextTick()
    scrollBottom()
  },
)

async function quick(text) {
  pick.value = text
  if (pending.value) {
    showToast('图片请点发送按钮一起发出')
    return
  }
  await send(text)
}

function preview(url) {
  if (url) showImagePreview([url])
}

function onImgError(e) {
  const el = e?.target
  if (el) el.src = drink
}

function onOversize() {
  showToast('图片大小不能超过 10MB')
}

function clearPending() {
  if (pending.value?.status === 'uploading') return
  pending.value = null
}

async function afterRead(item) {
  if (sending.value) {
    showToast('小蜜正在回复，稍等一下再发吧')
    return
  }
  if (pending.value) {
    showToast('一次先发一张图片吧')
    return
  }
  const first = Array.isArray(item) ? item[0] : item
  if (!first?.file) return

  const type = first.file.type || ''
  if (type && !type.startsWith('image/')) {
    showToast('只能选择图片文件哦')
    return
  }

  const dataUrl = await readAsDataUrl(first.file)
  if (!dataUrl) {
    showToast('这张图片读不出来，换一张试试吧')
    return
  }

  pending.value = {
    file: first.file,
    url: dataUrl,
    serverUrl: '',
    status: 'ready',
  }

  const el = document.querySelector('.cp-uploader input[type=file]')
  if (el) el.value = ''
}

function readAsDataUrl(file) {
  return new Promise((resolve) => {
    const reader = new FileReader()
    reader.onload = () => resolve(String(reader.result || ''))
    reader.onerror = () => resolve('')
    reader.readAsDataURL(file)
  })
}

async function submit() {
  if (sending.value) return
  if (!isLoggedIn()) {
    requireLogin()
    return
  }
  const text = draft.value.trim()
  const attach = pending.value
  if (!text && !attach) {
    showToast('先输入想问的内容吧')
    return
  }

  let image = attach?.serverUrl || ''
  if (attach?.file && !image) {
    uploading.value = true
    attach.status = 'uploading'
    let data = null
    try {
      data = await uploadFile('/upload/image', attach.file)
    } catch (err) {
      attach.status = 'ready'
      uploading.value = false
      if (err?.code === 40101 || err?.code === 40102) {
        clearSession()
        requireLogin()
      } else {
        showToast(err?.message || '图片上传失败，请重试')
      }
      return
    }
    uploading.value = false
    attach.status = 'ready'
    if (!data?.url) {
      showToast('图片上传失败，请重试')
      return
    }
    image = data.url
    attach.serverUrl = image
  }

  const ok = await send(text, { image })
  if (ok || image) pending.value = null
}

function tool(name) {
  showToast(`${name}功能开发中`)
}
function go(path) {
  router.push(path)
}
function goProduct(id) {
  router.push(`/product/${id}`)
}

onMounted(async () => {
  scrollBottom()
  if (!isLoggedIn()) {
    clearSession()
    showToast('请先登录后再聊')
    router.push({ path: '/login', query: { redirect: '/chat' } })
    return
  }
  const state = await restore()
  if (state === 'unauthorized') return
  await nextTick()
  scrollBottom()
})
</script>

<style scoped src="../../styles/views/app/AppChat.css"></style>