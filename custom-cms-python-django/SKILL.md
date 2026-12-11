---
name: Custom CMS — Python / Django
description: "Build, audit, and ship bespoke CMS/content applications in Python with Django and Wagtail. Use when asked to build a custom CMS, admin panel, editorial tool, internal app, or a Django/Wagtail back office; to extend Wagtail with custom page models and StreamField blocks; or to review a Django CMS for security, permissions, performance, deployment, or i18n/RTL. Persian triggers: «سی‌ام‌اس اختصاصی پایتون»، «پنل ادمین جنگو»، «واگتال»، «سیستم مدیریت محتوا با جنگو»، «امنیت پنل جنگو»."
---

# Custom CMS — Python / Django

Build a custom CMS in Python when the editorial model, workflow, or data relationships are the product — a publisher with moderation stages, a research portal with structured documents, a multi-site back office, an internal knowledge base with permissions. Use **Wagtail as the CMS layer** and Django for the application around it; do not rebuild page trees, revisions, preview, and permissions from scratch.

**The security rule:** a custom CMS is only safer than a mature CMS while the attack surface stays small and dependencies stay patched. Django gives you strong defaults, but every custom block, upload endpoint, embed finder, and API serializer adds surface. Wagtail wins on editor UX; Django wins on data modeling; neither wins automatically on security.

## When to use

- Editors need a page tree, preview, revisions, scheduling, and moderation — not a CRUD table.
- Content has structured, repeating components (StreamField) plus relational data (authors, series, documents, events).
- Multi-site or multi-locale publishing with per-site permissions and workflows.
- You need a Python application around content: search, data pipelines, integrations, DRF/Ninja APIs, Celery jobs.
- The admin is an internal tool with custom operational models and role-based access.
- You are productizing a vertical editorial product (publisher, research institute, school, clinic content portal).

### When not to build custom

| Requirement | Choose instead | Why |
|---|---|---|
| Brochure site, blog, 10–30 pages | WordPress or Statamic | Faster, cheaper, familiar editing |
| PHP-only shared hosting | WordPress/October/Laravel | Django needs Python, WSGI, and a process manager |
| Simple internal CRUD over a few tables | Django admin (optionally Unfold) | Wagtail page tree is unnecessary overhead |
| Content API only, no editors | DRF/Ninja + a headless SaaS CMS | Skip the CMS UI you won't use |
| Editorial agency with complex commerce | Craft CMS / Craft Commerce | Mature authoring and commerce |
| Team is PHP/Laravel | Laravel + Filament or October | Hiring and hosting fit beat language preference |

Use Wagtail when **non-technical editors publish pages**. Use plain Django admin when **operators manage records**. Use both when both are true, with a clear boundary.

## Non-negotiables

1. **Wagtail is the editor, not a plugin.** Page models, StreamField, revisions, workflows, and preview are the product. Don't bolt on a second SPA admin.
2. **Every view authorizes object-level.** A scoped queryset is necessary but not sufficient; check the object before mutating.
3. **Django security settings are explicit and tested** with `check --deploy` in CI, not discovered in production.
4. **Rich text is sanitized.** `|richtext` for Wagtail-authored content; `nh3` for any raw HTML from users. Never `mark_safe` on input.
5. **Uploads are validated and re-encoded**; no SVG, no executable types, private media, random names.
6. **Migrations are committed and reviewed.** No `--fake` in production, no editing applied migrations, no `reset_db` outside local.
7. **Revisions and audit logs are enabled** for content, permissions, and exports.
8. **Celery has a worker and a beat**, both supervised; scheduled publishing and emails are not "maybe".
9. **Backups are restored in drills.** PostgreSQL dump + media, offsite, documented RTO/RPO.
10. **Dependencies are patched monthly.** `pip-audit`, pinned requirements, Django/Wagtail minor upgrades on a schedule.
11. **Performance is measured on production-shaped data**, not the 12 demo pages.

## Stack and version baseline

| Layer | Baseline (Dec 2026) | Notes |
|---|---|---|
| Python | 3.12+ | 3.13 supported; pin in `pyproject.toml`/Docker |
| Framework | Django 6.1 | Security fixes for 6.1 and 5.2 LTS |
| CMS | Wagtail 8.1 | Page models, StreamField, workflows, sites, API v2 |
| Database | PostgreSQL 17 | JSONB, full-text, `pg_trgm`; SQLite only for local demos |
| Cache/queue | Redis 7 + Celery 5.5 | Celery Beat for schedules; Redis for cache/sessions optional |
| API | DRF 3.16+ or Django Ninja 1.x | Pick one per project; don't mix styles |
| Auth | Django auth + `django-otp`/`django-two-factor-auth` | TOTP + recovery codes; passkeys optional |
| Hardening | `django-csp` 4.x, `django-axes`, `django-ratelimit` | CSP, lockout, request throttling |
| Files | Wagtail images/documents + `django-storages` | S3-compatible or local private media |
| Server | Gunicorn 23 (sync) or Uvicorn workers | Nginx in front; no dev server in production |
| Observability | Sentry + structured logs | Redact PII/tokens; request IDs |

Commands:

```bash
python -m venv .venv && source .venv/bin/activate
pip install "django==6.1.*" "wagtail==8.1.*"
wagtail start cms .
python manage.py migrate
python manage.py createsuperuser
python manage.py runserver
```

Pin exact versions in `requirements/base.txt` or `pyproject.toml` + lock file. Run `pip-audit` and `python manage.py check --deploy --fail-level WARNING` in CI.

## Architecture and folder structure

One Django project, apps by domain. Wagtail lives inside it, not beside it.

```
config/
├── settings/
│   ├── base.py           # shared, secure defaults
│   ├── dev.py
│   └── prod.py           # DEBUG=False, HSTS, CSP, S3
├── urls.py               # i18n_patterns + Wagtail serve
├── wsgi.py
└── asgi.py
apps/
├── content/              # Page models, StreamField blocks, hooks
│   ├── models.py
│   ├── blocks.py
│   ├── views.py
│   └── wagtail_hooks.py
├── accounts/             # users, invitations, 2FA, profile
├── tenancy/              # Site helpers, scoping, middleware
├── media/                # custom uploads, validation, renditions
├── integrations/         # payment, SMS, webhooks, imports
├── audit/                # audit log models + signals
└── api/                  # DRF/Ninja viewsets, serializers
templates/
├── base.html
├── pages/
└── components/
static/
├── css/
├── js/
└── fonts/                # Vazirmatn woff2, self-hosted
locale/fa/LC_MESSAGES/
media/                    # local only; production uses object storage
requirements/{base,dev,prod}.txt
```

Rules: page models only in `content`; blocks in `blocks.py`; Wagtail hooks in `wagtail_hooks.py`; business logic in services, not views; templates use `{% include %}` components; API serializers explicit; no model logic in templates.

Build order: settings + auth → page models + blocks → templates → workflows/permissions → API/search → integrations → hardening/load test.

## Content modeling

Choose the right container before writing a field:

| Content shape | Use | Why |
|---|---|---|
| Has a URL, preview, revisions, editor workflow | Wagtail `Page` | Page tree, chooser, moderation, scheduled publish |
| Reusable object (author, category, badge, FAQ, redirect) | Wagtail `Snippet` | Admin UI without a page URL |
| High-volume operational record (order, booking, log, appointment) | Django model + admin/API | Pages are a poor fit for thousands of rows |
| Content served only via API | Wagtail Page + API v2, or DRF | Keep editing in Wagtail, expose JSON |
| Per-locale editorial workflow | Wagtail `Locale` + `TranslatableMixin` | Built-in translation grouping |

StreamField rules:

- 8–15 block types maximum. Every extra block is an editor decision and a template to maintain.
- One `StructBlock` per visual component (`HeroBlock`, `CardGridBlock`, `QuoteBlock`). Use `ListBlock` for repeats; cap with `block_counts`.
- Limit rich-text features (`features=["h2","h3","bold","italic","link","ol","ul"]`); no raw HTML block for untrusted editors.
- Validate in the block's `clean()` (e.g., at least one card, alt text required); don't rely on the editor.
- Give every block an icon, label, and template; unknown blocks must fail loudly in development.

```python
# apps/content/models.py
from django.db import models
from wagtail.models import Page
from wagtail.fields import StreamField
from wagtail.admin.panels import FieldPanel
from wagtail import blocks
from wagtail.images.blocks import ImageChooserBlock

class HeadingBlock(blocks.StructBlock):
    text = blocks.CharBlock(max_length=180)
    level = blocks.ChoiceBlock(choices=[("h2", "H2"), ("h3", "H3")], default="h2")

    class Meta:
        icon = "title"
        label = "Heading"

class IndexPage(Page):
    subpage_types = ["content.ArticlePage"]

class ArticlePage(Page):
    intro = models.CharField(max_length=300, blank=True)
    body = StreamField(
        [
            ("heading", HeadingBlock()),
            ("paragraph", blocks.RichTextBlock(
                features=["h2", "h3", "bold", "italic", "link", "ol", "ul"])),
            ("image", ImageChooserBlock()),
            ("quote", blocks.BlockQuoteBlock()),
        ],
        block_counts={"image": {"max": 12}},
    )
    published_at = models.DateTimeField(null=True, blank=True, db_index=True)

    content_panels = Page.content_panels + [
        FieldPanel("intro"),
        FieldPanel("body"),
        FieldPanel("published_at"),
    ]

    parent_page_types = ["content.IndexPage"]
    subpage_types = ["content.ArticlePage"]
    api_fields = ["intro", "body", "published_at"]
```

Revisions and workflows are built in: `page.save_revision()`, moderation tasks, `go_live_at`, and `PageLogEntry`. Do not write a parallel revision table for pages. For non-page models that need history, use `django-simple-history` or `django-auditlog`.

Slugs: unique per site/locale; Wagtail handles `slug` uniqueness under the parent. On change, add a redirect (`wagtail.contrib.redirects`). Don't put dates or IDs in slugs.

## Auth and authorization

- **Editors:** Django auth + Wagtail admin. Enforce 2FA for every staff account (`django-otp` + `django-two-factor-auth`, or a custom OTP-backed login). `is_staff` alone is not enough.
- **Roles:** Django groups for coarse roles (Editor, Reviewer, Publisher, Admin); permissions for actions; Wagtail page permissions and collections for object scope.
- **Object-level:** explicit ownership/tenant checks in every custom view; `django-guardian` only when per-object grants are a real requirement (it adds complexity and query cost).
- **Sessions:** rotate on login (Django does), expire sensibly, `SESSION_COOKIE_SECURE`, `HTTPONLY`, `SAMESITE=Lax`; invalidate on password change.
- **API:** DRF token/JWT or Ninja session auth; scoped tokens; throttling; never reuse the admin session for public API writes.
- **Mass assignment:** ModelForms with explicit `fields`, DRF serializers with explicit `fields`/`read_only_fields`, never `Model.objects.create(**request.POST)`.

```python
# apps/content/views.py
from django.core.exceptions import PermissionDenied
from django.shortcuts import get_object_or_404
from wagtail.models import Site

def require_article_edit(user, article, site):
    if not user.is_authenticated or not user.is_active:
        raise PermissionDenied
    if user.is_superuser:
        return
    if article.get_site() != site:
        raise PermissionDenied
    owns = article.owner_id == user.id
    if not (owns or user.has_perm("content.change_articlepage")):
        raise PermissionDenied

def edit_article(request, pk):
    site = Site.find_for_request(request)
    article = get_object_or_404(
        ArticlePage.objects.descendant_of(site.root_page), pk=pk, live=True)
    require_article_edit(request.user, article, site)
```

For per-object grants, call `user.has_perm("content.change_articlepage", article)` **only** with an object-permission backend installed (django-guardian); the default backend ignores the object and checks the global permission. For page-tree permissions, keep Wagtail's page permissions/collections authoritative and mirror the same rule in custom views.

### Tenancy and site scoping

Wagtail's built-in multi-site (one database, one page tree per `Site`) covers most agencies and publishers. Use schema-per-tenant (`django-tenants`) only when legal/contractual isolation demands it; it complicates migrations, media, and shared apps.

For non-page models, add an explicit `site` FK and a manager that **requires** a site:

```python
class SiteScopedQuerySet(models.QuerySet):
    def for_site(self, site):
        if site is None:
            return self.none()          # fail closed
        return self.filter(site=site)

class Article(models.Model):
    site = models.ForeignKey("wagtailcore.Site", on_delete=models.CASCADE)
    objects = SiteScopedQuerySet.as_manager()
```

Resolve the site with `Site.find_for_request(request)`; never trust `site_id` from the query string. Include site + locale in cache keys, search filters, sitemaps, redirects, and email templates. Test with two sites and assert 404, not 403.

## Security checklist (OWASP-mapped)

| OWASP | Risk in a CMS | Concrete Django/Wagtail control |
|---|---|---|
| A01 Broken access control | IDOR on page/document IDs; staff-only views; site leak | `get_object_or_404` on scoped querysets + object permission check + two-site tests |
| A02 Cryptographic failures | `SECRET_KEY` in repo, HTTP, weak passwords | Env secrets, HTTPS/HSTS, Django password validators, encrypted backups |
| A03 Injection | XSS in StreamField/raw HTML; SQL in search | Wagtail's `richtext` filter, `nh3.clean`, ORM params, no f-string SQL |
| A04 Insecure design | Publish without review; unlimited exports | Workflows, quotas, approval tasks, threat model |
| A05 Misconfiguration | `DEBUG=True`, `ALLOWED_HOSTS=*`, admin exposed | Split settings, `check --deploy`, 2FA, IP allowlist, rate limits |
| A06 Vulnerable components | Old Django/Wagtail/DRF | `pip-audit` in CI, monthly upgrades, remove unused packages |
| A07 Auth failures | Credential stuffing, no 2FA, weak reset | `django-axes`, 2FA, throttling, generic error messages |
| A08 Integrity failures | Unsigned releases, tampered wheels | Hash-pinned requirements, signed artifacts, protected CI |
| A09 Logging failures | No audit trail; tokens in logs | `django-auditlog`/Wagtail log, redaction, alerts on privilege changes |
| A10 SSRF | Embeds, "import from URL", webhooks | Embed provider allowlist, block private IPs, no redirects, timeouts |

Specifics:

- **Mass assignment:** a ModelForm with `fields = "__all__"` on a model with `is_staff`/`role` is a privilege escalation. List fields explicitly; mark `is_staff`, `groups`, `site`, `owner` read-only or admin-only.
- **IDOR:** sequential IDs are fine **if** every fetch is scoped and authorized. Slugs/UUIDs are not authorization. Test `user A` fetching `site B`'s page/document/export.
- **XSS:** Wagtail rich text is sanitized on save; `|richtext` expands embeds. Content pasted from external sources or custom HTML blocks needs `nh3.clean(html, tags=..., attributes=...)`. Never `mark_safe` on request data; autoescape stays on.
- **Unsafe uploads:** validate size, Pillow `verify()` + re-encode, allow only JPEG/PNG/WebP; reject SVG and HTML. Randomize names, store outside the web root, cap bodies at Nginx and `DATA_UPLOAD_MAX_MEMORY_SIZE`, and serve with `X-Content-Type-Options: nosniff`. Wagtail documents are downloadable by design: collections only control admin access, so serve sensitive files through an authorized view with `Content-Disposition: attachment`.

```python
# apps/media/validators.py
from io import BytesIO
from uuid import uuid4
from django.core.exceptions import ValidationError
from django.core.files.base import ContentFile
from PIL import Image, ImageOps, UnidentifiedImageError

MAX_BYTES = 8 * 1024 * 1024

def sanitize_image(upload) -> ContentFile:
    if upload.size > MAX_BYTES:
        raise ValidationError("حجم فایل بیش از حد مجاز است.")
    try:
        probe = Image.open(upload)
        probe.verify()
    except (UnidentifiedImageError, OSError, Image.DecompressionBombError) as exc:
        raise ValidationError("فایل تصویر معتبر نیست.") from exc
    upload.seek(0)
    try:
        img = ImageOps.exif_transpose(Image.open(upload)).convert("RGBA")
        out = BytesIO()
        img.save(out, "WEBP", quality=82, method=6)
    except (UnidentifiedImageError, OSError, Image.DecompressionBombError) as exc:
        raise ValidationError("فایل تصویر معتبر نیست.") from exc
    return ContentFile(out.getvalue(), name=f"{uuid4().hex}.webp")
```

- **SSRF:** Wagtail embeds fetch oEmbed from external providers. Restrict `WAGTAILEMBEDS_FINDERS` to trusted providers (or a custom allowlist finder) and disable embeds for untrusted editors. Any "import from URL" needs DNS/IP checks, `allow_redirects=False`, and a 5 s timeout.
- **CSRF:** `CsrfViewMiddleware` on; `CSRF_COOKIE_SECURE=True`; `CSRF_TRUSTED_ORIGINS` exact HTTPS origins; API token auth must not be cookie-only.
- **Cookies/session:** `SESSION_COOKIE_SECURE=True`, `SESSION_COOKIE_HTTPONLY=True`, `SESSION_COOKIE_SAMESITE="Lax"`, `SESSION_COOKIE_AGE` reasonable; `SECRET_KEY` rotation logs everyone out (plan it).
- **Secrets/debug:** `DEBUG=False`, `ALLOWED_HOSTS` explicit, `SECRET_KEY` from env, no stack traces to users, error tracking server-side.
- **Admin exposure:** changing `/admin/` to `/cms/` is obscurity. Require 2FA, rate-limit login (`django-axes`), optionally IP-allowlist at Nginx, and keep Wagtail/Django patched.
- **Audit:** log logins/failures, role and permission changes, publishes/unpublishes, deletions, exports, impersonation, integration settings. Append-only; alert on admin grants.
- **Tenant leaks:** site filter on every query, media collections per site, search index per site, cache key includes site/locale, sitemap and redirects filtered.

```python
# Rate limiting the login POST; pair with django-axes for lockout.
from django_ratelimit.decorators import ratelimit

@ratelimit(key="ip", rate="10/m", method="POST", block=True)
@ratelimit(key="post:username", rate="5/m", method="POST", block=True)
def login_view(request):
    ...
```

Also set Nginx `limit_req_zone` for `/admin/` and `/api/`. Configure `429` with `Retry-After` (django-ratelimit defaults to `403`), and remember per-IP limits fail behind NAT — combine IP + account.

## Performance

- `select_related`/`prefetch_related` on every list and API queryset; inspect with `django-debug-toolbar` in staging and `EXPLAIN ANALYZE` on slow queries.
- `Page.objects.live().public().specific()` is convenient and N+1-prone. Query the concrete model (`ArticlePage.objects.live()`) when you know the type; cache rendered pages/fragments for anonymous traffic.
- Index FKs, `site`, `locale`, `live`, `first_published_at`, slugs, and search columns. Use composite indexes for the actual filters; add `GinIndex`/`pg_trgm` for search.
- Cache settings, navigation, and rendered fragments in Redis. Keys include site, locale, page id, and `live_revision_id`; invalidate on publish via signals.
- Serve images through Wagtail renditions with `srcset`; pre-generate common widths on upload; use WebP/AVIF; put a CDN in front.
- Celery for imports, exports, emails, thumbnails, webhooks; separate queues (`default`, `media`, `exports`); monitor queue age.
- `CONN_MAX_AGE=60` + PgBouncer for many workers; don't enable `ATOMIC_REQUESTS` globally without understanding the write amplification.
- Static files via WhiteNoise or Nginx; `collectstatic` at build; gzip/brotli; long cache headers for hashed assets.
- Budget: < 20 queries per page, p95 < 500 ms server time, cached TTFB < 200 ms.

## Persian/RTL and i18n

- **Settings:** `LANGUAGE_CODE="fa-ir"`, `USE_I18N=True`, `TIME_ZONE="Asia/Tehran"`, `USE_TZ=True`. Store UTC; render in Tehran time.
- **Wagtail admin:** the admin is translated to Persian; `LocaleMiddleware` selects it. Self-host **Vazirmatn** and load it in the admin via an `insert_global_admin_css` hook; don't depend on Google Fonts.
- **RTL:** Wagtail admin follows the active language direction; the front end needs `dir="rtl"` and CSS logical properties (`margin-inline-start`, `padding-inline-end`). Test mixed Persian/Latin/number layouts.
- **Shamsi dates:** display with `jdatetime`/`django-jalali`; store Gregorian UTC. Wagtail's date pickers are Gregorian — use a Jalali widget or accept Gregorian input and show Jalali in lists/templates. Don't store Jalali strings.
- **Numbers/currency:** Persian digits and separators at render time; store integers (Rial/Toman) and label the unit everywhere. Never floats for money.
- **Content i18n:** `Locale` + `TranslatableMixin` for pages/snippets; `wagtail-localize` for translation workflow; `i18n_patterns` for URLs; `hreflang`; explicit fallback. Don't duplicate page trees by hand.
- **Search:** normalize Persian (ي→ی, ك→ک, ZWNJ), use PostgreSQL `simple` config + `pg_trgm` (no reliable Persian stemmer), and test real queries. Add synonyms for transliterations.
- **Iranian hosting:** Iranian cloud/VPS (e.g., ArvanCloud, ParsPack) or a nearby region; S3-compatible object storage and CDN; avoid hard dependency on outbound services that are unreliable locally.
- **Payments/SMS:** abstract `PaymentGateway`/`SmsProvider` with drivers (Zarinpal/Zibal/IDPay; Kavenegar/Melipayamak/SMS.ir), verify callbacks and amounts, idempotency, redacted logs.
- **Licensing:** Rial pricing, VAT invoice, marketplace escrow, manual renewal, offline grace. If provider terms or sanctions restrict you, take legal advice; don't build circumvention into the product.

## Deployment and operations

- **Settings split:** `base.py` secure defaults; `prod.py` requires env vars and fails fast if missing. `DJANGO_SETTINGS_MODULE=config.settings.prod`.
- **Pre-deploy gate:**

```bash
python manage.py check --deploy --fail-level WARNING
python manage.py migrate --noinput
python manage.py collectstatic --noinput
python manage.py update_index --remove
```

- **App server:** Gunicorn sync workers (`2 × CPU + 1`, timeout 60) for normal Django; Uvicorn workers only if async views/WebSockets justify it. Never run `runserver` in production.
- **Nginx:** TLS, `client_max_body_size 10m`, `proxy_set_header X-Forwarded-Proto`, static alias, media `internal` + `X-Accel-Redirect`, rate-limit zones for `/admin/` and `/api/`.
- **Celery:** systemd/Supervisor runs `celery -A config worker -l INFO` and `celery -A config beat -l INFO`; one beat only. Monitor with Flower or healthchecks.
- **Static/media:** `collectstatic` to a release dir or S3; media to S3-compatible storage. In Docker, never keep media on the container filesystem.
- **Backups:** `pg_dump -Fc` daily + media sync; offsite; retention 30/12/7; quarterly restore drill into staging.
- **Releases:** symlink releases or blue/green; run migrations before switching traffic when backward-compatible; keep the previous release for rollback.
- **Health:** `/healthz` checks DB, Redis, Celery ping, storage write, and scheduler heartbeat; 503 on failure.
- **Upgrades:** Django 6.1 → 7.0 and Wagtail 8.1 → 9.0 are majors; read release notes, run on staging, upgrade one major at a time. Patch minors monthly.
- **Docker:** app, Postgres, Redis, worker, beat, Nginx; volumes only for dev; env via secrets.

## Admin panel/editor UX

- **Wagtail explorer** for pages; **choosers** for images/documents/pages/snippets; **StreamField** for composition; **preview** for confidence; **revisions** for recovery; **workflows** for approval.
- Use `TabbedInterface` for long forms (Content / SEO / Settings), `help_text` in Persian, and validation messages that say what to fix.
- Page models: `parent_page_types`/`subpage_types` to prevent nonsense trees; `max_count` where appropriate; `search_fields` for admin search.
- Snippets for authors, categories, badges, and global settings; register with `@register_snippet`; keep the list small.
- Operational data (orders, appointments, logs) in Django admin or a compact custom view — not as pages. If the default admin is too plain, use Unfold, not a new SPA.
- Media: required alt text, usage counts, private collections for sensitive documents, image focal points.
- Guardrails: publish checklist, required blocks, max counts, broken-link report, SEO fields with counters, scheduled publish.
- Accessibility/keyboard: Wagtail admin is solid; don't break it with custom widgets. Test RTL and Persian input.

## Build vs buy

| Option | Pick when | License/cost | Editor UX | Ops burden |
|---|---|---|---|---|
| Wagtail + Django | Python team, page tree, StreamField, workflows | Free (BSD) | Strong for editors | Medium–high |
| Plain Django admin | Internal CRUD, operators, few public pages | Free | Functional, not editorial | Medium |
| WordPress | Budget sites, non-technical handover, plugins | Free + paid plugins | Familiar | Medium |
| Craft CMS | Editorial agency, complex relations, commerce | Paid | Excellent | Medium |
| Statamic | Git-based content, Laravel team | Paid | Excellent | Low–medium |
| Laravel + Filament | PHP team, bespoke back office | Build cost | You own it | High |
| Headless SaaS CMS | Global API, no ops team | Subscription | Good | Low, vendor lock-in |

**Wagtail vs fully custom Django admin:** choose Wagtail when humans publish pages and need preview, revisions, scheduling, and moderation. Choose plain Django admin when the app is transactional and content is secondary. Choose a SaaS/headless CMS when you have no Python team or no ops capacity.

## Marketplace/productization notes

Python CMS products are a harder sell on Iranian marketplaces than PHP: shared hosting is PHP-first, and buyers expect a zip + installer. Position accordingly:

- **Sell to agencies and VPS owners**, or as a Docker appliance/SaaS, not to cPanel buyers.
- **Installer:** `install.sh` + `.env.example` + `python manage.py bootstrap_cms` (create site, admin, demo content, permissions). Fail fast on missing env.
- **Demo:** fixture-based reset command; no real data; one command to reseed.
- **Licensing:** signed license file (Ed25519) with instance/domain binding and 7–30 day offline grace; check once a day, never brick the app; send only version/instance metadata.
- **Updates:** signed zip or git tag, backup, `pip install`, `migrate`, `collectstatic`, restart Gunicorn/Celery, health check, rollback to previous release. Support the previous two versions.
- **Packaging:** no `.env`, no `media/`, no `db.sqlite3`, no tests/demo secrets; include `requirements.txt` with hashes, `Dockerfile`, `docker-compose.yml`, `LICENSE`, `CHANGELOG`.
- **Docs:** INSTALL (VPS/Docker), ADMIN (every screen), DEVELOPER (page models, blocks, hooks, API), FAQ (500, media 404, static, Celery, migrations).
- **Pricing:** sell the vertical outcome and support, not "a Django CMS". Base + modules (multilingual, workflow, API, payments) + installation.
- **Iran specifics:** Rial pricing, VAT invoice, marketplace commission, Persian docs/support, local payment/SMS drivers, Shamsi dates, RTL admin.

## Common pitfalls

- Building a second React admin beside Wagtail "because it looks better" — double the permissions and drift.
- Using pages for high-volume transactional rows; the page tree becomes a database table.
- 30 StreamField block types; editors stop understanding the page.
- `specific()` everywhere with 200 pages per listing — N+1 by default.
- `mark_safe`/`|safe` on user HTML; raw HTML blocks open to all editors.
- SVG or HTML uploads accepted; media served from the app's own origin without `nosniff`.
- `DEBUG=True` or `ALLOWED_HOSTS=["*"]` in production.
- `SECRET_KEY` committed; rotating it logs out every session with no plan.
- `fields = "__all__"` on a user/profile form — mass assignment of `is_staff`.
- Object permission checks that call `has_perm(perm, obj)` without an object backend.
- Celery beat not running; scheduled publishing silently never happens.
- Media on ephemeral Docker storage; every deploy loses images.
- Cache keys missing site/locale; one tenant sees another's navigation.
- Upgrading Wagtail two majors at once on Friday.

## Definition of done

- [ ] `check --deploy --fail-level WARNING` passes in CI and production.
- [ ] `DEBUG=False`, explicit `ALLOWED_HOSTS`, secrets from env, no stack traces to users.
- [ ] 2FA enforced for staff; login rate-limited/lockout; sessions secure.
- [ ] Every custom view scopes the queryset and checks the object; cross-site tests return 404.
- [ ] StreamField blocks validated; rich text sanitized; no raw HTML for untrusted roles.
- [ ] Uploads re-encoded, size-limited, non-executable, private where needed; no SVG.
- [ ] CSP, HSTS, `X-Content-Type-Options`, `Referrer-Policy`, `X-Frame-Options` configured.
- [ ] `pip-audit` clean; Django/Wagtail on supported, patched versions.
- [ ] Revisions, workflows, scheduled publish, and audit log verified.
- [ ] Indexes and eager loading checked; listing p95 < 500 ms on production-shaped data.
- [ ] Persian admin, Vazirmatn, Shamsi display, RTL front end, Toman/Rial labeling.
- [ ] Gunicorn + Nginx + Celery worker/beat supervised; health endpoint live.
- [ ] PostgreSQL + media backup and restore drill passed.
- [ ] `python manage.py test` (or pytest) and a browser smoke test pass in CI.
- [ ] INSTALL, ADMIN, DEVELOPER, CHANGELOG, FAQ complete; demo resets safely.

## References

- Django 6.1 docs: https://docs.djangoproject.com/en/6.1/
- Django deployment checklist: https://docs.djangoproject.com/en/6.1/howto/deployment/checklist/
- Django security: https://docs.djangoproject.com/en/6.1/topics/security/
- Wagtail 8.1 docs: https://docs.wagtail.org/en/stable/
- Wagtail StreamField: https://docs.wagtail.org/en/stable/topics/streamfield.html
- Wagtail permissions: https://docs.wagtail.org/en/stable/topics/permissions.html
- django-otp: https://django-otp-official.readthedocs.io/
- django-csp: https://django-csp.readthedocs.io/
- OWASP Top 10: https://owasp.org/www-project-top-ten/
- OWASP ASVS: https://owasp.org/www-project-application-security-verification-standard/
- OWASP File Upload Cheat Sheet: https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html
- OWASP SSRF Prevention Cheat Sheet: https://cheatsheetseries.owasp.org/cheatsheets/Server_Side_Request_Forgery_Prevention_Cheat_Sheet.html
- 12-Factor App: https://12factor.net/
