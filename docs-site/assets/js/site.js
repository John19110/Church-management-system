// My Church architecture docs: theme, navigation, code copy, Mermaid, table of contents, search.
(function () {
  'use strict';

  var root = document.body.getAttribute('data-root') || '';
  var html = document.documentElement;

  // ---------- theme ----------

  function currentTheme() {
    return html.getAttribute('data-theme') === 'dark' ? 'dark' : 'light';
  }

  var themeBtn = document.querySelector('.theme-btn');
  if (themeBtn) {
    themeBtn.addEventListener('click', function () {
      var next = currentTheme() === 'dark' ? 'light' : 'dark';
      html.setAttribute('data-theme', next);
      try { localStorage.setItem('docs-theme', next); } catch (e) { /* storage disabled */ }
      renderMermaid();
    });
  }

  // ---------- mobile navigation ----------

  var menuBtn = document.querySelector('.menu-btn');
  var backdrop = document.querySelector('.sidebar-backdrop');

  function setNav(open) {
    document.body.classList.toggle('nav-open', open);
    if (menuBtn) menuBtn.setAttribute('aria-expanded', String(open));
    if (backdrop) backdrop.hidden = !open;
  }

  if (menuBtn) menuBtn.addEventListener('click', function () { setNav(!document.body.classList.contains('nav-open')); });
  if (backdrop) backdrop.addEventListener('click', function () { setNav(false); });
  document.querySelectorAll('.sidebar a').forEach(function (a) {
    a.addEventListener('click', function () { setNav(false); });
  });

  var activeNav = document.querySelector('.sidebar a.active');
  if (activeNav && activeNav.scrollIntoView) activeNav.scrollIntoView({ block: 'nearest' });

  // Prefetch documentation pages on hover so navigation feels instant.
  var prefetched = {};
  document.querySelectorAll('.sidebar nav a, .pager a').forEach(function (a) {
    a.addEventListener('mouseenter', function () {
      var href = a.href.split('#')[0];
      if (prefetched[href] || href === location.href.split('#')[0]) return;
      prefetched[href] = true;
      var l = document.createElement('link');
      l.rel = 'prefetch';
      l.href = href;
      document.head.appendChild(l);
    });
  });

  // ---------- copy buttons ----------

  function copyText(text) {
    if (navigator.clipboard && window.isSecureContext) return navigator.clipboard.writeText(text);
    return new Promise(function (resolve, reject) {
      var ta = document.createElement('textarea');
      ta.value = text;
      ta.setAttribute('readonly', '');
      ta.style.position = 'fixed';
      ta.style.opacity = '0';
      document.body.appendChild(ta);
      ta.select();
      try { document.execCommand('copy') ? resolve() : reject(); } catch (e) { reject(e); }
      document.body.removeChild(ta);
    });
  }

  document.querySelectorAll('.code-block').forEach(function (block) {
    var head = block.querySelector('.code-head');
    var code = block.querySelector('pre code');
    if (!head || !code) return;
    var btn = document.createElement('button');
    btn.type = 'button';
    btn.className = 'copy-btn';
    btn.textContent = 'Copy';
    btn.setAttribute('aria-label', 'Copy code to clipboard');
    btn.addEventListener('click', function () {
      copyText(code.textContent).then(function () {
        btn.textContent = 'Copied';
        btn.classList.add('copied');
      }, function () {
        btn.textContent = 'Copy failed';
      }).then(function () {
        setTimeout(function () { btn.textContent = 'Copy'; btn.classList.remove('copied'); }, 1600);
      });
    });
    head.appendChild(btn);
  });

  // ---------- mermaid ----------

  var diagrams = Array.prototype.slice.call(document.querySelectorAll('pre.mermaid'));
  diagrams.forEach(function (el) { el.setAttribute('data-source', el.textContent); });

  // Mermaid scales diagrams down to the column width; "Expand" shows the natural size with scrolling.
  function applyDiagramSize(block) {
    var svg = block.querySelector('pre.mermaid svg');
    if (!svg) return;
    var expanded = block.classList.contains('expanded');
    var vb = svg.viewBox && svg.viewBox.baseVal;
    if (expanded && vb && vb.width) {
      svg.style.width = Math.max(vb.width, block.clientWidth - 40) + 'px';
      svg.style.maxWidth = 'none';
    } else {
      svg.style.width = '';
      svg.style.maxWidth = '';
    }
  }

  document.querySelectorAll('.mermaid-expand').forEach(function (btn) {
    btn.addEventListener('click', function () {
      var block = btn.closest('.mermaid-block');
      var expanded = block.classList.toggle('expanded');
      btn.textContent = expanded ? 'Fit to width' : 'Expand';
      btn.setAttribute('aria-pressed', String(expanded));
      applyDiagramSize(block);
    });
  });

  var renderToken = 0;
  function renderMermaid() {
    if (!diagrams.length || !window.mermaid) return;
    var token = ++renderToken;
    var dark = currentTheme() === 'dark';
    window.mermaid.initialize({
      startOnLoad: false,
      securityLevel: 'strict',
      theme: dark ? 'dark' : 'default',
      fontFamily: getComputedStyle(document.body).fontFamily,
      flowchart: { htmlLabels: true, curve: 'basis' },
      er: { useMaxWidth: true },
      sequence: { useMaxWidth: true },
    });
    diagrams.forEach(function (el) {
      el.removeAttribute('data-processed');
      el.textContent = el.getAttribute('data-source');
      var err = el.parentNode.querySelector('.mermaid-error');
      if (err) err.remove();
    });
    diagrams.reduce(function (chain, el) {
      return chain.then(function () {
        if (token !== renderToken) return;
        return window.mermaid.run({ nodes: [el] }).then(function () {
          applyDiagramSize(el.closest('.mermaid-block'));
        }, function (e) {
          el.setAttribute('data-processed', 'true');
          el.style.color = 'inherit';
          el.style.textAlign = 'left';
          el.textContent = el.getAttribute('data-source');
          var msg = document.createElement('div');
          msg.className = 'mermaid-error';
          msg.textContent = 'Diagram could not be rendered: ' + (e && e.message ? e.message : e);
          el.parentNode.appendChild(msg);
          if (window.console) console.error('Mermaid render failed', e);
        });
      });
    }, Promise.resolve());
  }
  if (diagrams.length) {
    if (window.mermaid) renderMermaid();
    else window.addEventListener('load', renderMermaid);
  }

  // ---------- table of contents scroll spy ----------

  var tocLinks = Array.prototype.slice.call(document.querySelectorAll('.toc a'));
  if (tocLinks.length && 'IntersectionObserver' in window) {
    var byId = {};
    tocLinks.forEach(function (a) { byId[decodeURIComponent(a.getAttribute('href').slice(1))] = a; });
    var headings = Object.keys(byId).map(function (id) { return document.getElementById(id); }).filter(Boolean);
    var visible = {};
    var observer = new IntersectionObserver(function (entries) {
      entries.forEach(function (e) { visible[e.target.id] = e.isIntersecting; });
      var firstVisible = headings.find(function (h) { return visible[h.id]; });
      if (!firstVisible) {
        var above = headings.filter(function (h) { return h.getBoundingClientRect().top < 120; });
        firstVisible = above[above.length - 1];
      }
      tocLinks.forEach(function (a) { a.classList.remove('active'); });
      if (firstVisible && byId[firstVisible.id]) byId[firstVisible.id].classList.add('active');
    }, { rootMargin: '-70px 0px -65% 0px' });
    headings.forEach(function (h) { observer.observe(h); });
  }

  // ---------- search ----------

  var input = document.getElementById('search-input');
  var results = document.getElementById('search-results');
  var indexState = 'idle';
  var selected = -1;

  function loadIndex(cb) {
    if (window.DOCS_SEARCH_INDEX) { indexState = 'ready'; cb(); return; }
    if (indexState === 'loading') { document.addEventListener('docs-index-ready', cb, { once: true }); return; }
    indexState = 'loading';
    var s = document.createElement('script');
    s.src = root + 'assets/js/search-index.js';
    s.onload = function () { indexState = 'ready'; cb(); document.dispatchEvent(new Event('docs-index-ready')); };
    s.onerror = function () { indexState = 'error'; showMessage('Search index could not be loaded.'); };
    document.head.appendChild(s);
  }

  function escapeHtml(s) {
    return s.replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; });
  }

  function escapeRegex(s) { return s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'); }

  function highlight(text, terms) {
    var out = escapeHtml(text);
    terms.forEach(function (t) {
      out = out.replace(new RegExp('(' + escapeRegex(escapeHtml(t)) + ')', 'gi'), '<mark>$1</mark>');
    });
    return out;
  }

  function snippet(text, terms) {
    var lower = text.toLowerCase();
    var pos = -1;
    for (var i = 0; i < terms.length && pos < 0; i++) pos = lower.indexOf(terms[i]);
    if (pos < 0) return text.slice(0, 160);
    var start = Math.max(0, pos - 60);
    var end = Math.min(text.length, pos + 120);
    return (start > 0 ? '… ' : '') + text.slice(start, end) + (end < text.length ? ' …' : '');
  }

  function search(query) {
    var terms = query.toLowerCase().split(/\s+/).filter(function (t) { return t.length > 0; });
    if (!terms.length) return { terms: terms, hits: [] };
    var hits = [];
    window.DOCS_SEARCH_INDEX.forEach(function (e) {
      var title = e.t.toLowerCase(), head = e.h.toLowerCase(), text = e.x.toLowerCase();
      var score = 0;
      for (var i = 0; i < terms.length; i++) {
        var t = terms[i];
        var inHead = head.indexOf(t) >= 0, inTitle = title.indexOf(t) >= 0;
        var count = 0, idx = text.indexOf(t);
        while (idx >= 0 && count < 20) { count++; idx = text.indexOf(t, idx + t.length); }
        if (!inHead && !inTitle && !count) return;
        score += (inHead ? 12 : 0) + (inTitle ? 4 : 0) + Math.min(count, 10);
      }
      if (head === query.toLowerCase().trim()) score += 30;
      hits.push({ e: e, score: score });
    });
    hits.sort(function (a, b) { return b.score - a.score; });
    return { terms: terms, hits: hits.slice(0, 25) };
  }

  function showMessage(msg) {
    results.innerHTML = '<div class="sr-empty">' + escapeHtml(msg) + '</div>';
    results.hidden = false;
    input.setAttribute('aria-expanded', 'true');
  }

  function hideResults() {
    results.hidden = true;
    input.setAttribute('aria-expanded', 'false');
    selected = -1;
  }

  function renderResults() {
    var q = input.value.trim();
    if (q.length < 2) { hideResults(); return; }
    var r = search(q);
    if (!r.hits.length) { showMessage('No results for "' + q + '"'); return; }
    results.innerHTML = r.hits.map(function (h) {
      var e = h.e;
      var url = root + e.p + (e.a ? '#' + e.a : '');
      var path = e.h === e.t ? e.t : e.t + ' › ' + e.h;
      return '<a role="option" href="' + escapeHtml(url) + '">' +
        '<div class="sr-path">' + escapeHtml(e.t) + '</div>' +
        '<div class="sr-heading">' + highlight(e.h, r.terms) + '</div>' +
        '<div class="sr-snippet">' + highlight(snippet(e.x, r.terms), r.terms) + '</div>' +
        '</a>';
    }).join('');
    results.hidden = false;
    input.setAttribute('aria-expanded', 'true');
    selected = -1;
  }

  function moveSelection(delta) {
    var items = results.querySelectorAll('a');
    if (!items.length) return;
    selected = (selected + delta + items.length) % items.length;
    items.forEach(function (a, i) { a.classList.toggle('selected', i === selected); });
    items[selected].scrollIntoView({ block: 'nearest' });
  }

  if (input && results) {
    var timer;
    input.addEventListener('focus', function () { loadIndex(function () { if (input.value.trim()) renderResults(); }); });
    input.addEventListener('input', function () {
      clearTimeout(timer);
      timer = setTimeout(function () { loadIndex(renderResults); }, 90);
    });
    input.addEventListener('keydown', function (e) {
      if (e.key === 'ArrowDown') { e.preventDefault(); moveSelection(1); }
      else if (e.key === 'ArrowUp') { e.preventDefault(); moveSelection(-1); }
      else if (e.key === 'Enter') {
        var items = results.querySelectorAll('a');
        var target = items[selected >= 0 ? selected : 0];
        if (target) { e.preventDefault(); location.href = target.href; hideResults(); }
      } else if (e.key === 'Escape') { input.value = ''; hideResults(); input.blur(); }
    });
    results.addEventListener('click', function (e) { if (e.target.closest('a')) hideResults(); });
    document.addEventListener('click', function (e) { if (!e.target.closest('.search')) hideResults(); });
    document.addEventListener('keydown', function (e) {
      var tag = (document.activeElement && document.activeElement.tagName) || '';
      var typing = tag === 'INPUT' || tag === 'TEXTAREA' || (document.activeElement && document.activeElement.isContentEditable);
      if ((e.key === '/' && !typing) || ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'k')) {
        e.preventDefault();
        input.focus();
        input.select();
      } else if (e.key === 'Escape') {
        setNav(false);
      }
    });
  }
})();
