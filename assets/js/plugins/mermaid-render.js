/**
 * Docsify Mermaid 渲染插件（本地自实现，依赖同目录 mermaid.min.js）
 *
 * 作用：docsify 默认把 ```mermaid 代码块渲染成 <pre><code class="lang-mermaid">，
 * 不会出图。本插件在每次路由渲染完成后，把这些代码块交给 mermaid 渲染成 SVG。
 *
 * 用法：在 index.html 中先引入 mermaid.min.js，再引入本插件：
 *   <script src="assets/js/plugins/mermaid.min.js"></script>
 *   <script src="assets/js/plugins/mermaid-render.js"></script>
 */
(function () {
  function renderMermaid() {
    if (typeof window.mermaid === 'undefined') {
      console.warn('[mermaid-render] mermaid 库未加载，跳过渲染');
      return;
    }
    // 初始化（只执行一次）
    if (!window.__mermaidInited) {
      try {
        window.mermaid.initialize({
          startOnLoad: false,
          securityLevel: 'loose',
          theme: 'default',
        });
        window.__mermaidInited = true;
      } catch (e) {
        console.error('[mermaid-render] initialize 失败', e);
        return;
      }
    }

    var app = document.getElementById('app');
    if (!app) return;

    // 找到所有 ```mermaid 代码块
    var blocks = app.querySelectorAll('pre > code.lang-mermaid, pre > code.language-mermaid');
    var idx = 0;
    blocks.forEach(function (codeEl) {
      var pre = codeEl.parentNode;
      if (pre && pre.getAttribute('data-mermaid-rendered') === 'true') return;

      var graphDef = codeEl.textContent;
      var id = 'mermaid-svg-' + Date.now() + '-' + (idx++);
      var container = document.createElement('div');
      container.className = 'mermaid-block';

      window.mermaid
        .render(id, graphDef)
        .then(function (result) {
          container.innerHTML = result.svg;
          if (pre && pre.parentNode) {
            pre.parentNode.replaceChild(container, pre);
          }
        })
        .catch(function (err) {
          console.error('[mermaid-render] 渲染失败', err);
          // 渲染失败保留原代码块，不破坏内容
          if (pre) pre.setAttribute('data-mermaid-rendered', 'true');
        });
    });
  }

  // 作为 docsify 插件注册（若 docsify 已存在）
  if (window.$docsify && Array.isArray(window.$docsify.plugins)) {
    window.$docsify.plugins.push(function (hook) {
      hook.doneEach(function () {
        // 等 DOM 更新完成
        setTimeout(renderMermaid, 0);
      });
    });
  }

  // 兜底：即使没走插件注册，也监听 DOMContentLoaded 与 hashchange 渲染
  document.addEventListener('DOMContentLoaded', function () {
    setTimeout(renderMermaid, 300);
  });
  window.addEventListener('hashchange', function () {
    setTimeout(renderMermaid, 300);
  });
})();
