# Product Engineering Skills for OpenCode

Private pack of four OpenCode skills for building and selling digital products in the Iranian market (RastChin / rtl-theme, Zhaket, WordPress.org, direct).

## Skills

| Skill | Use it for | Core gates |
|---|---|---|
| `wordpress-theme-engineering` | Classic/block/hybrid WordPress themes, Elementor, WooCommerce, RTL/Persian, demo importer, marketplace packaging | PHPCS/WPCS, Theme Check, zero debug notices, Lighthouse ≥ 90, WooCommerce HPOS, RTL |
| `html-template-engineering` | Static HTML templates, admin dashboards, landing pages, RTL, performance, SEO | HTML validation, axe/WCAG 2.2 AA, Core Web Vitals, responsive 320–1920, asset licenses |
| `wordpress-plugin-engineering` | WordPress plugins, WooCommerce extensions, gateways, SMS/OTP, invoice, settings, REST/AJAX, licensing | Plugin Check, PHPCS, nonce/capability on every write, lifecycle + uninstall, HPOS |
| `marketplace-script-engineering` | Standalone PHP/Laravel or Node scripts, installers, admin panels, payments, licensing, docs | Installer, OWASP checklist, payment idempotency, migrations/rollback, docs, load test |

Each skill follows one lifecycle:

```
Intake → Spec → Architecture → Build in slices → QA gates → Package → Sell → Support
```

## Install

Copy the folders into your OpenCode skills directory:

```bash
git clone <this-repo> opencode-product-skills
cp -R opencode-product-skills/wordpress-theme-engineering ~/.config/opencode/skills/
cp -R opencode-product-skills/html-template-engineering ~/.config/opencode/skills/
cp -R opencode-product-skills/wordpress-plugin-engineering ~/.config/opencode/skills/
cp -R opencode-product-skills/marketplace-script-engineering ~/.config/opencode/skills/
```

Or symlink them while developing:

```bash
ln -s "$PWD/wordpress-theme-engineering" ~/.config/opencode/skills/wordpress-theme-engineering
```

Start a new OpenCode session so the skill descriptions are discovered.

## Use

Ask naturally; the descriptions contain Persian and English triggers:

- «برای راست‌چین یک قالب فروشگاهی بساز»
- «ساختار اصولی این قالب وردپرس را بررسی کن»
- «یک قالب HTML داشبورد مدیریتی بساز»
- «یک افزونه فاکتور ووکامرس بساز»
- «یک اسکریپت لاراول فروشگاهی با installer بساز»

Or invoke the skill explicitly by id.

## Update protocol

1. Edit the relevant `SKILL.md`.
2. Add a dated entry to that skill's `CHANGELOG.md`.
3. If the change is a release gate, update the "Definition of done" checklist.
4. Commit and push.

The skills are versioned by behavior, not by WordPress version. New marketplace rules, integrations, or QA gates should go in the phase they belong to, not in a random appendix.

## Research basis

- WordPress Theme Handbook, Theme Review Requirements (June 2026), theme.json v3 reference (November 2026), WordPress Coding Standards, WordPress 7.2.
- WordPress Plugin Handbook, Plugin Check, REST API, WooCommerce HPOS and payment gateway docs.
- WCAG 2.2, MDN, Core Web Vitals, OWASP Top 10/ASVS.
- RastChin and Zhaket best-seller pages, category supply/demand, seller terms, and marketplace pricing (snapshot 2026-12-11).

## Notes

- The pack intentionally excludes `model-selection-advisor` and `ecommerce-seo`; add them if you want the full personal skill library in one place.
- This repository is private. Do not publish customer data, API keys, or licensed assets in it.
