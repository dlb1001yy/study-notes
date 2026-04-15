# Electron与Vue桌面应用开发

<cite>
**本文引用的文件**
- [Vue+Electron开发一款Markdown编辑器.md](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md)
- [npm安装electron,‘RequestError_ unable to verify the first certificate‘问题-CSDN博客.md](file://前端笔记/前端框架/vue/electron学习汇总/npm安装electron,‘RequestError_ unable to verify the first certificate‘问题-CSDN博客.md)
- [解决electron打包vue-element-admin项目页面无法跳转的问题.md](file://前端笔记/前端框架/vue/electron学习汇总/解决electron打包vue-element-admin项目页面无法跳转的问题.md)
- [Electron使用electron-builder打包时下载electron失败或慢的解决方案.md](file://前端笔记/前端框架/vue/electron学习汇总/Electron使用electron-builder打包时下载electron失败或慢的解决方案.md)
</cite>

## 目录
1. [引言](#引言)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构总览](#架构总览)
5. [详细组件分析](#详细组件分析)
6. [依赖分析](#依赖分析)
7. [性能考虑](#性能考虑)
8. [故障排除指南](#故障排除指南)
9. [结论](#结论)
10. [附录](#附录)

## 引言
本指南围绕使用 Electron 与 Vue 开发桌面应用展开，结合仓库中的实践笔记，系统讲解应用架构、IPC 通信机制、Vue 组件在渲染进程中的生命周期与交互、打包与分发策略、常见问题（证书验证、页面跳转、资源加载）、权限与系统集成、用户体验优化、开发工具与调试技巧，以及性能优化方法。目标是帮助读者从零到一构建稳定、可维护的桌面应用。

## 项目结构
本仓库中与 Electron/Vue 桌面应用开发直接相关的资料集中在“前端笔记/前端框架/vue/electron学习汇总/”目录下，包含以下关键主题：
- Electron 与 Vue 结合的项目搭建与启动
- background.js（主进程）与渲染进程（Vue SPA）的交互
- IPC 通信（ipcMain/ipcRenderer）与窗口控制
- 文件系统操作（打开/保存/导出）
- 打包与分发（electron-builder）与网络加速
- 路由与 Cookie 在 Electron 环境下的差异
- 开发期网络与证书问题

```mermaid
graph TB
subgraph "主进程"
BG["background.js<br/>Electron主进程"]
WIN["BrowserWindow<br/>窗口实例"]
IPCMAIN["ipcMain<br/>消息接收器"]
FS["文件系统(fs/fs-extra)<br/>读写文件"]
DLG["dialog<br/>文件对话框"]
end
subgraph "渲染进程"
VUE["Vue SPA<br/>App.vue 等组件"]
IPCREN["ipcRenderer<br/>消息发送器"]
EDIT["mavon-editor<br/>Markdown编辑器"]
end
BG --> WIN
WIN <- --> VUE
BG <- --> IPCMAIN
VUE <- --> IPCREN
IPCMAIN <- --> IPCREN
IPCMAIN --> FS
IPCMAIN --> DLG
VUE --> EDIT
```

图表来源
- [Vue+Electron开发一款Markdown编辑器.md:101-150](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L101-L150)
- [Vue+Electron开发一款Markdown编辑器.md:300-365](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L300-L365)
- [Vue+Electron开发一款Markdown编辑器.md:614-743](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L614-L743)

章节来源
- [Vue+Electron开发一款Markdown编辑器.md:28-68](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L28-L68)

## 核心组件
- 主进程（background.js）
  - 负责创建 BrowserWindow、注册应用生命周期事件、处理 IPC 消息、调用系统 API（文件、对话框）。
  - 示例路径：[Vue+Electron开发一款Markdown编辑器.md:101-150](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L101-L150)
- 渲染进程（Vue SPA）
  - 负责 UI 呈现、用户交互、通过 ipcRenderer 与主进程通信。
  - 示例路径：[Vue+Electron开发一款Markdown编辑器.md:326-362](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L326-L362)
- IPC 通信
  - 主进程：ipcMain.on 监听；渲染进程：ipcRenderer.send 发送。
  - 示例路径：[Vue+Electron开发一款Markdown编辑器.md:300-365](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L300-L365)
- 文件系统与对话框
  - 通过 dialog 显示打开/保存对话框，fs/fs-extra 读写文件。
  - 示例路径：[Vue+Electron开发一款Markdown编辑器.md:614-743](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L614-L743)
- 打包与分发
  - electron-builder；网络加速与缓存目录配置。
  - 示例路径：[Electron使用electron-builder打包时下载electron失败或慢的解决方案.md:1-57](file://前端笔记/前端框架/vue/electron学习汇总/Electron使用electron-builder打包时下载electron失败或慢的解决方案.md#L1-L57)
- 路由与 Cookie
  - Electron 环境下建议使用 hash 路由；避免 js-cookie，改用本地存储。
  - 示例路径：[解决electron打包vue-element-admin项目页面无法跳转的问题.md:7-26](file://前端笔记/前端框架/vue/electron学习汇总/解决electron打包vue-element-admin项目页面无法跳转的问题.md#L7-L26)

章节来源
- [Vue+Electron开发一款Markdown编辑器.md:101-150](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L101-L150)
- [Vue+Electron开发一款Markdown编辑器.md:300-365](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L300-L365)
- [Vue+Electron开发一款Markdown编辑器.md:614-743](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L614-L743)
- [Electron使用electron-builder打包时下载electron失败或慢的解决方案.md:1-57](file://前端笔记/前端框架/vue/electron学习汇总/Electron使用electron-builder打包时下载electron失败或慢的解决方案.md#L1-L57)
- [解决electron打包vue-element-admin项目页面无法跳转的问题.md:7-26](file://前端笔记/前端框架/vue/electron学习汇总/解决electron打包vue-element-admin项目页面无法跳转的问题.md#L7-L26)

## 架构总览
Electron 采用“主进程 + 多个渲染进程”的架构。主进程负责创建窗口、系统集成与安全策略，渲染进程承载 Vue 应用 UI。二者通过 IPC 通信，主进程通过 dialog、fs 等模块提供系统能力，渲染进程通过 ipcRenderer 发起请求并接收结果。

```mermaid
sequenceDiagram
participant Renderer as "渲染进程<br/>Vue组件"
participant IpcRen as "ipcRenderer"
participant Main as "主进程<br/>background.js"
participant IpcMain as "ipcMain"
participant Dialog as "dialog"
participant FS as "fs/fs-extra"
Renderer->>IpcRen : "发送消息如打开文件"
IpcRen->>IpcMain : "转发到主进程"
IpcMain->>Dialog : "显示打开文件对话框"
Dialog-->>IpcMain : "返回文件路径"
IpcMain->>FS : "读取文件内容"
FS-->>IpcMain : "返回文件内容"
IpcMain-->>IpcRen : "发送结果成功/失败"
IpcRen-->>Renderer : "回调处理结果"
```

图表来源
- [Vue+Electron开发一款Markdown编辑器.md:614-743](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L614-L743)

## 详细组件分析

### 组件A：窗口与无框窗体验
- 主进程通过 BrowserWindow 创建窗口，支持 frame:false 实现无框窗。
- 渲染侧通过 CSS 控制拖拽区域与禁用选择，配合 ipcRenderer 控制最小化、最大化、关闭。
- 窗口尺寸变化通过 webContents.send 通知渲染进程，保持 UI 与状态一致。

```mermaid
flowchart TD
Start(["创建窗口"]) --> Config["配置 BrowserWindow<br/>frame:false 等"]
Config --> Load["加载开发/生产页面<br/>开发: devServer URL<br/>生产: app://./index.html"]
Load --> Events["注册窗口事件<br/>resize/close 等"]
Events --> IPCListen["注册 ipcMain 监听器<br/>min/max/close"]
IPCListen --> Render["渲染进程注册 ipcRenderer 监听器"]
Render --> UI["更新 UI 状态<br/>如最大化图标"]
UI --> End(["完成"])
```

图表来源
- [Vue+Electron开发一款Markdown编辑器.md:101-150](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L101-L150)
- [Vue+Electron开发一款Markdown编辑器.md:300-396](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L300-L396)

章节来源
- [Vue+Electron开发一款Markdown编辑器.md:101-150](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L101-L150)
- [Vue+Electron开发一款Markdown编辑器.md:300-396](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L300-L396)

### 组件B：文件读写与导出
- 打开文件：渲染进程发送 openFile，主进程弹出对话框，fs 读取，返回状态与内容。
- 另存为：渲染进程发送 saveNewFile，主进程弹出保存对话框，fs 写入。
- 导出 HTML：渲染进程发送 saveAsHtml，主进程拼接模板与样式，fs 写入。

```mermaid
sequenceDiagram
participant UI as "渲染进程<br/>菜单/按钮"
participant IpcRen as "ipcRenderer"
participant Main as "主进程<br/>background.js"
participant IpcMain as "ipcMain"
participant Dlg as "dialog"
participant FS as "fs/fs-extra"
UI->>IpcRen : "openFile/saveNewFile/saveAsHtml"
IpcRen->>IpcMain : "转发消息"
IpcMain->>Dlg : "打开文件/保存对话框"
Dlg-->>IpcMain : "返回路径/确认"
IpcMain->>FS : "读/写文件"
FS-->>IpcMain : "返回结果"
IpcMain-->>IpcRen : "发送状态码与数据"
IpcRen-->>UI : "更新界面/提示"
```

图表来源
- [Vue+Electron开发一款Markdown编辑器.md:614-743](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L614-L743)

章节来源
- [Vue+Electron开发一款Markdown编辑器.md:614-743](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L614-L743)

### 组件C：打包与分发（electron-builder）
- electron-builder 首次运行会下载依赖，国内网络可能较慢或失败。
- 解决方案：离线缓存 electron 与构建二进制（winCodeSign、NSIS 等），放置到本地缓存目录。
- 可通过镜像源或代理加速下载，或使用 cnpm 等工具。

```mermaid
flowchart TD
Start(["执行打包"]) --> Download["下载 electron/构建依赖"]
Download --> Fail{"下载失败/缓慢？"}
Fail --> |是| Cache["手动下载并放入缓存目录"]
Cache --> Retry["重新执行打包"]
Fail --> |否| Build["正常构建"]
Retry --> Build
Build --> End(["完成"])
```

图表来源
- [Electron使用electron-builder打包时下载electron失败或慢的解决方案.md:1-57](file://前端笔记/前端框架/vue/electron学习汇总/Electron使用electron-builder打包时下载electron失败或慢的解决方案.md#L1-L57)

章节来源
- [Electron使用electron-builder打包时下载electron失败或慢的解决方案.md:1-57](file://前端笔记/前端框架/vue/electron学习汇总/Electron使用electron-builder打包时下载electron失败或慢的解决方案.md#L1-L57)

### 组件D：路由与Cookie在Electron中的注意事项
- 路由模式：建议使用 hash 模式，避免 file 协议下的 history 模式限制。
- Cookie：Electron 环境不支持 js-cookie，应改用本地存储（localStorage/sessionStorage）。
- Source Map：生产环境开启 productionSourceMap 有助于调试与 token 读取。

章节来源
- [解决electron打包vue-element-admin项目页面无法跳转的问题.md:7-26](file://前端笔记/前端框架/vue/electron学习汇总/解决electron打包vue-element-admin项目页面无法跳转的问题.md#L7-L26)

## 依赖分析
- 主进程依赖
  - electron：BrowserWindow、app、ipcMain、dialog 等
  - fs/fs-extra：文件读写
  - path：路径拼接
- 渲染进程依赖
  - electron：ipcRenderer
  - mavon-editor：Markdown 编辑与预览
  - Element UI：窗口控制按钮与菜单
- 打包依赖
  - electron-builder：打包与分发
  - electron：主进程运行时

```mermaid
graph LR
BG["background.js"] --> E["electron"]
BG --> FS["fs/fs-extra"]
BG --> PATH["path"]
BG --> DLG["dialog"]
RENDER["Vue 渲染进程"] --> IPCREN["ipcRenderer"]
RENDER --> EDIT["mavon-editor"]
RENDER --> EL["Element UI"]
BUILD["electron-builder"] --> OUT["可执行安装包"]
```

图表来源
- [Vue+Electron开发一款Markdown编辑器.md:614-743](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L614-L743)
- [Vue+Electron开发一款Markdown编辑器.md:300-365](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L300-L365)

章节来源
- [Vue+Electron开发一款Markdown编辑器.md:614-743](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L614-L743)
- [Vue+Electron开发一款Markdown编辑器.md:300-365](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L300-L365)

## 性能考虑
- 渲染进程资源加载
  - 将静态资源置于本地或使用相对路径，减少跨域与网络抖动。
  - 合理拆分与懒加载，降低首屏体积。
- 主进程与渲染进程通信
  - 批量合并 IPC 消息，避免高频细碎通信。
  - 大文件读写使用流式处理，避免阻塞主线程。
- 打包体积
  - electron-builder 配置 externals 与按需加载第三方库。
  - 去除开发期依赖与调试代码（如 devtools 安装）。
- UI 与动画
  - 使用硬件加速的 CSS 属性，减少重排重绘。
  - 无框窗拖拽区域与禁用选择，避免不必要的事件处理。

## 故障排除指南
- 证书验证失败（unable to verify the first certificate）
  - 使用国内镜像源（如 cnpm）安装依赖。
  - 参考：[npm安装electron,‘RequestError_ unable to verify the first certificate‘问题-CSDN博客.md:1-23](file://前端笔记/前端框架/vue/electron学习汇总/npm安装electron,‘RequestError_ unable to verify the first certificate‘问题-CSDN博客.md#L1-L23)
- 打包下载缓慢或失败
  - 手动下载 electron 与构建二进制，放入缓存目录。
  - 参考：[Electron使用electron-builder打包时下载electron失败或慢的解决方案.md:1-57](file://前端笔记/前端框架/vue/electron学习汇总/Electron使用electron-builder打包时下载electron失败或慢的解决方案.md#L1-L57)
- 登录后页面无法跳转
  - 使用 hash 路由；替换 js-cookie 为本地存储；开启 productionSourceMap。
  - 参考：[解决electron打包vue-element-admin项目页面无法跳转的问题.md:7-26](file://前端笔记/前端框架/vue/electron学习汇总/解决electron打包vue-element-admin项目页面无法跳转的问题.md#L7-L26)
- 开发期 Vue Devtools 安装缓慢
  - 注释掉安装代码，跳过安装步骤。
  - 参考：[Vue+Electron开发一款Markdown编辑器.md:84-99](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L84-L99)

章节来源
- [npm安装electron,‘RequestError_ unable to verify the first certificate‘问题-CSDN博客.md:1-23](file://前端笔记/前端框架/vue/electron学习汇总/npm安装electron,‘RequestError_ unable to verify the first certificate‘问题-CSDN博客.md#L1-L23)
- [Electron使用electron-builder打包时下载electron失败或慢的解决方案.md:1-57](file://前端笔记/前端框架/vue/electron学习汇总/Electron使用electron-builder打包时下载electron失败或慢的解决方案.md#L1-L57)
- [解决electron打包vue-element-admin项目页面无法跳转的问题.md:7-26](file://前端笔记/前端框架/vue/electron学习汇总/解决electron打包vue-element-admin项目页面无法跳转的问题.md#L7-L26)
- [Vue+Electron开发一款Markdown编辑器.md:84-99](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L84-L99)

## 结论
通过主进程与渲染进程的清晰分工、稳定的 IPC 通信、完善的文件系统与对话框集成，以及合理的打包与调试策略，可以高效构建可靠的 Electron + Vue 桌面应用。在 Electron 特定环境下（路由、Cookie、证书、网络），遵循本文提供的最佳实践，可显著降低开发与运维成本，提升用户体验与稳定性。

## 附录
- 开发工具与调试
  - 使用 electron:serve 快速启动；开发期打开 DevTools；必要时禁用 Vue Devtools 安装。
  - 参考：[Vue+Electron开发一款Markdown编辑器.md:47-68](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L47-L68)
- 权限与系统集成
  - 使用 dialog 获取用户授权；fs 读写受限于应用沙箱；合理规划用户目录。
  - 参考：[Vue+Electron开发一款Markdown编辑器.md:614-743](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L614-L743)
- 用户体验优化
  - 无框窗拖拽区域与禁用选择；窗口状态同步；图片粘贴备份；Markdown 编辑器配置。
  - 参考：[Vue+Electron开发一款Markdown编辑器.md:160-280](file://前端笔记/前端框架/vue/electron学习汇总/Vue+Electron开发一款Markdown编辑器.md#L160-L280)