import './styles/theme.css'
import './styles/mobile.css'
import 'element-plus/dist/index.css'
import 'vant/lib/index.css'
import './styles/element-theme.css'

import { createApp } from 'vue'
import { createPinia } from 'pinia'
import ElementPlus from 'element-plus'
import router from './router'
import App from './App.vue'
import { useTheme } from './composables/useTheme'

useTheme()

const app = createApp(App)
app.use(createPinia())
app.use(router)
app.use(ElementPlus)
app.mount('#app')