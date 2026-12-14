---
name: october-cms-engineering
description: "Build, secure, deploy, and sell sites and products on October CMS (Laravel + Twig). Use when asked to build an October CMS site, plugin, theme, component, Tailor blueprint, backend controller, multisite setup, or to review one for security, performance, licensing, PHP/Laravel fit, Persian/RTL, or marketplace packaging. Also use when comparing October CMS with Statamic, Craft, Winter CMS, or WordPress. Persian triggers: «اکتبر سی‌ام‌اس»، «سایت با October»، «پلاگین اکتبر»، «قالب اکتبر»، «تیلور»، «مولتی‌سایت اکتبر»، «امنیت اکتبر»."
---

# October CMS Engineering

October CMS is a Laravel-based CMS with a Twig theme layer, a plugin marketplace, Tailor blueprints for content types, and a backend UI built from list/form controllers. It is the best fit for a PHP/Laravel team that wants a conventional CMS without WordPress, and for client projects where shared/VPS PHP hosting is the norm.

**Current baseline (verify before starting):** October 4.4.x (4.4.15 at 2026-12-01), PHP 8.2+, Laravel 12. October 5.x documentation exists; treat it as a migration target, not the default, until the stable release is confirmed.

## When to use this skill

- Building a site, theme, or plugin on October CMS.
- Modeling content with Tailor instead of a custom plugin.
- Adding a backend module: list, form, relation, widget, settings page, permission.
- Multisite, localization, or Persian/RTL setup.
- Auditing an October install for security, performance, or license risk.
- Packaging an October plugin/theme for the Marketplace or a client handoff.
- Choosing between October, Winter CMS, Statamic, and Craft.

## Non-negotiables

1. **Do not modify core or vendor code.** Extend with plugins, themes, components, and Tailor.
2. **Pin October + plugin versions** in `composer.json`; commit `composer.lock`.
3. **Every backend route has a permission.** Use roles and `$requiredPermissions`; do not rely on "logged in" alone.
4. **Production is `APP_ENV=production`, `APP_DEBUG=false`, HTTPS, and a real `APP_KEY`.**
5. **Keep the license active.** October updates and security patches come through the licensed Gateway; an expired license means no patches.
6. **2FA is not built into the core.** Add a maintained 2FA plugin, or put the backend behind SSO/VPN/IP allowlist.
7. **Uploads are validated and non-executable.** No PHP in upload directories; prefer object storage.
8. **Queue + scheduler are running.** Email, thumbnails, imports, and webhooks must not block requests.
9. **Backups are tested.** Database + uploads + config, restore on a staging copy.
10. **No nulled plugins or pirated licenses.** It is a security and legal risk.

---

## Core concepts

| Concept | What it is | Where it lives |
|---|---|---|
| Plugin | Reusable feature package: models, controllers, components, permissions, migrations | `plugins/vendor/plugin/` |
| Theme | Twig templates, layouts, partials, pages, assets | `themes/name/` |
| Component | Reusable Twig/PHP widget attached to a page or partial | `components/` in a plugin |
| Tailor blueprint | YAML-defined content type + auto-generated backend UI | `app/blueprints/`, theme/plugin `blueprints/` |
| Backend controller | List/form UI for a model | `controllers/` in a plugin |
| Model | Eloquent model with October traits (Validation, Multisite, Translatable, SoftDelete) | `models/` |
| Migration | Versioned schema change | `updates/` in a plugin |
| Setting | Backend settings page | `models/Settings.php` + `models/settings/fields.yaml` |
| Permission | Dot-notation capability assigned to roles/users | `Plugin.php::registerPermissions()` |

### Plugin skeleton

```
plugins/acme/blog/
├── Plugin.php
├── components/
│   └── PostList.php
├── controllers/
│   └── Posts.php
├── models/
│   └── Post.php
├── updates/
│   ├── version.yaml
│   └── create_posts_table.php
├── views/
└── lang/
    ├── en/lang.php
    └── fa/lang.php
```

Create it:

```bash
php artisan create:plugin Acme.Blog
php artisan create:model Acme.Blog Post
php artisan create:controller Acme.Blog Posts
php artisan create:component Acme.Blog PostList
```

### Plugin registration

```php
namespace Acme\Blog;

class Plugin extends \System\Classes\PluginBase
{
    public function pluginDetails()
    {
        return [
            'name' => 'Blog',
            'description' => 'Posts, categories, and a front-end list.',
            'author' => 'Acme',
            'icon' => 'icon-pencil',
        ];
    }

    public function registerPermissions()
    {
        return [
            'acme.blog.manage_posts' => [
                'label' => 'Manage blog posts',
                'tab' => 'Blog',
            ],
            'acme.blog.manage_categories' => [
                'label' => 'Manage blog categories',
                'tab' => 'Blog',
            ],
        ];
    }

    public function registerComponents()
    {
        return [
            \Acme\Blog\Components\PostList::class => 'postList',
        ];
    }
}
```

---

## Build workflow

1. **Spec + content model** — list content types, fields, relationships, roles, and workflows. Decide Tailor vs plugin before writing code.
2. **Install** — `composer create-project october/october mysite` or the client's existing project. Set `.env`, `APP_URL`, database, Redis, mail.
3. **Plugin or Tailor** — reusable logic → plugin; site-specific content types → Tailor blueprints. Most sites need both.
4. **Theme** — create a child theme if customizing a marketplace theme; keep layouts/partials small; use components for data.
5. **Backend UI** — list/form controllers, relations, filters, exports, permissions, settings.
6. **Front-end** — Twig pages, components, partials, caching; no queries in templates.
7. **Security pass** — permissions, uploads, debug off, trusted hosts, Safe Mode, 2FA.
8. **Performance pass** — cache, eager loading, images, CDN, queue.
9. **Deploy** — migrations, mirror, optimize, queue restart, scheduler.
10. **Handoff** — license, roles, update procedure, backups, docs.

### Tailor vs plugin

| Use Tailor when | Use a plugin when |
|---|---|
| Content types are site-specific | Feature is reusable across sites |
| Editors need a backend UI fast | You need custom PHP logic, APIs, or integrations |
| Blueprint changes are content changes | You need migrations, tests, and versioning |
| Simple entry/single/structure/stream | Complex relations, workflows, or permissions |

Tailor blueprint example:

```yaml
handle: blog
type: stream
name: Blog
navigation:
    label: Blog
    icon: icon-pencil
    order: 100
fields:
    title:
        label: Title
        type: text
        required: true
    slug:
        label: Slug
        type: text
        preset:
            field: title
            type: slug
    excerpt:
        label: Excerpt
        type: textarea
        size: small
    content:
        label: Content
        type: richeditor
    cover:
        label: Cover image
        type: mediafinder
        mode: image
        maxItems: 1
    published_at:
        label: Published at
        type: datepicker
        mode: date
```

Tailor types: `entry` (single record), `single` (one record, e.g. settings), `structure` (tree), `stream` (list with drafts/published). Use `multisite` and `permissions` keys when needed.

---

## Backend UI

### List controller

```php
class Posts extends \Backend\Classes\Controller
{
    public $implement = [
        \Backend\Behaviors\ListController::class,
        \Backend\Behaviors\FormController::class,
        \Backend\Behaviors\RelationController::class,
    ];

    public $listConfig = 'config_list.yaml';
    public $formConfig = 'config_form.yaml';
    public $relationConfig = 'config_relation.yaml';

    public $requiredPermissions = ['acme.blog.manage_posts'];
}
```

### Model with validation and relations

```php
namespace Acme\Blog\Models;

use Model;

class Post extends Model
{
    use \October\Rain\Database\Traits\Validation;
    use \October\Rain\Database\Traits\SoftDelete;

    public $table = 'acme_blog_posts';

    public $rules = [
        'title' => 'required|max:255',
        'slug' => 'required|max:255|unique:acme_blog_posts,slug',
        'content' => 'required',
    ];

    public $belongsTo = [
        'author' => [\Backend\Models\User::class, 'key' => 'author_id'],
    ];

    public $attachOne = [
        'cover' => \System\Models\File::class,
    ];

    public $hasMany = [
        'comments' => [\Acme\Blog\Models\Comment::class],
    ];

    public function scopePublished($query)
    {
        return $query->where('published_at', '<=', now());
    }
}
```

### Permission checks in PHP

```php
if (!BackendAuth::userHasAccess('acme.blog.manage_posts')) {
    throw new \Backend\Classes\BackendException('Not authorized');
}
```

- Roles bundle permissions; users can also have per-user allow/deny.
- Super users bypass checks; keep the super-user list short.
- Use `userHasAccess` (respects super user) unless you need strict per-user checks.

---

## Security

### Production configuration

```ini
APP_ENV=production
APP_DEBUG=false
APP_URL=https://example.com
APP_KEY=base64:...
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_DATABASE=october
DB_USERNAME=october
DB_PASSWORD=...
CACHE_STORE=redis
SESSION_DRIVER=redis
QUEUE_CONNECTION=redis
```

- `APP_KEY` must be set and backed up; changing it invalidates encrypted data and sessions.
- Serve only the `public/` directory; run `php artisan october:mirror` if the host expects a public folder.
- Disable directory listing; block `.env`, `.git`, `composer.*`, `storage/`, and backups at the web server.
- Configure trusted hosts/proxies when behind a proxy/CDN; otherwise IPs and HTTPS detection break.

### Backend hardening

- **2FA**: no first-class core feature. Install a maintained two-factor plugin from the Marketplace, or put `/backend` behind Cloudflare Access/VPN/IP allowlist. Test recovery codes.
- **Rate limiting**: October throttles backend sign-in; add proxy-level limits for login and password reset.
- **Permissions**: define granular permissions per plugin; assign roles, not individual users; review super users quarterly.
- **Safe Mode**: enable it when installing untrusted themes/plugins; it restricts PHP in templates. Test the site because some plugins rely on disabled behavior.
- **Sessions**: Redis/database driver, `SESSION_SECURE_COOKIE=true`, `SESSION_SAME_SITE=lax` (or `strict` if compatible).
- **CSRF**: use `{{ form_open() }}` / `{{ form_token() }}`; never hand-roll POST forms without a token.
- **XSS**: Twig auto-escapes. Audit every `|raw`, `{{ html }}`, and rich-text render. Sanitize editor HTML server-side.
- **Uploads**: validate with `file` rules (`mimes:jpg,jpeg,png,webp,pdf`, `max:10240`); store via `System\Models\File` or S3; never allow `.php`, `.phtml`, `.phar`; disable execution in the upload directory.
- **SSRF**: any "import from URL", image fetch, or webhook feature needs an allowlist and private-IP blocking.
- **Secrets**: `.env` outside Git, `APP_KEY`/license/API keys not in the database, rotate on staff change.
- **Logging**: ship backend activity and failed logins off-box; alert on repeated failures and permission changes.

### Front-end hardening

- Validate and sanitize all user input; use October's `Validation` trait and Form Requests where applicable.
- Do not expose unpublished/private records: scope queries by status, publish date, and site.
- Use signed URLs for private files; do not rely on obscure filenames.
- Set security headers at the web server/CDN: CSP, HSTS, `X-Content-Type-Options`, `Referrer-Policy`, `Permissions-Policy`.
- Keep the CMS and plugins updated; subscribe to October security advisories and plugin changelogs.

---

## Performance

- **Cache**: Redis for cache/session/queue; enable OPcache; use `{% cache %}` for expensive fragments; cache settings and navigation.
- **Queries**: eager-load with `with()`; paginate lists; avoid queries in Twig loops; add indexes for filters/sorts.
- **Images**: use October's image resizer/thumbnails; generate responsive sizes; serve WebP/AVIF; CDN.
- **Assets**: combine/minify via October's asset combiner or Vite; long-lived hashed filenames; Brotli/gzip.
- **Backend**: `php artisan october:optimize`, `composer dump-autoload --optimize`, cache config/routes where supported.
- **Queue**: move email, thumbnails, imports, exports, and webhooks to jobs; monitor queue depth.
- **Database**: MySQL 8/MariaDB 10.6+, proper charset (`utf8mb4`), connection pooling where available.

Measure before optimizing: TTFB, Lighthouse, slow query log, queue wait time.

---

## Multisite, localization, RTL

October has five localization approaches; choose deliberately:

| Approach | Use when |
|---|---|
| Locale strings (`lang/fa.json`) | UI labels, validation messages, plugin text |
| Multisite trait | Entire record differs per site (separate content per locale) |
| Translatable trait | Same record, translated attributes (product name/description) |
| MultisiteGroup trait | Multi-tenancy: records scoped to a site group/tenant |
| MultisiteGroup + Translatable | Multi-tenant sites with translated attributes |

```php
use \October\Rain\Database\Traits\Multisite;

protected $propagatable = ['category_id'];
```

- Multisite uses `site_id` / `site_root_id`; plan the data migration before enabling it on existing content.
- Site groups are not a replacement for hard multi-tenancy; validate isolation with tests.
- Persian/RTL: set `<html lang="fa" dir="rtl">`, use logical CSS, self-host Vazirmatn, Shamsi dates, Persian digit formatting, and normalize ی/ک before search.
- Translate the theme and plugin strings; do not hardcode Persian in PHP.
- Email/SMS templates need RTL layout and a plain-text fallback.

---

## Deployment and operations

### Standard deploy

```bash
composer install --no-dev --optimize-autoloader
php artisan october:migrate
php artisan october:mirror
php artisan october:optimize
php artisan cache:clear
php artisan queue:restart
```

- `auth.json` (license) is required for Composer installs from the October Gateway; recreate with `php artisan project:set <key>`.
- Use a zero-downtime symlink release: shared `.env`, `storage/`, uploads, and `auth.json`.
- Scheduler: `* * * * * cd /path && php artisan schedule:run >> /dev/null 2>&1`.
- Queue: Supervisor/systemd with `php artisan queue:work --tries=3 --timeout=120`; restart on deploy.
- Backups: database + `storage/app/uploads` + `.env` + `auth.json`; test restore.
- Health checks: `/`, `/backend` (auth), database, Redis, queue, disk.
- Logs: `storage/logs`, PHP-FPM, web server, queue; ship to a central store.

### Upgrade procedure

1. Read the October changelog and plugin changelogs.
2. Back up DB + files.
3. Update in staging: `composer update october/... --with-dependencies`, `php artisan october:migrate`.
4. Run the test suite (`php artisan plugin:test acme.blog`), smoke-test backend and front-end.
5. Deploy the lockfile and migrations; restart queue; clear caches.
6. Keep the previous release for rollback.

---

## Marketplace and productization

- **License**: one free site, then $39/site/year for updates; unlimited agency plan around $312/year. The license is per project and updates stop when it expires.
- **Plugins/themes**: use a stable author namespace; follow Marketplace quality guidelines; include screenshots, docs, changelog, and a demo; price for support, not just code.
- **Client handoff**: transfer the project license, document renewal, and give the client a copy of the installation files (the Gateway requires an active license to re-download).
- **What sells**: niche plugins (booking, CRM, invoice, SMS, payment), industry themes, and Tailor-based starter kits. Generic blogs are crowded.
- **Do not** bundle pirated plugins or bypass the license; it breaks updates and creates legal/security risk.

---

## Common pitfalls

1. Editing core/plugin files, then losing changes on update.
2. Leaving `APP_DEBUG=true` in production (stack traces, secrets, paths).
3. No 2FA on `/backend`, exposed to the public internet.
4. Expired license → no security patches; nobody notices.
5. Unmaintained plugin as a critical dependency (check last commit, issues, author).
6. Queue not running: slow pages, missing emails, stuck image processing.
7. Tailor used for logic that needs migrations/tests, or a plugin built for one field.
8. Multisite enabled after content exists without a migration plan.
9. `|raw` on user/editor HTML → stored XSS.
10. Uploads served from a PHP-executable directory.
11. No trusted proxy/host config behind Cloudflare → wrong IPs, redirect loops.
12. Cache not cleared after deploy → stale settings/navigation.
13. October 5 migration planned without checking plugin compatibility.

---

## Definition of done

- [ ] Content model documented; Tailor vs plugin decision recorded.
- [ ] Permissions/roles mapped; every backend controller has `$requiredPermissions`.
- [ ] 2FA or SSO/VPN in front of `/backend`; super users reviewed.
- [ ] `APP_ENV=production`, `APP_DEBUG=false`, `APP_KEY` backed up, HTTPS enforced.
- [ ] Uploads validated, non-executable, backed up.
- [ ] Redis cache/session/queue; queue worker and scheduler supervised.
- [ ] `october:mirror` + `october:optimize` in deploy; OPcache enabled.
- [ ] Persian/RTL verified with real content; dates/numbers correct.
- [ ] Staging + rollback tested; DB/files backup restore tested.
- [ ] License renewal date and patch owner recorded.
- [ ] Handoff docs: roles, publish flow, updates, backups, emergency contacts.

## References

- October CMS docs 4.x: plugins, Tailor, backend controllers, permissions, multisite, deployment, web server config, queue, scheduler.
- October CMS 5.x docs (upcoming; check release status before migrating).
- October CMS pricing/EULA (2026-12-11): one free license, $39/site/year updates, unlimited plan.
- Laravel 12/13 docs: Eloquent, validation, queues, cache, security.
- OWASP Top 10 / ASVS; Twig escaping; file upload cheat sheet.
