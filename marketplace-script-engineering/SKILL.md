---
name: Marketplace Script Engineering
description: "Build, audit, package, and sell standalone web scripts and SaaS applications for marketplaces like RastChin/rtl-theme and Zhaket. Use when asked to create or improve a script, PHP/Laravel script, Node/Next script, shop script, CRM, LMS, classifieds, social media panel, license manager, school/HR/restaurant script, installer, admin panel, licensing/update server, or to review one for security, multi-tenancy, payments, SMS, deployment, documentation, or marketplace acceptance. Also use for Persian requests like «اسکریپت بساز»، «اسکریپت فروشگاهی»، «اسکریپت لاراول»، «اسکریپت مدیریت لایسنس»، «اسکریپت راستچین»، «ساختار اصولی اسکریپت»، «امنیت اسکریپت»."
---

# Marketplace Script Engineering

A marketplace script is a **deployable application**, not a code dump. The buyer expects: install in 10 minutes, configure from an admin panel, connect Iranian payments/SMS, understand the docs, and get support. The price is high (1.5–12M toman) and the volume is low (100–750 sales lifetime), so the economics reward reliability, not feature count.

## When to use this skill

- Building a standalone script (not a WordPress plugin/theme): shop, marketplace, CRM, LMS, school management, HR, classifieds, social media panel, license manager, restaurant menu, Torob-style search, booking, payment form.
- Converting a Laravel/Node project into a sellable script with an installer and docs.
- Auditing a script for security, tenancy, payments, licensing, deployment, or marketplace acceptance.
- Building a licensing/update server, addon ecosystem, or SaaS version.
- Persian/Iranian integrations: gateways, SMS, Shahkar, Shamsi dates, RTL admin, Iranian hosting.

## Non-negotiables

1. **Installer first.** If the buyer cannot install it without you, it is a service, not a script. Build a web installer with requirements check, DB setup, admin user, `.env`, permissions, and a lock file.
2. **One deployment story.** Document PHP/Node version, extensions, database, queue, cron, web server, and permissions. Provide a Docker option if possible.
3. **Multi-tenancy is a design decision, not an afterthought.** Single-tenant (one install per customer) is the default for marketplace scripts; SaaS/multi-tenant only if you will support it.
4. **Payments and SMS are provider-abstracted.** Do not hardcode one gateway or one SMS panel; build an interface + drivers.
5. **Every write action is authorized.** Policies/gates, CSRF, validation, rate limits.
6. **No secrets in the repo or the demo.** `.env.example`, masked admin fields, no real API keys.
7. **Migrations are versioned.** The installer and the updater must migrate from the previous 2 versions.
8. **Backups and logs are part of the product.** The buyer will break something; give them a way to recover and diagnose.
9. **Licensing/updates are explicit.** Domain lock, license server, offline grace, and a clear privacy statement.
10. **Docs are a deliverable.** Install, configure, admin guide, developer guide, changelog, FAQ, troubleshooting.

---

## Phase 0 — Product strategy

The script market is high-ticket, low-volume. The top RastChin scripts are around 100–745 sales lifetime, priced 1.7–11.8M toman. The winners:

| Script type | Why it sells | Price range | Complexity |
|---|---|---|---|
| Social media panel (SMM) | Recurring demand, clear ROI | 1.5–3M | Medium |
| Shop / marketplace | Evergreen, but crowded | 5–11M | High |
| CRM (Perfex-like) | B2B, addons, recurring | 7–12M | High |
| License manager | Sells to other developers | 1.5–3M | Medium |
| LMS / school | Education boom | 7–12M | High |
| Classifieds (Asanyab-like) | Local demand, addons | 8–9M | High |
| HR/payroll | B2B, compliance | 2–7M | Medium |
| Restaurant menu | Small business, quick deploy | 2–3M | Low |
| Torob-style search | Niche, data-heavy | 8–9M | High |

**Strategy:** pick a **base script + addon ecosystem**. Asanyab is the model: a classifieds base, then Shahkar, members club, tags, and other modules sold separately. The base gets the customer; the addons grow revenue per customer and increase switching cost.

Avoid: a generic "shop script" with no differentiator; a SaaS multi-tenant platform as your first product; a script that needs a dedicated server admin to install.

### Deliverable: product spec

Write `docs/PRODUCT-SPEC.md`:

- One-sentence positioning.
- Target buyer (developer, agency, small business, enterprise).
- The 3 workflows the script must nail.
- Deployment model: shared hosting, VPS, Docker, SaaS.
- Tech stack and minimum versions.
- Integrations (gateways, SMS, storage, queue, mail).
- License/update model.
- Addon roadmap.
- Price, support term, installation service.
- Non-goals.

---

## Phase 1 — Tech stack decision

| Stack | Best for | Pros | Cons |
|---|---|---|---|
| Laravel (PHP 8.2+) | Most marketplace scripts | Shared hosting friendly, huge talent pool, mature auth/queue/mail, easy install | Heavier than plain PHP; requires composer |
| Plain PHP + components | Small scripts, maximum compatibility | Runs anywhere, low requirements | You rebuild auth/ORM/security; harder to maintain |
| Node/Next.js | Modern dashboards, real-time, SaaS | Fast UI, TypeScript, real-time | Hosting is less common in Iran; SSR/queue complexity |
| WordPress plugin/theme | Content-heavy sites | Distribution, familiar admin | Not a standalone script; plugin constraints |

**Default for RastChin/Zhaket:** Laravel. It matches buyer expectations, shared hosting is common, and the installer/queue/auth story is mature. Use Blade + Tailwind (or Bootstrap RTL) for the admin, not a heavy SPA unless the product needs it.

Minimum: PHP 8.2, MySQL 8 / MariaDB 10.6, Composer 2, Node 20 only for building assets (ship compiled assets). Document extensions: `bcmath`, `ctype`, `curl`, `dom`, `fileinfo`, `gd`/`imagick`, `intl`, `mbstring`, `openssl`, `pdo_mysql`, `tokenizer`, `xml`, `zip`.

---

## Phase 2 — Architecture

### Reference structure (Laravel)

```
script-slug/
├── app/
│   ├── Actions/                 # single-purpose use cases
│   ├── Console/Commands/
│   ├── Enums/
│   ├── Events/
│   ├── Exceptions/
│   ├── Http/
│   │   ├── Controllers/Admin/
│   │   ├── Controllers/Api/
│   │   ├── Middleware/
│   │   ├── Requests/            # validation
│   │   └── Resources/           # API transformation
│   ├── Jobs/
│   ├── Listeners/
│   ├── Models/
│   ├── Policies/
│   ├── Providers/
│   ├── Repositories/
│   ├── Services/                # payments, SMS, licensing, reports
│   └── Support/
├── bootstrap/
├── config/
├── database/
│   ├── migrations/
│   ├── seeders/
│   └── factories/
├── public/
│   ├── index.php
│   └── assets/
├── resources/
│   ├── views/
│   │   ├── admin/
│   │   ├── auth/
│   │   └── installer/
│   ├── lang/fa/
│   └── js/ + css/
├── routes/
│   ├── web.php
│   ├── admin.php
│   ├── api.php
│   └── console.php
├── storage/
├── tests/
│   ├── Feature/
│   └── Unit/
├── docs/
│   ├── PRODUCT-SPEC.md
│   ├── INSTALL.md
│   ├── ADMIN.md
│   ├── DEVELOPER.md
│   └── CHANGELOG.md
├── .env.example
├── composer.json
├── package.json
├── phpunit.xml
├── pint.json
├── phpstan.neon
└── docker-compose.yml          # optional
```

Rules:
- Controllers are thin; validation in Form Requests; business logic in Actions/Services.
- No queries in Blade; no business logic in models beyond relationships/scopes.
- One service per integration (Payment, SMS, Storage, License).
- Use events/jobs for side effects (email, SMS, invoice, webhook) so a failure does not roll back the main action.
- API resources for every JSON response; no `Model::all()` leaking fields.
- Feature tests for every write flow; unit tests for money/tax/commission calculations.

### Modular monolith

Start as a modular monolith, not microservices. Boundaries:

- **Identity**: users, roles, permissions, 2FA/OTP.
- **Billing**: plans, invoices, payments, refunds, coupons, taxes.
- **Catalog**: products/items, categories, media, pricing.
- **Orders**: carts, checkout, orders, fulfillment.
- **Content**: pages, posts, settings, translations.
- **Notifications**: SMS, email, in-app, webhooks.
- **Reporting**: dashboards, exports, audit log.
- **Licensing**: domains, activations, updates.

Each module has its own models, actions, routes, and tests. A future addon can hook into events without touching core.

---

## Phase 3 — Installer

The installer is the first impression. It must be boring and reliable.

### Flow

1. **Requirements**: PHP version, extensions, `openssl`, `pdo`, writable `storage/` and `bootstrap/cache/`, `mod_rewrite`/Nginx config, MySQL version.
2. **Database**: host, port, name, user, password; test connection; create tables via migrations; seed admin.
3. **Admin user**: name, email, password (strength meter), 2FA optional.
4. **Site settings**: name, URL, timezone, currency, language, logo.
5. **Integrations**: skip or configure a gateway/SMS (test mode).
6. **Finish**: write `.env`, generate `APP_KEY`, run migrations/seeders, create `storage/installed.lock`, redirect to admin.
7. **Security**: delete or lock the installer after success; require a secret in the URL; do not expose it publicly.

### Rules

- Idempotent: re-running the installer must not wipe data; detect `installed.lock`.
- Validate every input; escape every output.
- Do not display raw SQL errors to the user; log them.
- Use a transaction for migrations/seeders where possible.
- Provide a CLI installer (`php artisan app:install`) for advanced users.
- Provide a `health.php` or `php artisan app:health` for post-install checks.

### `.env.example`

```dotenv
APP_NAME="Script Slug"
APP_ENV=production
APP_KEY=
APP_DEBUG=false
APP_URL=https://example.com
APP_TIMEZONE=Asia/Tehran
APP_LOCALE=fa

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=script_slug
DB_USERNAME=script_slug
DB_PASSWORD=

QUEUE_CONNECTION=database
CACHE_STORE=database
SESSION_DRIVER=database

PAYMENT_DEFAULT=zarinpal
ZARINPAL_MERCHANT_ID=
SMS_DEFAULT=kavenegar
KAVENEGAR_API_KEY=
LICENSE_SERVER=https://license.example.com
LICENSE_KEY=
```

Never ship a real `.env`. The installer writes it with `0600` permissions where possible.

---

## Phase 4 — Auth, roles, permissions

- Use the framework's auth (Laravel Breeze/Jetstream or a custom minimal stack); do not invent password hashing.
- Password: `bcrypt`/`argon2id`, min 8–12 chars, breached-password check optional.
- 2FA: TOTP (Google Authenticator) + recovery codes; enforce for admin.
- OTP: SMS login for end users; rate-limit per phone/IP; expire in 2–5 minutes; max 5 attempts.
- Sessions: secure cookies, `SameSite=Lax`, HTTPS, regenerate on login, logout everywhere.
- Roles: admin, manager, staff, customer, vendor (if marketplace). Permissions via policies/gates, not role checks scattered in controllers.
- Impersonation: explicit, logged, time-limited; never silent.
- Audit log: who did what, when, from which IP; immutable for sensitive actions.

---

## Phase 5 — Payments

Build a `PaymentGateway` interface:

```php
interface PaymentGateway {
    public function key(): string;
    public function request(PaymentIntent $intent): PaymentRedirect;
    public function verify(array $callback): PaymentResult;
    public function refund(Payment $payment, int $amount): RefundResult;
}
```

Rules:
- Amounts in the smallest unit (rial/toman) or a Money object; never floats.
- Store: gateway, authority/transaction ID, amount, currency, status, raw request/response (redacted), paid_at.
- Verify the callback signature, amount, currency, and order; never trust the return URL.
- Idempotency: the same transaction ID twice must not double-credit.
- Handle failed/cancelled/expired/refunded/partially refunded.
- Webhooks: verify signature, respond 200 quickly, process in a job.
- Test mode + sandbox for every gateway.
- Reconcile daily: compare gateway reports with local payments; alert on mismatch.
- Support Iranian gateways: Zarinpal, Zibal, IDPay, Digipay, SnappPay, Saman (SEP), Mellat (Behpardakht), Parsian, Pasargad. Abstract them; do not hardcode one.

---

## Phase 6 — SMS, email, notifications

- Provider interface: `SmsProvider::send(string $to, string $message, array $options)`.
- Drivers: Kavenegar, Melipayamak, Farazsms, IPPanel, SMS.ir, Ghasedak.
- Templates with named placeholders, not string concatenation.
- Queue sends; retry with backoff; log provider message ID and delivery status.
- Rate-limit per user/phone; opt-out for marketing.
- Email: SMTP/transactional provider; SPF/DKIM/DMARC docs.
- In-app notifications: database + broadcast (optional).
- Webhooks: signed, retried, with an event log.

Persian specifics:
- Unicode messages; avoid concatenation that breaks RTL.
- Shamsi dates in templates; number formatting.
- Test send button in admin; provider balance check if API supports it.

---

## Phase 7 — Admin panel

- Dashboard: revenue, orders, users, growth, recent activity, failed jobs.
- CRUD: list, filter, sort, search, bulk actions, export CSV/Excel, soft delete.
- Forms: server-side validation, old input, inline errors, CSRF.
- Media: upload, crop, alt text, storage disk abstraction (local/S3).
- Settings: tabs, grouped, cached, validated, masked secrets.
- Users: roles, permissions, impersonation, audit.
- Reports: date range, Shamsi calendar, charts, export.
- Empty states, loading states, error states.
- RTL-first admin, Persian fonts, logical CSS.
- Responsive: the buyer will use a laptop and a phone.
- Accessibility: labels, focus, keyboard, contrast.

Do not build 40 custom JS widgets. Use a component library (Tailwind UI, Bootstrap RTL, or a small set of Blade components). Consistency beats novelty.

---

## Phase 8 — API, integrations, webhooks

- Versioned API: `/api/v1/...`.
- Auth: Sanctum/Passport or signed tokens; scopes; rate limits.
- Resources for responses; never expose internal IDs/secrets.
- Pagination, filtering, sorting, includes; document with OpenAPI.
- Webhooks: event name, payload, signature (`HMAC-SHA256`), retries, logs, replay.
- Idempotency keys for create endpoints.
- CORS: explicit origins, not `*` with credentials.
- Rate limiting: per user/IP/route; return `429` with `Retry-After`.
- Deprecation policy: 6–12 months, changelog, sunset headers.

---

## Phase 9 — Licensing and updates

Marketplace scripts need a license/update path. Build it explicitly:

### License server

- Endpoints: activate, deactivate, check, update.
- Domain/product/license key; max activations; expiry; status.
- Signed responses (public key in the client) so the client can verify offline.
- Grace period (7–30 days) for offline/staging.
- Revoke on refund/chargeback; allow transfer.
- Privacy: send only domain, product version, PHP version; document it; allow opt-out for updates.

### Client

- Store license key encrypted at rest if possible.
- Check on admin page load at most once per day; cache.
- Do not block the entire app if the license server is down; degrade gracefully.
- Update: download URL with a short-lived signed token; verify checksum/signature; backup before update; migration after.
- Provide a manual update path (zip upload) for hosts without outbound access.

### Marketplace guard

- If the marketplace provides a guard (e.g., Zhaket Guard), integrate it as one driver, not the only licensing path.
- Do not obfuscate/encode the whole codebase; it breaks debugging and trust.

---

## Phase 10 — Security (OWASP)

- **Auth**: secure sessions, 2FA, rate limits, lockout, no user enumeration.
- **Authorization**: policies/gates on every resource; IDOR tests.
- **CSRF**: framework tokens on every state-changing form; API uses tokens, not cookies alone.
- **XSS**: Blade escapes by default; `{!! !!}` only for sanitized HTML; sanitize rich text with a whitelist.
- **SQLi**: Eloquent/query builder bindings; raw SQL only with bindings.
- **SSRF**: validate outbound URLs; block private IP ranges; allowlist hosts for webhooks.
- **File upload**: MIME + extension + size; store outside public root or with a non-executable handler; random names; image re-encode.
- **Deserialization**: never `unserialize()` user input; use JSON.
- **Secrets**: `.env` outside web root; masked in UI; rotate on leak.
- **Headers**: CSP, HSTS, X-Frame-Options, X-Content-Type-Options, Referrer-Policy.
- **Dependencies**: `composer audit`, `npm audit`, Dependabot/Renovate; pin major versions.
- **Logging**: no passwords/tokens/API keys; redact PII.
- **Backups**: encrypted, offsite, restore tested.
- **Admin path**: optional custom path, IP allowlist, basic auth in front, 2FA.

Threat model the money flows: payment callback replay, coupon abuse, commission manipulation, refund fraud, race conditions on stock/wallet, privilege escalation via mass assignment.

---

## Phase 11 — Performance and scale

- Database indexes on every foreign key, status, date, and search column; `EXPLAIN` slow queries.
- Pagination everywhere; no `all()` on large tables.
- Cache settings/menus/permissions; invalidate on write.
- Queue emails/SMS/exports/imports; workers supervised (Supervisor/systemd).
- Chunk imports/exports (`chunkById`); progress + resume.
- Image optimization; CDN for static assets.
- OPcache + realpath cache; PHP-FPM tuning docs.
- Horizontal scale: sessions/cache in Redis/DB, storage in S3, queue in Redis; document the path.
- Load test the top 3 flows (browse, checkout, login) with k6/Locust; set a target (e.g., 200 req/s on a 2 vCPU VPS).
- Health endpoint: DB, cache, queue, storage, license.

---

## Phase 12 — Deployment and operations

- `docs/INSTALL.md`: shared hosting (cPanel), VPS (Ubuntu + Nginx + PHP-FPM + MySQL + Redis), Docker.
- Cron: `schedule:run` every minute; queue worker via Supervisor.
- Permissions: `storage/` and `bootstrap/cache/` writable; `public/` only web root.
- HTTPS: Let's Encrypt; force HTTPS; HSTS after testing.
- Backups: DB + files; schedule; restore drill.
- Logs: `storage/logs`, rotation; error tracking (Sentry optional).
- Updater: maintenance mode, backup, download, verify, extract, migrate, clear cache, health check, rollback.
- Zero-downtime: symlink releases (Deployer/Envoyer style) or maintenance window.
- Docker: `docker-compose.yml` with app, db, redis, worker, scheduler; document volumes.

---

## Phase 13 — Documentation and marketplace packaging

### Docs

- `INSTALL.md`: requirements, upload, permissions, installer, cron, queue, HTTPS, troubleshooting.
- `ADMIN.md`: every screen, every setting, with screenshots.
- `DEVELOPER.md`: architecture, events, hooks, addon API, coding standards.
- `CHANGELOG.md`: semantic versions, security fixes highlighted.
- `FAQ.md`: common host issues, white screen, 500, queue not running, SMS not sending, gateway callback.
- `LICENSE.md`: your license + third-party licenses.
- Video: 5–15 minutes install + first workflow.

### Marketplace listing

- Title: type + niche + differentiator.
- Screenshots: dashboard, list, form, front end, mobile, RTL.
- Feature list: modules, integrations, multi-language, roles, reports, API, licensing.
- Demo: reset daily; test accounts; no real data.
- Installation service: priced separately; define what is included.
- Support: 6–12 months, 2-hour first response, ticket system.
- Addons: sell modules (Shahkar, members club, SMS, gateways, reports) to increase LTV.
- Price: base 3–8M; addons 0.8–2M; installation 1–3M; customization hourly/project.

### Definition of done

- [ ] Installer works on a clean shared host and a VPS; idempotent; locks after install.
- [ ] `.env.example` complete; no secrets; `APP_DEBUG=false` in production.
- [ ] Auth/roles/permissions tested; 2FA/OTP rate-limited.
- [ ] Payments verified, idempotent, refundable; test mode documented.
- [ ] SMS/email queued, retried, logged; provider abstraction.
- [ ] Admin CRUD, filters, export, audit log.
- [ ] API versioned, documented, rate-limited; webhooks signed.
- [ ] Licensing/update path works offline/gracefully.
- [ ] OWASP checklist passed; dependency audit clean.
- [ ] Migrations from previous 2 versions; rollback tested.
- [ ] Backups/restore tested; health endpoint.
- [ ] Load test on the top 3 flows.
- [ ] RTL/Persian/Shamsi pass.
- [ ] Docs, changelog, license, demo, screenshots complete.

---

## AI workflow rules

1. **Spec + schema + route list first.** No code before the data model and the flows are clear.
2. **Installer and auth first.** Then the primary workflow, then admin, then integrations, then licensing.
3. **One module at a time.** Migrations → models → actions → controllers → views → tests.
4. **Review money and auth code manually.** AI is weakest at race conditions, idempotency, and authorization.
5. **Use AI for:** boilerplate, CRUD, validation, tests, docs, translations, seeders, admin views.
6. **Do not use AI for:** unreviewed payment callbacks, license enforcement, encryption, or SQL with user input.
7. **Keep a decision log.** Why Laravel, why single-tenant, why a queue, why a provider abstraction.

### Prompt contract

```
You are building a standalone marketplace script. Follow the skill `Marketplace Script Engineering`.
Product: <one sentence>; stack: <Laravel/Node>; deployment: <shared/VPS/Docker>.
Deliver: product spec, data model, route list, then implement module <n> only.
Constraints: PHP <version>, MySQL <version>, single-tenant, Iranian gateways/SMS, RTL admin.
Definition of done: installer works, OWASP checklist, payment idempotency, docs, tests.
Ask only for missing provider docs; otherwise state assumptions and proceed.
```

---

## Anti-patterns

- No installer, or an installer that only works on your machine.
- Hardcoding one gateway/SMS provider.
- `APP_DEBUG=true` in production, or a `.env` in the repo.
- Trusting the payment return URL without verification.
- No idempotency on callbacks; double credits.
- Mass assignment without `$fillable`/validation.
- `all()` on large tables; no pagination.
- Storing uploads in `public/` with executable PHP.
- Licensing that phones home and bricks the app when the server is down.
- No migrations, no rollback, no backups.
- Docs that say "contact support" instead of explaining.
- A SaaS multi-tenant platform as a first product.

---

## References

- Laravel docs: https://laravel.com/docs
- Laravel security: https://laravel.com/docs/security
- OWASP Top 10: https://owasp.org/www-project-top-ten/
- OWASP ASVS: https://owasp.org/www-project-application-security-verification-standard/
- 12-Factor App: https://12factor.net/
- PHP The Right Way: https://phptherightway.com/
- RastChin scripts: https://www.rtl-theme.com/category/script/
- Zhaket scripts: https://www.zhaket.com/web/category/script

---

## Skill maintenance

1. Add a dated entry to `CHANGELOG.md`.
2. Put new rules in the correct phase; update the definition of done.
3. Add new providers (gateway/SMS) under the integration phase with a test checklist.
4. Keep pricing/support/marketplace notes current.
5. Never delete a security rule without recording why.
