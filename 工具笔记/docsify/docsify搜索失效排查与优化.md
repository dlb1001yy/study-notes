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
