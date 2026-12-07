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
      <div class="adm-user">
        <div class="adm-avatar">甜</div>
        <span>甜小蜜</span>
        <el-icon class="caret"><ArrowDown /></el-icon>
      </div>
    </div>
  </header>
</template>

<script setup>
import { ref } from 'vue'
import { Bell, Search, ArrowDown } from '@element-plus/icons-vue'

const keyword = ref('')

defineProps({
  badge: { type: Number, default: 0 },
})

defineEmits(['open-service'])
</script>

<style scoped src="../../styles/components/admin/AdminTopbar.css"></style>