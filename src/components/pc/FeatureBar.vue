<template>
  <div class="feature-bar">
    <div
      v-for="f in features"
      :key="f.title"
      class="feature"
      :style="{ left: f.left - 88 + 'px' }"
    >
      <img :src="f.icon" class="feature-ico" :style="{ width: f.iw + 'px' }" alt="" />
      <div class="feature-text">
        <p class="feature-title">{{ f.title }}</p>
        <p class="feature-desc">{{ f.desc }}</p>
      </div>
    </div>
  </div>
</template>

<script setup>
defineProps({
  features: { type: Array, required: true },
})
</script>

<style scoped src="../../styles/components/pc/FeatureBar.css"></style>
