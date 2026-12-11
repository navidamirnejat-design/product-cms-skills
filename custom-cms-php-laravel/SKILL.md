---
name: Custom CMS — PHP / Laravel
description: "Build, audit, and ship bespoke CMS/content applications in PHP with Laravel and Filament. Use when asked to build a custom CMS, admin panel, internal tool, content app, client portal, or a Laravel/Filament back office; to choose between Laravel, October CMS, Statamic, Craft, and WordPress; or to review a custom CMS for security, multi-tenancy, performance, deployment, or marketplace packaging. Persian triggers: «سی‌ام‌اس اختصاصی»، «پنل ادمین لاراول»، «سیستم مدیریت محتوا با لاراول»، «فیلمنت»، «پنل مدیریت اختصاصی»، «امنیت پنل ادمین»."
---

# Custom CMS — PHP / Laravel

A custom CMS is a product decision, not a technical flex. You build one when the content model, editorial workflow, or integrations **are** the product — a clinic portal with appointments and insurance rules, a publisher with a five-stage review chain, a multi-tenant SaaS back office. If the requirement is "pages, posts, media, menu, SEO", a mature CMS does it better for a fraction of the lifetime cost.

**The security rule that governs this whole skill:** a custom CMS is only safer than a mature CMS while its attack surface stays small and its dependencies stay patched. Add a rich-text editor, public uploads, a plugin API, and five integrations and you have rebuilt WordPress with fewer eyes on it. Custom wins on fit and tenancy; it loses on security-hours-per-year unless you budget them.

## When to use

- The content model is unusual: products + content + bookings, courses + cohorts, properties + documents, patient records + articles.
- The editorial workflow is the value: drafts, review, legal approval, scheduled publish, per-locale sign-off, audit trail.
- Multi-tenancy, SSO, or a client portal is required and must be enforced at the query layer.
- You need deep integration with an internal ERP/CRM, Iranian payments/SMS, or a proprietary data source.
- You are productizing a vertical back office (clinic, school, publisher, real-estate agency) for multiple clients.
- You must own the data model and the upgrade path; no plugin marketplace dependency.

### When not to build custom

| Requirement | Choose instead | Why |
|---|---|---|
| Marketing site, blog, 10–30 pages | WordPress or Statamic | Cheaper, familiar editor, huge plugin/theme pool |
| Content team already knows WordPress | WordPress + ACF/CPT or a block theme | Retraining cost exceeds the custom benefit |
| Laravel team wants a CMS base, Twig templates | October CMS | Laravel underneath, CMS, plugins, Tailor blueprints |
| Git-based content, no database for content | Statamic | Flat-file, versioned content, Laravel ecosystem |
| Editorial agency, complex relations, multi-site, commerce | Craft CMS | Mature authoring UX, Craft Commerce, paid but supported |
| Simple CRUD admin over 5 tables | Laravel + Filament, no "CMS" layer | Don't build publishing workflow you don't need |
| You cannot staff security updates for 3 years | WordPress/Statamic/Craft | Maintenance is the real cost of custom |

Decision rule: **build custom when at least two of these are true** — the workflow is a differentiator, the data model breaks a generic CMS, tenancy/SSO is mandatory, and you will own the product for 24+ months.

## Non-negotiables

1. **Threat model before schema.** Classify data (public, internal, PII, financial), list actors, and write the tenancy boundary down.
2. **Authorization at two layers:** policy/gate for intent, scoped query for data. A policy without a scoped query still leaks via IDOR.
3. **Tenancy fails closed.** No tenant context means no rows, not all rows. Queue jobs and console commands set context explicitly.
4. **Rich text is untrusted HTML.** Sanitize on write with an allowlist; escape on render. The editor account is phishable.
5. **Uploads never execute.** Private disk, random names, MIME sniff + re-encode images, serve with `Content-Disposition` or signed URLs.
6. **Production is boring:** `APP_DEBUG=false`, secrets only in env, HTTPS, secure cookies, 2FA on every admin, rate limits on auth.
7. **Revisions and audit logs are features**, not nice-to-haves. Content and permission changes must be reconstructable.
8. **Migrations are forward-only and reviewed.** No editing old migrations after deploy; no `migrate:fresh` outside local.
9. **Backups are tested.** An untested backup is a hope. Restore drill quarterly, documented RTO/RPO.
10. **Dependencies are patched monthly.** `composer audit` in CI, Filament/Laravel minor upgrades on a schedule, not "when it breaks".
11. **Measure before scaling.** p95 admin page < 500 ms, cached front-end TTFB < 200 ms, queue wait < 60 s.

## Stack and version baseline

| Layer | Baseline (Dec 2026) | Notes |
|---|---|---|
| Language | PHP 8.3 | Laravel 13 baseline; 8.2 only for legacy Laravel 12 apps |
| Framework | Laravel 13.x | Pin `^13.0`; read upgrade guides before minors |
| Admin | Filament 5.x | Panels, resources, relation managers, tenancy, actions |
| Database | MySQL 8.0.36+ or MariaDB 10.11+ | `utf8mb4`, JSON, CTEs, generated columns |
| Cache/queue | Redis 7.x | Horizon for queues; database queue only for tiny installs |
| Auth | Fortify (2FA, passkeys) + Sanctum (API) | Session auth for admin; tokens for machine clients |
| Permissions | `spatie/laravel-permission` + policies | Shield optional for Filament permission UI |
| Media | `intervention/image` v3, private disk/S3 | Re-encode, variants, no SVG uploads |
| Backup | `spatie/laravel-backup` | DB + media to offsite disk |
| Web | Nginx + PHP-FPM 8.3 | Octane only when a profile proves the need |
| Build | Node 22 LTS | Assets compiled at build time; never build on the server |
| Observability | Sentry + structured logs | Redact PII, tokens, cookies |

Commands:

```bash
composer create-project laravel/laravel:^13.0 cms
composer require filament/filament:"^5.0" -W
php artisan filament:install --panels
php artisan make:filament-user
php artisan about
```

Commit `composer.lock`. No `*` constraints. Run `composer audit` and `php artisan test --parallel` in CI, plus Pint and PHPStan (level 6+).

## Architecture and folder structure

Modular monolith by domain, not by file type. One deployable, clear boundaries, no microservices.

```
app/
├── Domain/
│   ├── Content/          # pages, posts, blocks, revisions, publishing
│   ├── Media/            # uploads, variants, storage
│   ├── Taxonomy/         # categories, tags, menus
│   ├── Identity/         # users, roles, invitations, 2FA
│   ├── Tenancy/          # tenants, context, scoping
│   ├── Integrations/     # payment, SMS, webhooks, imports
│   └── Audit/            # append-only events
├── Filament/
│   ├── Resources/
│   ├── Pages/
│   └── Widgets/
├── Http/
│   ├── Controllers/
│   ├── Middleware/
│   ├── Requests/
│   └── Resources/
├── Models/               # Eloquent models, thin
├── Policies/
├── Providers/
└── Support/              # value objects, helpers, casts
database/migrations/      # one concern per migration
resources/
├── views/                # Blade: front-end + mail
├── css/                  # Tailwind, RTL logical properties
└── js/
lang/fa/                  # UI + validation translations
routes/web.php
routes/api.php
routes/console.php
tests/Feature/            # including Tenancy/ leak tests
tests/Unit/
```

Rules: controllers thin; validation in Form Requests; business logic in Actions; queries in models/scopes or dedicated query objects; no queries in Blade; side effects in events/jobs; API responses through Resources.

Build order: tenancy + auth → content schema + revisions → Filament resources → public front-end → integrations → audit/reporting → hardening/load test.

## Content modeling

Model the **workflow and relationships**, not the page. A page is a rendering of a content record.

- **Core records:** `pages`, `posts` (or `articles`), `blocks`, `media`, `taxonomies`, `taxonomyables`, `menus`, `redirects`, `settings`, `revisions`, `audit_events`.
- **Structured fields stay in columns** (title, slug, status, published_at, author_id, tenant_id). Flexible page-builder content goes in a `blocks` JSON column validated against a block registry — not "everything JSON".
- **Block registry:** each block type has a PHP class with `rules()`, `view()`, and a Filament form schema. Unknown block types fail validation; never render raw JSON keys.
- **Revisions:** snapshot title/blocks/metadata, editor, status, and diff summary on every publish and every N edits. Keep 50–100 per record, prune older.
- **Publishing:** `status` enum (draft, in_review, approved, published, archived), `published_at`, `unpublished_at`, `locked_by`, `lock_expires_at`. Scheduled publish via a minute scheduler, not client-side timers.
- **Slugs:** unique per `(tenant_id, locale, slug)`. On change, write a 301 `redirects` row; never break inbound links silently.
- **Taxonomy:** many-to-many with tenant-scoped pivot; enforce same-tenant relations in validation, not only in the UI.
- **Translations:** separate `*_translations` table when per-locale workflow matters; JSON columns for small sites. Do not mix both.
- **Soft delete + trash** for content; hard delete only via a privileged, audited action.

```php
Schema::create('posts', function (Blueprint $table) {
    $table->id();
    $table->foreignId('tenant_id')->constrained()->cascadeOnDelete();
    $table->foreignId('author_id')->constrained('users');
    $table->string('slug', 180);
    $table->string('status', 20)->default('draft');
    $table->timestamp('published_at')->nullable();
    $table->json('blocks')->nullable();
    $table->timestamps();
    $table->softDeletes();
    $table->unique(['tenant_id', 'slug']);
    $table->index(['tenant_id', 'status', 'published_at']);
});
```

## Auth and authorization

- **Admin:** session auth via Fortify. Enforce 2FA (TOTP + recovery codes) for every admin; passkeys where the team accepts WebAuthn. No "remember me" on shared machines.
- **API:** Sanctum tokens with abilities and expiry; never put long-lived JWTs in `localStorage`.
- **Roles:** a small fixed set (super-admin, tenant-admin, editor, author, reviewer). Permissions are granular (`posts.publish`, `users.manage`, `settings.edit`); roles are bundles.
- **Policies:** one per aggregate; `before()` only for super-admin; every state-changing route calls `authorize()` or a Filament policy.
- **Filament access:** implement `FilamentUser::canAccessPanel()` and check active status + role + 2FA. A logged-in user is not automatically an admin.
- **IDOR:** bind through the tenant scope: `Post::whereBelongsTo($tenant)->findOrFail($id)`. `Post::findOrFail($id)` is a bug in a multi-tenant app.
- **Mass assignment:** explicit `$fillable`; create from `$request->validated()` with an explicit map; never `$guarded = []`, never `Model::create($request->all())`.

```php
final class PostPolicy
{
    public function create(User $user): bool
    {
        return $user->can('posts.create');
    }

    public function view(User $user, Post $post): bool
    {
        return $user->tenant_id === $post->tenant_id
            && ($user->can('posts.view.any') || $post->author_id === $user->id);
    }

    public function update(User $user, Post $post): bool
    {
        return $user->tenant_id === $post->tenant_id
            && ! $post->isLockedByAnother($user)
            && ($user->can('posts.update.any')
                || ($user->can('posts.update.own') && $post->author_id === $user->id));
    }

    public function publish(User $user, Post $post): bool
    {
        return $this->update($user, $post) && $user->can('posts.publish');
    }
}
```

```php
final class StorePostRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()->can('create', Post::class);
    }

    public function rules(): array
    {
        return [
            'title' => ['required', 'string', 'max:180'],
            'slug' => ['required', 'alpha_dash', 'max:180',
                Rule::unique('posts')->where('tenant_id', $this->user()->tenant_id)],
            'body' => ['required', 'string', 'max:200000'],
            'status' => ['required', Rule::enum(PostStatus::class)],
            'published_at' => ['nullable', 'date', 'after:now'],
            'taxonomy_ids' => ['array', 'max:20'],
            'taxonomy_ids.*' => ['integer',
                Rule::exists('taxonomies', 'id')->where('tenant_id', $this->user()->tenant_id)],
        ];
    }
}
```

### Tenancy scope (fail closed)

```php
trait BelongsToTenant
{
    protected static function bootBelongsToTenant(): void
    {
        static::addGlobalScope('tenant', function (Builder $query) {
            $tenant = app(TenantContext::class)->get();
            $tenant
                ? $query->where($query->getModel()->qualifyColumn('tenant_id'), $tenant->id)
                : $query->whereRaw('1 = 0'); // no context = no data
        });

        static::creating(function (Model $model) {
            $model->tenant_id ??= app(TenantContext::class)->id();
        });
    }
}
```

`TenantContext` is a scoped singleton set by middleware from the authenticated user/subdomain. **Never** trust a `tenant_id` request parameter. Queue jobs must carry `tenant_id`, set the context in `handle()`, and clear it in `finally`. Provide an explicit `withoutGlobalScope('tenant')` allowlist for console/system queries and test it. Single DB + `tenant_id` is the default; separate databases (`stancl/tenancy`) only for contractual isolation — migrations, queues, and cross-tenant reporting get harder.

## Security checklist (OWASP-mapped)

| OWASP | Risk in a CMS | Concrete control |
|---|---|---|
| A01 Broken access control | IDOR on post/media IDs; tenant leak; missing Filament policy | Scoped queries, policies on every resource, two-tenant tests asserting 404 |
| A02 Cryptographic failures | Secrets in repo, weak hashing, HTTP | Env secrets, bcrypt/argon2id, HTTPS + HSTS, encrypted backups |
| A03 Injection | XSS via rich text, SQL via filters, template injection | Blade escaping, HTMLPurifier allowlist, Eloquent bindings, no `DB::raw` with input |
| A04 Insecure design | Publish without review, unlimited exports, no lockout | Workflow states, quotas, approval gates, threat model |
| A05 Misconfiguration | `APP_DEBUG=true`, default admin path, directory listing | `APP_ENV=production`, debug off, headers, Nginx deny rules |
| A06 Vulnerable components | Unpatched Filament/Laravel/plugins | `composer audit` in CI, monthly updates, remove unused packages |
| A07 Auth failures | Credential stuffing, no 2FA, weak reset | Fortify + 2FA, rate limits, lockout, no user enumeration |
| A08 Integrity failures | Unsigned updates, tampered CI artifacts | Signed releases, checksums, protected branches, 2FA on GitHub |
| A09 Logging failures | No audit trail, logs with passwords/tokens | Append-only audit, redaction, alerts on privilege changes |
| A10 SSRF | "Import from URL", webhooks, oEmbed | Host allowlist, block private IPs, disable redirects, timeouts |

Specifics that bite Laravel CMS builds:

- **XSS in rich text:** Filament's editor output is HTML. Sanitize on write with a strict profile (`p,h2,h3,strong,em,a[href|rel],ul,ol,li,blockquote,img[src|alt],table`), force `rel="noopener noreferrer"` on links, and render with `{!! $sanitized !!}` only. Never `{!! $post->body !!}`.
- **Unsafe uploads:** validate size + MIME server-side, re-encode images (strips EXIF and polyglots), random UUID names, store on a private disk, serve through a controller or `X-Accel-Redirect`. No SVG (scriptable), no PHP/JHTML in upload paths. Use `ImageManager::gd()` where Imagick is unavailable; re-encoding either way removes metadata and polyglot payloads.

```php
final class StoreImage
{
    public function __invoke(UploadedFile $file, Tenant $tenant, User $user): Media
    {
        abort_unless(in_array($file->getMimeType(), ['image/jpeg', 'image/png', 'image/webp'], true), 422);
        abort_if($file->getSize() > 8 * 1024 * 1024, 422);

        $image = ImageManager::imagick()->read($file->getRealPath())->orient();
        $image->scaleDown(width: 2400);
        $path = sprintf('%d/%s/%s.webp', $tenant->id, now()->format('Y/m'), Str::uuid());
        Storage::disk('private')->put($path, (string) $image->toWebp(82));

        return Media::create([
            'tenant_id' => $tenant->id, 'uploaded_by' => $user->id,
            'disk' => 'private', 'path' => $path, 'mime' => 'image/webp',
            'width' => $image->width(), 'height' => $image->height(),
        ]);
    }
}
```

- **SSRF:** any "fetch URL" feature can hit `169.254.169.254` or internal services. Resolve DNS, reject private/link-local ranges, `allow_redirects => false`, 5 s timeout, allowlist known hosts.
- **CSRF:** keep `VerifyCsrfToken` on; exclude only signed webhook routes. Filament forms include tokens; custom axios needs `X-XSRF-TOKEN`.
- **Cookies/session:** `SESSION_SECURE_COOKIE=true`, `SESSION_SAME_SITE=lax`, `SESSION_ENCRYPT=true`, `http_only => true` in `config/session.php`, Redis/database driver, regenerate on login, `logoutOtherDevices` on password change.
- **CSP:** ship a real policy (`default-src 'self'`, `frame-ancestors 'none'`, allowlisted image/CDN hosts). Filament needs `style-src 'unsafe-inline'` until you adopt nonces; budget that work, don't skip CSP entirely.
- **Admin exposure:** 2FA + rate limit + optional IP allowlist at Nginx. A secret path is obscurity, not control.
- **Audit:** log auth events, role/permission changes, publish/unpublish, deletes, exports, impersonation, settings and integration secrets changes. Append-only table; no UI delete.
- **Tenant leaks:** cache keys include tenant, file paths include tenant, search indexes filter by tenant, exports and scheduled reports filter by tenant, jobs re-validate tenant on write.

```php
// AppServiceProvider::boot()
RateLimiter::for('admin-login', fn (Request $request) => [
    Limit::perMinute(5)->by(Str::lower($request->input('email')).'|'.$request->ip()),
    Limit::perMinute(20)->by($request->ip()),
]);

RateLimiter::for('api', fn (Request $request) => Limit::perMinute(60)->by($request->user()?->id ?: $request->ip()));
```

Apply `throttle:admin-login` to the login POST, `throttle:api` to API groups, and a tighter limit to password reset and OTP endpoints. Return `429` with `Retry-After`; log repeated failures.

## Performance

- Index every FK, `status`, `published_at`, `slug`; composite `(tenant_id, status, published_at)` for listings. Verify with `EXPLAIN`.
- Eager load relationships in Filament tables (`modifyQueryUsing(fn ($q) => $q->with(['author', 'media']))`). Enable `Model::preventLazyLoading(! app()->isProduction())`.
- Paginate 25–50; cursor pagination for exports and large APIs. No `all()` on content tables.
- Cache settings, menus, taxonomy trees, and rendered fragments; invalidate via model observers on save/publish. Include tenant + locale in every key.
- Redis for cache and queues; Horizon with `high,default,media,exports` queues. Image variants, imports, exports, and mail are jobs.
- Serve WebP/AVIF variants with `srcset`; generate on upload in a queued job, not on first request.
- `php artisan optimize` (config + routes + views) on deploy; OPcache on; realpath cache sized.
- Octane only if profiling proves it; it exposes singleton state leaks. Run `php artisan octane:reload` on every deploy.
- Budget: 10–20 queries per admin page, < 300 ms DB time. Use Telescope locally/staging, never production.

## Persian/RTL and i18n

- **Admin RTL:** Filament panel `->defaultLocale('fa')` renders RTL for Persian; set `->font('Vazirmatn')` and self-host the woff2 (no Google Fonts dependency). Test mixed Persian/Latin/numbers; use CSS logical properties (`margin-inline-start`, not `margin-left`).
- **Dates:** store UTC Gregorian; convert for display with `hekmatinasser/verta` or `morilog/jalali`; timezone `Asia/Tehran`. Never store Jalali strings. Filament date pickers need a Jalali adapter — use a maintained one or a custom field; do not fake it with text inputs.
- **Numbers/currency:** format with the Persian locale; label **Toman vs Rial** explicitly in every UI and invoice. Store integer minor units, never floats.
- **Content i18n:** `lang/fa` for UI/validation; per-locale content tables with a fallback chain; `/{locale}/...` routes, `hreflang`, and a locale switcher that preserves the current record.
- **Search:** normalize Persian (ي→ی, ك→ک, ZWNJ/half-space), use `utf8mb4` with a Persian-aware collation, and test with real content. Add a synonym list for common transliterations.
- **Iranian hosting:** latency to local users matters; choose Iranian cloud/VPS or a nearby region, local CDN, and S3-compatible object storage (e.g., ArvanCloud) when data residency requires it. Do not design around outbound services that are unreliable from Iran.
- **Payments/SMS:** abstract behind interfaces (`PaymentGateway`, `SmsProvider`) with drivers for Zarinpal/Zibal/IDPay and Kavenegar/Melipayamak/SMS.ir; verify callbacks, amount, and idempotency; store redacted raw payloads.
- **Licensing/payments for products:** Rial pricing, marketplace escrow/commission, VAT invoice, manual renewal. Support offline license grace. If sanctions or provider terms restrict you, get legal advice — do not build circumvention into the product.

## Deployment and operations

- **Environments:** local, staging (data-masked), production. Staging mirrors PHP/DB/Redis versions; no production `.env` on developer machines.
- **Releases:** Envoyer/Forge, Deployer, or Docker with atomic symlink releases. Build assets and `composer install` in CI or on the release, not in the live directory.
- **Deploy sequence:**

```bash
php artisan down --secret="$(openssl rand -hex 16)"
composer install --no-dev --optimize-autoloader
php artisan migrate --force
php artisan optimize
php artisan queue:restart
php artisan horizon:terminate
php artisan up
```

- **Queue:** Supervisor/systemd runs `php artisan horizon`; monitor wait time and failed jobs. `queue:restart` after code changes.
- **Scheduler:** one cron `* * * * * cd /var/www/cms && php artisan schedule:run >> /dev/null 2>&1`. Scheduled publishing, prune, backups, sitemap, integration sync.
- **Storage:** `storage/app/private` for originals; `storage:link` only for public theme assets. Protected media served by a controller or Nginx `internal` + `X-Accel-Redirect`.
- **Backups:** `spatie/laravel-backup` to an offsite disk; DB daily, media daily incremental, retention 30/12/7. Run `php artisan backup:run --only-db` in a drill and restore to staging.
- **Logs/metrics:** JSON logs with request ID, rotation, Sentry; alert on 5xx rate, queue age, disk > 85%, failed logins spike.
- **Health:** `/health` checks DB, Redis, queue, storage write, scheduler heartbeat, and license state; return 503 on failure.
- **Upgrades:** monthly Laravel/Filament minors on staging; read upgrade guides; run `composer audit`; never skip two majors.

## Admin panel/editor UX

- Navigate by **task**, not by database table: Content, Media, Taxonomy, People, Settings, Integrations, Reports.
- Filament resources: global search, saved views/filters, bulk publish/unpublish, inline relation managers, soft-delete/restore, export with permission.
- Editor: autosave draft, explicit Save, preview (desktop/mobile), revision history with restore, scheduled publish, lock warning, publish checklist (title, slug, SEO, alt text, required blocks).
- Media library: search, alt text required for images, credit field, replace-in-place, usage count, no orphan uploads.
- SEO: title/description with counters, canonical, OG image, sitemap inclusion, redirects on slug change.
- Permissions-aware UI (hide unavailable actions) **plus** server-side enforcement. Hiding a button is not authorization.
- Empty states with a first action; Persian help text; inline validation; keyboard accessible; RTL-correct.
- Don't build 40 custom widgets. Filament + one small design system; consistency beats novelty.

## Build vs buy

| Option | Pick when | License/cost | Admin UX | Ops burden |
|---|---|---|---|---|
| WordPress | Marketing site, non-technical editors, plugin needs | Free; plugins/themes paid | Familiar, plugin-dependent | Medium; updates + plugin conflicts |
| October CMS | Laravel team, Twig, CMS + custom plugins, multisite | Free core; paid plugins | Good, developer-centric | Medium |
| Statamic | Git-based content, Laravel, no content DB | Paid (solo/pro) | Excellent for marketers | Low–medium |
| Craft CMS | Editorial agency, complex relations, commerce | Paid; Craft Commerce | Best-in-class authoring | Medium |
| Laravel + Filament | Bespoke workflow, tenancy, integrations, product | Your build cost | You own it | High (you are the vendor) |
| SaaS CMS (Contentful/Sanity) | Global content API, no ops team | Subscription | Good | Low, but vendor lock-in |

Rule: if the CMS is not the product, buy. If the workflow is the product and you can fund 2–3 years of maintenance, build. A hybrid is common: WordPress/Statamic for marketing, Laravel for the application, shared auth and design tokens.

## Marketplace/productization notes

Two different products, don't confuse them:

- **Client project:** one deploy, no installer, no licensing, no demo. Still needs migrations, backups, audit, docs, and a handover.
- **Sellable script:** the buyer installs it without you. Add an installer (requirements, DB, admin, `.env`, lock file), `.env.example`, licensing, updater, demo reset, docs, and support terms.

For a productized CMS on RastChin/Zhaket:

- **Niche down:** "CMS for clinics", "publisher back office with workflow", not "universal CMS". The schema and demo sell it.
- **Single-tenant per install by default.** Multi-tenant SaaS is a different business with different support.
- **Package:** `composer install --no-dev --optimize-autoloader`, compiled assets, no `node_modules`, no `.env`, no tests in the release zip, `LICENSE.md`, `CHANGELOG.md`.
- **Licensing:** domain lock with signed offline grace (7–30 days); never brick when the license server is down; send only domain/version; document it.
- **Updates:** signed manifest + checksum, backup, maintenance mode, migrate, cache clear, health check, rollback path. Support the previous two versions.
- **Docs:** INSTALL (shared host/VPS/Docker), ADMIN (every screen), DEVELOPER (blocks, events, addons), FAQ (500, queue, permissions, image driver).
- **Pricing:** sell the vertical outcome, not the framework. Base + modules (booking, payments, SMS, multilingual) + installation service. Persian support and a demo that resets daily.
- **Iran specifics:** Rial pricing, VAT invoice, marketplace commission, local gateway/SMS drivers, Shamsi dates, RTL admin, Iranian hosting instructions.

## Common pitfalls

- `Post::findOrFail($id)` in a tenant app — IDOR by design.
- Global scope that returns everything when context is missing (fail-open).
- `$guarded = []` plus `$request->all()` — mass assignment of `tenant_id`, `role`, `status`.
- Rich text rendered raw because "only editors use it". Editors get phished.
- Uploads in `public/` with original extensions; SVG accepted.
- Filament installed but `canAccessPanel()` returns true for every user.
- `APP_DEBUG=true` in production leaking env and SQL.
- Queue workers not restarted after deploy, running old code.
- Cache keys missing tenant/locale — cross-tenant content leaks.
- Dates stored as Jalali strings or timezone-shifted twice.
- No revisions; an editor overwrites a published article and nobody can restore.
- Migrations edited after deploy; staging and production drift.
- Backup job "green" but never restored.
- Permission checks only in the UI.

## Definition of done

- [ ] Threat model, data classification, and tenancy boundary documented.
- [ ] `.env.example` complete; production `APP_DEBUG=false`; secrets not in repo.
- [ ] 2FA enforced for admins; login/reset/OTP rate-limited; sessions secure.
- [ ] Policies + scoped queries on every resource; two-tenant leak tests pass (404, not 403).
- [ ] Rich text sanitized with an allowlist; uploads re-encoded, private, non-executable.
- [ ] CSRF, CSP, HSTS, `X-Content-Type-Options`, `Referrer-Policy`, frame denial configured.
- [ ] `composer audit` clean; Laravel/Filament on supported, patched versions.
- [ ] Revisions, audit log, and restore tested.
- [ ] Indexes and eager loading verified; admin p95 < 500 ms on staging data.
- [ ] RTL admin, Vazirmatn, Shamsi display, Toman/Rial labeling, Persian validation messages.
- [ ] Deploy is scripted and repeatable; queue + scheduler supervised; health endpoint live.
- [ ] Backup + restore drill passed; retention documented.
- [ ] `php artisan test`, Pint, PHPStan, and a browser smoke test pass in CI.
- [ ] Docs: INSTALL, ADMIN, DEVELOPER, CHANGELOG, FAQ; handover or marketplace package complete.

## References

- Laravel 13 docs: https://laravel.com/docs/13.x
- Laravel security: https://laravel.com/docs/13.x/security
- Eloquent, queues, Horizon, Octane, Fortify, Sanctum: https://laravel.com/docs/13.x
- Filament 5 docs: https://filamentphp.com/docs
- OWASP Top 10: https://owasp.org/www-project-top-ten/
- OWASP ASVS: https://owasp.org/www-project-application-security-verification-standard/
- OWASP File Upload Cheat Sheet: https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html
- OWASP SSRF Prevention Cheat Sheet: https://cheatsheetseries.owasp.org/cheatsheets/Server_Side_Request_Forgery_Prevention_Cheat_Sheet.html
- PHP The Right Way: https://phptherightway.com/
- 12-Factor App: https://12factor.net/
- RastChin scripts: https://www.rtl-theme.com/category/script/
- Zhaket scripts: https://www.zhaket.com/web/category/script
