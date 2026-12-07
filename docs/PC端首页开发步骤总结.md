# 蜜语甜间 · PC 端首页开发步骤总结

> 页面入口：[PcDay.vue](../src/views/PcDay.vue)（133 行，只负责组装）
> 设计基准：[design1024.png](../.ref/design1024.png)（1024 × 576）

---

## 0. 一句话结论

这个页面由 **1 张干净纸面底图 + 7 个透明装饰贴纸 + 11 个区块组件** 组成。所有文字、商品、标签、按钮、图标都是真实 DOM，由 `data/` 里的数组渲染，可以随时改文案、改数据、改主题色，不需要重新做图。

页面入口 `PcDay.vue` 只有 133 行，里面没有一处坐标、没有一条数据、没有一个 SVG。

---

## 1. 明确设计基准

设计稿原图分辨率很高，但页面只需要在 PC 端展示一个固定比例的视觉舞台，所以第一步是**把设计稿归一到标准尺寸**，后续所有坐标都以这个尺寸为准。

| 项 | 取值 | 原因 |
|---|---|---|
| 舞台尺寸 | `1024 × 576` | 16:9，和设计稿等比，坐标计算方便 |
| 缩放方式 | `transform: scale()` | 任意窗口都能完整显示，不改布局 |
| 缩放算法 | `min(w / 1024, h / 576)` | 取较小值，保证不裁切 |
| 窄屏阈值 | `width < 1024` | 低于此宽度直接提示用 APP 访问 |

这段逻辑抽成了独立的 composable，[useStageScale.js](../src/composables/useStageScale.js)：

```js
export const STAGE_WIDTH = 1024
export const STAGE_HEIGHT = 576

export function useStageScale() {
  const scale = ref(1)
  const narrow = ref(false)

  function fit() {
    const w = window.innerWidth
    const h = window.innerHeight
    narrow.value = w < STAGE_WIDTH
    scale.value = Math.min(w / STAGE_WIDTH, h / STAGE_HEIGHT)
  }

  onMounted(() => {
    fit()
    window.addEventListener('resize', fit)
  })

  onBeforeUnmount(() => {
    window.removeEventListener('resize', fit)
  })

  return { scale, narrow }
}
```

**要点**：整个页面是一个 `1024 × 576` 的 `position: relative` 舞台，内部所有元素都用 `position: absolute` 定位。缩放只作用在最外层容器上，所以内部坐标永远是设计稿像素，不会因为窗口变化而错乱。

---

## 2. 素材分层策略（关键决策）

这是整个项目最重要的一次思路转变。

### 2.1 错误做法：整张图当背景

最初想的是「把设计稿的文字、卡片全部擦掉，留一张干净底图，再把整张图作为背景」。问题在于：

- OpenCV `inpaint` 大面积涂抹会留下明显的糊痕
- 邻域像素填充会把「今日推荐」这类文字复制成纹理残留
- 一旦要改文案，就得重新做图

### 2.2 正确做法：三层分离

```
┌─────────────────────────────────────────┐
│ 第 3 层  数据驱动 HTML（可改）            │  ← 文字/卡片/按钮/标签
├─────────────────────────────────────────┤
│ 第 2 层  装饰贴纸 PNG（不可改）           │  ← 樱花/桃子/花枝/纸胶带
├─────────────────────────────────────────┤
│ 第 1 层  干净纸面底图 base.png            │  ← 纯背景
└─────────────────────────────────────────┘
```

**判定标准**：这个元素将来会不会改文案、改数据、改状态？
- 会 → 必须是 HTML
- 不会，纯装饰 → 可以是贴纸 PNG

### 2.3 底图的生成方式

放弃「擦除 + 修补」，改成**程序化填充**：把所有功能区（通知条、导航、hero 文案、聊天卡片、商品卡片、底部栏）的矩形区域，用纸面噪声纹理直接覆盖。

```python
# 伪代码示意
for (x, y, w, h) in functional_areas:
    patch = paper_noise_texture(w, h, base_color)
    img[y:y+h, x:x+w] = patch
```

这样得到的 `base.png` 里，功能区是完全干净的纸面，不会有任何文字残留或涂抹痕迹。**代价是功能区的纸纹是程序生成的，和周围可能有轻微差异**——但因为它上面马上要盖 HTML 卡片，视觉上完全看不出。

### 2.4 贴纸透明通道提取

需要保留的装饰元素单独抠成 PNG（带 alpha）：

| 文件 | 用途 | 位置 |
|---|---|---|
| `logo-cup.png` | 品牌咖啡杯 logo | 顶栏左侧 |
| `chat-peach.png` | 聊天卡片右上角桃子 | 卡片内 |
| `chat-flower.png` | 聊天卡片底部花枝 | 卡片内 |
| `ico-leaf.png` | 底部「精选食材」图标 | 特色栏 |
| `ico-cup.png` | 底部「现萃现做」图标 | 特色栏 |
| `ico-heart.png` | 底部「甜蜜陪伴」图标 | 特色栏 |
| `ico-crown.png` | 底部「会员专享」图标 | 特色栏 |

提取方法：按背景色阈值生成 alpha mask，再裁到内容包围盒。

### 2.5 商品照片的标签清理

商品卡片照片上原本印着「经典必喝」「草莓控」「幸福加倍」这些标签。因为标签要改成 HTML（可改文案），所以照片上必须清掉。

做法不是硬擦除，而是：

1. 用标签**右侧的邻域水平条带**填充标签区域
2. 对填充结果做**垂直方向高斯模糊**，和上下自然融合
3. 保留边缘 1~2px 的渐变过渡，避免出现硬边界

最终得到 `photo1.png` ~ `photo3.png`，标签由 HTML 的 `.tag` 元素重新绘制。

---

## 3. 技术栈与工程配置

| 项 | 选择 |
|---|---|
| 框架 | Vue 3 `<script setup>` + **纯 JavaScript**（不使用 TypeScript） |
| 构建 | Vite |
| UI 库 | Element Plus（只用了 `ElDialog` 和 `ElMessage`） |
| 路由 | vue-router（`/pc`、`/pc/products`、`/pc/miyu`、`/pc/about` 都指向同一个组件） |
| 状态 | Pinia（已挂载，当前页面未用） |
| 字体 | `Ma Shan Zheng`（手写体标题）、`Noto Serif SC`（正文衬线）、`Cormorant Garamond`（英文） |
| 路径别名 | `@` → `src`（`vite.config.js` + `jsconfig.json` 两处都要配） |

字体通过 `@fontsource` 本地安装，不依赖外网 CDN：

```css
@import '@fontsource/ma-shan-zheng/400.css';
@import '@fontsource/noto-serif-sc/400.css';
/* ... */
```

主题色统一收在 `theme.css` 的 CSS 变量里：

```css
:root {
  --m-ink: #6b4436;
  --m-red: #b0453a;
  --m-page: #fcf2e6;
  --m-card: #fdf7f0;
  /* ... */
}
```

### 3.1 为什么是纯 JS

项目初期用的是 TypeScript，后来按要求转成了纯 JS。转换只做了三件事：

| 改动 | 改前 | 改后 |
|---|---|---|
| 脚本声明 | `<script setup lang="ts">` | `<script setup>` |
| 类型声明 | `interface Product { ... }` | 删除（运行时本来就不存在） |
| 类型标注 | `function send(text: string)`、`ref<Msg[]>([])` | 去掉 `: string` 和尖括号 |

**逻辑一行没变**。同时删掉了 6 个 TS 相关依赖和 3 个 tsconfig 文件。

### 3.2 jsconfig.json 的两个坑

转 JS 后编辑器会报两类误报，都要在 [jsconfig.json](../jsconfig.json) 里处理：

```json
{
  "compilerOptions": {
    "target": "ES2022",
    "module": "ESNext",
    "moduleResolution": "bundler",
    "checkJs": false,
    "paths": {
      "@/*": ["./src/*"]
    }
  },
  "include": ["src/**/*.js", "src/**/*.vue", "vite.config.js"],
  "exclude": ["node_modules", "dist"]
}
```

**坑一**：`??`（空值合并）是 ES2020 标准语法，不是 TS 语法。但不写 `target` 时 TS 语言服务默认按 ES5 校验，会误报「`??` 修饰符只能在 TypeScript 文件中使用」。加 `"target": "ES2022"` 即可。

**坑二**：`baseUrl` 在新版 TypeScript（6.0+）已弃用。删掉它，`paths` 的值改成 `./src/*` 相对路径。

### 3.3 关掉自动生成的 .d.ts

`unplugin-auto-import` 和 `unplugin-vue-components` 默认会在项目里生成 `auto-imports.d.ts`、`components.d.ts` 两个 TS 类型文件。只删文件不改配置，下次启动又会冒出来。必须在 `vite.config.js` 里显式关掉：

```js
AutoImport({
  resolvers: [ElementPlusResolver()],
  imports: ['vue', 'vue-router', 'pinia'],
  dts: false,
}),
Components({
  resolvers: [ElementPlusResolver()],
  dts: false,
}),
```

---

## 4. 项目结构：分层与拆分

### 4.1 第一版的问题：1126 行塞一个文件

页面第一版能跑、效果也对，但全部代码挤在 `PcDay.vue` 一个文件里，1126 行，包含：

- 所有数据（商品、导航、消息、特色栏）
- 所有逻辑（缩放、筛选、聊天、路由）
- 所有模板（8 个区块）
- 所有样式（约 700 行 CSS）
- 所有内联 SVG 图标

这种写法有三个实际危害：

| 问题 | 后果 |
|---|---|
| 改一个商品价格要滚到 1000 行找数据 | 容易改错、容易冲突 |
| 想复用聊天面板到别的页面 | 只能复制粘贴 |
| 纯数据/纯函数无法单测 | 必须挂载整个组件才能测 |

### 4.2 拆分原则：按「变化原因」分，不按「代码类型」分

常见错误是按 `<script>` / `<template>` / `<style>` 拆，那样每个组件还是被切成三份，没解决问题。正确做法是按**谁会因为什么原因改动**来分：

| 层 | 职责 | 什么情况下改它 | 依赖 Vue？ |
|---|---|---|---|
| `data/` | 纯数据 + 纯函数 | 改文案、加商品、调排序规则 | 否 |
| `composables/` | 响应式状态逻辑 | 换接口、改交互规则 | 是 |
| `components/icons/` | 原子图标 | 换图标形状 | 是（仅模板） |
| `components/pc/` | 单个 UI 区块 | 调某块布局、样式 | 是 |
| `views/` | 页面组装 | 加板块、删板块 | 是 |

### 4.3 拆分后的结构

```
src/
├── assets/
│   ├── bg/                         底图 + 7 个装饰贴纸
│   └── prod/                       photo1~3.png
│
├── data/                           ① 数据层（不含 Vue 代码）
│   ├── site.js                     品牌、导航、hero 文案
│   ├── products.js                 商品数据 + 筛选/布局纯函数
│   ├── features.js                 底部特色栏
│   └── chat.js                     初始消息、快捷标签
│
├── composables/                    ② 逻辑层
│   ├── useStageScale.js            舞台缩放 + 窄屏判断
│   ├── useChat.js                  消息状态与发送
│   └── useProductFilter.js         商品分类筛选
│
├── components/
│   ├── icons/                      ③ 原子图标
│   │   ├── IconHeart.vue           被 5 处复用
│   │   ├── IconClose.vue
│   │   └── IconQrCode.vue          被 2 处复用
│   └── pc/                         ④ 区块组件
│       ├── StageCanvas.vue         1024×576 舞台 + 底图
│       ├── NoticeBar.vue           通知条
│       ├── SiteHeader.vue          顶栏
│       ├── HeroBlock.vue           主视觉文案
│       ├── ChatPanel.vue           聊天卡片
│       ├── SectionTitle.vue        今日推荐标题
│       ├── CategoryFilters.vue     分类筛选
│       ├── ProductCard.vue         单个商品卡片
│       ├── FeatureBar.vue          底部特色栏
│       ├── NarrowHint.vue          窄屏提示
│       └── AppDownloadDialog.vue   二维码弹窗
│
├── router/index.js
├── styles/theme.css
├── views/PcDay.vue                 ⑤ 页面组装（133 行）
├── App.vue
└── main.js
```

### 4.4 拆分带来的 5 个具体改进

**① 布局公式从组件里抽成纯函数**

原来卡片位置计算藏在 `computed` 里，现在放在 [products.js](../src/data/products.js)，不依赖 Vue，可以直接在 Node 里跑单元测试：

```js
const CARD_LEFT = 381
const CARD_WIDTH = 193
const CARD_STEP = 189
const SLOT_COUNT = 3

export function layoutProducts(list) {
  const n = list.length
  const offset = (SLOT_COUNT - n) * (CARD_STEP / 2)
  return list.map((p, i) => ({
    ...p,
    left: CARD_LEFT + offset + i * CARD_STEP,
    width: CARD_WIDTH,
  }))
}

export function filterProducts(category) {
  if (category === '全部') return allProducts
  return allProducts.filter((p) => p.cats.includes(category))
}
```

**② 自动滚动从「调用方手动触发」改成「组件内部监听」**

原来 `send()` 里手动调 `nextTick(scrollBottom)`。现在 [ChatPanel.vue](../src/components/pc/ChatPanel.vue) 自己监听消息数量：

```js
watch(
  () => props.messages.length,
  () => {
    nextTick(() => {
      const el = listRef.value
      if (el) el.scrollTop = el.scrollHeight
    })
  },
)
```

好处：不管消息是本地发送、接口返回还是外部注入，只要数量变了就自动滚，逻辑和调用方解耦。

**③ 图标去重**

`IconHeart` 被 hero、聊天标题、消息气泡、商品标签、今日推荐标题 5 处使用。原来每处都复制一遍 SVG path，现在只写一份：

```vue
<IconHeart class="chat-heart" />
```

父组件通过 `:deep(svg)` 控制尺寸，因为 `<svg>` 在子组件内部，scoped 样式默认穿不进去。

**④ 弹窗用 computed 做双向绑定**

[AppDownloadDialog.vue](../src/components/pc/AppDownloadDialog.vue) 不直接改 `modelValue`，而是用 getter/setter 桥接，这是 Vue 3 `v-model` 的标准做法：

```js
const open = computed({
  get: () => props.modelValue,
  set: (v) => emit('update:modelValue', v),
})
```

父组件写 `<AppDownloadDialog v-model="qrOpen" />` 即可。

**⑤ 输入框数据流保持单向**

`ChatPanel` 内部不持有输入状态，只透传：

```vue
<input :value="modelValue" @input="$emit('update:modelValue', $event.target.value)" />
```

父组件 `v-model="draft"`，状态始终只有一份。

---

## 5. 页面骨架

拆分后 [PcDay.vue](../src/views/PcDay.vue) 的全部模板只有这些：

```vue
<div class="page">
  <div v-if="!narrow" class="viewport">
    <StageCanvas :scale="scale">
      <transition name="pop">
        <NoticeBar v-if="noticeOpen" @close="noticeOpen = false" />
      </transition>

      <SiteHeader
        :brand="brand"
        :navs="navs"
        :active-path="activePath"
        :lifted="!noticeOpen"
        @nav="goNav"
        @open-qr="qrOpen = true"
      />

      <HeroBlock :hero="hero" :lifted="!noticeOpen" />

      <ChatPanel v-model="draft" :messages="messages" :chips="chips" @send="send" />

      <SectionTitle />
      <CategoryFilters :filters="filters" @pick="pickFilter" />

      <ProductCard
        v-for="p in products"
        :key="p.name"
        :photo="p.photo"
        :tag="p.tag"
        :name="p.name"
        :desc="p.desc"
        :price="p.price"
        :note="p.note"
        :left="p.left"
        :width="p.width"
        @order="orderApp"
      />

      <FeatureBar :features="features" />
    </StageCanvas>
  </div>

  <NarrowHint v-else />

  <AppDownloadDialog v-model="qrOpen" />
</div>
```

脚本部分只做三件事：取数据、取逻辑、连线：

```js
const { scale, narrow } = useStageScale()
const { messages, draft, chips, send } = useChat()
const { filters, products, pickFilter } = useProductFilter()

const noticeOpen = ref(true)
const qrOpen = ref(false)

const activePath = computed(() => {
  const hit = navs.find((n) => route.path === n.path)
  return hit ? hit.path : '/pc'
})

function goNav(path) {
  if (route.path !== path) router.push(path)
}
```

### 5.1 各区块基准坐标

这些坐标全部来自设计稿测量，一次性确定后**硬编码在对应组件的 CSS 里**，不再动态测量：

| 区块 | 组件 | left | top | 尺寸 |
|---|---|---|---|---|
| 通知条 | `NoticeBar` | 320 | 3 | 390 × 31 |
| 顶栏 | `SiteHeader` | 88 | 31 | 870 × 51 |
| 顶栏导航 | `SiteHeader` | 307 | 16 | 高 20，gap 22 |
| 二维码按钮 | `SiteHeader` | 711 | 15 | 20 × 20 |
| 下载按钮 | `SiteHeader` | 751 | 9 | 102 × 31 |
| Hero 第一行 | `HeroBlock` | 132 | 95 | 字号 46px |
| Hero 第二行 | `HeroBlock` | 232 | 138 | 字号 46px |
| Hero 副标题 | `HeroBlock` | 144 | 198 | 字号 19px |
| Hero 波浪线 | `HeroBlock` | 142 | 228 | 318 × 10 |
| 聊天卡片 | `ChatPanel` | 78 | 243 | 294 × 247 |
| 今日推荐 | `SectionTitle` | 401 | 248 | — |
| 筛选按钮 | `CategoryFilters` | 722 | 256 | 高 24，gap 9 |
| 商品卡片 | `ProductCard` | 381 / 570 / 757 | 285 | 193 × 215 |
| 底部特色栏 | `FeatureBar` | 88 | 501 | 656 × 70，圆角 35 |

---

## 6. 数据驱动改造

这一步是把「画出来的图」变成「渲染出来的页面」的核心。

### 6.1 品牌与导航

[site.js](../src/data/site.js)：

```js
export const brand = {
  name: '蜜语甜间',
  en: 'MIYU SWEET TIME',
  logo: logoCup,
}

export const navs = [
  { label: '首页', path: '/pc' },
  { label: '全部商品', path: '/pc/products' },
  { label: '蜜语', path: '/pc/miyu' },
  { label: '关于我们', path: '/pc/about' },
]

export const hero = {
  lines: ['生活有点甜，', '好在有蜜语'],
  sub: '每一口甜蜜，都是生活的温柔奖励',
}
```

当前高亮项由路由推导，不额外维护状态：

```js
const activePath = computed(() => {
  const hit = navs.find((n) => route.path === n.path)
  return hit ? hit.path : '/pc'
})
```

### 6.2 商品数据 + 分类筛选

商品带 `cats` 分类标签，筛选和布局各是一个纯函数（见 4.4 ①）。组合逻辑放在 [useProductFilter.js](../src/composables/useProductFilter.js)：

```js
export function useProductFilter() {
  const activeFilter = ref('全部')

  const filters = computed(() =>
    productCategories.map((label) => ({
      label,
      active: activeFilter.value === label,
    })),
  )

  const products = computed(() => layoutProducts(filterProducts(activeFilter.value)))

  function pickFilter(label) {
    activeFilter.value = label
  }

  return { activeFilter, filters, products, pickFilter, total: allProducts.length }
}
```

`left` 的公式含义：3 张卡片时基准是 381，每少一张就整体右移半个卡宽 + 半个间距（94.5px），保持视觉居中。

### 6.3 聊天消息

[chat.js](../src/data/chat.js) 只放初始数据：

```js
export const initialMessages = [
  { from: 'bot', text: '今天想喝点什么呢？', heart: true },
  { from: 'me', text: '来一杯蜜桃乌龙吧，清甜又治愈！' },
]

export const quickChips = ['今天喝什么好？', '推荐一款甜品吧', '有没有低糖的？']
```

状态逻辑在 [useChat.js](../src/composables/useChat.js)：

```js
export function useChat() {
  const messages = ref([...initialMessages])
  const draft = ref('')

  const chips = computed(() => quickChips)

  function send(text) {
    const t = (text ?? draft.value).trim()
    if (!t) {
      ElMessage({ message: '先输入想问的内容吧', type: 'info', plain: true })
      return
    }
    messages.value.push({ from: 'me', text: t })
    draft.value = ''
  }

  return { messages, draft, chips, send }
}
```

`send()` 同时服务三个入口：输入框回车、发送按钮、快捷标签点击——因为它们都把文本作为参数传进来。

### 6.4 底部特色栏

[features.js](../src/data/features.js)：

```js
export const features = [
  { icon: icoLeaf, title: '精选食材', desc: '严选优质食材，自然安心', left: 130, iw: 31 },
  { icon: icoCup, title: '现萃现做', desc: '新鲜现萃，保留自然风味', left: 283, iw: 37 },
  { icon: icoHeart, title: '甜蜜陪伴', desc: '每一口都是温柔的治愈', left: 436, iw: 31 },
  { icon: icoCrown, title: '会员专享', desc: '专属福利，甜蜜加倍', left: 578, iw: 35 },
]
```

图标是贴纸 PNG（尺寸各不同，所以单独给 `iw`），标题和描述是 HTML 文字。

---

## 7. 交互实现细节

### 7.1 通知条关闭 → 头部与 Hero 上移

通知条关掉后，顶栏和 hero 不该留着空白。做法是给顶栏和 hero 都传 `lifted`，靠 CSS `transition` 平滑过渡：

```css
.topbar {
  transition: top 0.28s ease;
}
.topbar.lifted {
  top: 15px;
}

.hero {
  transition: top 0.28s ease;
}
.hero.lifted {
  top: -16px;
}
```

```vue
<SiteHeader ... :lifted="!noticeOpen" />
<HeroBlock :hero="hero" :lifted="!noticeOpen" />
```

**注意**：`hero` 本身 `height: 0`，它的子元素用绝对定位撑开，所以给父级加 `top` 位移就能整体移动，不用逐个改子元素坐标。

### 7.2 图标全部用内联 SVG

二维码、爱心、锁、箭头、笔记本这些图标没有用图片，而是手写 SVG path。好处：

- 颜色由 `currentColor` 控制，跟随主题色
- 任意缩放不糊
- 不增加图片请求

复用的图标已抽成组件（见 4.4 ③）。

### 7.3 消息列表自动滚到底

由 `ChatPanel` 内部 `watch` 监听消息数量实现（见 4.4 ②），必须放在 `nextTick` 里，等 DOM 更新完再滚。

### 7.4 订单按钮的提示

PC 端不支持下单，点击后弹 Element Plus 的 `ElMessage`：

```js
function orderApp() {
  ElMessage({ message: 'PC 端暂不支持下单，请使用手机 APP 下单', type: 'warning', plain: true })
}
```

---

## 8. 验证与微调流程

页面写完后，用 Playwright 驱动本机 Edge 无头浏览器截图核对，而不是继续做像素测量。

```bash
node <skill>/scripts/screenshot.mjs \
  --url "http://localhost:5173/" \
  --out "shots/pc-day.png" \
  --width 1440 --height 900 \
  --goto-wait networkidle --wait 800
```

### 8.1 验证清单

| 场景 | 操作 | 预期 |
|---|---|---|
| 首屏布局 | 直接截图 | 各区块位置与设计稿一致 |
| 通知条关闭 | `--click ".notice-close"` | 顶栏和 hero 上移，动画平滑 |
| 导航切换 | `--click ".nav-item:nth-child(3)"` | 跳转 `/pc/miyu`，下划线跟随 |
| 分类筛选 | `--click ".filter:nth-child(2)"` | 只剩 1 张卡片并居中 |
| 低糖筛选 | `--click ".filter:nth-child(4)"` | 剩 2 张卡片并居中 |
| 聊天发送 | `--fill ".inp=..." --press Enter` | 追加气泡并滚到底 |
| 快捷标签 | `--click ".chip:nth-child(3)"` | 追加对应消息 |
| 二维码弹窗 | `--click ".qr"` | 弹窗出现 |
| 窄屏 | `--width 800` | 显示"请使用手机 APP"提示 |

### 8.2 实际做过的几处微调

截图对比后调整的具体数值：

| 调整项 | 改前 | 改后 |
|---|---|---|
| 通知条宽度 | 344 × 27，left 342 | 390 × 31，left 320 |
| Hero 字号 | 49px | 46px |
| Hero 第二行 left | 200 | 232 |
| Hero 副标题字号 | 16px | 19px，letter-spacing 1.2px |
| 聊天标题字号 | 25px | 30px |
| 底部特色栏各图标 left | 118 / 271 / 424 / 566 | 130 / 283 / 436 / 578 |

**经验**：这类微调一轮截图就能看出来，不要为了 2px 反复截图测量——先出一版完整的，再整体对比调整。

### 8.3 拆分后必须重跑一次回归

组件拆分属于结构性重构，虽然没有改视觉效果，但必须验证「拆完和拆前完全一致」：

| 检查 | 方法 |
|---|---|
| 首屏像素对比 | 拆分前后各截一张，逐区块肉眼比对 |
| 5 个交互 | 按 8.1 清单逐条点一遍 |
| 构建 | `pnpm build` 通过 |
| 诊断 | 编辑器无错误 |

---

## 9. 清理与构建验证

### 9.1 清理内容

| 类别 | 处理 |
|---|---|
| `.ref/` 临时 Python 脚本（m27x~m29x 共 20+ 个） | 删除，只留 `design1024.png` |
| `.ref/` 中间截图（b_*.png、v_*.png 等） | 删除 |
| 脚手架自带组件 `HelloWorld.vue`、`TheWelcome.vue`、`WelcomeItem.vue`、`icons/` | 删除 |
| `shots/` 截图目录 | 删除 |
| `dist/` 构建产物 | 删除 |
| `_tmp_vue_guide.md` | 删除 |
| 6 个 TS 相关 devDependencies | 卸载（连带清掉 31 个包） |
| `tsconfig.json` / `tsconfig.app.json` / `tsconfig.node.json` / `env.d.ts` | 删除 |
| `auto-imports.d.ts` / `components.d.ts` | 删除，并在 `vite.config.js` 里 `dts: false` 防止再生 |

### 9.2 最终资产清单

```
src/assets/
├── bg/
│   ├── base.png          干净纸面底图
│   ├── logo-cup.png      品牌 logo
│   ├── chat-peach.png    聊天区桃子贴纸
│   ├── chat-flower.png   聊天区花枝贴纸
│   ├── ico-leaf.png      特色栏图标
│   ├── ico-cup.png
│   ├── ico-heart.png
│   └── ico-crown.png
└── prod/
    ├── photo1.png        焦糖奶茶（标签已清理）
    ├── photo2.png        草莓奶油蛋糕
    └── photo3.png        焦糖布丁
```

### 9.3 质量检查

```bash
pnpm build      # vite build，通过
```

纯 JS 项目已移除 `type-check` 脚本和 `vue-tsc`，不再有类型检查步骤。编辑器错误由 `jsconfig.json` + Volar 提供。

---

## 10. 踩过的坑与经验

### 10.1 陷入「反复测量」的死循环

**现象**：花了一整天反复截图、放大裁剪、像素扫描、写测量脚本，却一行页面代码都没写出来。

**原因**：把「还原度」当成必须先解决的问题，试图通过精确测量保证一次写对。

**正确做法**：
1. 先定一个**基准**（1024 × 576 舞台）
2. 一次性量出所有区块边界（一轮就够）
3. **立刻写出完整页面**
4. 用浏览器截图整体对比，再统一微调

测量是手段，不是目的。设计稿坐标差 3px 用肉眼根本看不出来，但少写一天代码的代价是实实在在的。

### 10.2 不要用 inpaint 擦大面积区域

`cv2.inpaint` 适合修补小面积瑕疵（比如一道划痕）。拿它擦整块功能区，会得到一片糊掉的色块。大面积区域应该用**程序化纹理填充**。

### 10.3 硬擦除会留边界

商品照片上的标签区域，如果用矩形直接覆盖纯色，会看到明显的方块边界。必须用**邻域内容填充 + 模糊融合**。

### 10.4 该用浏览器工具就用

判断元素位置有两个途径：
- 截图 + 像素测量（慢，容易陷入循环）
- 浏览器 F12 开发者工具直接看 `getBoundingClientRect()`（快，精确）

后者才是正解。截图的用途是**验证整体视觉效果**，不是用来量坐标的。

### 10.5 分层原则要早定

如果一开始就确定「文字和功能元素必须是 HTML，只有纯装饰才是贴纸」，就不会走「整张图当背景」的弯路，也不会反复重做底图。

### 10.6 「先能跑」不等于「写完」

第一版单文件 1126 行是合理的选择——**先跑通比先拆好更重要**。但跑通之后必须补上结构，否则后面每加一个功能都在给这个文件续命。

拆分的正确时机：**第一次需要复用它里面的东西时**。比如想在别的页面用聊天面板、想单测卡片布局公式，这时拆分才有明确目标。如果只是「听说应该拆」就拆，容易拆出更碎、更难懂的代码。

### 10.7 拆完必须重跑回归

结构重构没有改视觉，但风险恰恰在这里——很容易在传参、`:deep()`、`v-model` 这些接缝处出错。**拆完和拆前各截一张图对比**，比看代码可靠得多。

---

## 11. 后续可做的事

| 优先级 | 事项 |
|---|---|
| 高 | 聊天区接入真实对话接口（改 `useChat` 的 `send` 即可） |
| 高 | 商品数据接 API（把 `data/products.js` 换成请求，`composables` 不用动） |
| 中 | 夜间版页面（MiYv 目录有对应夜间设计稿，`components/pc/` 可复用） |
| 中 | 商品卡片 hover 动效、加购动画 |
| 中 | 加 `api/` 目录封装请求 |
| 低 | 移动端页面（当前窄屏只做提示） |
| 低 | 路由拆分，让 `/pc/products`、`/pc/miyu` 有独立内容 |

---

## 附：启动命令

```bash
pnpm install     # 安装依赖
pnpm dev         # 启动开发服务器（默认 http://localhost:5173/）
pnpm build       # 生产构建
pnpm preview     # 预览构建产物
```