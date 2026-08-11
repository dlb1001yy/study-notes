---
name: 修复Docsify在Nginx子路径下搜索失败
overview: 修复 study-notes 部署到 Nginx 子路径后搜索框搜不到文件的问题。根因有两点：(1) index.html 搜索配置缺 pathNamespaces 导致子路径下抓取根错误；(2) Nginx 对中文 .md 路径返回 404 且被全局 error_page 404 改写成 50x.html 返回 200，搜索插件解析失败。分前端与 Nginx 两部分修复。
todos:
  - id: fix-search-basepath
    content: "修改 index.html 的 search 块新增 pathNamespaces: ['/study-notes/'] 对齐 basePath"
    status: completed
  - id: fix-nginx-location
    content: 在 Nginx location /study-notes/ 增加 charset utf-8 与 merge_slashes off
    status: completed
  - id: fix-nginx-errorpage
    content: 将全局 error_page 移除 404 避免 .md 404 被改写为 50x.html
    status: completed
    dependencies:
      - fix-nginx-location
  - id: verify-search
    content: 重载 Nginx 后验证搜索框可搜到文件并跳转
    status: completed
    dependencies:
      - fix-search-basepath
      - fix-nginx-errorpage
---

## 用户需求
项目部署在 Nginx 子路径 `http://gz.aeert.com:19612/study-notes/#/` 下，左侧菜单栏能正常显示，但搜索框搜不到任何文件内容。需要调查根因并优化，使搜索恢复正常。

## 产品概述
基于 Docsify 的纯前端文档站点，部署于 Nginx 子路径 `/study-notes/`。当前搜索功能完全失效，根因来自前端搜索配置与服务器 Nginx 配置两侧问题叠加，需协同修复。

## 核心功能（修复要点）
- 修正 Docsify 搜索插件在子路径 `basePath` 下的抓取根，使其能正确抓取所有 `.md` 建立索引。
- 修正 Nginx 对中文文件名 / 多级中文目录 `.md` 请求的返回行为，避免 404 被改写为错误页面导致搜索插件解析失败。
- 确保搜索框可搜到标题关键词（如 MySQL、Docker、DeepSeek）并能正确跳转。
- 菜单栏分组节点视觉保持不变。

## 技术栈
- 文档框架：Docsify（纯前端，`index.html` 配置 + `_sidebar.md` + `_coverpage.md`）
- 搜索插件：`assets/js/plugins/search.min.js`（内置 `paths` / `pathNamespaces` 配置项）
- 服务器：Nginx（子路径 `/study-notes/`，配置文件位于服务器 `/etc/nginx/conf.d/default.conf`）

## 实现方法
采用「前端对齐 basePath + 修正 Nginx 中文路径与 404 重写」两段式策略，分 A、B 两部分执行。

### 根因与对应方案
1. **Nginx 致命点（首要原因）**：全局 `error_page 500 502 503 504 404 /50x.html;` 把所有 404 改写成 `/50x.html` 并以 **200** 返回。Docsify 搜索插件逐个 fetch `.md` 建索引，凡是路径抖动或中文解码失败的请求不会收到真正的 404，而是收到 `50x.html` 的 HTML 文本。搜索插件把 HTML 当 markdown 解析，索引为空或错乱，搜索彻底失效。
   - 修复：将 404 从全局 `error_page` 中移除，改为 `error_page 500 502 503 504 /50x.html;`，使 `/study-notes/` 下真实的 `.md` 404 能正常返回，搜索插件才能正确判断。
2. **Nginx 中文路径（次因）**：`alias /opt/local/app/study-notes/` 下含大量中文文件名（如 `Vibe Coding 是什么当"感觉编程"遇上数据库.md`）与多级中文目录。Nginx 默认无 `charset utf-8`，`try_files` 对含百分号编码的中文路径可能解析异常导致 404。
   - 修复：在 `location /study-notes/` 内新增 `charset utf-8;` 与 `merge_slashes off;`，确保中文 `.md` 与 `assets` 以 UTF-8 正确返回。
3. **前端搜索配置（次要叠加）**：`index.html` 的 `search` 块缺 `pathNamespaces`，在 `basePath: '/study-notes/'` 子路径下，搜索插件靠 `location.pathname` 推导抓取根，可能与实际可访问地址不符。
   - 修复：在 `search` 配置中显式增加 `pathNamespaces: ['/study-notes/']`，使抓取根与 `basePath` 对齐。

### 关于「优化 # 占位链接」的修正决策
经 code-explorer 核查：`index.html` 未加载任何折叠插件（仅 docsify 核心、search、prism、back-to-top、zoom-image），`_sidebar.md` 的 `* [名称](#)` 占位链接当前不被任何插件消费，且搜索失效与链接形态无关。`Generate-Sidebar.ps1` 第 113 行注释表明 `#` 是预留给折叠点击的约定写法。**将 `#` 改为 `()` 既无收益，又可能破坏将来启用折叠插件的兼容，因此放弃修改 `_sidebar.md` 与 `Generate-Sidebar.ps1`，保留 `#` 不动。** 真正的优化在于修对 Nginx 与 search 配置。

## 实现注意事项
- A 部分仅修改工作区 `index.html` 的 `search` 块，不动其余插件行为与任何其它文件，控制回归范围。
- `pathNamespaces` 的值必须与 `basePath` 完全一致（`/study-notes/`），末尾斜杠必须保留，避免重复键。
- B 部分修改服务器 `/etc/nginx/conf.d/default.conf`：移除全局 `error_page` 中的 `404` 是关键；修改后需 `nginx -t` 校验并重载（`nginx -s reload`）。改动不计入工作区目录。
- 保留 Docsify 既有能力（搜索 depth=6、回到顶部、zoom-image、编辑本页插件）不变。

## 架构设计
单一静态站点配置修复，无新增架构。数据流：浏览器加载 `index.html` → 搜索插件按 `pathNamespaces` 抓取 `/study-notes/**.md` → Nginx 以 UTF-8 正确返回真实 markdown（404 不再被吞）→ 建立索引 → 搜索可用。

## 目录结构
```
d:/学习资料/study-notes/
└── index.html   # [MODIFY] search 块新增 pathNamespaces: ['/study-notes/']，修复子路径下 .md 抓取根。
```
（B 部分目标文件位于服务器 /etc/nginx/conf.d/default.conf，由用户提供的配置段修改，不计入本工作区目录。）

## 关键修改点（已核实行号）
- `index.html` 第 37–44 行 `search` 块：`paths: 'auto'` 之后新增 `pathNamespaces: ['/study-notes/'],`
- 服务器 `default.conf` `location /study-notes/` 块：新增 `charset utf-8;` 与 `merge_slashes off;`
- 服务器 `default.conf` 全局：将 `error_page 500 502 503 504 404 /50x.html;` 改为 `error_page 500 502 503 504 /50x.html;`

## Agent Extensions
### SubAgent
- **code-explorer**
  - Purpose: 在实施前深度核查工作区内与搜索/侧边栏相关的所有引用点（index.html 搜索配置键名、Generate-Sidebar.ps1 生成逻辑、_sidebar.md 占位形态、index.html 脚本引用），确认修改点无遗漏、无副作用。
  - Expected outcome: 已确认 index.html search 块无 pathNamespaces 可安全新增、未加载折叠插件、# 占位链接无需修改，为 A 部分提供精确行号与零风险依据。
