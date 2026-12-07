<template>
  <header class="topbar" :class="{ lifted }">
    <img class="logo" :src="brand.logo" :alt="brand.name" />
    <div class="brand">
      <span class="brand-name">{{ brand.name }}</span>
      <span class="brand-en">{{ brand.en }}</span>
    </div>

    <nav class="nav">
      <span
        v-for="n in navs"
        :key="n.path"
        class="nav-item"
        :class="{ on: activePath === n.path }"
        @click="$emit('nav', n.path)"
      >
        {{ n.label }}
        <i v-if="activePath === n.path" class="nav-line"></i>
      </span>
    </nav>

    <button class="user" type="button" title="我的" @click="goMe">
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7">
        <circle cx="12" cy="8.5" r="3.6" />
        <path d="M4.8 20c0-4 3.2-6.8 7.2-6.8s7.2 2.8 7.2 6.8" />
      </svg>
    </button>

    <button class="qr" type="button" @click="$emit('open-qr')">
      <IconQrCode />
    </button>

    <button class="download" type="button" @click="$emit('open-qr')">
      <span>下载 APP</span>
      <svg class="ico-arrow" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9">
        <path d="M5 12h13M13 6l6 6-6 6" />
      </svg>
    </button>
  </header>
</template>

<script setup>
import IconQrCode from '@/components/icons/IconQrCode.vue'
import { getToken } from '@/api/http'

const props = defineProps({
  brand: { type: Object, required: true },
  navs: { type: Array, required: true },
  activePath: { type: String, required: true },
  lifted: { type: Boolean, default: false },
})

const emit = defineEmits(['nav', 'open-qr'])

function goMe() {
  if (props.activePath === '/pc/me') return
  emit('nav', getToken() ? '/pc/me' : '/pc/login')
}
</script>

<style scoped src="../../styles/components/pc/SiteHeader.css"></style>