# MiYvTianJian

蜜语甜间 PC 端首页，基于 Vue 3 + Vite 构建，纯 JavaScript 项目（不含 TypeScript）。

## Recommended IDE Setup

[VS Code](https://code.visualstudio.com/) + [Vue (Official)](https://marketplace.visualstudio.com/items?itemName=Vue.volar) (and disable Vetur).

## Project Setup

```sh
pnpm install
```

### Compile and Hot-Reload for Development

```sh
pnpm dev
```

### Compile and Minify for Production

```sh
pnpm build
```

### Preview the Production Build

```sh
pnpm preview
```

## Customize configuration

See [Vite Configuration Reference](https://vite.dev/config/).

## 项目结构

```
src/
├── assets/
│   ├── bg/            装饰素材（底图、logo、贴纸、图标）
│   └── prod/          商品照片
├── router/index.js    路由配置
├── styles/theme.css   主题色变量与字体
├── views/PcDay.vue    PC 端首页
├── App.vue
└── main.js            应用入口
```