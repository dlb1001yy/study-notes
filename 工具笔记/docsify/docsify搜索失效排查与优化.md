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
