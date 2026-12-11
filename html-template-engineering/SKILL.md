---
name: HTML Template Engineering
description: "Build, audit, package, and sell production HTML templates and landing pages. Use when asked to create or improve a static HTML template, multi-page template, admin dashboard template, landing page, coming-soon page, RTL/Persian HTML template, Bootstrap/Tailwind template, or to review one for semantics, accessibility, Core Web Vitals, responsive design, SEO, or marketplace acceptance on RastChin/Zhaket/ThemeForest. Also use for Persian requests like «قالب HTML بساز»، «قالب اچ تی ام ال»، «لندینگ پیج»، «قالب داشبورد مدیریتی»، «قالب راستچین HTML»، «بهینه سازی قالب HTML»."
---

# HTML Template Engineering

An HTML template is a **design system plus a page library plus a build pipeline**, not a folder of 40 copied HTML files. The buyer judges the demo in 30 seconds; the developer judges the code in 5 minutes; Google judges the performance in the first visit. This skill covers all three.

## When to use this skill

- Building a static HTML template (corporate, shop, admin dashboard, landing, coming-soon, personal, education, restaurant, real estate).
- Converting a Figma/Adobe XD design into a responsive, accessible template.
- Creating a multi-demo template with shared partials and a build step.
- Auditing an existing template for semantics, accessibility, performance, SEO, or code quality.
- Packaging for RastChin, Zhaket, ThemeForest, or a direct store.
- Persian/RTL templates: fonts, direction, numerals, Shamsi dates, marketplace requirements.

## Non-negotiables

1. **Semantic HTML first.** Landmarks, heading order, lists, tables, forms, buttons vs links. Divs are a last resort.
2. **Mobile-first, fluid, and tested at 320px.** No horizontal scroll, no tiny tap targets, no fixed widths.
3. **WCAG 2.2 AA.** Keyboard, focus, contrast, labels, alt text, reduced motion. Accessibility is not a plugin.
4. **Core Web Vitals budgets:** LCP ≤ 2.5s, INP ≤ 200ms, CLS ≤ 0.1 on mobile 4G. A pretty template that ships 3 MB of JS fails.
5. **No jQuery by default.** ES modules, progressive enhancement, small footprint.
6. **One source of truth for tokens.** Colors, spacing, type, radius, shadows live in CSS custom properties, not in 200 inline styles.
7. **RTL is a first-class mode.** Logical properties, mirrored icons, tested layouts, not `direction: rtl` sprinkled on top.
8. **Every page validates.** No unclosed tags, no duplicate IDs, no invalid nesting.
9. **Every asset is licensed.** Fonts, images, icons, illustrations. The marketplace will ask.
10. **Documentation is part of the product.** Install, structure, customization, credits, changelog.

---

## Phase 0 — Product strategy

The HTML market is oversupplied: on RastChin, roughly 1,200+ HTML products compete for a fraction of the sales of WordPress themes. The winners are narrow:

| Product type | Why it sells | Price range | Effort |
|---|---|---|---|
| Admin dashboard | B2B, developers/agencies, many pages | 0.7–1.2M toman | High |
| Seasonal landing (Nowruz/Yalda/Black Friday) | Urgent, cheap, repeatable | 0.6–0.9M | Low |
| Niche shop template | Merchants who don't want WordPress | 0.8–1.2M | Medium |
| Corporate/multipurpose | Agencies, high page count | 0.7–1M | High |
| Personal/portfolio/resume | Low price, high volume, low margin | 0.3–0.6M | Low |

**Recommendation:** do not build a generic multipurpose HTML template as your first product. Build either (a) an admin dashboard with a real component library, or (b) a seasonal landing page engine, or (c) a niche shop template with a distinctive demo. Then expand into a multi-demo product.

### Deliverable: product spec

Write `docs/PRODUCT-SPEC.md`:

- One-sentence positioning.
- Target buyer (agency, merchant, developer, marketer).
- Page list (minimum 12–30; top sellers ship 100–150+).
- Demo list (3–10; each with a distinct visual direction).
- Differentiator (speed, RTL quality, dashboard components, seasonal variants, Figma file).
- Non-goals.
- Acceptance criteria and price.

---

## Phase 1 — Architecture

### Reference file tree

```
template-slug/
├── package.json
├── vite.config.js
├── .browserslistrc
├── .editorconfig
├── .eslintrc.cjs
├── .stylelintrc.json
├── README.md
├── CHANGELOG.md
├── LICENSE
├── docs/
│   ├── PRODUCT-SPEC.md
│   ├── PAGE-MAP.md
│   ├── CUSTOMIZATION.md
│   └── CREDITS.md
├── src/
│   ├── index.html
│   ├── pages/                 # about.html, shop.html, product.html, ...
│   ├── partials/              # head.html, header.html, footer.html, scripts.html
│   ├── styles/
│   │   ├── main.css
│   │   ├── tokens.css
│   │   ├── reset.css
│   │   ├── base.css
│   │   ├── layout.css
│   │   ├── components/
│   │   ├── utilities.css
│   │   └── rtl.css
│   ├── scripts/
│   │   ├── main.js
│   │   └── modules/
│   ├── assets/
│   │   ├── fonts/
│   │   ├── images/
│   │   ├── icons/
│   │   └── favicon/
│   └── data/                  # optional JSON for repeated cards/pages
├── public/                    # copied as-is
└── dist/                      # build output, zipped for sale
```

Rules:
- One `tokens.css`; no raw hex values in component files.
- Partials are included at build time (Vite plugin, PostHTML, Eleventy, or a small Node script). Do not copy-paste the header into 30 pages.
- `dist/` is what the buyer receives; `src/` is what you maintain. Ship both if the marketplace expects editable sources.
- Keep the build dependency-light: Vite + PostCSS/Sass + ESLint + Stylelint is enough.

### Build stack

**Recommended:** Vite + vanilla HTML/CSS/JS + PostCSS (or Sass) + `vite-plugin-html`/PostHTML for partials. It is fast, modern, and produces clean output.

```bash
npm create vite@latest template-slug -- --template vanilla
cd template-slug
npm install -D sass postcss autoprefixer eslint stylelint prettier html-validate
npm install -D vite-plugin-html
```

`vite.config.js` (multi-page + partials):

```js
import { defineConfig } from 'vite';
import { resolve } from 'node:path';
import { createHtmlPlugin } from 'vite-plugin-html';

const root = process.cwd();

export default defineConfig({
  plugins: [
    createHtmlPlugin({
      inject: { data: { siteName: 'Template Slug' } },
      minify: true,
    }),
  ],
  build: {
    rollupOptions: {
      input: {
        index: resolve(root, 'src/index.html'),
        about: resolve(root, 'src/pages/about.html'),
        shop: resolve(root, 'src/pages/shop.html'),
        product: resolve(root, 'src/pages/product.html'),
        contact: resolve(root, 'src/pages/contact.html'),
      },
    },
  },
});
```

If the buyer expects a "no-build" template (some marketplaces do), ship a `dist/` with plain HTML/CSS/JS and document that the source uses a build step. Do not ship a build that only works on your machine.

---

## Phase 2 — Semantics and document structure

### Page shell

```html
<!doctype html>
<html lang="fa" dir="rtl">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Page title — Site name</title>
  <meta name="description" content="One clear sentence, 120–160 characters.">
  <link rel="canonical" href="https://example.com/page/">
  <meta property="og:title" content="Page title">
  <meta property="og:description" content="One clear sentence.">
  <meta property="og:image" content="/assets/images/og.jpg">
  <meta name="theme-color" content="#0f766e">
  <link rel="icon" href="/assets/favicon/favicon.svg" type="image/svg+xml">
  <link rel="preload" href="/assets/fonts/Vazirmatn-Regular.woff2" as="font" type="font/woff2" crossorigin>
  <link rel="stylesheet" href="/styles/main.css">
</head>
<body>
  <a class="skip-link" href="#main">پرش به محتوا</a>
  <header class="site-header">
    <nav aria-label="ناوبری اصلی">...</nav>
  </header>
  <main id="main">
    <h1>...</h1>
  </main>
  <footer class="site-footer">...</footer>
  <script type="module" src="/scripts/main.js"></script>
</body>
</html>
```

Rules:
- One `<h1>` per page. Heading levels must not skip.
- `<header>`, `<nav>`, `<main>`, `<aside>`, `<footer>` are landmarks; use them once per page where appropriate.
- Links navigate; buttons act. Never `<div onclick>`.
- Forms: `<label for>`, `name`, `autocomplete`, `aria-describedby` for errors, `<fieldset>`/`<legend>` for groups.
- Tables: `<caption>`, `<thead>`, `<th scope>`, no layout tables.
- Images: `alt` for informative, `alt=""` for decorative, `width`/`height` to prevent CLS.
- Icons: inline SVG with `aria-hidden="true"` when decorative, `role="img"` + `<title>` when meaningful.
- Language: `lang="fa"` and `dir="rtl"` on `<html>`; mark English fragments with `lang="en"`.

### Accessibility baseline (WCAG 2.2 AA)

- Skip link visible on focus.
- Keyboard: all interactive elements reachable; focus visible; no traps; Esc closes modals/menus; focus returns.
- Contrast: 4.5:1 normal text, 3:1 large text and UI components.
- Target size: 24×24 px minimum (2.5.8).
- Labels: every input has a visible label; placeholders are not labels.
- Errors: text, associated with the field, not color-only.
- Motion: `prefers-reduced-motion`; pause/stop for auto-playing carousels; no flashing.
- Zoom: 200% and 400% reflow without loss; no `user-scalable=no`.
- Status messages: `role="status"` / `aria-live="polite"` for toasts and async results.

Test with axe DevTools, WAVE, keyboard-only, and a screen reader on the main flows.

---

## Phase 3 — CSS architecture

### Layers and tokens

```css
@layer reset, tokens, base, layout, components, utilities;

@layer tokens {
  :root {
    --color-ink: #111827;
    --color-paper: #ffffff;
    --color-brand: #0f766e;
    --color-brand-600: #0d9488;
    --color-muted: #6b7280;
    --color-border: #e5e7eb;
    --color-danger: #b91c1c;

    --font-body: "Vazirmatn", system-ui, sans-serif;
    --font-display: "Estedad", "Vazirmatn", sans-serif;

    --step--1: clamp(0.8rem, 0.77rem + 0.15vw, 0.875rem);
    --step-0: clamp(0.95rem, 0.9rem + 0.25vw, 1.05rem);
    --step-1: clamp(1.15rem, 1.05rem + 0.5vw, 1.35rem);
    --step-2: clamp(1.4rem, 1.2rem + 1vw, 1.8rem);
    --step-3: clamp(1.7rem, 1.35rem + 1.8vw, 2.4rem);

    --space-1: 0.25rem;
    --space-2: 0.5rem;
    --space-3: 0.75rem;
    --space-4: 1rem;
    --space-6: 1.5rem;
    --space-8: 2rem;
    --space-12: 3rem;
    --space-16: 4rem;

    --radius-sm: 0.375rem;
    --radius-md: 0.75rem;
    --radius-lg: 1.25rem;
    --shadow-sm: 0 1px 2px rgb(0 0 0 / 0.06);
    --shadow-md: 0 10px 30px rgb(0 0 0 / 0.08);
    --container: 1200px;
    --header-height: 4rem;
  }
}
```

Rules:
- Use `rem` for type/spacing, `px` only for hairlines and media queries where necessary.
- Fluid type with `clamp()`; no 12 breakpoints for font sizes.
- Logical properties: `margin-inline`, `padding-inline`, `inset-inline`, `border-inline`, `text-align: start`.
- Dark mode: tokens under `@media (prefers-color-scheme: dark)` and `[data-theme="dark"]`; test contrast.
- No `!important` except utilities or third-party overrides with a comment.
- Keep components scoped with a prefix (`.c-card`, `.c-nav`), utilities with `.u-`.
- Avoid deep nesting (max 2–3 levels). Avoid element selectors for components.
- Use `:where()` for zero-specificity resets; `:is()` for grouping.

### Layout

- CSS Grid for page-level layouts, Flexbox for components.
- `minmax()`, `auto-fit`, `clamp()` for responsive cards without media queries.
- Container queries for components that appear in different widths.
- Sticky header with `position: sticky`; account for `scroll-margin-top` on anchors.
- Avoid layout shift: reserve space for images, ads, embeds, and fonts.

### RTL

- Prefer logical properties over a separate RTL stylesheet.
- For icons that imply direction (arrows, chevrons), mirror with `[dir="rtl"] .icon-arrow { transform: scaleX(-1); }`.
- Test: navigation, breadcrumbs, carousels, tables, form labels, date pickers, pagination, dashboard sidebars.
- Do not mirror logos, numbers, or charts.
- Persian numerals: keep Latin digits in code/inputs; use Persian digits in display if the brand requires it, with a helper class, not a global replacement.

---

## Phase 4 — JavaScript

- ES modules, one entry, small modules.
- Progressive enhancement: navigation, accordions, tabs, modals, form validation work with keyboard; JS adds convenience.
- No framework by default. If the template is an admin dashboard, a tiny reactive layer (Alpine.js) or vanilla Web Components is enough; do not ship React unless the product is a React template.
- Event delegation for lists; `AbortController` for fetch; no memory leaks on page transitions.
- No `innerHTML` with untrusted data; use `textContent` or a sanitizer.
- No global variables; use a module scope.
- Respect `prefers-reduced-motion` in JS animations.
- Lazy-load heavy libraries (charts, editors, maps) only on pages that need them.

Example: accessible mobile nav

```js
const toggle = document.querySelector('[data-nav-toggle]');
const nav = document.querySelector('[data-nav]');
if (toggle && nav) {
  toggle.addEventListener('click', () => {
    const open = toggle.getAttribute('aria-expanded') === 'true';
    toggle.setAttribute('aria-expanded', String(!open));
    nav.toggleAttribute('data-open', !open);
  });
  document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && toggle.getAttribute('aria-expanded') === 'true') {
      toggle.setAttribute('aria-expanded', 'false');
      nav.removeAttribute('data-open');
      toggle.focus();
    }
  });
}
```

---

## Phase 5 — Performance / Core Web Vitals

Budgets (mobile 4G, Lighthouse):

| Metric | Target |
|---|---|
| LCP | ≤ 2.5s |
| INP | ≤ 200ms |
| CLS | ≤ 0.1 |
| Total JS | ≤ 150 KB gzip for a marketing page |
| Total CSS | ≤ 80 KB gzip |
| Hero image | ≤ 200 KB (AVIF/WebP) |
| Fonts | ≤ 2 families, ≤ 4 weights, woff2 |

Techniques:
- Critical CSS inline for the first viewport; defer the rest.
- `loading="lazy"` + `decoding="async"` for below-fold images; `fetchpriority="high"` for the LCP image.
- `srcset`/`sizes` for responsive images; AVIF/WebP with fallback.
- `font-display: swap`; preload only the primary weight; subset Persian/Arabic glyphs.
- Preconnect only to origins you actually use; avoid third-party fonts/CDNs.
- Minify HTML/CSS/JS; compress with Brotli; cache immutable assets with hashed filenames.
- Avoid layout thrash: animate `transform`/`opacity`, not `top`/`left`/`width`.
- Use `content-visibility: auto` for long below-fold sections, with care.
- Test with throttling, not on a fast local machine.

---

## Phase 6 — SEO and sharing

- Unique `<title>` and `<meta name="description">` per page.
- Canonical URL.
- Open Graph + Twitter card.
- JSON-LD for the relevant type: `Organization`, `WebSite`, `Product`, `BreadcrumbList`, `FAQPage`, `Article`.
- Semantic headings and crawlable links (no JS-only navigation for primary content).
- `robots.txt` and `sitemap.xml` for the demo, not necessarily the template.
- `hreflang` only if the template ships multiple languages.
- Avoid keyword stuffing; write real copy for the demo.

---

## Phase 7 — Page library and demos

Top HTML templates ship 30–150+ pages. Build a page library, not one-off pages:

- Core: home, about, services, service detail, portfolio, portfolio detail, blog, blog post, contact, pricing, FAQ, 404, search, privacy, terms.
- Shop: shop, product, cart, checkout, account, order confirmation.
- Dashboard: login, overview, analytics, tables, forms, settings, users, invoices, 404, empty states.
- Landing: hero, features, proof, pricing, FAQ, CTA, footer; seasonal variants.
- Utility: coming soon, maintenance, password protected, thank you.

Demos: 3–10 visual directions sharing the same components. A demo is a token override + a page set + real copy + real images, not a different codebase.

Demo checklist:
- Real Persian/English copy, no lorem ipsum.
- Real images with licenses.
- All links work; no dead buttons.
- Mobile and RTL tested.
- Lighthouse ≥ 90.
- Screenshot for the marketplace.

---

## Phase 8 — Forms and integrations

Static templates have no backend. Be explicit:

- `action` points to a documented endpoint or a service (Formspree, Getform, Basin) or the buyer's own backend.
- Client-side validation is UX, not security. Document that server-side validation is required.
- Add honeypot + time-trap for spam; do not ship a fake CAPTCHA.
- For Persian markets, document SMS/OTP integration as a backend task.
- Never put API keys in the template.
- Provide a `forms/README.md` with the expected payload and a sample PHP/Node handler.

---

## Phase 9 — QA gates

### Code

```bash
npx html-validate "src/**/*.html"
npx eslint "src/scripts/**/*.js"
npx stylelint "src/styles/**/*.css"
npx prettier --check "src/**/*.{html,css,js,json,md}"
npm run build
```

- HTML validator: zero errors. Warnings reviewed.
- No duplicate IDs, no unclosed tags, no invalid nesting.
- No inline styles except dynamic CSS variables or critical CSS.
- No unused CSS/JS in `dist/`.
- Build output is reproducible from a clean install.

### Accessibility

- axe DevTools: zero serious/critical on every page type.
- WAVE: review.
- Keyboard-only: skip link, nav, modal, tabs, carousel, form, footer.
- Screen reader: VoiceOver/NVDA on home, product, checkout, dashboard.
- 200% zoom and 400% reflow.
- Contrast check in light and dark modes.

### Performance

- Lighthouse mobile ≥ 90 on home, shop, dashboard.
- LCP/INP/CLS within budget.
- No render-blocking third-party assets.
- Images optimized; fonts subset; JS ≤ budget.
- Test on a throttled 4G profile and a mid-range Android.

### Cross-browser/device

- Chrome, Firefox, Safari, Edge (latest).
- iOS Safari, Android Chrome.
- 320, 375, 414, 768, 1024, 1280, 1440, 1920.
- RTL and LTR.
- Print stylesheet for invoices/articles (if relevant).

### Content

- No lorem ipsum in the demo.
- No broken images/links.
- All licenses documented in `docs/CREDITS.md`.
- Changelog and version updated.

---

## Phase 10 — Packaging and selling

### What the buyer receives

- `dist/` with all pages, assets, and a clean folder structure.
- `src/` (if the marketplace expects editable source).
- `docs/` with install, customization, page map, credits, changelog.
- `README.md` at the root.
- `LICENSE` (check the marketplace's license; most allow commercial use of the end product, not resale of the template).
- Optional: Figma file, Sketch file, or design tokens JSON.

### Marketplace listing

- Title: type + niche + page count + differentiator.
- Screenshots: home, inner page, mobile, dashboard, RTL, dark mode.
- Feature list: pages, components, responsive, RTL, dark mode, build, docs, support.
- Demo: fast, real content, no broken links.
- Price: 0.6–1.2M toman for HTML templates; seasonal landing 0.6–0.9M; dashboard 0.8–1.2M.
- Support: 6 months; document what is covered.
- Updates: changelog + version; fix browser/accessibility issues.

### Marketplace realities

- HTML is a smaller market than WordPress on RastChin/Zhaket. The top HTML product is around 1,500 sales lifetime on RastChin, while a top WordPress theme is 47,000. Most HTML products sell under 100.
- The winners are admin dashboards and seasonal landing pages. Do not enter with a generic corporate template unless you have a distribution channel.
- A seasonal landing page can sell 70–80 copies per event at ~745K toman; it is a cash-flow product, not a moat.
- Use HTML templates as lead magnets or as the front-end for a WordPress theme/script; the bundle is more valuable than the HTML alone.

---

## AI workflow rules

1. **Design tokens first.** Generate `tokens.css` from the brand; then components; then pages.
2. **One page type at a time.** Home → inner page → shop → dashboard. Validate and Lighthouse after each.
3. **Partials, not copies.** Generate the header/footer once; include them everywhere.
4. **Review the output.** AI often produces invalid nesting, duplicate IDs, missing labels, and `div` soup. Run the validator and axe.
5. **Use AI for:** copy, variants, component markup, CSS refactors, docs, alt text, JSON-LD, test data.
6. **Do not use AI for:** license claims, accessibility claims you did not test, performance claims you did not measure.
7. **Keep a page map.** `docs/PAGE-MAP.md` lists every page, its sections, and its status. It prevents duplicate work and missing pages.

### Prompt contract

```
You are building an HTML template. Follow the skill `HTML Template Engineering`.
Type: <corporate/shop/admin/landing>; market: <RastChin/Zhaket/ThemeForest>.
Pages: <list>; demos: <n>; direction: <RTL/LTR/both>.
Constraints: semantic HTML, WCAG 2.2 AA, Lighthouse mobile >= 90, no jQuery, Vite build.
Deliver: tokens.css, partials, one page type at a time, docs.
Ask only for missing brand assets; otherwise state assumptions and proceed.
```

---

## Definition of done

- [ ] All pages validate; no duplicate IDs; no invalid nesting.
- [ ] Every page has one `h1`, landmarks, skip link, and logical heading order.
- [ ] axe: zero serious/critical; keyboard and screen-reader pass.
- [ ] Lighthouse mobile ≥ 90 on home, shop, dashboard; LCP/INP/CLS within budget.
- [ ] Responsive at 320–1920; no horizontal scroll; tap targets ≥ 24px.
- [ ] RTL and LTR both tested; logical properties; mirrored directional icons.
- [ ] Dark mode tested (if shipped); contrast passes.
- [ ] Forms have labels, validation, error text, and a documented backend contract.
- [ ] SEO: unique titles/descriptions, canonical, OG, JSON-LD where relevant.
- [ ] Build reproducible; `dist/` clean; assets optimized; licenses documented.
- [ ] Docs: README, page map, customization, credits, changelog.
- [ ] Marketplace screenshots and demo ready.

---

## Anti-patterns

- 40 copied HTML files with 40 copies of the header.
- `div` soup with `onclick`.
- `outline: none`, `user-scalable=no`, fixed pixel widths.
- 10 JS libraries for a landing page.
- Lorem ipsum and placeholder images in the demo.
- "Responsive" that only hides overflow.
- RTL by flipping the entire layout with `transform: scaleX(-1)`.
- Shipping unlicensed fonts/images.
- Claiming WCAG/performance without testing.
- Selling a generic template in an oversupplied category with no distribution.

---

## References

- MDN HTML elements and semantics: https://developer.mozilla.org/en-US/docs/Web/HTML/Element
- WCAG 2.2 quick reference: https://www.w3.org/WAI/WCAG22/quickref/
- web.dev Core Web Vitals: https://web.dev/articles/vitals
- web.dev Learn Performance: https://web.dev/learn/performance
- OWASP Top 10: https://owasp.org/www-project-top-ten/
- Schema.org: https://schema.org/
- Vite: https://vite.dev/guide/
- RastChin HTML category: https://www.rtl-theme.com/category/template-html/
- Zhaket HTML category: https://www.zhaket.com/web/category/html-site-templates

---

## Skill maintenance

When the user adds new requirements:

1. Add a dated entry to `CHANGELOG.md`.
2. Put the rule in the phase it belongs to, not an appendix.
3. Update the definition of done if the rule is a release gate.
4. Keep marketplace-specific rules in the "Marketplace realities" section.
5. Never remove a rule without recording why.
