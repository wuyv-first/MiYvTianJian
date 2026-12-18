<template>
  <div class="rw">
    <div class="rw-bg"></div>

    <div class="rw-head">
      <span class="rw-back m-tap" @click="back"><van-icon name="arrow-left" /></span>
      <span class="rw-title m-hand">写下蜜语 <i>♥</i></span>
    </div>
    <img class="rw-sakura" :src="sakura" alt="" />

    <div class="rw-tip">
      <span class="rw-tip-ic">✎</span>
      <div>
        <div class="rw-tip-t">这杯还合口味吗</div>
        <div class="rw-tip-s">你的每一句蜜语，小蜜都会认真读</div>
      </div>
    </div>

    <div class="rw-list">
      <div v-for="(it, idx) in items" :key="it.id" class="rw-card">
        <div class="rw-card-tape"></div>
        <div class="rw-item">
          <div class="rw-photo">
            <img v-if="it.product_image" :src="it.product_image" alt="" />
            <img v-else :src="photoOf(it, idx)" alt="" />
          </div>
          <div class="rw-item-info">
            <div class="rw-item-name m-hand">{{ it.product_name }}</div>
            <div class="rw-item-sub">×{{ it.quantity }}</div>
          </div>
        </div>

        <div class="rw-stars">
          <span
            v-for="n in 5"
            :key="n"
            class="rw-star m-tap"
            :class="{ on: n <= it.star }"
            @click="setStar(it, n)"
          >★</span>
          <span class="rw-star-tip">{{ starTip(it.star) }}</span>
        </div>

        <div class="rw-moods">
          <span
            v-for="m in moods"
            :key="m.key"
            class="rw-mood m-tap"
            :class="{ on: it.emotion_tag === m.key }"
            @click="toggleMood(it, m.key)"
          >{{ m.label }}</span>
        </div>

        <textarea
          v-model="it.content"
          class="rw-input"
          :maxlength="200"
          placeholder="说说这杯的味道，或者此刻的心情…"
        ></textarea>
        <div class="rw-count">{{ (it.content || '').length }}/200</div>

        <div class="rw-photos">
          <div v-for="(p, k) in it.images" :key="p" class="rw-photo-item">
            <img :src="p" alt="" />
            <span class="rw-photo-del m-tap" @click="removePhoto(it, k)">×</span>
          </div>
          <div
            v-if="it.images.length < maxPhotos"
            class="rw-photo-add m-tap"
            :class="{ busy: it.uploading }"
            @click="pickPhoto(it)"
          >
            <template v-if="it.uploading">上传中…</template>
            <template v-else>
              <span class="rw-photo-plus">+</span>
              <span class="rw-photo-tip">晒图</span>
            </template>
          </div>
        </div>
      </div>

      <div class="rw-empty" v-if="!items.length && loaded">
        <div class="m-hand">这单暂时没有可评价的商品</div>
      </div>
    </div>

    <div class="rw-submit m-tap" :class="{ disabled: submitting || !items.length }" @click="submit">
      {{ submitting ? '提交中…' : '发布蜜语' }}
    </div>
  </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { showToast, showSuccessToast } from 'vant'

import { getOrder } from '@/api/orders'
import { createComment } from '@/api/comments'
import { uploadFile, getToken, clearSession } from '@/api/http'
import { useBack } from '@/composables/useBack'

import sakura from '@/assets/deco/sakura-cluster.png'
import p1 from '@/assets/prod/photo1.png'
import p2 from '@/assets/prod/photo2.png'
import p3 from '@/assets/prod/photo3.png'
import p4 from '@/assets/prod/photo4.png'
import p5 from '@/assets/prod/photo5.png'
import p6 from '@/assets/prod/photo6.png'

const fallbackPhotos = [p1, p2, p3, p4, p5, p6]

const NAME_PHOTOS = {
  桂花乌龙拿铁: p1,
  海盐焦糖玛奇朵: p2,
  草莓芝士冰沙: p3,
  满杯百香果: p4,
  港式丝袜奶茶: p5,
  蜂蜜柚子茶: p6,
}

function photoOf(it, idx) {
  return NAME_PHOTOS[it?.product_name] || fallbackPhotos[idx % fallbackPhotos.length]
}

const router = useRouter()
const back = useBack()
const route = useRoute()

const items = ref([])
const maxPhotos = 3
const loaded = ref(false)
const submitting = ref(false)

const moods = [
  { key: 'happy', label: '开心' },
  { key: 'daily', label: '日常' },
  { key: 'tired', label: '有点累' },
  { key: 'low', label: '低落' },
  { key: 'anxious', label: '焦虑' },
  { key: 'lonely', label: '想被陪' },
]

function starTip(n) {
  return ['', '还需努力', '有点一般', '还不错', '很满意', '甜到心里'][n] || '轻轻点亮星星'
}

function setStar(it, n) {
  it.star = n
}

function toggleMood(it, key) {
  it.emotion_tag = it.emotion_tag === key ? '' : key
}

let picking = null
let fileInput = null

function ensureInput() {
  if (fileInput) return fileInput
  fileInput = document.createElement('input')
  fileInput.type = 'file'
  fileInput.accept = 'image/*'
  fileInput.style.display = 'none'
  document.body.appendChild(fileInput)
  fileInput.addEventListener('change', async () => {
    const files = Array.from(fileInput.files || [])
    const target = picking
    fileInput.value = ''
    if (!target || !files.length) return
    const room = maxPhotos - target.images.length
    const picked = files.slice(0, room)
    if (!picked.length) {
      showToast('最多上传 ' + maxPhotos + ' 张照片')
      return
    }
    target.uploading = true
    try {
      for (const f of picked) {
        const data = await uploadFile('/upload/image', f)
        if (data?.url) target.images.push(data.url)
      }
    } catch (err) {
      showToast(err?.message || '图片上传失败')
    } finally {
      target.uploading = false
    }
  })
  return fileInput
}

function pickPhoto(it) {
  if (it.uploading) return
  picking = it
  ensureInput().click()
}

function removePhoto(it, k) {
  it.images.splice(k, 1)
}

onMounted(async () => {
  if (!getToken()) {
    showToast('请先登录')
    return router.push('/login')
  }
  try {
    const order = await getOrder(route.params.id)
    const rows = (order?.items || []).filter((it) => it.commented === 0)
    items.value = rows.map((it) => ({
      ...it,
      star: 5,
      emotion_tag: '',
      content: '',
      images: [],
      uploading: false,
    }))
  } catch (err) {
    if (err?.code === 40101) {
      clearSession()
      router.push('/login')
    } else {
      showToast(err?.message || '订单加载失败')
    }
  } finally {
    loaded.value = true
  }
})

async function submit() {
  if (submitting.value || !items.value.length) return
  const todo = items.value.filter((it) => it.star > 0)
  if (!todo.length) {
    showToast('请先点亮星星')
    return
  }
  submitting.value = true
  try {
    for (const it of todo) {
      await createComment({
        order_item_id: it.id,
        star: it.star,
        content: it.content || '',
        emotion_tag: it.emotion_tag || '',
        images: it.images.join(','),
        is_anonymous: 1,
      })
    }
    showSuccessToast('蜜语已送达')
    router.replace('/orders?tab=COMPLETED')
  } catch (err) {
    showToast(err?.message || '提交失败')
  } finally {
    submitting.value = false
  }
}
</script>

<style scoped src="../../styles/views/app/AppReviewWrite.css"></style>