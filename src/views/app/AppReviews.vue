<template>
  <div class="rv">
    <div class="rv-bg"></div>

    <div class="rv-head">
      <span class="rv-back" @click="router.back()"><van-icon name="arrow-left" /></span>
      <span class="rv-title m-hand">我的评价</span>
      <span class="rv-daytag m-hand">Sweet <i>♥</i></span>
    </div>
    <img class="rv-sakura" :src="sakura" alt="" />

    <div class="rv-sum">
      <div class="rv-sum-left">
        <div class="rv-score m-num">{{ avgStar }}</div>
        <div class="rv-stars">
          <span v-for="n in 5" :key="n" class="rv-star" :class="{ on: n <= Math.round(avgStar) }">★</span>
        </div>
        <div class="rv-sum-sub">共 <b>{{ list.length }}</b> 条甜蜜记录</div>
      </div>
      <div class="rv-sum-right">
        <span v-for="(t, i) in tags" :key="t" class="rv-tag" :class="{ on: activeTag === i }" @click="activeTag = i">{{ t }}</span>
      </div>
    </div>

    <div
      v-for="(r, i) in shown"
      :key="r.id"
      class="rv-card"
      :style="{ top: cardLayout[i].top + 'px', height: cardLayout[i].height + 'px' }"
    >
      <div class="rv-card-tape"></div>
      <div class="rv-card-head">
        <img v-if="r.photo" class="rv-photo" :src="r.photo" alt="" />
        <div class="rv-card-meta">
          <div class="rv-product m-hand">{{ r.product }}</div>
          <div class="rv-time">{{ r.time }}</div>
        </div>
        <div class="rv-card-stars">
          <span v-for="n in 5" :key="n" class="rv-star sm" :class="{ on: n <= r.star }">★</span>
        </div>
      </div>
      <div class="rv-text">{{ r.text }}</div>
      <div class="rv-imgs">
        <img v-for="(p, k) in r.imgs" :key="k" class="rv-img" :src="p" alt="" />
      </div>

      <div v-if="r.appends.length" class="rv-appends" :style="{ top: cardLayout[i].appendTop + 'px' }">
        <div v-for="(a, k) in r.appends" :key="a.id || k" class="rv-append">
          <div class="rv-append-head">
            <span class="rv-append-tag">追评</span>
            <span class="rv-append-time">{{ a.time }}</span>
          </div>
          <div v-if="a.text" class="rv-append-text">{{ a.text }}</div>
          <div v-if="a.imgs.length" class="rv-append-imgs">
            <img v-for="(p, n) in a.imgs" :key="n" class="rv-append-img" :src="p" alt="" />
          </div>
        </div>
      </div>

      <div class="rv-card-foot">
        <span class="rv-op" :class="{ on: r.liked }" @click="toggleLike(r)">
          <van-icon :name="r.liked ? 'good-job' : 'good-job-o'" />
          {{ r.liked ? '已赞' : '有帮助' }}<b v-if="r.likeCount">{{ r.likeCount }}</b>
        </span>
        <span class="rv-op" @click="openAppend(r)"><van-icon name="edit" /> 追加评价</span>
        <span class="rv-op del" @click="remove(r)"><van-icon name="delete-o" /> 删除</span>
      </div>
    </div>

    <div v-if="!shown.length" class="rv-empty">
      <img class="rv-empty-ic" :src="postcard" alt="" />
      <div class="m-hand">这个分类还没有评价</div>
      <div class="rv-empty-sub">去喝一杯，然后告诉小蜜味道如何</div>
    </div>

    <van-popup v-model:show="appendShow" position="bottom" round :style="{ maxHeight: '80%' }">
      <div class="rv-ap">
        <div class="rv-ap-head">
          <span class="rv-ap-title m-hand">追加评价</span>
          <span class="rv-ap-close" @click="appendShow = false"><van-icon name="cross" /></span>
        </div>
        <textarea
          v-model="appendForm.content"
          class="rv-ap-input"
          :maxlength="500"
          placeholder="隔了这些天，味道还合心意吗…"
        ></textarea>
        <div class="rv-ap-count">{{ appendForm.content.length }}/500</div>

        <div class="rv-ap-photos">
          <div v-for="(p, k) in appendForm.images" :key="p" class="rv-ap-photo">
            <img :src="p" alt="" />
            <span class="rv-ap-photo-del" @click="removeAppendPhoto(k)">×</span>
          </div>
          <div
            v-if="appendForm.images.length < maxPhotos"
            class="rv-ap-add"
            :class="{ busy: appendUploading }"
            @click="pickAppendPhoto"
          >
            <template v-if="appendUploading">上传中…</template>
            <template v-else>
              <span class="rv-ap-plus">+</span>
              <span class="rv-ap-tip">晒图</span>
            </template>
          </div>
        </div>

        <div
          class="rv-ap-submit"
          :class="{ disabled: appendSubmitting }"
          @click="submitAppend"
        >
          {{ appendSubmitting ? '提交中…' : '发布追评' }}
        </div>
      </div>
    </van-popup>

    <div class="rv-homebar"></div>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { showToast } from 'vant'

import { getMyComments, deleteComment, likeComment, unlikeComment, appendComment } from '@/api/comments'
import { uploadFile } from '@/api/http'

import sakura from '@/assets/deco/sakura-branch.png'
import postcard from '@/assets/deco/postcard.png'

const router = useRouter()

const tags = ['全部', '好评', '有图', '带蜜语']
const activeTag = ref(0)

const list = ref([])
const maxPhotos = 3

const appendShow = ref(false)
const appendTarget = ref(null)
const appendUploading = ref(false)
const appendSubmitting = ref(false)
const appendForm = ref({ content: '', images: [] })

const avgStar = computed(() => {
  if (!list.value.length) return '0.0'
  const sum = list.value.reduce((s, r) => s + (r.star || 0), 0)
  return (sum / list.value.length).toFixed(1)
})

const shown = computed(() => {
  if (activeTag.value === 0) return list.value
  if (activeTag.value === 1) return list.value.filter((r) => r.star >= 4)
  if (activeTag.value === 2) return list.value.filter((r) => r.imgs.length > 0 || r.appends.some((a) => a.imgs.length))
  return list.value.filter((r) => (r.text || '').length > 20)
})

const cardLayout = computed(() => {
  let y = 620
  return shown.value.map((r) => {
    const appendTop = 240 + (r.imgs.length ? 172 : 0)
    const appendHeight = r.appends.reduce((sum, a) => {
      const lines = a.text ? Math.ceil(a.text.length / 32) : 0
      const body = 64 + lines * 39 + (a.imgs.length ? 118 : 0)
      return sum + body + 10
    }, 0)
    const height = appendTop + appendHeight + 72
    const item = { top: y, height, appendTop }
    y += height + 34
    return item
  })
})

function formatTime(t) {
  if (!t) return ''
  const d = new Date(t)
  if (Number.isNaN(d.getTime())) return String(t)
  const m = String(d.getMonth() + 1).padStart(2, '0')
  const day = String(d.getDate()).padStart(2, '0')
  const hh = String(d.getHours()).padStart(2, '0')
  const mm = String(d.getMinutes()).padStart(2, '0')
  return `${m}月${day}日 ${hh}:${mm}`
}

function splitImgs(v) {
  return (v || '').split(',').filter(Boolean)
}

function normalizeAppend(a) {
  return {
    id: a.id,
    text: a.content || '',
    time: formatTime(a.created_time || a.createdTime),
    imgs: splitImgs(a.images),
  }
}

async function load() {
  try {
    const data = await getMyComments({ pageNum: 1, pageSize: 50 })
    const rows = Array.isArray(data?.list) ? data.list : Array.isArray(data) ? data : []
    list.value = rows.map((c) => ({
      id: c.id,
      product: c.product_name || c.productName || `商品 ${c.product_id}`,
      time: formatTime(c.created_time || c.createdTime),
      star: c.star || 5,
      text: c.content || '',
      photo: c.product_image || c.productImage || '',
      imgs: splitImgs(c.images),
      likeCount: c.like_count || c.likeCount || 0,
      liked: Boolean(c.liked),
      appends: (Array.isArray(c.appends) ? c.appends : []).map(normalizeAppend),
    }))
  } catch {
    list.value = []
    showToast('评价加载失败')
  }
}

async function toggleLike(r) {
  const prevLiked = r.liked
  const prevCount = r.likeCount
  r.liked = !prevLiked
  r.likeCount = Math.max(0, prevCount + (prevLiked ? -1 : 1))
  try {
    const data = prevLiked ? await unlikeComment(r.id) : await likeComment(r.id)
    if (data) {
      r.likeCount = data.like_count ?? data.likeCount ?? r.likeCount
      r.liked = Boolean(data.liked)
    }
  } catch (err) {
    r.liked = prevLiked
    r.likeCount = prevCount
    showToast(err?.message || '操作失败')
  }
}

function openAppend(r) {
  appendTarget.value = r
  appendForm.value = { content: '', images: [] }
  appendShow.value = true
}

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
    fileInput.value = ''
    if (!files.length) return
    const room = maxPhotos - appendForm.value.images.length
    const picked = files.slice(0, room)
    if (!picked.length) {
      showToast('最多上传 ' + maxPhotos + ' 张照片')
      return
    }
    appendUploading.value = true
    try {
      for (const f of picked) {
        const data = await uploadFile('/upload/image', f)
        if (data?.url) appendForm.value.images.push(data.url)
      }
    } catch (err) {
      showToast(err?.message || '图片上传失败')
    } finally {
      appendUploading.value = false
    }
  })
  return fileInput
}

function pickAppendPhoto() {
  if (appendUploading.value) return
  ensureInput().click()
}

function removeAppendPhoto(k) {
  appendForm.value.images.splice(k, 1)
}

async function submitAppend() {
  if (appendSubmitting.value) return
  const target = appendTarget.value
  if (!target) return
  const content = appendForm.value.content.trim()
  const images = appendForm.value.images.join(',')
  if (!content && !images) {
    showToast('写点什么或者晒张图吧')
    return
  }
  appendSubmitting.value = true
  try {
    const data = await appendComment(target.id, { content, images })
    target.appends.push(normalizeAppend(data || { content, images, created_time: new Date().toISOString() }))
    appendShow.value = false
    showToast('追评已发布')
  } catch (err) {
    showToast(err?.message || '追评失败')
  } finally {
    appendSubmitting.value = false
  }
}

async function remove(r) {
  try {
    await deleteComment(r.id)
    list.value = list.value.filter((x) => x.id !== r.id)
    showToast('评价已删除')
  } catch (err) {
    showToast(err?.message || '删除失败')
  }
}

onMounted(load)
</script>

<style scoped src="../../styles/views/app/AppReviews.css"></style>