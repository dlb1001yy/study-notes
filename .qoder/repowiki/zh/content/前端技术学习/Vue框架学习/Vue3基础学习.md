# Vue3基础学习

<cite>
**本文引用的文件**
- [vue3快速入门系列 —— 基础.md](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md)
- [vue3文档学习.md](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3文档学习.md)
- [vue3本地运行错误集.md](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3本地运行错误集.md)
- [TypeScript语法详解.md](file://前端笔记/前端框架/vue/TypeScript学习汇总/TypeScript语法详解.md)
- [vue2文档学习.md](file://前端笔记/前端框架/vue/VUE2学习汇总/vue2文档学习.md)
- [Vue(八) localStorage、组件的自定义事件、Todo案例修改.md](file://前端笔记/前端框架/vue/VUE2学习汇总/Vue(八) localStorage、组件的自定义事件、Todo案例修改.md)
- [Vue-QRCode 使用教程-CSDN博客.md](file://前端笔记/前端框架/vue/VUE组件汇总/ Vue-QRCode 使用教程-CSDN博客.md)
- [npmrc 配置文件.md](file://前端笔记/前端框架/vue/VUE配置学习/npmrc 配置文件.md)
</cite>

## 目录
1. [引言](#引言)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构总览](#架构总览)
5. [详细组件分析](#详细组件分析)
6. [依赖分析](#依赖分析)
7. [性能考虑](#性能考虑)
8. [故障排查指南](#故障排查指南)
9. [结论](#结论)
10. [附录](#附录)

## 引言
本学习指南面向零基础到入门阶段的读者，系统梳理 Vue3 相比 Vue2 的重大改进与新特性，重点围绕 Composition API（ref、reactive、computed、watch/watchEffect）、响应式系统与性能优化、生命周期钩子与模板语法改进、项目创建与配置、TypeScript 集成与现代化工具链，辅以常见问题与最佳实践，帮助你从入门到熟练掌握 Vue3 的基础与实战。

## 项目结构
本仓库中与 Vue3 学习相关的资料主要集中在“前端笔记/前端框架/vue”目录下，包含：
- Vue3 学习汇总：包含从项目创建、基础 API 使用到生命周期、TypeScript 集成、组件通信等系统性内容
- Vue2 学习汇总：用于对比 Vue2 的生命周期、组件通信、本地存储等基础概念
- TypeScript 学习汇总：涵盖 TypeScript 基础语法、接口、泛型、模块等，支撑 Vue3 的类型安全
- 组件汇总：展示 Vue3 生态组件的使用方式
- 配置学习：npmrc 等工具配置，支撑依赖安装与发布

```mermaid
graph TB
subgraph "Vue3 学习"
A["vue3快速入门系列 —— 基础.md"]
B["vue3文档学习.md"]
C["vue3本地运行错误集.md"]
end
subgraph "Vue2 对比"
D["vue2文档学习.md"]
E["Vue(八) localStorage、组件的自定义事件、Todo案例修改.md"]
end
subgraph "TypeScript"
F["TypeScript语法详解.md"]
end
subgraph "生态与配置"
G["Vue-QRCode 使用教程-CSDN博客.md"]
H["npmrc 配置文件.md"]
end
A --> B
A --> C
D --> E
A --> F
A --> G
A --> H
```

图表来源
- [vue3快速入门系列 —— 基础.md:1-2304](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1-L2304)
- [vue3文档学习.md:1-182](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3文档学习.md#L1-L182)
- [vue3本地运行错误集.md:1-74](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3本地运行错误集.md#L1-L74)
- [vue2文档学习.md:1-830](file://前端笔记/前端框架/vue/VUE2学习汇总/vue2文档学习.md#L1-L830)
- [Vue(八) localStorage、组件的自定义事件、Todo案例修改.md](file://前端笔记/前端框架/vue/VUE2学习汇总/ Vue(八) localStorage、组件的自定义事件、Todo案例修改.md#L1-L359)
- [TypeScript语法详解.md:1-353](file://前端笔记/前端框架/vue/TypeScript学习汇总/TypeScript语法详解.md#L1-L353)
- [Vue-QRCode 使用教程-CSDN博客.md:1-76](file://前端笔记/前端框架/vue/VUE组件汇总/ Vue-QRCode 使用教程-CSDN博客.md#L1-L76)
- [npmrc 配置文件.md:1-232](file://前端笔记/前端框架/vue/VUE配置学习/npmrc 配置文件.md#L1-L232)

章节来源
- [vue3快速入门系列 —— 基础.md:1-2304](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1-L2304)
- [vue3文档学习.md:1-182](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3文档学习.md#L1-L182)

## 核心组件
本节聚焦 Vue3 的核心能力与基础 API，帮助你建立“从零到一”的认知框架。

- 项目创建与脚手架
  - 推荐使用 Vite 创建 Vue3 项目，具备更快的冷启动与热更新体验
  - 也可使用 npm create vue@latest 交互式创建，支持 TypeScript、JSX、路由、状态管理、测试、ESLint 等可选特性
  - 本地运行常见问题：Node 版本过低导致的语法错误，需升级到 Node 16+ 或 18+

- 响应式系统与 API
  - ref：用于基本类型与对象的响应式包装，模板中使用时无需 .value
  - reactive：用于对象/数组的响应式包装，深层对象天然响应，但整体替换会丢失响应性
  - computed：计算属性，支持 getter/setter
  - watch/watchEffect：监听响应式数据变化，watchEffect 自动追踪依赖，适合副作用逻辑

- 组合式 API（Composition API）
  - setup：组合式 API 的入口，替代 Vue2 的 beforeCreate/created 合并
  - defineProps/defineExpose：宏函数，无需显式引入，用于接收 props 与暴露内部属性/方法
  - 生命周期钩子：onBeforeMount/onMounted/onBeforeUpdate/onUpdated/onBeforeUnmount/onUnmounted

- 模板与组件
  - 单文件组件（SFC）：模板、脚本、样式分离，<script setup> 简化组合式 API 使用
  - 组件通信：props（含类型约束与默认值）、自定义事件（$emit）、provide/inject
  - 多根节点：支持多个根节点，便于结构化布局

- TypeScript 集成
  - 在 Vue3 中使用 TypeScript，结合泛型、接口、类型别名等，提升类型安全
  - 在 SFC 中通过 lang="ts" 与 defineProps/defineExpose 等宏函数获得良好类型体验

章节来源
- [vue3快速入门系列 —— 基础.md:22-160](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L22-L160)
- [vue3快速入门系列 —— 基础.md:707-1010](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L707-L1010)
- [vue3快速入门系列 —— 基础.md:1126-1310](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1126-L1310)
- [vue3快速入门系列 —— 基础.md:1573-1634](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1573-L1634)
- [vue3快速入门系列 —— 基础.md:1638-1724](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1638-L1724)
- [vue3快速入门系列 —— 基础.md:1726-1790](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1726-L1790)
- [vue3快速入门系列 —— 基础.md:1792-1945](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1792-L1945)
- [vue3快速入门系列 —— 基础.md:1947-2132](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1947-L2132)
- [vue3文档学习.md:67-182](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3文档学习.md#L67-L182)
- [TypeScript语法详解.md:1-353](file://前端笔记/前端框架/vue/TypeScript学习汇总/TypeScript语法详解.md#L1-L353)

## 架构总览
下图从“项目创建—构建工具—响应式系统—组件与生命周期—TypeScript 集成—生态组件—配置管理”的维度，展示 Vue3 学习的关键路径与相互关系。

```mermaid
graph TB
subgraph "项目与工具"
S1["Vite 脚手架<br/>npm create vue@latest"]
S2["开发服务器与 HMR"]
S3["构建与打包"]
end
subgraph "响应式与组合式 API"
R1["ref/响应式包装"]
R2["reactive/对象响应式"]
R3["computed/计算属性"]
R4["watch/watchEffect/监听"]
R5["setup/组合式入口"]
end
subgraph "组件与生命周期"
C1["单文件组件 SFC"]
C2["defineProps/defineExpose"]
C3["生命周期钩子"]
end
subgraph "TypeScript 集成"
T1["lang='ts'"]
T2["接口/泛型/类型别名"]
end
subgraph "生态与配置"
E1["Vue-QRCode 等生态组件"]
E2[".npmrc 镜像与发布配置"]
end
S1 --> S2 --> S3
S3 --> R1
S3 --> R2
S3 --> R3
S3 --> R4
S3 --> R5
R5 --> C1
C1 --> C2
C1 --> C3
C1 --> T1
T1 --> T2
C1 --> E1
S1 --> E2
```

图表来源
- [vue3快速入门系列 —— 基础.md:22-160](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L22-L160)
- [vue3快速入门系列 —— 基础.md:707-1010](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L707-L1010)
- [vue3快速入门系列 —— 基础.md:1126-1310](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1126-L1310)
- [vue3快速入门系列 —— 基础.md:1573-1634](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1573-L1634)
- [vue3快速入门系列 —— 基础.md:1726-1790](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1726-L1790)
- [vue3快速入门系列 —— 基础.md:1792-1945](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1792-L1945)
- [vue3快速入门系列 —— 基础.md:1947-2132](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1947-L2132)
- [Vue-QRCode 使用教程-CSDN博客.md:12-46](file://前端笔记/前端框架/vue/VUE组件汇总/ Vue-QRCode 使用教程-CSDN博客.md#L12-L46)
- [npmrc 配置文件.md:24-139](file://前端笔记/前端框架/vue/VUE配置学习/npmrc 配置文件.md#L24-L139)

## 详细组件分析

### 响应式系统与 API：ref、reactive、computed、watch/watchEffect
- ref
  - 用于基本类型与对象的响应式包装，模板中使用时无需 .value
  - 与 reactive 的区别：ref 可包装基本类型，reactive 仅能包装对象/数组
  - 建议：对象场景优先使用 reactive，基本类型使用 ref
- reactive
  - 对象/数组天然响应，深层属性变更可被追踪
  - 整体替换对象会丢失响应性，应使用 Object.assign 合并
- computed
  - 计算属性，支持 getter/setter，减少模板中的复杂表达式
- watch/watchEffect
  - watch：监听 ref/reactive/Getter/数组，支持 deep/immediate
  - watchEffect：自动追踪依赖，适合副作用逻辑（如请求、日志）

```mermaid
flowchart TD
Start(["开始"]) --> Decide["选择响应式 API"]
Decide --> |基本类型| UseRef["使用 ref 包装"]
Decide --> |对象/数组| UseReactive["使用 reactive 包装"]
UseRef --> Computed["计算属性 computed"]
UseReactive --> Computed
Computed --> Watch["监听 watch/watchEffect"]
Watch --> End(["结束"])
```

图表来源
- [vue3快速入门系列 —— 庩础.md:707-1010](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L707-L1010)
- [vue3快速入门系列 —— 基础.md:1126-1310](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1126-L1310)
- [vue3快速入门系列 —— 基础.md:1573-1634](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1573-L1634)

章节来源
- [vue3快速入门系列 —— 基础.md:707-1010](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L707-L1010)
- [vue3快速入门系列 —— 基础.md:1126-1310](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1126-L1310)
- [vue3快速入门系列 —— 基础.md:1573-1634](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1573-L1634)

### 组合式 API：setup、defineProps、defineExpose、生命周期钩子
- setup
  - 组合式 API 的入口，替代 beforeCreate/created 合并
  - 可直接返回渲染函数或对象，简化逻辑组织
- defineProps/defineExpose
  - 宏函数，无需显式引入，用于接收 props 与暴露内部属性/方法
  - 支持类型约束与默认值（withDefaults）
- 生命周期钩子
  - onBeforeMount/onMounted/onBeforeUpdate/onUpdated/onBeforeUnmount/onUnmounted
  - 与父组件生命周期顺序一致，便于理解组件树的挂载/更新/卸载流程

```mermaid
sequenceDiagram
participant Parent as "父组件"
participant Child as "子组件"
participant Hooks as "生命周期钩子"
Parent->>Child : 挂载子组件
Hooks->>Hooks : onBeforeMount
Hooks->>Hooks : onMounted
Parent->>Child : 触发更新
Hooks->>Hooks : onBeforeUpdate
Hooks->>Hooks : onUpdated
Parent->>Child : 卸载子组件
Hooks->>Hooks : onBeforeUnmount
Hooks->>Hooks : onUnmounted
```

图表来源
- [vue3快速入门系列 —— 基础.md:1947-2132](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1947-L2132)

章节来源
- [vue3快速入门系列 —— 基础.md:1947-2132](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1947-L2132)

### 模板与组件：单文件组件、多根节点、组件通信
- 单文件组件（SFC）
  - 模板、脚本、样式分离，<script setup> 简化组合式 API 使用
- 多根节点
  - 支持多个根节点，便于结构化布局与样式作用域
- 组件通信
  - props：父传子，支持类型约束与默认值
  - 自定义事件：子向父传递数据（$emit）
  - provide/inject：跨层级传递数据

章节来源
- [vue3文档学习.md:67-182](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3文档学习.md#L67-L182)
- [Vue(八) localStorage、组件的自定义事件、Todo案例修改.md:81-315](file://前端笔记/前端框架/vue/VUE2学习汇总/ Vue(八) localStorage、组件的自定义事件、Todo案例修改.md#L81-L315)

### TypeScript 集成：类型安全与开发体验
- 在 Vue3 中使用 TypeScript
  - lang="ts" + defineProps/defineExpose + 接口/泛型/类型别名
  - 通过泛型约束 reactive/ref 等，提升类型安全
- 常见实践
  - 定义接口与类型别名，统一数据结构
  - 使用 withDefaults 为可选 props 提供默认值
  - 在 watch/computed 中结合类型推断，减少样板代码

章节来源
- [TypeScript语法详解.md:1-353](file://前端笔记/前端框架/vue/TypeScript学习汇总/TypeScript语法详解.md#L1-L353)
- [vue3快速入门系列 —— 基础.md:1726-1790](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1726-L1790)

### 生态组件与配置：Vue-QRCode 与 .npmrc
- Vue-QRCode
  - 基于 node-qrcode 的 Vue3 QR 码组件，支持自定义样式与动态生成
- .npmrc 配置
  - 设置镜像源、scope 命名空间、发布配置等，提升依赖安装与发布效率

章节来源
- [Vue-QRCode 使用教程-CSDN博客.md:12-46](file://前端笔记/前端框架/vue/VUE组件汇总/ Vue-QRCode 使用教程-CSDN博客.md#L12-L46)
- [npmrc 配置文件.md:24-139](file://前端笔记/前端框架/vue/VUE配置学习/npmrc 配置文件.md#L24-L139)

## 依赖分析
- 组合式 API 与响应式系统
  - ref/reactive/computed/watch/watchEffect 构成 Vue3 响应式系统的核心
  - setup 作为组合式 API 的入口，统一逻辑组织与复用
- 生命周期与组件通信
  - 生命周期钩子与 defineProps/defineExpose 形成组件的“输入输出”契约
  - 自定义事件与 provide/inject 丰富组件通信方式
- TypeScript 与生态
  - TypeScript 提升类型安全与开发体验
  - 生态组件（如 Vue-QRCode）与配置（.npmrc）完善开发与发布流程

```mermaid
graph LR
Setup["setup"] --> Ref["ref"]
Setup --> Reactive["reactive"]
Setup --> Computed["computed"]
Setup --> Watch["watch/watchEffect"]
Ref --> Computed
Reactive --> Computed
Computed --> Watch
Setup --> Props["defineProps/defineExpose"]
Props --> Events["自定义事件"]
Props --> Provide["provide/inject"]
Setup --> Lifecycle["生命周期钩子"]
Lifecycle --> Events
```

图表来源
- [vue3快速入门系列 —— 基础.md:707-1010](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L707-L1010)
- [vue3快速入门系列 —— 基础.md:1126-1310](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1126-L1310)
- [vue3快速入门系列 —— 基础.md:1573-1634](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1573-L1634)
- [vue3快速入门系列 —— 基础.md:1792-1945](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1792-L1945)
- [vue3快速入门系列 —— 基础.md:1947-2132](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L1947-L2132)

## 性能考虑
- Vite 构建工具
  - 原生 ESM、按需编译、极快的 HMR，显著缩短开发启动时间
- Tree-Shaking 与包体积
  - Vue3 通过 Tree-Shaking 减少包体积，配合按需引入进一步优化
- 响应式系统优化
  - reactive 对深层对象天然响应，但整体替换会丢失响应性；应使用 Object.assign 合并
  - ref 与 reactive 的选择：基本类型用 ref，对象用 reactive，兼顾可读性与性能
- 生命周期与副作用
  - 使用 watchEffect 自动追踪依赖，减少样板代码与副作用管理成本

章节来源
- [vue3快速入门系列 —— 基础.md:184-192](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L184-L192)
- [vue3快速入门系列 —— 基础.md:950-1010](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3快速入门系列 —— 基础.md#L950-L1010)

## 故障排查指南
- 本地运行错误
  - Node 版本过低：升级到 Node 16+ 或 18+，解决 Unexpected token '??=' 等语法错误
  - Yarn 证书过期：临时关闭严格 SSL 或使用国内镜像源
  - 依赖引擎不兼容：忽略引擎检查或升级 Node 版本
- 依赖安装与发布
  - 使用 .npmrc 配置镜像源与 scope 命名空间，提升安装稳定性
  - 发布组件时，可通过 package.json 或 .npmrc 配置私有仓库

章节来源
- [vue3本地运行错误集.md:1-74](file://前端笔记/前端框架/vue/VUE3学习汇总/vue3本地运行错误集.md#L1-L74)
- [npmrc 配置文件.md:24-139](file://前端笔记/前端框架/vue/VUE配置学习/npmrc 配置文件.md#L24-L139)

## 结论
通过本学习指南，你将掌握 Vue3 的核心能力与最佳实践：从项目创建与脚手架，到响应式系统与组合式 API，再到生命周期、组件通信与 TypeScript 集成，最后结合生态组件与配置管理，形成完整的 Vue3 基础知识体系。建议在实践中逐步对照仓库中的学习资料，完成从入门到熟练的进阶。

## 附录
- 对比学习：可参考 Vue2 的生命周期与组件通信，加深对 Vue3 组合式 API 的理解
- 实战建议：以 Todo 案例为起点，逐步引入 watch/computed/自定义事件/Provide/Inject 等能力

章节来源
- [vue2文档学习.md:578-608](file://前端笔记/前端框架/vue/VUE2学习汇总/vue2文档学习.md#L578-L608)
- [Vue(八) localStorage、组件的自定义事件、Todo案例修改.md:52-78](file://前端笔记/前端框架/vue/VUE2学习汇总/ Vue(八) localStorage、组件的自定义事件、Todo案例修改.md#L52-L78)