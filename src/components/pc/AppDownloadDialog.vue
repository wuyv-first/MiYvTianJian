<template>
  <el-dialog v-model="open" title="下载蜜语甜间 APP" width="340px" align-center>
    <div class="qr-body">
      <div class="qr-img">
        <IconQrCode />
      </div>
      <p class="qr-tip">打开手机扫码下载 APP<br />随时随地享受甜蜜时光</p>
    </div>
  </el-dialog>
</template>

<script setup>
import { computed } from 'vue'
import IconQrCode from '@/components/icons/IconQrCode.vue'

const props = defineProps({
  modelValue: { type: Boolean, default: false },
})

const emit = defineEmits(['update:modelValue'])

const open = computed({
  get: () => props.modelValue,
  set: (v) => emit('update:modelValue', v),
})
</script>

<style scoped src="../../styles/components/pc/AppDownloadDialog.css"></style>
