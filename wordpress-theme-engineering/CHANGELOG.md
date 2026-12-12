# Changelog — WordPress Theme Engineering

## 1.0.0 — 2026-12-11

Initial release.

Built from:

- WordPress Theme Handbook (structure, template hierarchy, security, testing, build process, i18n).
- WordPress.org Theme Review Requirements (updated June 2026), including plugin territory, accessibility, files, classic/block theme rules.
- theme.json v3 reference (updated November 2026).
- WordPress Coding Standards (PHP), WordPress 7.2 as the current core version.
- WooCommerce HPOS documentation and modern checkout/block considerations.
- Elementor widget API patterns.
- RastChin and Zhaket best-seller data and seller requirements (support, updates, Persian/RTL, Iranian gateways/SMS/Shahkar/invoice).
- Marketplace economics: lifetime sales, pricing, support burden, category supply/demand.

Scope: classic, block, and hybrid themes; Elementor; WooCommerce; Persian/RTL; demo importer; packaging; QA; support.

## 2026-12-11 — WP 6.8 CPT name limit vs long rebrand prefixes
Discovered while rebranding a theme to prefix `amoozeshbaz_`: WordPress 6.8+ rejects `register_post_type()` names longer than 20 characters (`_doing_it_wrong` + WP_Error, silent failure in production). Long brand prefixes (e.g. `amoozeshbaz_certificate` = 23 chars) silently unregister CPTs. Rule: when choosing a rebrand prefix, keep **post type names ≤ 20 chars** — use a shortened CPT prefix (e.g. `amooz_`) while functions/meta/options may keep the full prefix; taxonomy limit is 32 chars. Add a length check to any scripted rename.

## 2026-12-12 — Multi-demo registry, Elementor coverage rule, palette wiring, public changelog
From shipping آموزش‌باز v1.0.0 (5 demos, 41 widgets, RastChin-ready):
- Added §3.11 coverage rule: every shipped page section = its own widget with Content+Style tabs; demo homes seeded as real `_elementor_data` documents, not HTML blobs.
- Added §3.12 "Multi-demo registry": per-demo palette/font/toggles/products/home-stack; admin radio picker; `active_demo` option; palettes must be consumed as CSS custom properties (an unwired palette silently does nothing — verify in rendered output).
- Phase 4: per-demo render pass (200 + builder content + palette applied + empty debug.log) and client-leftover sweep (trust-seal IDs, phones, addresses, real names in demo content).
- Phase 5: two changelogs — internal (repo) vs public (zip); public must never mention previous brands/clients.
- Phase 2: docker-compose test stack recipe as wp-env fallback; www-data/root exec rules; high-port advice.

## 2026-12-12 — Design-skin system: demos as visual languages, not palettes
Buyer feedback: "different demos" means different DESIGNS for different tastes (≥10), not palette swaps. Rule added to §3.12: each demo ships a `skin` (body class + skins.css) that redefines the visual language — border/shadow/radius tokens, surface colors, dark/glass/editorial treatments — plus its own font preset and home composition. Wire skins through `--border`/`--shadow` CSS vars so one file restyles ~90 component rules; adapt logos on dark skins via `filter: brightness(0) invert(1)`. Ship ≥10 demos for an Iranian marketplace launch and give each a distinct font from the bundled families.

## 2026-12-12 — Per-demo font distinctness
Buyer feedback round 2: demos must differ in TYPEFACE too, not only skin/palette. Rule: assign each demo a unique font preset from the bundled families (incl. NoEn/FaNum/light variants) and verify the rendered `data-font` token differs per demo in QA. Ship extra weights (light/NoEn) so 10 demos can stay distinct without repeating a family weight.

## 2026-12-12 — Few faithful demos beat many shallow ones; inspect benchmarks in a real browser
Third buyer correction: 10 token-different skins still read as "same style". Final rule: ship a SMALL number of demos (here 3), each a faithful Persian localization of one named benchmark (original design + QuikLearn TF#47739587 + Educate TF#49606280), reproducing that product's header/hero/card/button signatures, not just tokens. Method: ThemeForest previews 403 server-side fetches — open the full_screen_preview in the user's real browser (browse MCP), read the iframe src, screenshot top/mid/bottom and pull computed colors/fonts. Display-only faces (Colak: single weight 900, ascent 2200/descent -1200) must be paired with a readable body family and get line-height compensation in the preset CSS.
