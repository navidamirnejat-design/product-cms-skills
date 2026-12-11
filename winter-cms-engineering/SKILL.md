---
name: Winter CMS Engineering
description: "Build, audit, and maintain sites and plugins on Winter CMS (MIT fork of October CMS). Use when asked to build a Winter CMS site, theme, plugin, component, backend controller, or to migrate October plugins to Winter, compare Winter with October/Statamic/Craft, or review one for security, Laravel 9 EOL risk, performance, licensing, Persian/RTL, or client handoff. Persian triggers: «وینتر سی‌ام‌اس»، «Winter CMS»، «فورک اکتبر»، «سایت رایگان اکتبر»، «پلاگین وینتر»، «امنیت وینتر»."
---

# Winter CMS Engineering

Winter CMS is a community fork of October CMS, MIT licensed, with the same plugin/theme/component architecture and Twig backend. It is the "no license key" option for October-style projects. The trade-off is a smaller team, a smaller ecosystem, and — as of 2026 — a **Laravel 9 foundation that is end-of-life upstream**.

**Current baseline (verify):** Winter 1.2.15 (2026-11-04), PHP 8.1+, Laravel 9. A critical unauthenticated local file inclusion in the backend router was fixed in 1.2.15. Winter 2.x is not stable; check the repo before planning a long-lived project.

## When to use this skill

- Maintaining an existing Winter site or porting an October plugin/theme.
- Building a low-budget October-style site where a license key is impossible.
- Auditing Winter for security, Laravel 9 EOL exposure, or performance.
- Comparing Winter with October, Statamic, Craft, and a custom Laravel app.
- Packaging a Winter plugin/theme for a client or marketplace.

## Non-negotiables

1. **Patch Winter promptly.** 1.2.15 fixed a critical unauthenticated LFI; older versions are unsafe.
2. **Treat Laravel 9 EOL as a risk.** Upstream framework security fixes are not guaranteed; Winter must backport them. Budget for migration or isolation.
3. **Do not expose the backend without 2FA/SSO/VPN.** Winter inherits October's in-process plugin model and has no first-class 2FA.
4. **Do not modify core or vendor code.** Use plugins/themes/components.
5. **Pin versions and commit `composer.lock`.**
6. **Audit October plugin compatibility.** Not every October plugin works on Winter; test migrations.
7. **Production: `APP_ENV=production`, `APP_DEBUG=false`, HTTPS, real `APP_KEY`.**
8. **Uploads are validated and non-executable.**
9. **Queue + scheduler are supervised.**
10. **Backups are tested.** DB + uploads + config.

---

## Core concepts

Winter mirrors October:

| Concept | Where it lives |
|---|---|
| Plugin | `plugins/vendor/plugin/` |
| Theme | `themes/name/` |
| Component | `components/` in a plugin |
| Backend controller | `controllers/` |
| Model | `models/` |
| Migration | `updates/` |
| Permission | `Plugin.php::registerPermissions()` |
| Settings | `models/Settings.php` + `models/settings/fields.yaml` |

Commands are the same shape:

```bash
php artisan create:plugin Acme.Blog
php artisan create:model Acme.Blog Post
php artisan create:controller Acme.Blog Posts
php artisan create:component Acme.Blog PostList
php artisan winter:up
php artisan winter:mirror
php artisan config:cache
```

> Verify command names against the Winter version; some October commands were renamed. `winter:up` builds/updates database tables; `winter:update` updates the core and plugins.

---

## Build workflow

1. **Decide if Winter is justified.** If the client can pay $39/year, October 4 on Laravel 12 is the safer choice. If not, document the EOL risk and the migration path.
2. **Content model** — plugins for reusable features, Tailor-style blueprints if available in your version, themes for presentation.
3. **Plugin/theme** — namespace, migrations, permissions, settings, components.
4. **Backend UI** — list/form controllers, relations, filters, exports.
5. **Front-end** — Twig pages, components, partials, caching.
6. **Security pass** — permissions, uploads, debug off, 2FA/SSO, Safe Mode.
7. **Performance pass** — cache, eager loading, images, queue.
8. **Deploy** — migrations, mirror, optimize, queue restart, scheduler.
9. **Handoff** — document the fork, EOL risk, update process, and migration options.

### Porting from October

- Compare `composer.json` requirements; October 3/4 plugins may use newer Laravel APIs.
- Check namespace/class changes (`October\Rain` vs `Winter\Storm`).
- Test backend controllers, list/form YAML, Twig components, and permissions.
- Port migrations carefully; do not run October migrations blindly.
- Re-test file uploads, media, and settings.
- Keep a compatibility matrix per plugin.

---

## Security

### Critical context

- Winter 1.2.15 fixed **GHSA-gj7w-2hmm-q26q**: unauthenticated local PHP file inclusion in the backend controller router. Any older 1.2.x is exposed.
- Winter also had a 2024 SSTI advisory and several XSS/access-control issues in 2026.
- Laravel 9 is EOL; upstream CVEs may not be patched. Winter's team must backport, and you must track their releases.
- The plugin ecosystem is smaller; abandoned plugins are a real risk.

### Production baseline

```ini
APP_ENV=production
APP_DEBUG=false
APP_URL=https://example.com
APP_KEY=base64:...
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_DATABASE=winter
DB_USERNAME=winter
DB_PASSWORD=...
CACHE_STORE=redis
SESSION_DRIVER=redis
QUEUE_CONNECTION=redis
```

- Serve only `public/`; run `php artisan winter:mirror`.
- Block `.env`, `.git`, `storage/`, backups at the web server.
- Configure trusted hosts/proxies behind CDN.
- Enable Safe Mode when installing untrusted themes/plugins; test compatibility.
- 2FA: no first-class core feature; use a maintained plugin or SSO/VPN/IP allowlist.
- Permissions: roles + `$requiredPermissions`; review super users.
- CSRF: use `{{ form_open() }}` / `{{ form_token() }}`.
- XSS: Twig auto-escapes; audit `|raw`, `{{ html }}`, and editor output.
- Uploads: validate MIME/size; block `.php`, `.phtml`, `.phar`; serve from object storage or a non-executable directory.
- SSRF: import-from-URL features need allowlists/private-IP blocking.
- Logging: ship backend activity and failed logins off-box.
- Subscribe to Winter security advisories and the repo releases; patch within 24–48h for criticals.

### If you inherit an old Winter site

1. Inventory version, plugins, and custom code.
2. Back up DB/files.
3. Upgrade to 1.2.15+ in staging; test plugins.
4. Put the backend behind VPN/IP allowlist until 2FA is in place.
5. Scan uploads for PHP and remove execution.
6. Plan a migration to October 4, Statamic, Craft, or a custom Laravel app if the site is long-lived or sensitive.

---

## Performance

Same playbook as October:

- Redis cache/session/queue; OPcache.
- `php artisan config:cache` / `route:cache`, `composer dump-autoload -o`.
- Eager-load relations (`with`), paginate, index filters/sorts.
- Image resizing/thumbnails; CDN; WebP/AVIF.
- `{% cache %}` fragments; queue email/thumbnails/imports.
- MySQL 8/MariaDB 10.6+, `utf8mb4`.
- Measure TTFB, slow queries, queue depth.

---

## Persian/RTL

- `<html lang="fa" dir="rtl">`, logical CSS, Vazirmatn.
- Shamsi dates in UI, UTC/ISO in DB; Persian digits where appropriate.
- Normalize ی/ک and ZWNJ for search.
- Translate theme/plugin strings; check backend Persian locale coverage.
- Test forms, validation messages, and email templates.

---

## Deployment

```bash
composer install --no-dev --optimize-autoloader
php artisan winter:up
php artisan winter:mirror
php artisan config:cache
php artisan route:cache
php artisan cache:clear
php artisan queue:restart
```

- Zero-downtime symlink release: shared `.env`, `storage/`, uploads.
- Scheduler: `* * * * * php artisan schedule:run`.
- Queue: Supervisor/systemd.
- Backups: DB + uploads + `.env`; restore-tested.
- Health checks: home, backend login, DB, Redis, queue.
- Rollback: previous release + DB backup.

---

## Productization and marketplace notes

- **License**: MIT, free. No per-site fee; you own support/security.
- **What sells**: Winter plugins/themes for clients who refuse license fees; October-to-Winter migration; budget sites.
- **Positioning**: "October-compatible, no license key" — but be honest about Laravel 9 EOL and the smaller ecosystem.
- **Support**: expect more custom fixes; fewer ready plugins; document the migration path.
- **Iran**: no USD license is attractive, but the EOL risk may cost more in the long run. For sensitive projects, prefer October's free tier (one site) or a custom Laravel app on a supported version.

---

## Common pitfalls

1. Running an old Winter version with the critical LFI unpatched.
2. Assuming October plugins are drop-in compatible.
3. Laravel 9 EOL ignored; no plan for framework CVEs.
4. No 2FA on `/backend`.
5. Abandoned plugin in a critical path.
6. Editing core/plugins and losing changes.
7. Uploads in a PHP-executable directory.
8. Queue/scheduler not running.
9. Backend exposed without trusted proxy/host config.
10. Long-lived client site with no migration budget.

---

## Definition of done

- [ ] Winter 1.2.15+ pinned; advisories subscribed.
- [ ] Laravel 9 EOL risk documented; migration path agreed with the client.
- [ ] Backend behind 2FA/SSO/VPN; permissions reviewed.
- [ ] `APP_DEBUG=false`, `APP_KEY` backed up, HTTPS.
- [ ] Uploads validated/non-executable; SSRF protections.
- [ ] Redis cache/session/queue; queue + scheduler supervised.
- [ ] Persian/RTL verified.
- [ ] Backups restore-tested; rollback documented.
- [ ] Plugin compatibility matrix maintained.
- [ ] Handoff docs include the fork/EOL caveat.

## References

- Winter CMS 1.2 docs and repository; 1.2.15 release (2026-11-04).
- Winter security advisories: GHSA-gj7w-2hmm-q26q (critical LFI, patched 1.2.15), 2026 XSS/access-control advisories.
- October CMS docs for shared concepts; Laravel 9 EOL policy.
- OWASP Top 10 / ASVS.
