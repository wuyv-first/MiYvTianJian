<template>
  <div class="filters" :class="{ inline: inline }">
    <button
      v-for="f in filters"
      :key="f.label"
      class="filter"
      :class="{ on: f.active }"
      type="button"
      @click="$emit('pick', f.id)"
    >
      {{ f.label }}
    </button>
  </div>
</template>

<script setup>
defineProps({
  filters: { type: Array, required: true },
  inline: { type: Boolean, default: false },
})

defineEmits(['pick'])
</script>

<style scoped src="../../styles/components/pc/CategoryFilters.css"></style>