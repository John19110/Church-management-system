// Generates the static documentation website from docs/architecture/*.md.
//
//   node docs-site/scripts/build.mjs              -> regenerates docs-site/index.html, pages/, search index
//   node docs-site/scripts/build.mjs --site _site -> also assembles the full GitHub Pages folder
//
// No npm install is needed: marked and highlight.js are vendored in scripts/vendor
// and only run at build time. Mermaid is vendored in assets/vendor and runs in the browser.

import { readFileSync, writeFileSync, readdirSync, mkdirSync, rmSync, cpSync, existsSync, statSync } from 'node:fs';
import { createRequire } from 'node:module';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const require = createRequire(import.meta.url);
const scriptsDir = path.dirname(fileURLToPath(import.meta.url));
const siteDir = path.resolve(scriptsDir, '..');
const repoRoot = path.resolve(siteDir, '..');
const srcDir = path.join(repoRoot, 'docs', 'architecture');
const publicDocsDir = path.join(repoRoot, 'docs');

const REPO_URL = 'https://github.com/John19110/Church-management-system';
const BRANCH = 'main';
const SITE_NAME = 'My Church Architecture';

const { Marked } = require('./vendor/marked.umd.js');
const hljs = require('./vendor/highlight.min.js');
globalThis.hljs = hljs;
require('./vendor/dart.min.js');
require('./vendor/powershell.min.js');

// Sidebar groups. Titles come from each file's H1; files missing on disk are skipped,
// and Markdown files not listed here are appended under "Other".
const NAV_GROUPS = [
  { group: 'Start here', files: ['README.md', '00-system-overview.md'] },
  { group: 'Backend', files: ['01-backend-architecture.md', '02-api-request-lifecycle.md', '03-business-logic-and-repositories.md', '04-database-architecture.md'] },
  { group: 'Security', files: ['05-authentication-authorization.md', '06-multi-tenancy.md'] },
  { group: 'Frontend', files: ['07-flutter-architecture.md', '08-frontend-backend-integration.md'] },
  { group: 'Operations and quality', files: ['09-external-services-infrastructure.md', '10-testing-and-quality.md'] },
  { group: 'Guides', files: ['11-developer-guide.md', '12-feature-walkthroughs.md'] },
  { group: 'Decisions', files: ['13-architecture-decisions-and-technical-debt.md'] },
];

const PUBLIC_LINKS = [
  { label: 'Privacy Policy', href: 'privacy-policy.html' },
  { label: 'Account Deletion', href: 'account-deletion/' },
  { label: 'Notification image', href: 'images/notifications/my-church-notification.png' },
];

const LANG_LABELS = { csharp: 'C#', cs: 'C#', dart: 'Dart', powershell: 'PowerShell', ps1: 'PowerShell', json: 'JSON', yaml: 'YAML', yml: 'YAML', bash: 'Bash', sh: 'Shell', xml: 'XML', html: 'HTML', sql: 'SQL' };

const args = process.argv.slice(2);
const siteOutArg = args.includes('--site') ? args[args.indexOf('--site') + 1] : null;

// ---------- helpers ----------

const escapeHtml = (s) => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;').replace(/'/g, '&#39;');
const decodeEntities = (s) => s.replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&quot;/g, '"').replace(/&#39;/g, "'").replace(/&amp;/g, '&');
const stripTags = (html) => decodeEntities(html.replace(/<[^>]+>/g, ''));

// Same rules GitHub uses for heading anchors, so links written for GitHub keep working.
const slugify = (text) => text.trim().toLowerCase().replace(/[^\p{L}\p{N}\s\-_]/gu, '').replace(/\s/g, '-');

const pageFileFor = (mdName) => (mdName === 'README.md' ? 'index.html' : `pages/${mdName.replace(/\.md$/, '.html')}`);

function relativeUrl(fromPageFile, toPageFile) {
  const fromDir = path.posix.dirname(fromPageFile);
  let rel = path.posix.relative(fromDir, toPageFile);
  return rel || path.posix.basename(toPageFile);
}

const rootPrefix = (pageFile) => (pageFile.includes('/') ? '../' : '');

function shortTitle(h1) {
  return h1.replace(/^\d+\s*[—-]\s*/, '').trim();
}

// ---------- discover documents ----------

const mdFiles = readdirSync(srcDir).filter((f) => f.endsWith('.md')).sort();
const docs = new Map();
for (const file of mdFiles) {
  const md = readFileSync(path.join(srcDir, file), 'utf8');
  const h1 = (md.match(/^#\s+(.+)$/m) || [null, file])[1].trim();
  docs.set(file, { file, md, h1, title: file === 'README.md' ? 'Home' : shortTitle(h1), pageFile: pageFileFor(file) });
}

const nav = [];
const listed = new Set();
for (const g of NAV_GROUPS) {
  const items = g.files.filter((f) => docs.has(f));
  items.forEach((f) => listed.add(f));
  if (items.length) nav.push({ group: g.group, files: items });
}
const unlisted = mdFiles.filter((f) => !listed.has(f));
if (unlisted.length) nav.push({ group: 'Other', files: unlisted });

const order = nav.flatMap((g) => g.files);
const groupOf = new Map(nav.flatMap((g) => g.files.map((f) => [f, g.group])));

// ---------- markdown rendering ----------

const problems = [];

function renderDoc(doc) {
  const headings = [];
  const usedIds = new Map();
  const links = [];
  let hasMermaid = false;

  const marked = new Marked({ gfm: true });
  marked.use({
    renderer: {
      heading({ tokens, depth }) {
        const inner = this.parser.parseInline(tokens);
        const text = stripTags(inner);
        let id = slugify(text);
        const seen = usedIds.get(id) || 0;
        usedIds.set(id, seen + 1);
        if (seen) id = `${id}-${seen}`;
        headings.push({ depth, id, text });
        return `<h${depth} id="${id}">${inner}<a class="heading-anchor" href="#${id}" aria-label="Link to this section">#</a></h${depth}>\n`;
      },
      code({ text, lang }) {
        const language = (lang || '').trim().split(/\s+/)[0].toLowerCase();
        if (language === 'mermaid') {
          hasMermaid = true;
          return `<div class="mermaid-block"><div class="mermaid-toolbar"><span>Diagram</span><button type="button" class="mermaid-expand" aria-pressed="false">Expand</button></div><pre class="mermaid">${escapeHtml(text)}</pre></div>\n`;
        }
        let body;
        if (language && hljs.getLanguage(language)) {
          body = hljs.highlight(text, { language, ignoreIllegals: true }).value;
        } else {
          body = escapeHtml(text);
        }
        const label = LANG_LABELS[language] || (language ? language : 'Text');
        return `<div class="code-block"><div class="code-head"><span class="code-lang">${escapeHtml(label)}</span></div><pre><code class="hljs${language ? ` language-${escapeHtml(language)}` : ''}">${body}</code></pre></div>\n`;
      },
      link({ href, title, tokens }) {
        const inner = this.parser.parseInline(tokens);
        const resolved = resolveHref(doc, href);
        if (resolved.internal) links.push({ target: resolved.targetFile, anchor: resolved.anchor, raw: href });
        const titleAttr = title ? ` title="${escapeHtml(title)}"` : '';
        const ext = resolved.external ? ' target="_blank" rel="noopener noreferrer"' : '';
        return `<a href="${escapeHtml(resolved.url)}"${titleAttr}${ext}>${inner}</a>`;
      },
      codespan({ text }) {
        // Allow line breaks after "/" and "." so long paths wrap inside narrow table cells.
        return `<code>${escapeHtml(text).replace(/([/.])(?=[^\s])/g, '$1<wbr>')}</code>`;
      },
      html({ text }) {
        return escapeHtml(text);
      },
    },
  });

  let html = marked.parse(doc.md);
  html = html.replace(/<table>/g, '<div class="table-wrap"><table>').replace(/<\/table>/g, '</table></div>');
  return { html, headings, links, hasMermaid };
}

function resolveHref(doc, href) {
  if (/^(https?:|mailto:)/i.test(href)) return { url: href, external: true };
  if (href.startsWith('#')) return { url: href, internal: true, targetFile: doc.file, anchor: href.slice(1) };

  const [p, anchor] = href.split('#');
  const repoPath = path.posix.normalize(path.posix.join('docs/architecture', p));
  const inArch = repoPath.startsWith('docs/architecture/') && repoPath.split('/').length === 3;
  const name = path.posix.basename(repoPath);
  if (inArch && docs.has(name)) {
    const url = relativeUrl(doc.pageFile, docs.get(name).pageFile) + (anchor ? `#${anchor}` : '');
    return { url, internal: true, targetFile: name, anchor };
  }
  const abs = path.join(repoRoot, ...repoPath.split('/'));
  const kind = existsSync(abs) && statSync(abs).isDirectory() ? 'tree' : 'blob';
  if (!existsSync(abs)) problems.push(`${doc.file}: link target not found in repository: ${href}`);
  return { url: `${REPO_URL}/${kind}/${BRANCH}/${repoPath}${anchor ? `#${anchor}` : ''}`, external: true };
}

// ---------- templates ----------

const icons = {
  menu: '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 6h18M3 12h18M3 18h18"/></svg>',
  search: '<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/></svg>',
  sun: '<svg class="icon-sun" viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/></svg>',
  moon: '<svg class="icon-moon" viewBox="0 0 24 24" aria-hidden="true"><path d="M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z"/></svg>',
  github: '<svg viewBox="0 0 24 24" aria-hidden="true" class="filled"><path d="M12 .5a12 12 0 0 0-3.8 23.4c.6.1.8-.3.8-.6v-2.1c-3.3.7-4-1.6-4-1.6-.6-1.4-1.4-1.8-1.4-1.8-1.1-.7.1-.7.1-.7 1.2.1 1.9 1.3 1.9 1.3 1.1 1.8 2.8 1.3 3.5 1 .1-.8.4-1.3.8-1.6-2.7-.3-5.5-1.3-5.5-5.9 0-1.3.5-2.4 1.2-3.2-.1-.3-.5-1.5.1-3.2 0 0 1-.3 3.3 1.2a11.5 11.5 0 0 1 6 0C17.3 4.7 18.3 5 18.3 5c.7 1.7.3 2.9.1 3.2.8.8 1.2 1.9 1.2 3.2 0 4.6-2.8 5.6-5.5 5.9.4.4.8 1.1.8 2.2v3.3c0 .3.2.7.8.6A12 12 0 0 0 12 .5z"/></svg>',
  logo: '<svg viewBox="0 0 32 32" aria-hidden="true" class="logo"><rect width="32" height="32" rx="8"/><path d="M16 6v20M10 12h12" stroke-width="3"/></svg>',
};

function sidebarHtml(current) {
  const groups = nav.map((g) => {
    const items = g.files.map((f) => {
      const d = docs.get(f);
      const active = f === current.file;
      const num = f.match(/^(\d+)-/);
      return `<li><a href="${relativeUrl(current.pageFile, d.pageFile)}"${active ? ' class="active" aria-current="page"' : ''}>${num ? `<span class="nav-num">${num[1]}</span>` : ''}<span>${escapeHtml(d.title)}</span></a></li>`;
    });
    return `<div class="nav-group"><p class="nav-group-title">${escapeHtml(g.group)}</p><ul>${items.join('')}</ul></div>`;
  });

  const readme = docs.get('README.md');
  if (readme && /^##\s+Glossary\s*$/m.test(readme.md)) {
    groups.push(`<div class="nav-group"><p class="nav-group-title">Reference</p><ul><li><a href="${relativeUrl(current.pageFile, readme.pageFile)}#glossary"><span>Glossary</span></a></li></ul></div>`);
  }

  const root = rootPrefix(current.pageFile);
  const publicLinks = PUBLIC_LINKS.map((l) => `<li><a href="${root}${l.href}">${escapeHtml(l.label)}</a></li>`).join('');
  return `<nav aria-label="Documentation">${groups.join('')}</nav><div class="nav-group nav-public"><p class="nav-group-title">Public app pages</p><ul>${publicLinks}</ul></div>`;
}

function tocHtml(headings) {
  const items = headings.filter((h) => h.depth === 2 || h.depth === 3);
  if (items.length < 2) return '';
  return `<p class="toc-title">On this page</p><ul>${items.map((h) => `<li class="toc-d${h.depth}"><a href="#${h.id}">${escapeHtml(h.text)}</a></li>`).join('')}</ul>`;
}

function pageHtml(doc, rendered, prev, next) {
  const root = rootPrefix(doc.pageFile);
  const group = groupOf.get(doc.file);
  const homeUrl = relativeUrl(doc.pageFile, 'index.html');
  const crumbs = doc.file === 'README.md'
    ? `<a href="${homeUrl}">Docs</a><span aria-hidden="true">/</span><span aria-current="page">Home</span>`
    : `<a href="${homeUrl}">Docs</a><span aria-hidden="true">/</span><span>${escapeHtml(group)}</span><span aria-hidden="true">/</span><span aria-current="page">${escapeHtml(doc.title)}</span>`;
  const pager = [
    prev ? `<a class="pager-prev" href="${relativeUrl(doc.pageFile, prev.pageFile)}"><span class="pager-label">Previous</span><span class="pager-title">${escapeHtml(prev.title)}</span></a>` : '<span></span>',
    next ? `<a class="pager-next" href="${relativeUrl(doc.pageFile, next.pageFile)}"><span class="pager-label">Next</span><span class="pager-title">${escapeHtml(next.title)}</span></a>` : '<span></span>',
  ].join('');
  const toc = tocHtml(rendered.headings);
  const pageTitle = doc.file === 'README.md' ? SITE_NAME : `${doc.title} · ${SITE_NAME}`;
  const description = stripTags(rendered.html.match(/<p>([\s\S]*?)<\/p>/)?.[1] || doc.h1).replace(/\s+/g, ' ').slice(0, 180);

  return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${escapeHtml(pageTitle)}</title>
<meta name="description" content="${escapeHtml(description)}">
<meta name="color-scheme" content="light dark">
<script>(function(){try{var t=localStorage.getItem('docs-theme');if(!t){t=matchMedia('(prefers-color-scheme: dark)').matches?'dark':'light';}document.documentElement.setAttribute('data-theme',t);}catch(e){document.documentElement.setAttribute('data-theme','light');}})();</script>
<link rel="icon" href="${root}assets/images/favicon.svg" type="image/svg+xml">
<link rel="stylesheet" href="${root}assets/css/site.css">
</head>
<body data-root="${root}">
<a class="skip-link" href="#content">Skip to content</a>
<header class="topbar">
  <button type="button" class="icon-btn menu-btn" aria-label="Open navigation" aria-controls="sidebar" aria-expanded="false">${icons.menu}</button>
  <a class="brand" href="${homeUrl}">${icons.logo}<span class="brand-name">My Church</span><span class="brand-sub">Architecture</span></a>
  <div class="search" role="search">
    <span class="search-icon">${icons.search}</span>
    <input type="search" id="search-input" placeholder="Search docs" autocomplete="off" spellcheck="false" aria-label="Search documentation" aria-controls="search-results" aria-expanded="false">
    <kbd class="search-kbd">/</kbd>
    <div class="search-results" id="search-results" role="listbox" hidden></div>
  </div>
  <button type="button" class="icon-btn theme-btn" aria-label="Toggle dark theme">${icons.sun}${icons.moon}</button>
  <a class="icon-btn" href="${REPO_URL}" target="_blank" rel="noopener noreferrer" aria-label="GitHub repository">${icons.github}</a>
</header>
<div class="layout">
  <aside class="sidebar" id="sidebar">${sidebarHtml(doc)}</aside>
  <div class="sidebar-backdrop" hidden></div>
  <main id="content" class="content">
    <nav class="breadcrumb" aria-label="Breadcrumb">${crumbs}</nav>
    <article class="doc">
${rendered.html}
    </article>
    <nav class="pager" aria-label="Previous and next">${pager}</nav>
    <footer class="doc-footer">
      Generated from <a href="${REPO_URL}/blob/${BRANCH}/docs/architecture/${doc.file}" target="_blank" rel="noopener noreferrer">docs/architecture/${escapeHtml(doc.file)}</a>. Edit the Markdown, not this page.
    </footer>
  </main>
  <aside class="toc" aria-label="On this page">${toc}</aside>
</div>
${rendered.hasMermaid ? `<script src="${root}assets/vendor/mermaid.min.js" defer></script>\n` : ''}<script src="${root}assets/js/site.js" defer></script>
</body>
</html>
`;
}

// ---------- build ----------

rmSync(path.join(siteDir, 'pages'), { recursive: true, force: true });
mkdirSync(path.join(siteDir, 'pages'), { recursive: true });

const renderedAll = new Map();
for (const file of order) renderedAll.set(file, renderDoc(docs.get(file)));

const searchIndex = [];
order.forEach((file, i) => {
  const doc = docs.get(file);
  const rendered = renderedAll.get(file);
  const prev = i > 0 ? docs.get(order[i - 1]) : null;
  const next = i < order.length - 1 ? docs.get(order[i + 1]) : null;
  const out = path.join(siteDir, ...doc.pageFile.split('/'));
  writeFileSync(out, pageHtml(doc, rendered, prev, next), 'utf8');

  // Search entries: one per H1–H3 section; mermaid source is left out.
  const htmlNoDiagrams = rendered.html.replace(/<div class="mermaid-block">[\s\S]*?<\/pre><\/div>/g, ' ');
  const parts = htmlNoDiagrams.split(/(?=<h[1-3] id=")/);
  for (const part of parts) {
    const m = part.match(/^<h([1-3]) id="([^"]+)">([\s\S]*?)<a class="heading-anchor"/);
    const heading = m ? stripTags(m[3]).trim() : doc.title;
    const id = m ? m[2] : '';
    const text = stripTags(part.replace(/^<h[1-3][\s\S]*?<\/h[1-3]>/, '')).replace(/\s+/g, ' ').trim();
    if (!text && !m) continue;
    searchIndex.push({ p: doc.pageFile, t: doc.title, h: heading, a: id, x: text });
  }
});

writeFileSync(path.join(siteDir, 'assets', 'js', 'search-index.js'), `window.DOCS_SEARCH_INDEX=${JSON.stringify(searchIndex)};\n`, 'utf8');

// Validate internal links and anchors.
for (const [file, rendered] of renderedAll) {
  for (const l of rendered.links) {
    if (!l.anchor) continue;
    const target = renderedAll.get(l.target);
    if (!target || !target.headings.some((h) => h.id === l.anchor)) problems.push(`${file}: broken anchor ${l.raw}`);
  }
}

console.log(`Rendered ${order.length} pages, ${searchIndex.length} search entries.`);

if (siteOutArg) {
  const out = path.resolve(process.cwd(), siteOutArg);
  rmSync(out, { recursive: true, force: true });
  mkdirSync(out, { recursive: true });
  // Existing public pages (privacy policy, account deletion, images, raw Markdown) keep their URLs.
  cpSync(publicDocsDir, out, { recursive: true });
  for (const entry of ['index.html', 'pages', 'assets']) {
    cpSync(path.join(siteDir, entry), path.join(out, entry), { recursive: true });
  }
  writeFileSync(path.join(out, '.nojekyll'), '', 'utf8');
  console.log(`Assembled GitHub Pages site in ${path.relative(process.cwd(), out) || out}`);
}

if (problems.length) {
  console.error('Problems found:\n  ' + problems.join('\n  '));
  process.exitCode = 1;
}
