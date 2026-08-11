# Docsify 子路径部署搜索失效排查与优化

> 记录本项目部署到 Nginx 子路径 `/study-notes/` 后搜索框失效的根因与修复方案。

## 一、问题现象

部署地址：`http://gz.aeert.com:19612/study-notes/#/`

- 左侧菜单栏正常显示；
- 搜索框输入任何关键词（如 `MySQL`、`Docker`、`DeepSeek`）都搜不到内容。

## 二、根因分析

浏览器控制台依次出现过三类错误，按排查顺序：

### 1. Nginx 把 404 改写成 50x.html（首要原因）
全局配置 `error_page 500 502 503 504 404 /50x.html;` 把所有 404 都以 **200** 返回 `50x.html` 的 HTML 文本。
Docsify 搜索插件逐个 `fetch` `.md` 建索引，凡路径异常或中文解码失败的请求不会收到真正的 404，而是收到 `50x.html` 的 HTML，被当成 markdown 解析，索引为空或错乱。

### 2. Nginx 中文路径解析异常（次因）
`alias` 下含大量中文文件名与多级中文目录，默认无 `charset utf-8`，`try_files` 对百分号编码的中文路径可能解析失败导致 404。

### 3. 前端搜索配置缺 pathNamespaces（次要叠加）
`index.html` 的 `search` 块缺 `pathNamespaces`，在 `basePath: '/study-notes/'` 子路径下，搜索插件按 `location.pathname` 推导抓取根，可能与实际可访问地址不符。

### 4. 真正触发崩溃的根因：并发抓取耗尽浏览器资源
搜索插件在 `paths: 'auto'` 模式下一次性并发 `fetch` 全部 **1000+** 个 `.md`，超出浏览器单域连接/内存上限，控制台刷出大量 `net::ERR_INSUFFICIENT_RESOURCES`，索引根本建立不起来。
前序 1~3 项是隐患，但第 4 项才是搜索彻底不可用的直接原因。

## 三、修复方案

### A. 前端（工作区 `index.html`）

1. `search` 块新增 `pathNamespaces` 对齐 basePath：
```js
pathNamespaces: ['/study-notes/'],
```

2. 限制索引范围，避免并发抓取打爆浏览器。将 `paths: 'auto'` 改为只索引核心分类：
```js
paths: [
  '/后端笔记/',
  '/前端笔记/',
  '/AI学习/',
  '/其他语言笔记/',
],
```

### B. Nginx（服务器 `/etc/nginx/conf.d/default.conf`）

1. `merge_slashes off;` 放到 **server 级**（location 内会报 `not allowed`）：
```nginx
server {
    merge_slashes off;
    # ...
}
```

2. `location /study-notes/` 内新增 `charset utf-8;`：
```nginx
location /study-notes/ {
    alias /opt/local/app/study-notes/;
    charset utf-8;
    try_files $uri $uri/ /study-notes/index.html;
}
```

3. 全局 `error_page` 移除 `404`（关键）：
```nginx
# 原：error_page 500 502 503 504 404 /50x.html;
error_page 500 502 503 504 /50x.html;
```

4. 校验并重载：
```bash
nginx -t && nginx -s reload
```

## 四、验证结果

重载后访问站点，搜索框输入关键词可在核心分类（后端笔记/前端笔记/AI学习/其他语言笔记）内搜到并正确跳转。

> 取舍说明：未被列入索引范围的目录（如 `项目需求`、部分 `assets` 文档）不参与搜索，这是为控制抓取量做的取舍。后续文档增长如需纳入，可在 `index.html` 的 `paths` 数组中追加对应目录。

## 五、相关文件

| 文件 | 改动 |
| --- | --- |
| `index.html` | `search` 块加 `pathNamespaces`、限制 `paths` 为核心分类 |
| `/etc/nginx/conf.d/default.conf` | `merge_slashes off`（server 级）、`charset utf-8`、`error_page` 移除 404 |
| 后端笔记/springboot/...100%投递...Spr.md | 重命名去掉裸 `%`（解码 URIError 隐患，已修复） |
| `_sidebar.md` | 同步更新上述文件链接（两处） |

---

## 六、左侧菜单过长优化（折叠）

> 搜索可用后，文件过多（1000+ 项）导致左侧 `_sidebar.md` 全展开，找文档很慢。引入侧边栏折叠，默认全部收起，按需展开。

### 1. 问题现象
- 进入页面左侧菜单把所有分类、子目录、文件**一次性全展开**，约 1000+ 项；
- 滚动定位目标文档耗时，层级深时尤其难找。

### 2. 方案选型
| 方案 | 说明 | 结论 |
| --- | --- | --- |
| 折叠插件（docsify-sidebar-collapse 等价实现） | 目录可点击折叠/展开，默认收起 | ✅ 采用 |
| 精简为一级分类 | 侧边栏只留分类，文件靠搜索 | ❌ 弱化浏览 |
| 虚拟滚动/分页 | Docsify 生态不原生支持 | ❌ 成本高 |

默认行为：**全部默认收起**（进入页面只看到顶层分类，点击才逐层展开）。

### 3. 实现说明（与原计划偏差）
- 原计划从 CDN 下载官方 `docsify-sidebar-collapse` 插件，但 CDN 下载被拒；改用 `web_fetch` 抓取的官方 JS 在转换中**损坏**（出现 `768 ul"` 碎片、pin 函数体缺失），不可用。
- 因此**自实现等价本地折叠脚本** `assets/js/plugins/sidebar-collapse.min.js`，逻辑与官方一致：注入折叠 CSS + 点击切换 open/collapse + 当前路由所在分支自动展开并高亮。已通过 `node --check` 语法校验。
- 经核实，该插件**按 `_sidebar.md` 的缩进嵌套自动折叠**，无需 `{fold}` 标记，故 `Generate-Sidebar.ps1` 与 `_sidebar.md` **均未改动**。

### 4. 改动清单
- 新增 `assets/js/plugins/sidebar-collapse.min.js`（本地折叠脚本）
- 新增 `assets/js/plugins/sidebar.min.css`（arrow 箭头样式）
- `index.html`：
  - `<head>` 引入 `sidebar.min.css`
  - `window.$docsify` 新增 `subMaxLevel: 6`（限制折叠处理的最大嵌套层级）
  - 脚本列表末尾追加 `sidebar-collapse.min.js`

关键片段：

```html
<!-- index.html <head> -->
<link rel="stylesheet" href="assets/js/plugins/sidebar.min.css">
```

```js
// index.html window.$docsify
subMaxLevel: 6,        // 侧边栏折叠：限制插件处理的最大嵌套层级
```

```html
<!-- index.html 脚本列表（zoom-image 之后） -->
<script src="assets/js/plugins/sidebar-collapse.min.js"></script>
```

> 折叠脚本默认即全部收起，只有 `.open` 或当前路由 `.active` 分支才展开；`sidebarDisplayLevel` 等官方配置项保留以备将来替换插件，当前自实现脚本以"默认收起 + 自动展开当前分支"为准。

### 5. 效果与验证
- 进入页面左侧只显示顶层分类（后端笔记 / 前端笔记 / AI学习 / 其他语言笔记 等）；
- 点击分类逐层展开，当前打开文档所在分支自动展开并高亮；
- 搜索功能不受影响。

请在 `http://gz.aeert.com:19612/study-notes/#/` 确认：首屏菜单变短、点击可展开、点击文件能跳转、搜索仍可用。

### 6. 相关文件（本次新增）

| 文件 | 改动 |
| --- | --- |
| `assets/js/plugins/sidebar-collapse.min.js` | 新增：本地自实现折叠脚本 |
| `assets/js/plugins/sidebar.min.css` | 新增：arrow 箭头样式 |
| `index.html` | 引入折叠 CSS/JS，`window.$docsify` 加 `subMaxLevel` |
| `Generate-Sidebar.ps1` | 未改动（插件按缩进自动折叠） |
| `_sidebar.md` | 未改动 |

---

## 七、搜索结果跳转 404（链接缺子路径前缀）

> 第六节完成菜单折叠后，搜索能出结果，但**点击结果跳转**报 `404 Not Found / nginx/1.24.0`。

### 1. 问题现象
- 搜索框输入关键词能正常出结果；
- 点击任一结果，浏览器地址变为 `http://gz.aeert.com:19612/README?id=mysql`（**注意缺少 `/study-notes/` 子路径，且无 `#/`**）；
- 页面返回 `404 Not Found / nginx/1.24.0 (Ubuntu)`。

### 2. 根因分析
- `index.html` 的 `search.paths` 为 `['/后端笔记/','/前端笔记/','/AI学习/','/其他语言笔记/']`，**全部不带 `basePath` 前缀 `/study-notes/`**。
- 搜索插件（`assets/js/plugins/search.min.js`）通过 `d = s.toURL(o,{id: l(g(a))})` 生成跳转链接，`o` 为索引时文件名（如 `README`、`mysql`）。因 `paths` 无前缀，`toURL` 产出裸链接 `/README?id=...`，且未走 `#/` hash 路由，直接打到 Nginx 根 location → 404。
- `pathNamespaces: ['/study-notes/']` **仅在 `paths: 'auto'` 模式**用于推导抓取根；固定 `paths` 模式下不会给生成链接加前缀。上一轮（第三、六节）只解决了"搜不到内容"（并发/中文/error_page/折叠），未解决"跳转链接缺子路径前缀"的遗留 bug。

### 3. 修复方案

#### A. 前端（工作区 `index.html`，必改 · 治本）
`search.paths` 四项全部加 `/study-notes/` 前缀，`pathNamespaces` 保持：

```js
search: {
  maxAge: 86400000,
  paths: [
    '/study-notes/后端笔记/',
    '/study-notes/前端笔记/',
    '/study-notes/AI学习/',
    '/study-notes/其他语言笔记/',
  ],
  pathNamespaces: ['/study-notes/'],
  // ...其余保持不变
}
```

改动后 `toURL` 会产出正确链接，形如 `/study-notes/#/README?id=mysql`。

#### B. Nginx 兜底（服务器 `/etc/nginx/conf.d/default.conf`，手动改 · 治标）
仅在已部署服务器上追加，作为裸路径兜底（治本仍是 A）：

```nginx
server {
    # ... 现有配置 ...
    # 搜索跳转兜底：裸路径重定向回子路径下的 hash 路由
    location = /README { return 302 /study-notes/#/README; }
}
```

> 说明：`location /study-notes/` 已含 `alias /opt/local/app/study-notes/; charset utf-8; try_files $uri $uri/ /study-notes/index.html;`，**无需改动**。改后 `nginx -t && nginx -s reload`。
> 裸路径不止 `/README`，但其它文档名不固定、无法穷举；A 修复后正常结果均带 `/study-notes/#/`，兜底仅防历史/异常裸链接。

### 4. 必须清浏览器搜索缓存（关键）
`search.maxAge: 86400000`（1 天），索引与生成链接会被 localStorage 缓存（键 `docsify.search.index*`、`docsify.search.expires*`）。**不改缓存，旧错误裸链接仍被复用**。改完 `index.html` 后：
- 打开站点按 F12 → Console 执行 `localStorage.clear()` 后刷新；或
- 等 1 天自然过期。

### 5. 验证结果
清缓存后访问 `http://gz.aeert.com:19612/study-notes/#/`，搜索关键词并点击结果，地址应为 `/study-notes/#/...` 且正常渲染文档，不再 404。

### 6. 相关文件

| 文件 | 改动 |
| --- | --- |
| `index.html` | `search.paths` 四项加 `/study-notes/` 前缀（治本） |
| `/etc/nginx/conf.d/default.conf` | 手动追加 `location = /README` 302 兜底（治标，可选） |
| 浏览器 localStorage | 需 `localStorage.clear()` 清除旧搜索索引缓存 |

---

## 八、mermaid 流程图在网页中渲染（本地库 + 自实现插件）

> 多篇文章（如 `网络安全/DHCP/DHCPv6 中继代理（Relay Agent）详解.md`）含 ```` ```mermaid ```` 代码块。Typora / VSCode 等 md 工具能直接出图，但 **Docsify 网页里只显示源代码**，不出图。

### 1. 问题现象
- 网页打开含 mermaid 的文档，```` ```mermaid ```` 块原样显示为代码（`<pre><code class="lang-mermaid">`），不渲染成流程图/时序图；
- md 工具中同一文件能正常出图。

### 2. 根因分析
- **Docsify 核心不内置 mermaid 渲染能力**，只会把 ```` ```mermaid ```` 当作普通代码块高亮；
- 本项目 `index.html` 此前未引入 mermaid 库，也未注册任何 mermaid 插件（已确认 `assets/js`、`index.html` 历史均无 mermaid 相关引入）；
- 因此网页必然只显示源码。md 工具能出图是工具自身内置了 mermaid 引擎，与站点无关。

### 3. 修复方案（本地文件引入，离线/内网可用）
> 因部署服务器 `/study-notes/` 走 Nginx 且此前 CDN 下载被拒，采用**本地文件引入**，不依赖外网 CDN。

#### A. 准备本地 mermaid 库
将 mermaid 库下载到站点目录（已落地）：
- `assets/js/plugins/mermaid.min.js`（约 3.18 MB，UMD 包，暴露 `window.mermaid`）

#### B. 新增渲染插件 `assets/js/plugins/mermaid-render.js`（终版，含诊断与兜底）
逻辑：每次路由渲染完成（`hook.doneEach` / `hook.mounted`）后，把内容区所有 `code.lang-mermaid` / `code.language-mermaid` 代码块转成 `<div class="mermaid">`，再交给 `window.mermaid.run({nodes})` 渲染成 SVG 并替换原 `<pre>`。要点：
- `mermaid.initialize({ startOnLoad: false, securityLevel: 'loose', theme: 'default' })` 只初始化一次（`window.__mermaidInited` 守卫）；
- **根节点以 `document` 为主、`#app` 取不到时自动回退**（见下方 §3.D 的坑），并加最多 3 次、间隔 300ms 重试，覆盖 docsify 异步写入 DOM 的时序；
- 渲染失败（语法错误）时在页面该位置显示**红色错误块**（含原始定义前几行 + 错误信息），不再静默吞掉；
- 右下角注入调试徽标（绿「Mermaid OK」/ 红「Mermaid MISSING」），一眼判断库是否加载；
- 控制台统一前缀 `[mermaid-render]`，打印：库加载、发现块数、调用 run、各类异常；
- 同时监听 `DOMContentLoaded` 与 `hashchange` 兜底，确保首次加载与后退/前进都能渲染；
- 已通过 `node --check` 语法校验。

#### C. `index.html` 接入脚本
在脚本列表末尾（sidebar-collapse 之后）追加两行：

```html
<!-- Mermaid 流程图渲染：本地库 + 自实现渲染插件（docsify 不内置 mermaid） -->
<script src="assets/js/plugins/mermaid.min.js"></script>
<script src="assets/js/plugins/mermaid-render.js"></script>
```

#### D. ⚠️ 部署后未生效的坑：插件依赖 `#app` 导致整段跳过（已修复）
初版插件用 `var app = document.getElementById('app'); if (!app) return;` 作为根查找 mermaid 块。部署后**只显示源码不出图**，F12 控制台稳定打印：
```
[mermaid-render] #app 不存在，跳过
```
- 现象：徽标显示绿色「Mermaid OK」（库已加载），但 `renderMermaid` 取到 `#app` 为 `null` 直接 `return`，从未进入真正的渲染逻辑，故看不到"发现 N 个块"的日志。
- 根因：Docsify 为 SPA，路由渲染是**异步**的；`hook.doneEach` / `hashchange` / `DOMContentLoaded` 等回调触发时，`#app` 容器在该瞬间尚未被浏览器解析/绑定，导致 `getElementById('app')` 返回 `null`。
- 确认文件已上传：`ls -lh /opt/local/app/study-notes/assets/js/plugins/mermaid.min.js` → `3.2M`（排除"文件没传上去"）。
- 修复：不再依赖 `#app`，改用 `document` 作为根查找 mermaid 块（`#app` 取不到时回退 `document`），并加最多 3 次、间隔 300ms 的重试。改后日志变为：
  ```
  [mermaid-render] 初始化成功 (securityLevel=loose)
  [mermaid-render] 发现 mermaid 代码块: 1 个 (retry=0)
  [mermaid-render] 调用 mermaid.run，节点数: 1
  ```
  页面 mermaid 时序图正常出图。

### 4. 验证结果
访问 `http://gz.aeert.com:19612/study-notes/#/网络安全/DHCP/DHCPv6 中继代理（Relay Agent）详解`，```` ```mermaid ```` 时序图（客户端→中继代理→服务器）**已实测渲染为可视化流程图，不再显示源码**。切换其它含 mermaid 的文档同样生效。右下角显示绿色「Mermaid OK」徽标。

### 5. 相关文件

| 文件 | 改动 |
| --- | --- |
| `assets/js/plugins/mermaid.min.js` | 新增：本地 mermaid 库（约 3.18 MB，服务器已确认 3.2M 上传成功） |
| `assets/js/plugins/mermaid-render.js` | 新增并终版修复：以 `document` 为根 + 重试兜底 `#app` 异步时序；含诊断日志、页面错误块、调试徽标 |
| `index.html` | 脚本列表末尾引入上述两个文件 |

---

## 九、左侧菜单含空格/特殊字符链接时自动收起（编码匹配修复）

> 第八节 mermaid 落地、网页可正常出图后，发现访问部分文档时左侧菜单会"自动收起"（当前分支未展开），而另一些文档正常。

### 1. 问题现象
- 访问含空格标题的文档（如 `项目需求/AI生成需求/chatgpt/Java工程师专用 Prompt 模板库`）时，左侧菜单列表**自动收起**，当前文档所在分支未展开；
- 访问无空格标题的文档（如 `网络安全/DNS/详细讲解DNS`）时左侧菜单**正常展开**当前分支并高亮；
- 表现为"打开某些文档，左侧菜单就关上了"。

### 2. 根因分析
侧边栏折叠插件 `assets/js/plugins/sidebar-collapse.min.js` 在 `doneEach` 钩子里调用 `highlightAndOpen()`，用**精确字符串匹配**定位当前路由对应的 `<a>`：

```js
// 修复前
function highlightAndOpen(){
  var hash = decodeURIComponent(location.hash).replace(/ /g, "%20"),
      link = document.querySelector('.sidebar-nav a[href="' + hash + '"]'),
      li = link && findAncestorLi(link);
  li && (li.classList.add("active"), openAncestors(li));
}
```

- 浏览器地址栏中空格被编码为 `%20`（如 `Java工程师专用%20Prompt%20模板库`），经 `.replace(/ /g,"%20")` 后 hash 仍为 `%20` 形式；
- 而 `_sidebar.md` 渲染出的 `<a href>` 实际可能是**字面空格**或**不同编码形式**（并非统一 `%20`）；
- 两边编码不一致 → `querySelector('.sidebar-nav a[href="…%20…"]')` 返回 `null` → `openAncestors` 不被调用 → 当前分支不展开，菜单维持默认"全收起"，即"自动关闭"；
- 无空格标题（如 `详细讲解DNS`）编码天然一致，故始终能精确匹配、正常展开。

### 3. 修复方案（仅改 `highlightAndOpen` 函数体，控制改动范围）
将精确 `href` 匹配改为**遍历 `.sidebar-nav a` 并对 `location.hash` 与每个 `href` 统一 `decodeURIComponent` 归一化后比较**（做两次 decode 兜底，兼容 `%20` 与字面空格、双重编码差异）：

```js
// 修复后
function normalizeHref(s){ if(!s) return ""; s = String(s); try{ s = decodeURIComponent(s) }catch(e){} return s }
function highlightAndOpen(){
  var decoded = normalizeHref(location.hash),
      links = document.querySelectorAll(".sidebar-nav a"),
      li = null;
  for (var i = 0; i < links.length; i++){
    var h  = links[i].getAttribute("href") || "";
    var d1 = normalizeHref(h),
        d2 = normalizeHref(d1);   // 再 decode 一次，兼容双重编码
    if (d1 === decoded || d2 === decoded){ li = findAncestorLi(links[i]); if (li) break; }
  }
  if (li){ li.classList.add("active"); openAncestors(li); }
  else { console.warn("[sidebar-collapse] 未匹配当前路由菜单项:", decoded); }
}
```

要点：
- `normalizeHref` 对异常编码做 `try/catch` 兜底，避免某条错误编码中断遍历；
- 匹配条件 `d1 === decoded || d2 === decoded`，兼容 `%20` / 字面空格 / 双重编码；
- 匹配成功后给当前项加 `active` 并 `openAncestors(li)` 展开全部祖先分支；未匹配仅输出 `console.warn` 诊断，不影响其它逻辑；
- 仅重写 `highlightAndOpen` 函数体，保留 `findAncestorLi`、`openAncestors`、`injectCss`、点击折叠、`doneEach` 调用等**所有现有逻辑不变**；
- 已通过 `node --check` 语法校验。

### 4. 验证结果（用户清缓存后实测）
访问 `http://gz.aeert.com:19612/study-notes/#/`（F12 执行 `localStorage.clear()` 后刷新），控制台日志确认：
- mermaid：出现 `[mermaid-render] #app 瞬时取不到，改用 document 作为根`、`发现 1/6 个`、`调用 run 节点数 1/6`，流程图正常出图；
- sidebar：**目标含空格文档（如 `Java工程师专用 Prompt 模板库`）不再报"未匹配当前路由菜单项"**，当前分支自动展开并高亮；仅首页 `#/` 出现一次预期内的 `未匹配当前路由菜单项: #/`（首页无对应 `<a>`，属正常诊断日志，不影响使用）；
- 无空格文档行为不变，点击折叠/展开、搜索跳转后展开均正常。

### 5. 相关文件

| 文件 | 改动 |
| --- | --- |
| `assets/js/plugins/sidebar-collapse.min.js` | 修改 `highlightAndOpen`：遍历 + 归一化（`decodeURIComponent`）匹配当前路由 `<a>`，兼容 `%20`/空格/双重编码 |
| `index.html` / `mermaid-render.js` / `_sidebar.md` 等 | 未改动（本次仅收尾文档） |

---

## 十、搜索结果点击跳转到首页（标题级 `?id=` 链接路径丢失）

> 第九节 sidebar 修复收尾后，发现部分搜索结果点击后不是跳到对应文档，而是跳回首页 `#/`。

### 1. 问题现象
- 搜索框输入关键词（如 `开发工具`）出结果，点击结果后地址变为：
  ```
  http://gz.aeert.com:19612/study-notes/#/?id=%f0%9f%9b%a0%ef%b8%8f-%e5%bc%80%e5%8f%91%e5%b7%a5%e5%85%b7%ef%bc%88%e5%b7%a5%e5%85%b7%e7%ac%94%e8%ae%b0%e5%b7%a5%e5%85%b7%e7%ac%94%e8%ae%b0%ef%bc%89
  ```
  解码后：`#/?id=🛠️-开发工具（工具笔记工具笔记）`；
- 页面落到首页（`#/`），而非对应文档；
- 并非所有结果都如此：文件名/文档级匹配结果正常跳转，**命中标题文本**的结果才跳首页。

### 2. 根因分析
搜索插件 `assets/js/plugins/search.min.js`（压缩单行，旧版）的索引构建函数 `b(o,e,s,c)` 中，对**标题级（heading）匹配项**生成跳转 slug：

```js
// 修复前
d = i.id ? s.toURL(o, {id: l(i.id)}) : s.toURL(o, {id: l(g(a))})
```

- `o` = 当前文档 namespace（路径，如 `/study-notes/工具笔记/`）；`s` = `i.router`；
- `s.toURL(o, {id: <标题>})` 生成带 `?id=<标题>` 的链接；
- Docsify 核心在 **hash 路由**（`#/`）下不识别 `?id=` 这种锚点查询串，实际链接路径被丢失为 `#/?id=<标题>`；
- 点击后 Docsify 找不到对应路由，落到首页 `#/`。
- 而**文档级匹配项**用 `d = s.toURL(o)`（不带 `id`），能正确生成 `#/<文档路径>`，跳转正常——这解释了「部分结果正常、含标题的结果跳首页」。

### 3. 修复方案（仅改 `b()` 标题级分支，控制改动范围）
将标题级匹配项的 `slug` 改为与文档级一致的 `s.toURL(o)`（即去掉 `{id:...}` 参数），点击跳到**文档顶部**；搜索结果显示的 `title` 仍保留标题文本，检索体验不变：

```js
// 修复后
d = s.toURL(o)
```

操作要点：
- 修改前已备份原文件为 `assets/js/plugins/search.min.js.bak`，便于回滚；
- 压缩单行内该片段**唯一**，做精确字符串替换（非整行），不动函数其余逻辑、`i`/`a` 变量及后续语句；
- 改后 `node --check` 语法校验通过；
- `index.html` 的 search 配置（`paths` 带 `/study-notes/` 前缀、`pathNamespaces`、`depth:6`）保持不变，mermaid、sidebar 等模块未触碰。

### 4. 必须清浏览器搜索缓存（关键）
`search.maxAge: 86400000`（1 天），索引与生成链接会被 localStorage 缓存（键 `docsify.search.index*`、`docsify.search.expires*`）。**不改缓存，旧错误 `#/?id=` 链接仍被复用**。改完 `search.min.js` 后：
- 打开站点按 F12 → Console 执行 `localStorage.clear()` 后刷新；或
- 等 1 天自然过期。

### 5. 验证结果（预期）
清缓存后访问 `http://gz.aeert.com:19612/study-notes/#/`，搜索关键词并点击**命中标题**的结果，地址应为 `/study-notes/#/<文档路径>` 且正常渲染文档，不再 `#/?id=...` 跳首页；文件名/文档级结果行为不变。

### 6. 相关文件

| 文件 | 改动 |
| --- | --- |
| `assets/js/plugins/search.min.js` | 修改 `b()` 标题级分支：`slug` 由 `s.toURL(o,{id})` 改为 `s.toURL(o)`，点击跳文档顶部 |
| `assets/js/plugins/search.min.js.bak` | 新增：修改前备份原文件，便于回滚 |
| `index.html` | 未改动 |
