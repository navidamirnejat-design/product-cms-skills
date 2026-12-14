---
name: craft-cms-engineering
description: "Build, secure, deploy, and sell sites and plugins on Craft CMS (PHP/Yii2 + Twig). Use when asked to build a Craft site, section/entry type, Matrix field, Twig template, plugin/module, GraphQL API, multi-site setup, or to review one for security, Project Config, eager-loading, performance, licensing, Persian/RTL, or marketplace packaging. Also use when comparing Craft with Statamic, October CMS, WordPress, or a custom Laravel app. Persian triggers: «کرافت سی‌ام‌اس»، «سایت با Craft»، «پلاگین کرافت»، «پروژه‌کانفیگ کرافت»، «امنیت کرافت»، «کرافت مولتی‌سایت»."
---

# Craft CMS Engineering

Craft is a commercial, security-focused CMS with the best editorial UX in the PHP ecosystem. It uses Yii2 under the hood, Twig for templates, and a **Project Config** YAML layer that makes schema changes deployable. It is the right choice for agencies that need custom content modeling, multi-site, and a client-friendly control panel — and can budget for licenses and renewals.

**Current baseline (verify):** Craft 5.12.x (stable at 2026-12-10), PHP 8.2+, MySQL 8/MariaDB 10.6+ or PostgreSQL. Craft 6 documentation exists; confirm the stable release before starting a new build.

## When to use this skill

- Building a Craft site, section, entry type, field, or Matrix.
- Twig templates, element queries, eager-loading, image transforms.
- Plugin/module development or GraphQL.
- Multi-site/localization and Persian/RTL.
- Auditing security, Project Config, deployment, or performance.
- Choosing between Craft, Statamic, October, and WordPress.
- Packaging a Craft plugin/theme or a client handoff.

## Non-negotiables

1. **Project Config is the source of truth.** Schema changes go through YAML + Git, not production clicking.
2. **`allowAdminChanges=false` in production.** No schema edits on live.
3. **`devMode=false` in production.** Debug data must never reach visitors.
4. **A backed-up `securityKey`.** Losing it breaks encrypted data, sessions, and tokens.
5. **2FA/passkeys for every admin.** Craft includes them; enforce them.
6. **Least privilege.** User groups + permissions; review admin accounts quarterly.
7. **Eager-load relations.** Craft's N+1 problem is real; `.with()` is not optional at scale.
8. **Queue workers are supervised.** Image transforms, email, and imports depend on them.
9. **Every deploy is migrations + project-config apply + cache clear + queue restart.**
10. **Plugin licenses and Craft license renewals are security budget.** Expired licenses stop updates.

---

## Editions and licensing

| Edition | Users | Best for | Price (2026) |
|---|---|---|---|
| Solo | 1 | Personal site, prototype | Free |
| Team | 5, 1 group | Small client site | ~$279/project |
| Pro | Unlimited, unlimited groups | Agencies, multi-user editorial | ~$399/project |
| Enterprise | Pro + SSO/SAML | Large organizations | Custom |

- Renewals are ~$99/year for updates after year one.
- 2FA and passkeys are included in all editions.
- Craft Cloud is optional managed hosting; self-host is fully supported.
- Plugins may have their own licenses; budget them per project.

## Core concepts

| Concept | What it is | Where it lives |
|---|---|---|
| Section | A content channel (blog, products, pages) | Project Config / CP |
| Entry type | A variant of a section with its own fields | Project Config |
| Field | A typed content field | Project Config |
| Matrix | Repeatable block field for flexible content | Field config |
| Relation | Entry/asset/user/category relationship | Field config |
| Global set | Site-wide content | Project Config |
| Site | A localized/domain variant | `config/project/sites/` |
| User group | Permissions bundle | Project Config |
| Project Config | YAML schema + settings | `config/project/` |
| Plugin | Composer package extending Craft | `vendor/` or `modules/` |
| Module | Project-specific PHP code | `modules/` |

### Project structure

```
craft/
├── config/
│   ├── general.php
│   ├── db.php
│   ├── project/
│   │   ├── project.yaml
│   │   ├── sections/
│   │   ├── entryTypes/
│   │   ├── fields/
│   │   ├── sites/
│   │   └── ...
│   └── routes.php
├── modules/
├── templates/
│   ├── _layouts/
│   ├── _partials/
│   └── ...
├── public/
├── storage/
├── composer.json
└── .env
```

---

## Build workflow

1. **Content model** — sections, entry types, fields, relations, sites, user groups. Draw it before clicking.
2. **Local install** — `composer create-project craftcms/craft`, configure `.env`, run `php craft install`.
3. **Project Config in Git** — commit `config/project/` from day one.
4. **Templates** — layouts, partials, entry templates, queries, caching.
5. **CP UX** — field layout, tabs, conditional fields, preview targets, permissions.
6. **Plugins/modules** — only when native fields cannot do the job.
7. **Security pass** — 2FA, permissions, `allowAdminChanges`, `devMode`, uploads, GraphQL.
8. **Performance pass** — eager-loading, cache, image transforms, queue.
9. **Deploy** — migrations, project-config apply, caches, queue.
10. **Handoff** — license, roles, edit guide, backup/restore, update procedure.

### Useful commands

```bash
composer create-project craftcms/craft mysite
php craft install
php craft migrate/all
php craft project-config/apply
php craft project-config/write
php craft clear-caches/all
php craft resave/entries --section=blog
php craft queue/listen
php craft queue/restart
php craft update
php craft plugin/install acme/blog
```

---

## Content modeling

1. **Sections are channels, not pages.** Use a `pages` section with a page-builder Matrix for marketing pages.
2. **Entry types for variants.** A `blog` section can have `article`, `video`, and `link` entry types with different fields.
3. **Matrix for flexible blocks.** Keep block types small and purposeful; every block needs a template partial.
4. **Relations for real relationships.** Categories/tags are for classification; entries/assets/users for relationships.
5. **Field layout per entry type.** Show only relevant fields; use tabs and conditional fields (`when`) to reduce editor confusion.
6. **Globals for site-wide settings**, not page content.
7. **Sites from day one** if localization is likely. Craft's site/locale model is powerful but retrofits are costly.
8. **Validation** in field settings (`required`, `maxLength`, custom`) plus model/plugin validation for complex rules.
9. **Preview targets** so editors can preview entries on the front-end.
10. **Drafts/revisions** are core; use them with workflow/permissions.

Example Twig query with eager-loading:

```twig
{% set posts = craft.entries()
    .section('blog')
    .status('live')
    .with([
        'coverImage',
        'author',
        'categories',
    ])
    .orderBy('postDate DESC')
    .limit(12)
    .all() %}

{% for post in posts %}
    <article>
        <a href="{{ post.url }}">
            {% if post.coverImage %}
                <img src="{{ post.coverImage.url({ width: 800 }) }}"
                     alt="{{ post.coverImage.alt }}" loading="lazy">
            {% endif %}
            <h2>{{ post.title }}</h2>
            {{ post.excerpt|purify }}
        </a>
    </article>
{% endfor %}
```

- `|purify` sanitizes rich text; use it for user/editor HTML.
- `{{ }}` auto-escapes; `|raw` is a security decision.
- Use `craft.app.request.getQueryParam()` rather than `request.queryParams` when unsure.

---

## Security

### Production config

```php
// config/general.php
return [
    '*' => [
        'devMode' => false,
        'allowAdminChanges' => false,
        'runQueueAutomatically' => false,
        'securityKey' => getenv('CRAFT_SECURITY_KEY'),
        'defaultWeekStartDay' => 6, // Saturday for Persian calendars
        'omitScriptNameInUrls' => true,
        'usePathInfo' => true,
    ],
];
```

```ini
CRAFT_ENVIRONMENT=production
CRAFT_SECURITY_KEY=...
CRAFT_LICENSE_KEY=...
APP_URL=https://example.com
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_DATABASE=craft
DB_USERNAME=craft
DB_PASSWORD=...
```

- **Security key**: generated at install; back it up. Changing it invalidates encrypted data and sessions.
- **`allowAdminChanges=false`**: blocks schema/field/site changes in production; deploy Project Config instead.
- **`devMode=false`**: no debug toolbar, no detailed errors.
- **`runQueueAutomatically=false`**: use a real queue worker, not web requests.
- **Trusted hosts/proxies**: configure `trustedHosts` and proxy settings behind Cloudflare/Nginx.
- **Sessions**: secure cookies, SameSite, Redis/database; limit session duration for admins.
- **CSRF**: built-in; do not disable. Forms need `{{ csrfInput() }}`.
- **2FA/passkeys**: enable for all admins; require for super admins.
- **Permissions**: user groups; check in Twig `{% if currentUser.can('editEntries:blog') %}` and PHP `Craft::$app->user->checkPermission()`.
- **GraphQL**: disable if unused (`enableGraphQl=false`); if used, use private schemas/tokens, scope scopes, and rate-limit. Public schemas can expose drafts/private data.
- **OAuth/MCP**: new integrations; scope tokens narrowly, rotate secrets, and audit access.
- **Uploads**: validate MIME/extension/size; sanitize SVG (`enshrined/svg-sanitize` is in core); serve from S3/R2 or a non-executable directory.
- **XSS**: Twig auto-escapes; audit `|raw`, `|purify` behavior, and rich-text output.
- **SSRF**: import-from-URL/feed features need allowlists and private-IP blocking.
- **Secrets**: `.env` outside Git; license/API keys not in the DB; rotate on staff change.

### Permission examples

```twig
{% if currentUser.can('editEntries:blog') %}
  <a href="{{ cpUrl('entries/blog') }}">Edit posts</a>
{% endif %}
```

```php
if (!Craft::$app->user->checkPermission('editEntries:blog')) {
    throw new ForbiddenHttpException();
}
```

### Security headers

Set at Nginx/CDN: CSP, HSTS, `X-Content-Type-Options`, `Referrer-Policy`, `Permissions-Policy`, `frame-ancestors`.

---

## Performance

- **Eager-loading**: `.with(['relation', 'matrix.block:image'])`; avoid lazy relation access in loops.
- **Element queries**: select only needed fields, use `limit`, `offset`, `id`, `fixedOrder`; avoid `all()` on huge sets.
- **Caching**: `{% cache %}...{% endcache %}` for fragments; `craft.app.cache` for PHP data; Redis for object cache; reverse-proxy/CDN for pages.
- **Image transforms**: generate on upload or via queue; pre-generate common sizes; serve WebP/AVIF; use `srcset`.
- **Queue**: image transforms, email, imports, search indexing; run `queue/listen` under Supervisor.
- **Database**: indexes on custom fields used in filters/sorts; MySQL 8/Postgres; tune `innodb_buffer_pool_size`.
- **Templates**: `{% cache %}` around navigation/footer; avoid complex logic in Twig; use controllers/services for heavy work.
- **Assets**: Vite/hashed assets, Brotli/gzip, CDN, lazy loading.
- **Search**: Craft's native search for small sites; Algolia/Meilisearch/Elasticsearch for large catalogs.

Measure: TTFB, Lighthouse, slow query log, queue depth, transform generation time.

---

## Multi-site, localization, RTL

- Sites are configured in Project Config (`config/project/sites/`), each with base URL, language, and locale.
- Entries can be enabled per site, with field values translatable or shared.
- Use `craft.app.sites.getAllSites()`, `entry.getUrl()`, and `site` query params for switchers.
- Set `hreflang` and canonical URLs per site.
- Persian/RTL: `lang="fa" dir="rtl"`, Vazirmatn, logical CSS, Shamsi dates, Persian digits.
- Craft's CP has Persian translations (`src/translations/fa`); verify coverage before promising a fully Persian admin.
- Store dates in UTC; convert for display. Do not hand-roll Jalali math.
- Test multi-site URL routing and preview targets.

---

## Deployment and operations

### Standard deploy

```bash
composer install --no-dev --optimize-autoloader
php craft migrate/all --no-content --interactive=0
php craft project-config/apply --force
php craft clear-caches/all
php craft queue/restart
```

- Back up DB + `storage/` + `.env` + `config/project/` before migrating.
- Atomic symlink release: shared `.env`, `storage/`, and `web/uploads` (or S3).
- Project Config is applied from the deployed YAML; never edit schema in production.
- Queue worker: `php craft queue/listen --verbose` under Supervisor/systemd.
- Cron: `php craft schedule/run` every minute (Craft's scheduler).
- Health checks: home page, CP login, DB, Redis, queue, image transforms.
- Logs: `storage/logs`, PHP-FPM, Nginx, queue; ship to a central store.
- Rollback: previous release + previous DB backup; project-config drift can break rollback, so test.

### Upgrade procedure

1. Read the Craft changelog and plugin compatibility.
2. Back up DB, Project Config, and `storage/`.
3. Update in staging: `composer update craftcms/cms --with-dependencies`, `php craft migrate/all`, `php craft project-config/apply`.
4. Run tests and smoke-test CP/front-end/queue.
5. Deploy lockfile; run migrations; apply config; clear caches; restart queue.
6. Keep the previous release and DB backup.

---

## Plugins and modules

- **Plugin**: reusable, distributable Composer package (`craftcms/plugin-installer`).
- **Module**: project-specific code, not distributable.
- Use plugins for integrations (search, commerce, forms, SEO) and modules for client-specific business logic.
- Register permissions, CP sections, routes, and migrations properly.
- Pin plugin versions; review licenses and last release.
- Test plugin upgrades in staging; some plugins ship migrations.

---

## Common pitfalls

1. Editing schema in production with `allowAdminChanges=true` → Project Config drift.
2. `devMode=true` in production → debug data exposure.
3. Losing `securityKey` → broken encrypted data/sessions.
4. N+1 queries from lazy-loaded relations in loops.
5. Queue not running → missing image transforms, emails, imports.
6. GraphQL public schema exposing drafts/private fields.
7. Unvetted plugin with full PHP access; abandoned plugin.
8. No DB backup before migrations; rollback fails.
9. `|raw` on editor/user HTML → stored XSS.
10. Uploads served from a PHP-executable directory.
11. Multi-site routing/preview misconfiguration.
12. Forgetting to renew the Craft/plugin licenses → no security updates.

---

## Definition of done

- [ ] Project Config committed; production `allowAdminChanges=false`.
- [ ] `devMode=false`, `securityKey` backed up, HTTPS, secure cookies.
- [ ] 2FA/passkeys enforced; user groups/permissions reviewed.
- [ ] Eager-loading audited; cache layers configured.
- [ ] Queue worker + scheduler supervised; image transforms pre-generated.
- [ ] GraphQL disabled or scoped; uploads validated/sanitized.
- [ ] Persian/RTL verified with real content; dates/numbers correct.
- [ ] Backups (DB + storage + Project Config) restore-tested.
- [ ] License renewals (Craft + plugins) tracked.
- [ ] Handoff docs: roles, edit flow, deploy/rollback, updates.

## References

- Craft 5 docs: sections, entry types, fields, Matrix, relations, Project Config, eager-loading, image transforms, GraphQL, user management, deployment.
- Craft 6 docs (check stable status before migrating).
- Craft pricing (2026-12-11): Solo free, Team ~$279, Pro ~$399, ~$99/year updates.
- Yii2 and Twig documentation; OWASP Top 10 / ASVS.
