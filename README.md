# Product & CMS Engineering Skills

**Twenty agent skills for building, securing, and selling websites, themes, plugins, CMS platforms, and custom content applications — with a Persian/RTL and Iranian-market focus.**

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
![Skills](https://img.shields.io/badge/skills-20-blue)
![Format](https://img.shields.io/badge/format-SKILL.md-blue)
![Language](https://img.shields.io/badge/language-English%20%2F%20فارسی-blue)
![Updated](https://img.shields.io/badge/updated-December%202026-purple)

> **در یک نگاه:** بیست اسکیل برای ایجنت‌های هوش مصنوعی که مسیر ساخت و فروش محصولات وب را از انتخاب استک تا انتشار و پشتیبانی پوشش می‌دهند؛ از قالب وردپرس و افزونه ووکامرس تا Craft، Statamic، October، Wagtail، Payload، Directus، EmDash و CMS اختصاصی در شش استک.

Every skill is a working procedure, not a topic summary: it tells the agent what to ask before building, which architecture to choose, which security and performance gates are non-negotiable, and what "done" means for that product. Each skill is also published as a standalone repository — the name in the tables below links to it.

## What is inside

| Pack | Skills | Use it for |
|---|---|---|
| Product engineering | 4 | WordPress themes/plugins, static HTML templates, standalone marketplace scripts |
| CMS engineering | 9 | Choosing a CMS, October, Statamic, Craft, Wagtail, Payload, Directus, EmDash, Winter |
| Custom CMS | 7 | Laravel, TypeScript, Django, Go, Rust, .NET, plus Rails/Phoenix/Spring |

Every skill folder contains `SKILL.md` and `CHANGELOG.md`. `cms-engineering` is the router for the CMS pack; the custom-CMS skills cover the build-vs-buy path. [GUIDE.md](GUIDE.md) is the full operating manual: selection, triggers, install, update protocol, QA checklist, troubleshooting.

## Quick start

```bash
git clone https://github.com/navidamirnejat-design/product-cms-skills.git
cd product-cms-skills
./install.sh copy          # or: ./install.sh link
```

The default target is the shared skills directory, `~/.agents/skills`. Override it with `AGENT_SKILLS_DIR`:

```bash
AGENT_SKILLS_DIR=~/.claude/skills ./install.sh copy
AGENT_SKILLS_DIR=/path/to/skills ./install.sh copy
```

Then start a new agent session so the skill descriptions are discovered. To install a single skill instead, clone its standalone repository:

```bash
git clone https://github.com/navidamirnejat-design/wordpress-theme-engineering.git \
  ~/.agents/skills/wordpress-theme-engineering
```

## Skills

### Product engineering

| Skill | Use it for | Core gates |
|---|---|---|
| [`wordpress-theme-engineering`](https://github.com/navidamirnejat-design/wordpress-theme-engineering) | Classic/block/hybrid WordPress themes, Elementor, WooCommerce, RTL/Persian, demo importer, marketplace packaging | PHPCS/WPCS, Theme Check, zero debug notices, Lighthouse ≥ 90, WooCommerce HPOS, RTL |
| [`html-template-engineering`](https://github.com/navidamirnejat-design/html-template-engineering) | Static HTML templates, admin dashboards, landing pages, RTL, performance, SEO | HTML validation, axe/WCAG 2.2 AA, Core Web Vitals, responsive 320–1920, asset licenses |
| [`wordpress-plugin-engineering`](https://github.com/navidamirnejat-design/wordpress-plugin-engineering) | WordPress plugins, WooCommerce extensions, gateways, SMS/OTP, invoice, settings, REST/AJAX, licensing | Plugin Check, PHPCS, nonce/capability on every write, lifecycle + uninstall, HPOS |
| [`marketplace-script-engineering`](https://github.com/navidamirnejat-design/marketplace-script-engineering) | Standalone PHP/Laravel or Node scripts, installers, admin panels, payments, licensing, docs | Installer, OWASP checklist, payment idempotency, migrations/rollback, docs, load test |

### CMS engineering

| Skill | Use it for | Core gates |
|---|---|---|
| [`cms-engineering`](https://github.com/navidamirnejat-design/cms-engineering) | Choosing a CMS/stack, content model, shared security/performance/deploy/RTL/licensing playbook | Decision matrix, security baseline, patch SLA, backup/restore, build-vs-buy |
| [`october-cms-engineering`](https://github.com/navidamirnejat-design/october-cms-engineering) | October CMS sites, plugins, themes, Tailor, backend controllers, multisite | Permissions, `APP_DEBUG=false`, Tailor/plugin split, `october:optimize`, license renewal |
| [`statamic-engineering`](https://github.com/navidamirnejat-design/statamic-engineering) | Statamic collections/blueprints, Antlers, Stache, static caching, addons, Pro API | Stache warm, static-cache safety, Antlers escaping, Pro license, addon trust |
| [`craft-cms-engineering`](https://github.com/navidamirnejat-design/craft-cms-engineering) | Craft sections/fields, Matrix, Twig, Project Config, GraphQL, plugins | Project Config, `allowAdminChanges=false`, eager-loading, 2FA/passkeys |
| [`wagtail-engineering`](https://github.com/navidamirnejat-design/wagtail-engineering) | Wagtail page models, StreamField, workflows, API, multi-site | Custom user model, `check --deploy`, permissions, StreamField migrations, 2FA |
| [`payload-cms-engineering`](https://github.com/navidamirnejat-design/payload-cms-engineering) | Payload collections/access control, auth, versions, localization, Next.js | `overrideAccess` audit, default-deny, uploads, migrations, depth/index tuning |
| [`directus-engineering`](https://github.com/navidamirnejat-design/directus-engineering) | Directus data model, policies, Flows, extensions, REST/GraphQL | Public role, system collections, 2FA, SSRF deny list, schema snapshots |
| [`emdash-engineering`](https://github.com/navidamirnejat-design/emdash-engineering) | EmDash collections, Portable Text, sandboxed/native plugins, Astro/Cloudflare/Node | Capability manifest, `allowedHosts`, sandbox, advisories, migrations |
| [`winter-cms-engineering`](https://github.com/navidamirnejat-design/winter-cms-engineering) | Winter CMS maintenance, October plugin porting, budget October-style sites | Laravel 9 EOL risk, 1.2.15+ (critical LFI), 2FA/SSO, migration plan |

### Custom CMS by language

| Skill | Stack | Use it for | Core gates |
|---|---|---|---|
| [`custom-cms-php-laravel`](https://github.com/navidamirnejat-design/custom-cms-php-laravel) | Laravel 13 + Filament 5 | Custom CMS, admin panels, client portals, vertical back offices | Policies + scoped queries, tenancy, uploads, queues, migrations, audit |
| [`custom-cms-typescript`](https://github.com/navidamirnejat-design/custom-cms-typescript) | Next.js 16 + Payload 3 / NestJS 12 | SaaS content apps, headless backends, TS admin panels | Server-side authz, tenant from session, signed uploads, caching, migrations |
| [`custom-cms-python-django`](https://github.com/navidamirnejat-design/custom-cms-python-django) | Django 6.1 + Wagtail 8.1 | Editorial apps, data/AI portals, Wagtail extensions | Object-level authz, `check --deploy`, StreamField migrations, 2FA |
| [`custom-cms-go`](https://github.com/navidamirnejat-design/custom-cms-go) | Go 1.27 + templ/HTMX + sqlc | Content APIs, high-throughput services, single-binary tools | Parameterized SQL, CSRF, sessions, uploads, graceful shutdown |
| [`custom-cms-rust`](https://github.com/navidamirnejat-design/custom-cms-rust) | Rust + Axum/Askama/sqlx | Performance/security-sensitive content services | Authz + tenant scoping, CSRF, sanitization, migrations, minimal deps |
| [`custom-cms-dotnet`](https://github.com/navidamirnejat-design/custom-cms-dotnet) | .NET 10 + ASP.NET Core/EF Core | Enterprise back offices, Orchard Core/Umbraco extensions | Identity/2FA, resource authorization, DTO binding, antiforgery, Data Protection |
| [`custom-cms-other-stacks`](https://github.com/navidamirnejat-design/custom-cms-other-stacks) | Rails 8, Phoenix 1.8, Spring Boot 4.2 | Teams already on Ruby/Elixir/JVM | Object-level authz, uploads, jobs, framework LTS, RTL |

## How to use

Ask naturally; descriptions contain Persian and English triggers:

- «برای راست‌چین یک قالب فروشگاهی بساز»
- «یک افزونه فاکتور ووکامرس بساز»
- «یک اسکریپت لاراول فروشگاهی با installer بساز»
- «چه سی‌ام‌اسی برای سایت نامه‌نگاری انتخاب کنم؟»
- «سایت را با October CMS بساز و امنیتش را بررسی کن»
- «یک CMS اختصاصی با لاراول و فیلمنت بساز»
- «پنل ادمین جنگو برای یک مجله بساز»
- «امنیت این نصب Directus را audit کن»

Or invoke a skill explicitly by id (for example `cms-engineering`, `craft-cms-engineering`, `custom-cms-php-laravel`).

## Version baseline

Versions are pinned to December 2026 and must be re-checked before a new build:

- October 4.4.15, Statamic 6.44.3, Craft 5.12.6, Wagtail 8.1.1, Payload 3.96.0, Directus 12.7.0, EmDash 1.7, Winter 1.2.15.
- Laravel 13.46, Filament 5.12, Next.js 16.5, Django 6.1, Go 1.27, Rust 1.100, .NET 10, Rails 8.1, Phoenix 1.8, Spring Boot 4.2.

## Repository rules

- Skills are generic and reusable. Project-specific details belong in the project repo, not here.
- No secrets in `SKILL.md`, examples, or changelogs. Use placeholders (`<redacted>`, `example.com`).
- Every behavioral change gets a dated `CHANGELOG.md` entry.
- Each skill is also mirrored to its own public repository; keep both in sync when you change a skill.

## Update protocol

1. Edit the relevant `SKILL.md`.
2. Add a dated entry to that skill's `CHANGELOG.md`.
3. If the change is a release gate, update the "Definition of done" checklist.
4. Push to this repository and to the skill's standalone repository.
5. Start a new agent session so the updated description is discovered.

The skills are versioned by behavior, not by framework version. New marketplace rules, integrations, or QA gates should go in the phase they belong to, not in a random appendix.

## Research basis

- Internal browser research (December 2026): official docs for Statamic 6, Craft 5, Wagtail 8, EmDash 1.7; October 4.x/5.x, Payload, and Directus docs via their official repositories where the docs sites timed out from the local network.
- GitHub API: stars, releases, commit activity, contributors, security advisories for October, Statamic, Craft, Wagtail, Payload, Directus, EmDash, Winter, Grav, Kirby, Strapi, WordPress.
- OSV.dev vulnerability data and vendor advisories (2025–2026).
- Vendor pricing/EULA pages: October, Statamic, Craft (2026-12-11).
- Patchstack, State of WordPress Security 2026 (2025 data): 11,334 vulnerabilities, 91% in plugins, 46% unfixed at disclosure, median 5h to mass exploitation.
- OWASP Top 10/ASVS, WCAG 2.2, Core Web Vitals, MDN RTL guidance.
- RastChin and Zhaket best-seller pages, category supply/demand, seller terms, and marketplace pricing (snapshot 2026-12-11).

## Notes

- The pack intentionally excludes `model-selection-advisor` and `ecommerce-seo`; add them if you want the full personal skill library in one place.
- Secondary platforms (Grav, Kirby, Drupal, Umbraco, Orchard Core, Strapi) are covered in the `cms-engineering` decision matrix, not as dedicated skills. Add a dedicated skill when you actually ship on one.
- LavaLite is intentionally not given a skill: it is abandoned, on an EOL Laravel, and has unpatched CVEs.

## License

MIT © 2026 [Navid Amirnejat](https://github.com/navidamirnejat-design). See [LICENSE](LICENSE).
