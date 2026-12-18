<template>
  <aside class="adm-side">
    <div class="side-brand">
      <img class="side-cup" :src="cupIcon" alt="" />
      <div class="side-title">蜜语甜间·商家</div>
      <div class="side-sub">甜 在 每 一 刻</div>
    </div>

    <nav class="side-menu">
      <div
        v-for="m in visibleMenus"
        :key="m.key"
        class="side-item"
        :class="{ on: activeMenu === m.key }"
        @click="$emit('update:activeMenu', m.key)"
      >
        <el-icon class="side-ic"><component :is="iconMap[m.icon]" /></el-icon>
        <span>{{ m.label }}</span>
        <span v-if="m.key === 'service' && unread" class="side-dot">{{ unread }}</span>
      </div>
    </nav>

    <img class="side-art" :src="sideArt" alt="" />
  </aside>
</template>

<script setup>
import { computed } from 'vue'
import { adminMenus as menus, adminIconMap as iconMap } from '@/data/admin'
import sideArt from '@/assets/deco/admin-side-art.png'
import cupIcon from '@/assets/deco/admin-cup.png'

const STAFF_MENUS = ['dashboard', 'orders', 'reviews', 'refunds', 'service']

const props = defineProps({
  activeMenu: { type: String, required: true },
  unread: { type: Number, default: 0 },
  role: { type: String, default: 'OWNER' },
})

const visibleMenus = computed(() =>
  props.role === 'OWNER' ? menus : menus.filter((m) => STAFF_MENUS.includes(m.key)),
)

defineEmits(['update:activeMenu'])
</script>

<style scoped src="../../styles/components/admin/AdminSidebar.css"></style>