# 活动 H5 前端

当前目录是活动 H5 的前端工程目录，按 `Vue 3 + Vite + TypeScript + Vue Router + Pinia + Vant 4` 组织。

## 开发命令

```powershell
npm install
npm run assets:psd
npm run dev
npm run build
npm run typecheck
```

## 目录约定

```text
src/
  app/                 应用装配、路由、守卫
  assets/styles/       设计 token、主题、动画、Vant 覆盖
  components/base/     通用基础组件
  components/business/ 活动业务视觉组件
  components/layout/   页面结构组件
  composables/         业务流程组合函数
  constants/           路由、页面清单、状态映射
  pages/               页面级组件
  services/            HTTP 与业务 API 模块
  stores/              Pinia 全局状态
  types/               领域类型
```

设计稿页面与工程页面的映射入口在 `src/constants/pageManifest.ts`。

PSD 资产导出：

```powershell
npm run assets:psd
```

该命令只读取 `../doc/设计稿/*.psd`，并导出运行所需图片到 `public/design-screens/`。
