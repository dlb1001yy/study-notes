---
name: mermaid渲染诊断与修复
overview: 针对已部署站点 mermaid 流程图不渲染的问题：增强 mermaid-render.js 的诊断与错误可见性（库加载检测、代码块计数、渲染错误显示在页面），并据用户反馈的控制台/页面报错做针对性修复。文件已确认上传（3.2M），故根因在运行时渲染失败。
todos:
  - id: enhance-diagnostics
    content: 增强 mermaid-render.js 诊断：日志、页面错误块、调试徽标
    status: completed
  - id: user-verify
    content: 请用户刷新页面反馈控制台报错与顶部徽标状态
    status: completed
    dependencies:
      - enhance-diagnostics
  - id: targeted-fix
    content: 依据反馈做针对性修复（MIME/securityLevel/注册时机）
    status: completed
    dependencies:
      - user-verify
  - id: update-doc
    content: 补录文档第八章诊断步骤与最终修复结论
    status: completed
    dependencies:
      - targeted-fix
---

## 用户需求
部署站点 `http://gz.aeert.com:19612/study-notes/` 中，含 ```` ```mermaid ```` 代码块的文档（如 `网络安全/DHCP/DHCPv6 中继代理（Relay Agent）详解.md`）在网页里没有渲染成图片，仍显示源码或空白。用户已确认服务器上 `assets/js/plugins/mermaid.min.js` 存在（3.2M），排除文件未上传。目标是让网页正确把 mermaid 渲染成图。

## 产品概述
Docsify 站点需在不依赖外网 CDN 的前提下，把文章里 ```` ```mermaid ```` 代码块渲染成可视化流程图/时序图。当前已引入本地 mermaid 库与自实现渲染插件，但部署后未生效，需要增强诊断能力并定位根因（库加载、渲染报错、插件注册时机等），最终闭环修复。

## 核心功能
- 为 mermaid 渲染插件增加可见的诊断信息：库是否加载、发现的 mermaid 块数量、run 是否执行。
- 渲染失败时，在页面对应位置显示红色错误文本（含原始定义片段与错误信息），无需开控制台即可定位。
- 可选调试徽标：检测到 mermaid 库则在页面顶部显示状态。
- 根据用户反馈的控制台/页面报错做针对性修复（Nginx MIME、securityLevel、特殊字符转义或插件注册时机），直至文档中的 sequenceDiagram 正常出图。
- 把诊断步骤与最终修复补录到排查文档第八章。


## 技术栈
- 静态站点：Docsify（前端 SPA，hash 路由）
- 部署：Nginx 1.24.0 子路径 `alias` 部署（`/study-notes/`）
- 渲染：本地 `assets/js/plugins/mermaid.min.js`（mermaid v10 UMD）+ 自实现 `mermaid-render.js` 插件

## 实现方案

### 根因分析（结合已确认事实）
- 服务器 `mermaid.min.js` 已存在（3.2M），排除"文件未上传"。
- 文件存在但网页不渲染，可能原因：
  1. 库加载失败：Nginx 对 `.js` 返回了错误 MIME（非 `application/javascript`）或被拦截，导致脚本不执行，`window.mermaid` 未定义。
  2. 渲染报错：该 sequenceDiagram 含 `<br/>` 与中文括号，在默认 `securityLevel` 下解析抛错，旧版被 catch 静默吞掉，表现为"只显示源码"。
  3. 插件注册时机：`window.$docsify.plugins.push` 未被 docsify 消费（概率低，已有 DOMContentLoaded/hashchange 兜底）。
- 关键缺陷：当前插件**缺乏可视化诊断**，用户看不到任何错误，无法区分上述三种情况。

### 关键决策
1. 增强 `mermaid-render.js` 诊断能力（不改渲染主流程，控制改动范围）：
   - 在 `ensureInit` 与 `renderMermaid` 中增加 `console.log`：库是否加载、发现 mermaid 块数量、`mermaid.run` 是否执行。
   - 渲染失败时（捕获异常或 `mermaid.run` 元素内报错），在该位置插入红色错误提示块（含原始定义前几行 + 错误信息），使用 `securityLevel: 'loose'` 已允许 `<br/>`。
   - 页面顶部注入轻量调试徽标（检测到 `window.mermaid` 显示"Mermaid OK"，否则"Mermaid MISSING"），便于一眼判断库是否加载。
2. 保持 `mermaid.run({nodes, suppressErrors:false})` 标准流程（已 `node --check` 通过），不回退到旧版 `render().then().catch()`，避免异步时序问题。
3. 视用户反馈做针对性修复：
   - 若为 Nginx MIME：提示在服务器 `nginx.conf` 确保 `application/javascript` 含 `.js`（默认 mime.types 已含），必要时 `include mime.types;` 并 `nginx -t && nginx -s reload`。
   - 若为渲染报错：在插件中对该段做最小转义/容错（如 message 中 `<br/>` 保留、`()` 中文括号保留），或临时把该文档 mermaid 块改为不含 `<br/>` 的等价写法验证。
   - 若为插件注册时机：确认 docsify 启动后 `doneEach` 触发，必要时在 `hook.mounted` 也调用一次。

### 性能与可靠性
- `mermaid.run` 仅处理未渲染过的 `.mermaid:not([data-processed])`，避免重复渲染与内存增长。
- 初始化只执行一次（`window.__mermaidInited` 守卫）。
- 渲染失败时保留原代码语义（红色错误块仍含源码），不破坏页面其它内容。

## 实现注意
- 仅改动 `mermaid-render.js` 与文档，不动 `index.html` 引用（已正确）、`mermaid.min.js`、`sidebar-collapse` 等稳定模块，控制 blast radius。
- 诊断日志使用明确前缀 `[mermaid-render]`，便于用户在控制台过滤。
- 红色错误块样式内联，不依赖额外 CSS 文件。

## 架构设计
本次为既有 Docsify 站点的插件增强，不涉及架构变更：
- `index.html` 引入 mermaid 库与渲染插件 → 插件监听 docsify 路由渲染 → 把 `code.lang-mermaid` 转为 `<div class="mermaid">` → `mermaid.run` 出图。
- 诊断层：控制台日志 + 页面错误块 + 顶部徽标，作为临时可观测性，定位后可保留或简化。

## 目录结构
```
d:/学习资料/study-notes/
├── assets/js/plugins/mermaid-render.js   # [MODIFY] 增加诊断日志、页面错误块、调试徽标；保持 mermaid.run 流程
└── 工具笔记/docsify/docsify搜索失效排查与优化.md  # [MODIFY] 第八章补充诊断步骤与最终修复结论
```
（Nginx 仅当确为 MIME 问题时由用户手动改，不在仓库内。）

## 关键代码结构（插件诊断增强片段）
```js
// mermaid-render.js 诊断增强要点（保持现有 mermaid.run 主流程）
function showError(pre, def, msg) {
  var box = document.createElement('pre');
  box.style.color = '#c00';
  box.style.background = '#fff0f0';
  box.style.padding = '8px';
  box.style.whiteSpace = 'pre-wrap';
  box.textContent = '[mermaid 渲染失败] ' + msg + '\n\n' + def.slice(0, 200);
  if (pre && pre.parentNode) pre.parentNode.replaceChild(box, pre);
}
```

