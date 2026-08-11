---
name: 修复Docsify在Nginx子路径下搜索失败
overview: 修复 study-notes 部署到 Nginx 子路径 http://gz.aeert.com:19612/study-notes/ 后搜索框搜不到文件的问题。分两部分：工作区内修复 index.html 搜索配置与 _sidebar.md 占位链接；用户提供 Nginx 配置段后修正中文路径 404。
todos:
  - id: fix-search-basepath
    content: 用 [subagent:code-explorer] 核查后，在 index.html 搜索配置加 pathNamespaces 对齐 basePath
    status: pending
  - id: optimize-placeholder-links
    content: 修改 Generate-Sidebar.ps1 将分组链接 (#) 改为合法空锚 ()
    status: pending
    dependencies:
      - fix-search-basepath
  - id: regen-sidebar
    content: 重跑脚本重新生成 _sidebar.md 并校验分组节点
    status: pending
    dependencies:
      - optimize-placeholder-links
  - id: await-nginx-config
    content: 等待用户提供 nginx.conf 的 location 段
    status: pending
  - id: fix-nginx-chinese
    content: 在 Nginx location /study-notes/ 增加 charset/merge_slashes/try_files 修复中文 404
    status: pending
    dependencies:
      - await-nginx-config
  - id: verify-search
    content: 部署后验证搜索框可搜到文件并跳转
    status: pending
    dependencies:
      - regen-sidebar
      - fix-nginx-chinese
---

## 用户需求
项目已部署到 Nginx 子路径 `http://gz.aeert.com:19612/study-notes/#/`，左侧菜单栏正常显示，但搜索框搜不到任何文件内容。需要调查根因并优化，使搜索恢复正常。

## 产品概述
基于 Docsify 的纯前端文档站点，部署于 Nginx 子路径 `/study-notes/`。当前搜索功能失效，需在「工作区前端配置」与「服务器 Nginx 配置」两侧协同修复。

## 核心功能（修复要点）
- 修复 Docsify 搜索插件在子路径 `basePath` 下抓取 `.md` 的 URL 拼接错误，使索引能正确建立。
- 优化侧边栏 219 个 `#` 占位分组节点，避免搜索插件对其发送无效请求。
- 修正 Nginx 对中文文件名 / 多级中文目录 `.md` 请求的 404（待用户提供 location 段后实施），确保静态资源以正确编码返回。
- 验证搜索框可搜到标题关键词（如 MySQL、Docker、DeepSeek）并能跳转。

## 技术栈
- 文档框架：Docsify（纯前端，`index.html` 配置 + `_sidebar.md` + `_coverpage.md`）
- 搜索插件：`assets/js/plugins/search.min.js`（内置 `paths` / `pathNamespaces` 配置项）
- 脚本语言：Windows PowerShell 5.x（`Generate-Sidebar.ps1` 自动生成侧边栏）
- 服务器：Nginx（子路径 `/study-notes/`，配置在服务器端，工作区无 nginx.conf）

## 实现方法
采用「前端对齐 basePath + 消除占位噪声 + Nginx 中文路径兜底」三段式策略，分 A、B 两部分执行。

### 根因与对应方案
1. **主因（前端）**：搜索插件 `paths: 'auto'` 依赖 `window.location.pathname` 推导站点根。在强制 `basePath: '/study-notes/'` 的子路径下，推导出的抓取根与实际不符 → fetch `.md` 全 404 → 索引空。
   - 修复：在 `search` 配置中显式设置 `pathNamespaces: ['/study-notes/']`，使搜索插件将 `/study-notes/` 视为站点命名空间，抓取 URL 与 basePath 对齐。
2. **噪声（前端）**：`_sidebar.md` 含 219 个 `* [名称](#)` 占位分组节点，搜索插件会对其发起无效 `#` 请求。
   - 修复：在 `Generate-Sidebar.ps1` 中把目录分组链接从 `(#)` 改为合法空锚 `()`（Docsify 视为纯分组、不发起请求），重跑脚本重新生成 `_sidebar.md`。保留 `[名称]` 文字以维持折叠/分组视觉效果。
3. **次因（Nginx，待用户提供配置）**：中文文件名（如 `Vibe Coding 是什么当"感觉编程"遇上数据库.md`）与多级中文目录在 Nginx 默认配置下易 404。
   - 修复（用户提供 location 段后）：`charset utf-8;`、`merge_slashes off;`、`try_files $uri $uri/ /study-notes/index.html;` 回退，确保 `.md` 与 `assets` 以 UTF-8 正确返回。

## 实现注意事项
- 仅修改 `index.html`、`Generate-Sidebar.ps1`、`_sidebar.md`；不动 `index.html` 的其余插件行为与其他文件，控制回归范围。
- `pathNamespaces` 需与 `basePath` 完全一致（`/study-notes/`），末尾斜杠必须保留。
- 重跑 `Generate-Sidebar.ps1` 会重写 `_sidebar.md`，需确认 PowerShell 执行策略允许（`Set-ExecutionPolicy` 如有必要），且脚本排除规则不变。
- B 部分必须在用户提供 nginx.conf 的 `location /study-notes/` 段后才执行，避免凭空编造服务器配置。
- 保留 Docsify 既有能力（搜索 depth=6、回到顶部、zoom-image、编辑本页插件）不变。

## 架构设计
单一静态站点配置修复，无架构图必要。数据流：浏览器加载 index.html → 搜索插件按 pathNamespaces 抓取 `/study-notes/**.md`（Nginx 正确返回）→ 建立索引 → 搜索可用。

## 目录结构
```
d:/学习资料/study-notes/
├── index.html              # [MODIFY] 搜索配置增加 pathNamespaces: ['/study-notes/']，修复子路径下 .md 抓取 URL 拼接。
├── Generate-Sidebar.ps1   # [MODIFY] 目录分组节点链接由 `(#)` 改为 `()`，消除搜索插件的无效请求噪声。
└── _sidebar.md            # [NEW/REGEN] 由修改后的脚本重新生成，占位节点变为合法空锚。
```
（B 部分目标文件位于服务器 nginx.conf，用户提供段落后单独修改，不计入本工作区目录。）

## Agent Extensions
### SubAgent
- **code-explorer**
  - Purpose: 在实施前深度核查工作区内与搜索/侧边栏相关的所有引用点（index.html 搜索配置、Generate-Sidebar.ps1 生成逻辑、_sidebar.md 占位形态），确认修改点无遗漏、无副作用。
  - Expected outcome: 输出精确的待修改行号与生成逻辑位置，确保 pathNamespaces 与占位链接改写在正确位置生效，且重生成后菜单分组视觉不变。
