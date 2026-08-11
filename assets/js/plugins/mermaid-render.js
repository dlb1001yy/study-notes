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
  var LOG = '[mermaid-render]';

  // 顶部调试徽标：一眼判断 mermaid 库是否成功加载
  function ensureBadge() {
    var badge = document.getElementById('mermaid-debug-badge');
    if (!badge) {
      badge = document.createElement('div');
      badge.id = 'mermaid-debug-badge';
      badge.style.cssText =
        'position:fixed;right:8px;bottom:8px;z-index:9999;padding:4px 8px;' +
        'font:12px/1.4 monospace;color:#fff;border-radius:4px;opacity:.9;' +
        'pointer-events:none;';
      document.body.appendChild(badge);
    }
    var ok = typeof window.mermaid !== 'undefined';
    badge.textContent = ok ? 'Mermaid OK' : 'Mermaid MISSING';
    badge.style.background = ok ? '#2e7d32' : '#c62828';
    return ok;
  }

  // 渲染失败时，在页面该位置显示红色错误块（含原始定义片段）
  function showError(container, def, msg) {
    var box = document.createElement('pre');
    box.style.cssText =
      'color:#c00;background:#fff0f0;padding:8px;border:1px solid #f5c6cb;' +
      'white-space:pre-wrap;font-size:12px;';
    box.textContent =
      LOG + ' 渲染失败: ' + msg + '\n\n原始定义(前200字):\n' + (def || '').slice(0, 200);
    if (container && container.parentNode) {
      container.parentNode.replaceChild(box, container);
    }
  }

  function ensureInit() {
    if (window.__mermaidInited) return true;
    if (typeof window.mermaid === 'undefined') {
      console.warn(LOG + ' 未检测到 window.mermaid（mermaid.min.js 可能未加载/被拦截）');
      return false;
    }
    try {
      window.mermaid.initialize({
        startOnLoad: false,
        securityLevel: 'loose', // 允许 mermaid 图内使用 <br/> 等 HTML
        theme: 'default',
        suppressErrors: false,
      });
      window.__mermaidInited = true;
      console.log(LOG + ' 初始化成功 (securityLevel=loose)');
      return true;
    } catch (e) {
      console.error(LOG + ' initialize 失败', e);
      return false;
    }
  }

  function renderMermaid(retry) {
    retry = retry || 0;
    var ok = ensureInit();
    ensureBadge(); // 无论是否初始化，都刷新徽标状态
    if (!ok) return;

    // 根节点：优先 #app，取不到时回退到 document（docsify 异步渲染时序下 #app 可能瞬时取不到）
    var root = document.getElementById('app');
    if (!root) {
      if (retry === 0) console.warn(LOG + ' #app 瞬时取不到，改用 document 作为根');
      root = document;
    }
    if (!root) return;

    // 1) 把 ```mermaid 代码块转换为 <div class="mermaid">
    var blocks = root.querySelectorAll(
      'pre > code.lang-mermaid, pre > code.language-mermaid'
    );
    console.log(LOG + ' 发现 mermaid 代码块: ' + blocks.length + ' 个 (retry=' + retry + ')');
    if (blocks.length === 0) {
      // docsify 可能尚未把内容写入 DOM，轻量重试（最多 3 次，间隔 300ms）
      if (retry < 3) {
        setTimeout(function () {
          renderMermaid(retry + 1);
        }, 300);
      }
      return;
    }
    blocks.forEach(function (codeEl) {
      var pre = codeEl.parentNode;
      if (!pre || pre.getAttribute('data-mermaid-done') === '1') return;
      pre.setAttribute('data-mermaid-done', '1');
      var def = codeEl.textContent;
      var div = document.createElement('div');
      div.className = 'mermaid';
      div.textContent = def; // 用 textContent 保留原始定义，避免 HTML 注入
      if (pre.parentNode) pre.parentNode.replaceChild(div, pre);
    });

    // 2) 交给 mermaid 渲染（未渲染过的 .mermaid）
    var targets = root.querySelectorAll('.mermaid:not([data-processed])');
    if (!targets.length) {
      console.log(LOG + ' 无待渲染 .mermaid 节点');
      return;
    }
    console.log(LOG + ' 调用 mermaid.run，节点数: ' + targets.length);

    try {
      window.mermaid.run({
        nodes: Array.prototype.slice.call(targets),
        suppressErrors: false,
      });
    } catch (e) {
      console.error(LOG + ' run 抛错', e);
      // run 同步抛错时，把错误显示在第一个节点
      showError(targets[0], targets[0] ? targets[0].textContent : '', String(e));
    }
  }

  // 作为 docsify 插件注册（docsify 已存在时）
  if (window.$docsify && Array.isArray(window.$docsify.plugins)) {
    window.$docsify.plugins.push(function (hook) {
      hook.doneEach(function () {
        setTimeout(renderMermaid, 0);
      });
      // mounted 也触发一次，覆盖首次加载的时序边界
      hook.mounted(function () {
        setTimeout(renderMermaid, 0);
      });
    });
  }

  // 兜底：首次加载与 hashchange（后退/前进）也能渲染
  document.addEventListener('DOMContentLoaded', function () {
    setTimeout(renderMermaid, 300);
  });
  window.addEventListener('hashchange', function () {
    setTimeout(renderMermaid, 300);
  });
})();
