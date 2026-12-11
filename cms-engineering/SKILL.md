---
name: CMS Engineering
description: "Choose, build, secure, deploy, and productize self-hosted CMS and content applications. Use when asked to pick a CMS, compare October CMS / Statamic / Craft / Wagtail / Payload / Directus / EmDash / Winter / WordPress, plan a content model, audit a CMS for security or performance, migrate a site, build a Persian/RTL CMS site, or turn a CMS build into a sellable theme/plugin/script. Persian triggers: «چه سی‌ام‌اسی انتخاب کنم»، «مقایسه سی‌ام‌اس»، «سی‌ام‌اس امن»، «سی‌ام‌اس فارسی»، «مدل محتوا»، «مهاجرت سایت»، «سایت راست‌چین»، «امنیت سی‌ام‌اس»."
---

# CMS Engineering

A CMS choice is a 3–5 year commitment: it decides your content model, your hiring pool, your security patch cadence, your hosting bill, and how painful the next redesign will be. This skill is the router and the shared playbook. Load the platform-specific skill after choosing.

## When to use this skill

- Choosing between self-hosted CMSs for a site, client project, or product.
- Designing a content model before writing templates or plugins.
- Auditing an existing CMS for security, performance, or maintainability.
- Migrating from WordPress or an abandoned CMS.
- Building a Persian/RTL site or a multilingual site.
- Turning a CMS build into a repeatable product (theme, plugin, starter kit, script) for RastChin/Zhaket or direct clients.
- Deciding whether to build a custom CMS or buy a mature one.

## The 8-question intake

Ask these before naming a product:

1. **What is the primary job?** Publish content, run a workflow (letters, orders, approvals), expose an API, or host an app?
2. **Who edits?** Non-technical editors, a marketing team, developers, or nobody (API-only)?
3. **What is the team's language?** PHP, TypeScript, Python, Go, Rust, C#. A CMS your team cannot debug is a liability.
4. **What is the budget?** License + updates + hosting + plugin purchases + your time. Commercial CMS security patches are tied to renewal.
5. **How sensitive is the data?** Public marketing copy, customer PII, correspondence, payments, health data?
6. **What is the scale?** 100 pages, 100k entries, 1M assets, 20 locales, multi-tenant?
7. **Where will it run?** Iranian shared host, Iranian VPS, foreign VPS, Cloudflare, serverless? Sanctions/payment constraints matter.
8. **Who maintains it in 12 months?** You, the client, an agency, or nobody?

If the answer to #8 is "nobody", choose the option with the smallest moving parts and the best default security posture, not the most features.

---

## Decision matrix

| Need | First choice | Alternatives | Avoid |
|---|---|---|---|
| Marketing/content site, PHP team, budget for Pro | **Statamic** | Craft, October | WordPress with many plugins |
| Sensitive workflow / registry / correspondence | **Craft** or **October + Tailor** | Custom Laravel + Filament | WordPress, flat-file CMS |
| Headless backend for a TS app | **Payload** | Directus | Strapi if security is the top criterion |
| Existing SQL database + admin panel | **Directus** | Payload | Rebuilding CRUD by hand |
| Max security for a content site | **Static (Astro/Hugo) + Git CMS** | EmDash (watch) | Runtime CMS with many plugins |
| Python team, editorial CMS | **Wagtail** | Django + custom admin | PHP CMS you cannot maintain |
| .NET enterprise | **Orchard Core** or **Umbraco** | Custom ASP.NET Core | PHP CMS in a .NET shop |
| Zero license budget | **Payload**, **Directus** (BSL tier), **Wagtail**, **EmDash** | **Winter CMS** (Laravel 9 EOL risk), October free tier (1 site) | LavaLite, Grav for exposed sites |
| Multi-tenant SaaS | **Custom app** (Laravel/Next/Django) | Directus/Payload as backend | Statamic multi-site (not multi-tenant) |
| Marketplace product | **Laravel script/installer**, WordPress theme/plugin, October/Statamic addon | Next.js script | Selling a raw CMS install |

**Rule:** the CMS is the smallest decision. The content model, access control, deployment, and patch process are the product.

---

## Security: what actually determines it

No CMS is "unhackable". Rank the real risk on six axes:

1. **Attack surface** — every plugin, theme, API, and admin route is code that can be exploited.
2. **Plugin model** — in-process PHP/Node plugins have full database/filesystem access. Sandboxed plugins (EmDash) or no runtime (static) reduce blast radius.
3. **Patch cadence** — how fast does the vendor ship a fix after disclosure? Subscribe to the advisory feed.
4. **Auth features** — 2FA/passkeys, session security, rate limiting, password policy, SSO.
5. **Disclosure culture** — a vendor with many published low-severity advisories is often safer than one with none, because silence is not evidence.
6. **Operations** — debug off, admin behind VPN/IP allowlist, least privilege, backups, WAF, monitoring.

### CVE count is not a score

- WordPress core had 6 vulnerabilities in 2025; the plugin ecosystem had ~11,334. The core is not the problem.
- Craft publishes many low-severity advisories; that inflates counts but reflects good disclosure.
- A young CMS can have zero CVEs because nobody has audited it yet.
- Compare **pre-auth criticals + patch speed + plugin surface**, not raw totals.

### Non-negotiable security baseline (any CMS)

- [ ] 2FA or passkeys for every admin; no shared admin accounts.
- [ ] Admin panel not publicly discoverable: VPN, IP allowlist, or separate domain.
- [ ] Patch SLA: critical ≤ 24–48h, high ≤ 7 days. Subscribe to advisories; test in staging.
- [ ] Minimum plugins. Every plugin is a trust decision; review vendor, last commit, open issues, and permissions.
- [ ] `APP_DEBUG=false` / `DEBUG=False` / `devMode=false` in production.
- [ ] Secrets out of the webroot and out of Git; rotate on suspicion.
- [ ] Database user with least privilege; no `root` for the app.
- [ ] File uploads validated by MIME + extension + size; stored outside the webroot or in object storage; served with `Content-Disposition` and no execution.
- [ ] CSRF protection on all state-changing requests; SameSite cookies; Secure + HttpOnly.
- [ ] Rate limits on login, password reset, registration, search, and public APIs.
- [ ] Audit log for admin actions; retain it off-box.
- [ ] Backups 3-2-1; restore test at least quarterly.
- [ ] WAF/CDN in front; block access to `.env`, `.git`, backups, and config files.
- [ ] Dependency updates automated (Dependabot/Renovate) with a review gate.
- [ ] Incident response: who disables accounts, rotates keys, restores backups, and notifies users.

---

## Content modeling principles

1. **Model content types, not pages.** A "landing page" is a composition of blocks, not a table with 40 nullable columns.
2. **Separate content from presentation.** Store structured data; let templates decide layout.
3. **Make relationships explicit.** Author → posts, product → category, letter → sender/recipient/attachments.
4. **Draft/publish/revision from day one** if more than one person edits.
5. **Localization from day one** if there is any chance of a second language. Retrofitting translations is expensive.
6. **Don't build a page builder for everything.** Use blocks for marketing pages; fixed fields for transactional data.
7. **Name fields for humans.** `published_at`, not `field_17`; `recipient_org`, not `meta_2`.
8. **Validation belongs in the model/field layer**, not only in the form.
9. **Every content type needs an owner and a lifecycle.** Who creates, reviews, publishes, archives, deletes?
10. **Export must be possible.** If you cannot export content to JSON/CSV, you are locked in.

---

## Performance: cache layers, in order

1. **HTTP/CDN cache** — static pages, assets, images.
2. **Full-page cache** — Statamic static caching, October page cache, Craft `{% cache %}`, Wagtail `cache_page`.
3. **Object cache** — Redis/Memcached for queries, sessions, Stache, config.
4. **Query optimization** — eager-loading, indexes, pagination, `select` only needed fields.
5. **Image pipeline** — generate responsive renditions at upload or on first request; never serve 4MB originals.
6. **Asset pipeline** — build/minify, Brotli/gzip, long-lived hashed filenames.
7. **Background work** — email, thumbnails, imports, webhooks, search indexing go to a queue.

Measure with real tools: Lighthouse, WebPageTest, server TTFB, slow query log, APM. A CMS that feels slow is usually an N+1 query or a missing cache, not the CMS itself.

---

## Persian / RTL baseline

- Set `lang="fa"` and `dir="rtl"` on `<html>`; use logical CSS properties (`margin-inline-start`, `padding-inline-end`) instead of left/right.
- Font: Vazirmatn (or IRANSansX if licensed). Subset and self-host for performance.
- Numbers: Persian digits for UI, Latin digits for IDs, prices, and technical values where appropriate. Be consistent.
- Dates: Shamsi (Jalali) in the UI; store UTC/ISO in the database. Use a tested conversion library, never hand-rolled math.
- Mixed content: wrap Latin/code snippets in `dir="ltr"` spans; set `unicode-bidi: plaintext` where needed.
- Search: normalize Arabic/Persian variants (ي/ی, ك/ک, diacritics, ZWNJ) before indexing.
- Admin UI: check whether the CMS has a Persian locale; if not, budget for translation or use English for the client.
- Email/SMS templates: RTL layout, Persian fonts, Shamsi dates, and a plain-text fallback.
- Test with real Persian content, not "لورم ایپسوم".

---

## Deployment baseline

- **Immutable releases**: build artifact + symlink switch, or container image. Never edit files on production.
- **Config as code**: Craft Project Config, Statamic Git content/config, October plugins + migrations, Payload config/migrations, Directus schema snapshots.
- **Migrations before traffic**: backup, migrate, verify, then switch.
- **Queue workers + scheduler**: supervised (Supervisor/systemd/Horizon), restarted on deploy.
- **Health checks**: `/health` for app, DB, cache, queue, storage.
- **Backups**: database + uploads + config; encrypted; off-site; restore-tested.
- **Observability**: error tracking (Sentry), uptime, slow queries, disk, queue depth.
- **Rollback**: previous release + previous DB backup; document the procedure.

---

## Licensing and the Iranian reality

Commercial CMSs (October, Statamic, Craft, Kirby) tie **security updates** to a paid license/renewal. If the client stops paying, the site stops receiving patches. Price that into the proposal.

- **MIT/BSD**: Payload, Directus (BSL with free tier), Wagtail, Winter, EmDash, Filament, WordPress. Free updates, but you own the security process.
- **Winter CMS caveat**: MIT and free, but built on Laravel 9, which is end-of-life upstream. It fixed a critical unauthenticated LFI in 1.2.15 (Nov 2026), but framework CVEs may not be patched by Laravel. Use it only for low-risk/legacy sites with a migration plan; October 4 (Laravel 12) is the safer October-style option if $39/year is possible.
- **Commercial**: October ($39/site/year updates), Statamic Pro ($349 + $99/year), Craft Pro ($399 + $99/year), Kirby. Budget renewals as a fixed cost.
- **Payment/sanctions**: USD renewals can be difficult from Iran. Check the vendor's terms and payment options before promising a stack. Prefer MIT/BSD when the client cannot commit to recurring USD.
- **Hosting**: PHP is abundant and cheap on Iranian shared/VPS hosting. Node/Python are available but less standard. Cloudflare-dependent products (EmDash on Workers) may be impractical for some Iranian clients; EmDash also runs on Node with SQLite/Postgres.
- **Do not** advise or help evade sanctions, license checks, or payment controls. Choose a stack the client can legitimately pay for and maintain.

---

## Productization: turning a CMS build into a product

What sells on RastChin/Zhaket is a **solution**, not a CMS install:

- **WordPress**: themes and plugins dominate volume. Highest competition, lowest price, highest support load.
- **Laravel scripts**: shops, CRMs, LMS, license managers, social panels. High ticket (1.5–12M toman), low volume, support-heavy.
- **October/Statamic/Craft**: themes, addons, starter kits. Smaller market, higher price per unit, buyers are developers/agencies.
- **Next.js/Payload**: modern scripts/apps; smaller Iranian buyer pool but growing.

Packaging rules:

1. Installer or one-command setup; demo content; `.env.example`.
2. License/update story (domain lock, offline grace, clear privacy).
3. Docs: install, configure, admin guide, developer guide, changelog, FAQ.
4. Support term and response SLA; paid installation as an upsell.
5. No secrets, no pirated plugins, no "nulled" dependencies.
6. Versioned migrations and an upgrade path from the previous two versions.
7. A demo that resets automatically; never expose the demo admin.

---

## Build vs buy: when a custom CMS is the right answer

Build custom when:

- The core value is a workflow no CMS models well (letters, approvals, orders, compliance).
- You need deep integration with an existing database or internal system.
- You need a UI/UX that a CMS admin cannot deliver.
- You have a team that will maintain it and a security process.

Buy a CMS when:

- The job is mostly content publishing.
- You need an editor, media library, revisions, roles, and preview on day one.
- You do not have a security team to own auth, uploads, XSS, CSRF, and patching.
- The client needs to hand it to another agency later.

**Never write auth, file uploads, rich-text sanitization, and permission checks from scratch** unless you are prepared to own them. Use Laravel/Filament, Django/Wagtail, Payload, or Directus as the foundation.

### Custom CMS language fit

| Language / stack | Best for | Main cost | Skill |
|---|---|---|---|
| PHP / Laravel + Filament | Iranian hosting, fastest delivery, biggest talent pool | PHP runtime, you own security | `custom-cms-php-laravel` |
| TypeScript / Next.js + Payload | Modern UI, SaaS, headless | Node hosting, npm supply chain, churn | `custom-cms-typescript` |
| Python / Django + Wagtail | Editorial CMS, data/AI integration | Smaller Iranian talent pool | `custom-cms-python-django` |
| Go | High-throughput APIs, single binary | No CMS/admin ecosystem; build more | `custom-cms-go` |
| Rust | Performance/safety-critical services | Compile time, ecosystem churn, hiring | `custom-cms-rust` |
| C# / .NET | Enterprise, Microsoft shops | Hosting/licensing, heavier stack | `custom-cms-dotnet` |
| Ruby / Rails, Elixir / Phoenix, Java / Spring | Viable alternatives | Smaller local talent pool; no dedicated skill yet | — |

---

## Definition of done (any CMS project)

- [ ] Content model documented (types, fields, relationships, validation).
- [ ] Roles and permissions mapped to real people, not "admin/user".
- [ ] 2FA, rate limits, secure cookies, debug off, admin protected.
- [ ] Staging + production with the same config; deploy is repeatable.
- [ ] Backups scheduled and one restore tested.
- [ ] Cache layers configured and measured; images optimized.
- [ ] Persian/RTL verified with real content; dates/numbers correct.
- [ ] SEO: titles, descriptions, canonical, sitemap, robots, OG, structured data.
- [ ] Accessibility: keyboard, focus, contrast, alt text, form labels.
- [ ] Analytics/error tracking installed with consent.
- [ ] Handoff docs: login, roles, publish flow, backups, update procedure, emergency contacts.
- [ ] License/renewal calendar entry; advisory subscription; patch owner named.

## References

- Platform docs and security advisories for each CMS (see the platform skills).
- OWASP Top 10, OWASP ASVS, OWASP File Upload Cheat Sheet.
- Patchstack, State of WordPress Security 2026 (2025 data): 11,334 vulnerabilities, 91% in plugins, 46% unfixed at disclosure, median 5h to mass exploitation.
- Vendor pricing pages (October, Statamic, Craft) as of 2026-12-11.
- WCAG 2.2, Core Web Vitals, MDN RTL guidelines.
