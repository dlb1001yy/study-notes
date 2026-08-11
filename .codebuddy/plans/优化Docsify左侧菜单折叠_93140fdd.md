---
name: 优化Docsify左侧菜单折叠
overview: 引入 docsify-sidebar-collapse 折叠插件，让左侧菜单的目录可点击折叠/展开，默认全部收起子项，解决文件过多时菜单过长、找文件慢的问题。搜索功能不动。
todos:
  - id: add-collapse-plugin
    content: 下载并本地化 docsify-sidebar-collapse 到 assets/js/plugins
    status: completed
  - id: config-index
    content: 在 index.html 引入插件并配置 sidebarDisplay:none、subMaxLevel:6
    status: completed
    dependencies:
      - add-collapse-plugin
  - id: update-script
    content: 修改 Generate-Sidebar.ps1 目录节点追加 {fold} 标记
    status: completed
  - id: regen-sidebar
    content: 运行脚本重生成 _sidebar.md 并核对中文链接
    status: completed
    dependencies:
      - update-script
  - id: verify-collapse
    content: 验证菜单默认收起、可点击展开与跳转、搜索不受影响
    status: completed
    dependencies:
      - config-index
      - regen-sidebar
---

## 用户需求
左侧菜单在文件过多时（约 1000+ 项）全部平铺展开，导致浏览找文档很慢，希望优化菜单便于快速定位文件。搜索功能已可用，本次不改动。

## 产品概述
基于 Docsify 的纯前端文档站点，当前左侧菜单由 `Generate-Sidebar.ps1` 生成的全展开扁平列表。引入 `docsify-sidebar-collapse` 折叠插件，使目录节点可点击折叠/展开，默认全部收起子项，进入页面只看到顶层分类，点击分类才展开下级，从而大幅缩短菜单长度、提升查找效率。

## 核心功能（优化要点）
- 引入 docsify-sidebar-collapse 插件，使 `_sidebar.md` 中的目录分组具备点击折叠/展开能力。
- 默认全部收起（sidebarDisplay: 'none'），首屏只展示顶层分类，按需逐层展开。
- 折叠状态与现有 search / 回到顶部 / zoom-image / 编辑本页等插件共存，互不影响。
- 调整 `Generate-Sidebar.ps1` 生成带折叠标记的目录节点，并重生成 `_sidebar.md`，保持自动生成链路一致。
- 插件本地化部署（放入 assets/js/plugins），不依赖公网 CDN。


## Tech Stack
- 文档框架：Docsify（纯前端，index.html 配置 + _sidebar.md + Generate-Sidebar.ps1）
- 折叠插件：docsify-sidebar-collapse（本地化到 assets/js/plugins）
- 脚本工具：PowerShell（Generate-Sidebar.ps1，Windows PowerShell 5.x）

## Implementation Approach
采用「本地化引入折叠插件 + 脚本生成折叠标记 + 配置默认收起」三段式方案。

**方法**：将 docsify-sidebar-collapse 插件 JS 放到本地 `assets/js/plugins/`，在 `index.html` 中引入并在 `window.$docsify` 配置 `sidebarDisplay: 'none'`（全部默认收起）与 `subMaxLevel`（覆盖现有最多 5 层嵌套，设 6）。修改 `Generate-Sidebar.ps1` 让目录节点带插件可识别的折叠标记，重跑脚本重新生成 `_sidebar.md`。

**关键决策与权衡**：
1. 本地化而非 CDN：站点自托管于 Nginx 子路径，公网 CDN 不可控，本地引用保证可用性。
2. 默认收起（'none'）：用户确认选项，首屏最短，定位最快；与搜索互补（搜索找已知词，菜单树浏览未知分类）。
3. 折叠标记格式：docsify-sidebar-collapse 通过目录项文本后的 `<!-- {fold} -->` 注释识别可折叠分组。需验证 Docsify 渲染 sidebar 时是否保留该注释——经核实 Docsify 将 `_sidebar.md` 作为 markdown 渲染，HTML 注释在列表项内会被保留为 DOM 注释节点，插件可读取。脚本在目录节点行尾追加 `<!-- {fold} -->`。
4. 不改动搜索相关配置与手改链接：重生成 `_sidebar.md` 按实际文件名产出，之前修复的 100%→100百分 文件名已落盘，无回归。

**性能与可靠性**：插件仅操作 DOM 折叠/展开，不触发额外网络请求；首屏渲染项数不变（DOM 仍在），但视觉高度收敛。subMaxLevel 限制插件处理的嵌套深度，避免极端深目录开销。

## Implementation Notes
- 插件 JS 必须本地化到 `assets/js/plugins/docsify-sidebar-collapse.min.js`，并在 index.html 中以相对路径 `assets/js/plugins/...` 引用（站点 basePath 为 /study-notes/，相对路径 resolved 正确）。
- `sidebarDisplay: 'none'` 与 `subMaxLevel: 6` 写入 `window.$docsify` 根级配置，顺序在 search 配置附近，不影响其它插件。
- Generate-Sidebar.ps1 第 114 行目录节点追加 `<!-- {fold} -->`；重跑脚本后 `_sidebar.md` 被覆盖，需人工确认折叠标记已生成且中文链接（尖括号包裹）保持正确。
- 保持 index.html 现有脚本链（docsify 核心、search、prism、back-to-top、zoom-image）不变，仅追加折叠插件脚本，控制回归面。
- 验证：本地或服务器访问站点，确认首屏只显示分类、点击可展开、展开后可点击文件跳转、搜索仍可用。

## Architecture Design
无新增架构，纯前端配置增强。数据流：浏览器加载 index.html → 折叠插件注册 hook → 渲染 _sidebar.md（含 {fold} 标记的目录节点）→ 插件将带标记节点转为可点击折叠项 → 按 sidebarDisplay:'none' 默认收起 → 用户点击展开。

## Directory Structure
```
d:/学习资料/study-notes/
├── index.html                    # [MODIFY] 引入 docsify-sidebar-collapse 插件脚本；window.$docsify 新增 sidebarDisplay:'none'、subMaxLevel:6。
├── assets/js/plugins/
│   └── docsify-sidebar-collapse.min.js  # [NEW] 本地化折叠插件脚本，供 index.html 引用。
├── Generate-Sidebar.ps1          # [MODIFY] 第114行目录节点追加 `<!-- {fold} -->` 折叠标记。
└── _sidebar.md                   # [MODIFY] 由脚本重跑重新生成（含折叠标记），不手改。
```

## Key Code Structures
- index.html 新增配置（根级）：
  - `sidebarDisplay: 'none'`
  - `subMaxLevel: 6`
- Generate-Sidebar.ps1 目录节点行尾追加折叠标记：
  - `"${indent}* [$dirName](#) <!-- {fold} -->"`



## Agent Extensions
### SubAgent
- **code-explorer**
  - Purpose: 核实 docsify-sidebar-collapse 插件在 Docsify 渲染 _sidebar.md 时对 `<!-- {fold} -->` 注释标记的保留行为，以及确认 assets/js/plugins 目录现有文件与 index.html 脚本引用约定，避免引入错误标记或路径。
  - Expected outcome: 确认折叠标记格式可行、插件本地放置路径与 index.html 引用方式无冲突，为实施提供零风险依据。

