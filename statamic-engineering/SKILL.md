---
name: Statamic Engineering
description: "Build, secure, deploy, and sell sites and addons on Statamic (Laravel + flat-file CMS). Use when asked to build a Statamic site, collection/blueprint, Antlers template, addon, starter kit, multisite setup, headless API, or to review one for security, performance, Pro-license gating, static caching, Persian/RTL, or marketplace packaging. Also use when comparing Statamic with October CMS, Craft, WordPress, or a custom Laravel app. Persian triggers: «استاتیک سی‌ام‌اس»، «سایت با Statamic»، «آنترلر»، «بلوپرینت استاتیک»، «افزونه استاتیک»، «امنیت استاتیک»، «استاتیک مولتی‌سایت»."
---

# Statamic Engineering

Statamic is a Laravel package with a flat-file content layer (Markdown/YAML) indexed by the **Stache**, a powerful Antlers/Blade template layer, and a polished control panel. It is the fastest way for a Laravel team to ship an editorial site without a database, and it can scale to a database with the Eloquent driver.

**Current baseline (verify):** Statamic 6.44.x, PHP 8.2+, Laravel 12/13. Core is free but limited to **one admin and one content form**; real client work needs **Pro**. SSO, audit logging, and some enterprise controls are Enterprise.

## When to use this skill

- Building a Statamic site, theme, or starter kit.
- Designing collections, blueprints, fieldsets, and Antlers templates.
- Adding an addon (tag, modifier, fieldtype, widget, CP route).
- Multisite, localization, or Persian/RTL.
- Headless/API (REST or GraphQL) on Pro.
- Auditing security, static caching, Stache, or performance.
- Choosing between Statamic, October, Craft, and WordPress.

## Non-negotiables

1. **Content is code.** Keep content and config in Git, or have a clear backup/sync strategy.
2. **Pro for production teams.** Core's one-admin/one-form limit is not a client solution.
3. **Never expose the control panel without 2FA/SSO/VPN.** Addons run in-process with full PHP access.
4. **Static caching must not cache private content.** Audit protected pages, forms, and user-specific output.
5. **Antlers escaping is not optional.** `{{ }}` escapes; `{!! !!}` does not. Audit every raw output.
6. **API resources are opt-in.** Keep REST/GraphQL resources disabled until needed; scope tokens.
7. **Stache must be warmed after deploy.** A cold/stale Stache is a performance and correctness bug.
8. **Uploads are validated and non-executable.** Prefer S3/R2; never serve PHP from asset containers.
9. **Backups include `content/`, `config/`, `users/`, `resources/`, and `.env`.**
10. **License renewal is a security task.** Pro/Enterprise updates stop when the license lapses.

---

## Core concepts

| Concept | What it is | Where it lives |
|---|---|---|
| Collection | A content type (posts, products, pages) | `content/collections/{handle}.yaml` |
| Blueprint | Field definitions + UI tabs for a collection/entry | `resources/blueprints/collections/{handle}/` |
| Fieldset | Reusable group of fields | `resources/fieldsets/` |
| Entry | A content record (Markdown + front matter) | `content/collections/{handle}/` |
| Taxonomy | Tags/categories | `content/taxonomies/` |
| Global | Site-wide content set | `content/globals/` |
| Asset container | Media storage | `config/filesystems.php` + `content/assets/` |
| Form | Front-end form + submissions | `resources/forms/` |
| Site | A localized/multi-domain variant | `config/statamic/sites.php` |
| Stache | File-content index stored in Laravel cache | `storage/statamic/` + cache |
| Addon | Composer package extending Statamic | `vendor/` or `packages/` |

### Project structure

```
site/
├── app/
│   ├── Providers/
│   └── ...
├── config/statamic/
├── content/
│   ├── collections/
│   ├── globals/
│   ├── taxonomies/
│   └── trees/
├── resources/
│   ├── blueprints/
│   ├── fieldsets/
│   ├── views/
│   │   ├── layouts/
│   │   ├── partials/
│   │   └── ...
│   └── users/
├── routes/
├── public/
├── storage/
├── composer.json
└── .env
```

### CLI essentials

```bash
php please make:collection posts
php please make:blueprint posts
php please make:fieldset seo
php please make:user
php please make:addon acme/blog
php please stache:warm
php please stache:clear
php please static:clear
php please search:update
php please migrate
```

---

## Content modeling

1. **Collections are content types, not pages.** A "page" collection can use a `page_builder` field for layout.
2. **Blueprints are the schema.** Put fields, validation, and display tabs there; do not hide schema in templates.
3. **Fieldsets for reuse.** SEO, hero, CTA, and contact blocks belong in fieldsets.
4. **Bard/Replicator for flexible content**, but keep block types finite and meaningful. Every block is a rendering contract.
5. **Taxonomies for shared classification**, not for arbitrary relationships. Use entries/relations for real relationships.
6. **Globals for site-wide settings** (logo, contact, social), not for page content.
7. **Multi-site from day one** if a second language is likely. Retrofitting localization is painful.
8. **Validation in blueprints** (`required`, `max_length`, `validate`) plus server-side rules where needed.
9. **Computed values** for derived fields; do not duplicate data across entries.
10. **Export strategy**: content is Markdown/YAML, so Git and backups are your export.

Blueprint example:

```yaml
# resources/blueprints/collections/posts/post.yaml
tabs:
  main:
    display: Main
    sections:
      - fields:
          - handle: title
            field:
              type: text
              required: true
          - handle: slug
            field:
              type: slug
              required: true
          - handle: excerpt
            field:
              type: textarea
              character_limit: 300
          - handle: content
            field:
              type: bard
              sets:
                text:
                  display: Text
                image:
                  display: Image
                  fields:
                    - handle: image
                      field:
                        type: assets
                        max_files: 1
  sidebar:
    display: Sidebar
    sections:
      - fields:
          - handle: published_at
            field:
              type: date
              required: true
          - handle: categories
            field:
              type: terms
              taxonomy: categories
```

---

## Antlers and Blade

Antlers is Statamic's template language; Blade is also supported. Use one style per project unless there is a reason to mix.

```antlers
{{ collection:posts sort="published_at:desc" limit="12" paginate="true" as="posts" }}
  {{ if no_results }}
    <p>No posts yet.</p>
  {{ /if }}

  <div class="grid">
    {{ posts }}
      <article>
        <a href="{{ url }}">
          {{ if cover }}
            <img src="{{ cover:url }}" alt="{{ cover:alt }}" loading="lazy">
          {{ /if }}
          <h2>{{ title }}</h2>
          <p>{{ excerpt }}</p>
        </a>
      </article>
    {{ /posts }}
  </div>

  {{ pagination }}
{{ /collection:posts }}
```

Rules:

- `{{ }}` escapes HTML; `{!! !!}` is raw. Only use raw for content you have sanitized (Bard output is usually safe if configured).
- Use `{{ cache }}...{{ /cache }}` for expensive fragments; `{{ nocache }}` for user-specific fragments.
- Use `{{ protect }}` / permissions for private content; do not rely on hidden links.
- Keep queries out of partials that render in loops; fetch once, pass down.
- Prefer named routes and `url` over hardcoded paths.
- For RTL, set `dir="rtl"` and use logical CSS; test Antlers loops with Persian content.

---

## Security

### Control panel

- **Accounts**: one admin minimum; use roles/groups (Pro) and least privilege. Review super users.
- **2FA**: Statamic 6 includes two-factor code; confirm plan gating and enforce it for all CP users. Enterprise adds SSO/audit controls.
- **Password policy**: strong minimum length, breach checks if available, rate-limited login.
- **CP URL**: change from `/cp` if it reduces noise, but do not treat obscurity as security. Put the CP behind VPN/IP allowlist for sensitive sites.
- **Sessions**: secure cookies, `SESSION_SECURE_COOKIE=true`, SameSite, Redis/database driver; expire idle sessions.
- **CSRF**: built-in for CP and forms; do not disable it.
- **Audit**: Enterprise audit logging, or ship Laravel auth/activity events to a SIEM.

### Application

```ini
APP_ENV=production
APP_DEBUG=false
APP_KEY=base64:...
APP_URL=https://example.com
STATAMIC_API_ENABLED=false
```

- **Addons are PHP code** with full access. Vet the vendor, last release, open issues, and permissions. Remove unused addons.
- **Antlers XSS**: audit `{!! !!}`, `|raw`, and any HTML field. Sanitize user-submitted rich text server-side.
- **File uploads**: validate MIME/extension/size in asset containers; block `.php`, `.phtml`, `.phar`, `.svg` with scripts; serve from S3/R2 or a non-executable directory.
- **Private assets**: use signed URLs or a protected asset container; do not rely on unguessable paths.
- **API**: REST/GraphQL are Pro features. Enable only required resources, scope tokens, rate-limit, and never expose drafts/private entries.
- **Static caching**: do not cache authenticated/protected output. Use `nocache` for user-specific fragments and exclude forms with server-side validation.
- **Git automation**: use a deploy key with minimal scope; never store a personal token in the CP.
- **SSRF**: any import-from-URL or remote image feature needs an allowlist and private-IP blocking.
- **Secrets**: `.env` outside Git; rotate `APP_KEY` only with a plan (it breaks encrypted data/sessions).

### Security headers

Set at the web server/CDN: CSP, HSTS, `X-Content-Type-Options`, `Referrer-Policy`, `Permissions-Policy`, `X-Frame-Options`/`frame-ancestors`.

---

## Performance

### The Stache

The Stache indexes content files into Laravel's cache. It is ephemeral and rebuildable.

- Warm after deploy: `php please stache:warm`.
- Clear after content/config changes if the CP shows stale data: `php please stache:clear`.
- Use Redis for the application cache in production; file cache is fine for small sites.
- Watch file watchers and network filesystems; the Stache scans modification times.

### Static caching

Statamic can serve full static pages via the web server/reverse proxy.

- Enable per environment; use the file driver for simple servers, application driver for multi-server.
- Invalidate on publish: `php please static:clear` or the CP action.
- **Do not** statically cache protected pages, forms with validation, or user-specific content unless you fully understand the `nocache` boundaries.
- Warm the cache after deploy and after large content imports.
- Configure rewrite rules for Apache/Nginx/IIS as documented.

### Other layers

- Application cache (Redis) for settings, nav, and expensive queries.
- Image manipulation via Glide; generate responsive sizes; serve WebP/AVIF; CDN.
- Search: built-in driver for small sites; Algolia/Meilisearch/TNTSearch/Elasticsearch for large catalogs.
- Eloquent driver: for very large datasets or when SQL reporting is needed. It is an optional package; confirm v6 compatibility and migration path before committing.
- Queue: email, imports, image processing, search indexing.
- Front-end: Vite, hashed assets, Brotli/gzip, lazy loading, critical CSS.

Measure TTFB, Stache warm time, static hit ratio, and slow queries.

---

## Multisite, localization, RTL

- Configure sites in `config/statamic/sites.php` with handle, name, URL, locale, and direction.
- Pro required for multi-site.
- Each site can have its own domain/subdomain/subdirectory and content tree.
- Localize entries with translations; use the `site` parameter in queries.
- Language switcher: loop sites and preserve the current entry's localized URL.
- Persian/RTL: `direction: rtl` per site, `lang="fa"`, Vazirmatn, Shamsi dates, Persian digits, normalized search (ی/ک).
- Translate CP strings via `lang/fa.json`; check completeness before promising a Persian admin.
- Test hreflang/canonical for each site; avoid duplicate content.

---

## Addons

```bash
php please make:addon acme/blog
```

An addon is a Laravel package with a service provider. It can register:

- Tags (`{{ my_tag }}`)
- Modifiers (`{{ value | my_modifier }}`)
- Fieldtypes
- Widgets (dashboard)
- CP routes/nav
- Permissions
- Commands/migrations

Rules:

- Namespace under `Acme\Blog`.
- Register permissions and check them in CP routes.
- Add `composer.json` with `extra.statamic` metadata.
- Version with SemVer; write a changelog; test against the current Statamic minor.
- Never assume the latest Statamic APIs; pin compatibility in `composer.json`.
- For marketplace addons: docs, screenshots, demo, license, support terms.

---

## Deployment and operations

### Standard deploy

```bash
composer install --no-dev --optimize-autoloader
php artisan migrate --force
php please stache:warm
php please static:clear
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

- Content and config live in Git; deploy them with the code or via a content sync process.
- If the filesystem is read-only in production, ensure the Stache/cache paths are writable or use Redis.
- Multi-server: share the cache (Redis) and invalidate static caches on all nodes.
- Queue worker + scheduler for imports, emails, and search indexing.
- Backups: `content/`, `resources/`, `config/`, `users/`, `public/assets`, `.env`.
- Health checks: home page, CP login, search, forms, static cache.
- Rollback: previous release + content snapshot; static cache clear.

### Upgrade procedure

1. Read the Statamic changelog and addon compatibility.
2. Back up content and database (if Eloquent driver).
3. Update in staging: `composer update statamic/cms --with-dependencies`.
4. Run `php please migrate`, `stache:clear`, `stache:warm`.
5. Smoke-test CP, front-end, forms, API, static cache.
6. Deploy lockfile + content; clear caches.

---

## Licensing and productization

- **Core**: free, one admin, one content form. Good for a solo blog; not for client teams.
- **Pro**: around $349/site, $99/year renewals. Adds multi-user, revisions, REST/GraphQL, multi-site, permissions, Git automation.
- **Enterprise**: SSO, audit logging, premium support, custom terms.
- **Starter kits/addons**: a real market; buyers are Laravel developers/agencies. Price for support and updates.
- **Client handoff**: transfer the license, document renewal, and explain that updates stop if the license lapses.
- **Iran**: USD renewal can be a friction point; confirm payment before choosing Pro for a client. MIT alternatives (Winter, Payload, Wagtail) avoid this but have different trade-offs.

---

## Common pitfalls

1. Using Core for a multi-user client site (one admin/one form limit).
2. Forgetting `stache:warm` after deploy → slow first requests and stale content.
3. Static caching a protected page or a form with validation → data leak or broken form.
4. `{!! !!}` on user/editor content → stored XSS.
5. Unvetted addon with full PHP access; abandoned addon.
6. API enabled globally with all resources and a long-lived token.
7. Git automation with a personal token and broad repo scope.
8. Flat-file Git conflicts when multiple editors publish simultaneously.
9. Assuming multi-site is multi-tenant; it is not isolated per client.
10. Eloquent driver enabled without a migration/rollback plan.
11. No search index strategy at scale.
12. License lapse → no security updates.

---

## Definition of done

- [ ] Pro license active; renewal date recorded.
- [ ] Collections/blueprints/fieldsets documented; validation in schema.
- [ ] Roles/permissions configured; CP behind 2FA/SSO/VPN.
- [ ] `APP_DEBUG=false`, `APP_KEY` backed up, HTTPS, secure cookies.
- [ ] Static caching tested with protected pages, forms, and logged-in users.
- [ ] Stache warm in deploy; Redis cache in production.
- [ ] Addons reviewed and minimized; API resources scoped.
- [ ] Persian/RTL verified; dates/numbers/search normalized.
- [ ] Backups include content + config + users + assets; restore tested.
- [ ] Queue/scheduler running; search index updated.
- [ ] Handoff docs and license transfer complete.

## References

- Statamic 6 docs: collections, blueprints, Antlers, Stache, static caching, permissions, multi-site, REST/GraphQL, addons, deployment.
- Statamic pricing (2026-12-11): Core free; Pro ~$349/site + $99/year; Enterprise SSO/audit.
- Laravel 12/13 docs: cache, queues, sessions, validation, security.
- OWASP Top 10 / ASVS; Antlers escaping; file upload cheat sheet.
