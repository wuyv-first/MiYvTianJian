# MiYvTianJian（前端）

蜜语甜间前端工程，基于 Vue 3 + Vite 构建，纯 JavaScript 项目（不含 TypeScript）。

技术备注：**原生 HTML + CSS 为主，部分功能使用 Element Plus 组件**（管理端与登录表单、上传等交互模块），移动端 APP 部分另使用 Vant。

## 技术栈

- Vue 3 + Vue Router + Pinia
- Vite
- 原生 HTML/CSS 手写样式（PC 端固定 1024×576 舞台 + 整体缩放）
- Element Plus（部分组件，按需自动引入）
- Vant（APP 端组件）
- Axios（接口请求封装于 `src/api/http.js`）

## 本地运行

```sh
pnpm install
pnpm dev
```

生产构建与预览：

```sh
pnpm build
pnpm preview
```

开发环境默认将 `/api`、`/images`、`/uploads` 代理到 `http://localhost:8080`（后端服务），见 `vite.config.js`。

## 目录结构

```
src/
├── api/               接口封装（按业务域拆分）
├── assets/            静态素材（背景、装饰、商品图）
├── components/        通用组件（admin / app / pc / icons）
├── composables/       组合式函数（购物车、聊天、舞台缩放、主题等）
├── constants/         业务常量（心情标签等）
├── data/              前端演示数据
├── layouts/           布局
├── router/            路由配置
├── stores/            Pinia 状态
├── styles/            样式（主题变量 + 组件/页面样式）
└── views/             页面
    ├── app/           APP 端页面
    ├── Pc*.vue        PC 端页面
    └── AdminMerchant.vue  商家管理端
```

## 说明

- 本地工具配置 `.spring-api-helper.json`（含 API Key）已通过 `.gitignore` 排除，不纳入版本管理。
- 设计参考图与交付文档位于 `MiYv/`，其中大体积图片/文档已排除，仅保留接口定义与数据库脚本等必要文件。