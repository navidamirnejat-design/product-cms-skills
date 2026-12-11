---
name: Custom CMS — Rails, Phoenix, Spring
description: "Build, audit, and ship bespoke CMS/content applications in Ruby on Rails, Elixir/Phoenix, or Java/Kotlin Spring Boot. Use when asked to build a custom CMS, admin panel, content API, or editorial app in Rails, Phoenix/LiveView, or Spring Boot; to choose between those stacks and Laravel, Next.js, Django, Go, Rust, or .NET; or to review one for auth, authorization, uploads, background jobs, performance, deployment, i18n/RTL, or marketplace packaging. Persian triggers: «سی‌ام‌اس اختصاصی روبی»، «ریلز»، «فونیکس»، «الیکسیر»، «جاوا»، «اسپرینگ بوت»، «پنل ادمین Spring»، «سیستم مدیریت محتوا با Rails»."
---

# Custom CMS — Rails, Phoenix, Spring

These three stacks are viable for a bespoke CMS, but for different reasons. Rails optimizes for conventions and CRUD speed; Phoenix optimizes for real-time and concurrency; Spring Boot optimizes for enterprise integration and long-term support. None of them is the default for an Iranian client project — PHP and TypeScript have larger local talent pools — but each is the right answer in a specific context.

**Baseline (verify):** Rails 8.1.x, Ruby 4.0/3.4; Phoenix 1.8.x, Elixir 1.18+, Erlang/OTP 27+; Spring Boot 4.2.x, Java 25 LTS (or 21 LTS), Kotlin 2.5+.

## When to use this skill

- The team already runs Rails, Phoenix, or Spring and hiring/ops fit matters more than market share.
- You need Rails' conventions and Hotwire for a CRUD-heavy editorial app.
- You need Phoenix LiveView for real-time dashboards, presence, or collaborative editing.
- You need Spring's enterprise integrations, batch processing, or JVM ecosystem.
- You are auditing one of these stacks for security, performance, or deployment.
- You are choosing a custom CMS language and want an honest comparison.

## Decision table

| Need | Rails | Phoenix | Spring Boot |
|---|---|---|---|
| Fast CRUD/admin, small team | **Best** | Good | Slow start |
| Real-time/LiveView, presence | Good (Turbo) | **Best** | WebSocket support, heavier |
| Enterprise integration, batch, JVM | Possible | Possible | **Best** |
| Long-term LTS/compliance | Good | Good | **Best** |
| Iranian hiring pool | Small | Very small | Small-medium |
| Hosting simplicity | Medium (Ruby runtime) | Medium (BEAM release) | Heavy (JVM) |
| Memory footprint | Medium | Low | High |
| Ecosystem for CMS/admin | Mature gems | Smaller | Mature libraries |

**Rule:** choose the stack the team can operate for five years. A custom CMS is a maintenance product, not a one-off build.

---

## Shared non-negotiables

1. **Authorization at the object level**, not only route level. Every mutation checks ownership/tenant.
2. **Tenant/owner comes from the session**, never from a request parameter.
3. **Rich text is untrusted HTML.** Sanitize on write and escape on render.
4. **Uploads never execute.** Validate MIME/size, re-encode images, store private/object storage, serve with safe headers.
5. **Background jobs are supervised.** Email, imports, thumbnails, webhooks, indexing.
6. **Migrations are versioned and reviewed.** No destructive changes without a backup/rollback plan.
7. **Production is boring:** debug off, secrets in env, HTTPS, secure cookies, rate limits, 2FA/SSO.
8. **Backups are restore-tested.** DB + uploads + config.
9. **Dependencies are patched monthly.** Framework + gems/packages/starters.
10. **Persian/RTL and Shamsi dates are acceptance criteria**, not a theme at the end.
11. **A custom CMS is only safer while the attack surface stays small and dependencies are patched.** Otherwise a mature CMS wins.

---

## Ruby on Rails

### Why Rails

Rails is the fastest path from a domain model to a working CRUD admin. Convention over configuration, Active Record, Action Mailer, Active Job, Hotwire/Turbo, and a mature gem ecosystem. It is a strong fit for editorial apps, internal tools, and SaaS back offices.

### Stack baseline

| Layer | Default | Notes |
|---|---|---|
| Ruby | 4.0 or 3.4 | Pin in `.ruby-version` |
| Rails | 8.1.x | Rails 8 defaults: Solid Queue/Cache/Cable |
| Database | PostgreSQL 17 | `jsonb`, full-text, `pg_trgm` |
| Background | Solid Queue or Sidekiq + Redis | Supervised worker |
| Auth | Rails 8 auth generator / Devise | 2FA via `rotp`/`devise-two-factor` |
| Authorization | Pundit or Action Policy | Policy per model/action |
| Admin | Custom controllers + Hotwire, or ActiveAdmin/Avo | Keep admin separate |
| Uploads | Active Storage + S3/MinIO | Variants, private by default |
| Deploy | Kamal 2 + Docker, or Puma + Nginx | Zero-downtime with health checks |
| Tests | Minitest/RSpec + Capybara | Request + policy tests |

### Structure

```
app/
├── controllers/
│   ├── admin/
│   └── ...
├── models/
├── policies/
├── services/
├── jobs/
├── views/
│   ├── layouts/
│   └── admin/
├── javascript/
└── assets/
config/
├── routes.rb
├── database.yml
└── credentials.yml.enc
db/
├── migrate/
└── schema.rb
```

### Modeling and admin

- Use explicit tables + `jsonb` for flexible blocks; avoid serialized YAML for queryable data.
- `has_many`/`has_one`/`has_many :through`; add DB foreign keys and indexes.
- Scopes for tenancy/status; default scope is a footgun—avoid it.
- Admin controllers under `Admin::` namespace, separate layout, separate auth.
- Hotwire/Turbo for fast CRUD without a SPA; Stimulus for small interactions.
- Pagination (`pagy`/`kaminari`), search (`pg_search`/Meilisearch), soft delete (`discard`).

### Auth and authorization

- Rails 8 auth generator for sessions/password reset; or Devise.
- 2FA with `rotp`/`devise-two-factor`; recovery codes; enforce for admins.
- Pundit policies: `authorize record`, `policy_scope` for lists.
- Never trust `current_user` from params; use `Current`/session.
- Rate-limit login/reset (`rack-attack`); lockout after failures.
- API auth: `has_secure_token`/JWT (devise-jwt) with scopes; avoid long-lived tokens.

### Security

- `config.force_ssl = true`; secure cookies; `SameSite=Lax`.
- CSRF: Rails protects by default; do not skip for JSON unless token/API auth.
- Mass assignment: strong parameters; never `permit!`.
- SQL injection: ActiveRecord bindings; audit raw SQL and `order` with user input.
- XSS: ERB autoescapes; audit `raw`, `html_safe`, and sanitize rich text with `Rails::Html::SafeListSanitizer`.
- File uploads: Active Storage validations (`content_type`, size), image re-encode, private service, signed URLs.
- SSRF: `Net::HTTP`/Faraday calls to user URLs need allowlists/private-IP blocking.
- Secrets: Rails credentials or env; never commit `master.key`.
- Headers: CSP, HSTS, `X-Content-Type-Options`, `Referrer-Policy`.
- `config/environments/production.rb`: `config.log_level = :info`, no verbose errors; `config.active_record.dump_schema_after_migration = false` if needed.

### Performance and deployment

- N+1: `includes`/`preload`/`eager_load`; Bullet in dev.
- Indexes on foreign keys, status, slugs, tenant; `EXPLAIN ANALYZE` slow queries.
- Cache: Solid Cache/Redis, fragment caching, HTTP caching; CDN.
- Jobs: Solid Queue/Sidekiq; retries, dead letter, monitoring.
- Assets: Propshaft/importmap or Vite; hashed, compressed, CDN.
- Deploy: Kamal 2/Docker, health checks, migrations as a release step, backups.
- Zero-downtime: rolling containers; run migrations before switch; keep previous image.

### Pitfalls

- `params.permit!` or missing strong params.
- `html_safe` on user content.
- Default scope hiding tenant data.
- N+1 in admin lists.
- Solid Queue not supervised.
- `master.key` committed.
- No 2FA on admin.
- Unbounded exports/imports blocking requests.

---

## Elixir / Phoenix

### Why Phoenix

Phoenix is excellent for real-time, presence, and concurrent workflows. LiveView gives server-rendered interactive UIs without a SPA, with a small client payload. Ecto is a strong, explicit data layer. The BEAM handles many connections gracefully.

### Stack baseline

| Layer | Default | Notes |
|---|---|---|
| Elixir | 1.18+ | Pin in `.tool-versions` |
| Phoenix | 1.8.x | LiveView 1.x |
| Database | PostgreSQL 17 | Ecto + `pg_trgm` |
| Background | Oban | Postgres-backed jobs |
| Auth | `phx.gen.auth` / `mix phx.gen.auth` | 2FA via `nimble_totp` |
| Authorization | Policies/contexts, `Bodyguard` | Object-level checks |
| Admin | LiveView or `Kaffy`/`Backpex` | Keep admin separate |
| Uploads | `Waffle`/`Image` + S3 | Variants, private by default |
| Deploy | `mix release` + Docker | Or Fly.io/Gigalixir |
| Tests | ExUnit + Phoenix.ConnTest | Policy + LiveView tests |

### Structure

```
lib/
├── my_app/
│   ├── accounts/
│   ├── content/
│   ├── cms/
│   └── repo.ex
├── my_app_web/
│   ├── components/
│   ├── controllers/
│   ├── live/
│   └── router.ex
priv/
├── repo/migrations/
└── static/
config/
├── config.exs
├── dev.exs
├── prod.exs
└── runtime.exs
```

### Modeling and admin

- Contexts per domain; keep schemas and business logic inside the context.
- Ecto changesets for validation; `Ecto.Multi` for transactional multi-step writes.
- `many_to_many` with join schemas; indexes and foreign keys in migrations.
- LiveView for admin lists/forms; streams for large lists; pagination.
- Oban for imports, emails, thumbnails, webhooks; unique jobs/idempotency.
- Search: Postgres full-text/`pg_trgm` or Meilisearch.

### Auth and authorization

- `mix phx.gen.auth` for accounts/sessions; `phx.gen.auth` includes password reset/confirmation.
- 2FA with `nimble_totp`; recovery codes; enforce for admins.
- Authorization in contexts: `Content.get_post!(user, id)` scopes by user/tenant.
- Never trust `current_user`/`tenant_id` from params; load from session.
- Rate-limit login/reset with `Hammer`/PlugAttack.
- API auth: `Guardian`/`Phoenix.Token` with scopes; short expiry.

### Security

- `force_ssl`, secure cookies, `SameSite=Lax`.
- CSRF: Phoenix protects forms; APIs need token auth or CSRF exemption with care.
- XSS: HEEx autoescapes; `raw/1` and `Phoenix.HTML.raw` are decisions; sanitize rich text with `HtmlSanitizeEx`.
- SQL injection: Ecto parameterizes; audit `fragment/1` and raw SQL.
- Uploads: validate content type/size, re-encode images, private S3, signed URLs.
- SSRF: `Req`/`Finch` calls to user URLs need allowlists/private-IP blocking.
- Secrets: `runtime.exs` + env; `mix phx.gen.secret`; never commit.
- Headers: CSP, HSTS, `X-Content-Type-Options`, `Referrer-Policy`.
- LiveView: authorize on mount and on every event; don't trust socket assigns from the client.

### Performance and deployment

- Ecto: `preload`, `select`, `limit`, indexes; avoid N+1 in LiveView.
- LiveView streams for large lists; `assign_async` for slow data.
- Cache: ETS/`Cachex`/Redis; HTTP caching/CDN.
- Oban queues with concurrency limits; monitor failures.
- Releases: `mix release`, runtime config, health checks, migrations via `Ecto.Migrator`/release task.
- Deploy: Docker + Fly/Gigalixir/VPS; rolling releases; backups.
- Observability: Telemetry, LiveDashboard (protect it), OpenTelemetry.

### Pitfalls

- Authorizing only on mount, not on events.
- `raw/1` on user content.
- Unbounded LiveView streams.
- Oban not running/queue starvation.
- Runtime config missing → prod boots with dev secrets.
- No 2FA on admin.
- LiveDashboard exposed publicly.
- Ecto migrations with long locks.

---

## Java / Kotlin Spring Boot

### Why Spring

Spring Boot is the enterprise choice: mature security, batch, integration, messaging, and a huge library ecosystem. It is heavier and slower to start than the others, but it is predictable, well-documented, and long-supported. Choose it when the organization already runs JVM, needs compliance/LTS, or integrates with enterprise systems.

### Stack baseline

| Layer | Default | Notes |
|---|---|---|
| Java | 25 LTS (or 21 LTS) | Kotlin 2.5+ optional |
| Framework | Spring Boot 4.2.x | Spring Framework 7 |
| Database | PostgreSQL 17 | JPA/Hibernate or jOOQ |
| Migrations | Flyway or Liquibase | Versioned SQL |
| Security | Spring Security 7 | 2FA via TOTP, SAML/OIDC |
| Auth | Session or OAuth2/OIDC | Separate admin chain |
| Admin | Thymeleaf + HTMX, or a SPA | Avoid exposing Actuator |
| Uploads | S3/MinIO | Validate/re-encode |
| Deploy | Docker + K8s/VPS | Actuator health checks |
| Tests | JUnit 5, Testcontainers, MockMvc | Security tests |

### Structure

```
src/main/java/com/acme/cms/
├── config/
├── security/
├── content/
│   ├── domain/
│   ├── application/
│   ├── infrastructure/
│   └── web/
├── media/
├── tenancy/
└── CmsApplication.java
src/main/resources/
├── db/migration/
├── templates/
└── application.yml
```

### Modeling and admin

- JPA entities for transactional data; DTOs for web; MapStruct/manual mapping.
- Flyway migrations; no `ddl-auto=update` in production.
- Thymeleaf + HTMX for server-rendered admin; or a separate SPA with a scoped API.
- Validation: Jakarta Bean Validation + custom validators.
- Pagination/sorting via Spring Data `Pageable`; cap page size.
- Search: Postgres full-text or Elasticsearch/OpenSearch.

### Auth and authorization

- Spring Security: form login/session for admin, OAuth2/OIDC for SSO.
- 2FA: TOTP (`dev.samstevens.totp`) or WebAuthn; recovery codes.
- Method security (`@PreAuthorize`) + object-level checks in services.
- Tenant context from the authenticated principal, not request params.
- CSRF enabled for session apps; APIs use token auth and stateless config.
- Rate limiting: Bucket4j/Resilience4j + proxy limits.

### Security

- `server.forward-headers-strategy=framework` behind proxies; HTTPS/HSTS.
- Secure cookies (`HttpOnly`, `Secure`, `SameSite`), session fixation protection.
- Mass assignment: DTOs, not entities, in controllers; `@InitBinder` allowlists.
- SQL injection: JPA criteria/parameterized queries; audit native queries.
- XSS: Thymeleaf escapes by default; `th:utext` is a decision; sanitize rich text with OWASP Java HTML Sanitizer.
- Uploads: validate content type/size, re-encode images, private S3, signed URLs.
- SSRF: `RestClient`/`WebClient` calls to user URLs need allowlists/private-IP blocking.
- Secrets: env/Vault; never in `application.yml`.
- Actuator: expose only health/info, secure the rest, separate port.
- Headers: CSP, HSTS, `X-Content-Type-Options`, `Referrer-Policy`, `frame-ancestors`.
- Dependency scanning: OWASP Dependency-Check/Snyk, Spring Boot patch cadence.

### Performance and deployment

- JPA: `@EntityGraph`/fetch joins, projections, `@BatchSize`, avoid N+1; `AsNoTracking` equivalent via read-only transactions.
- Indexes on filters/joins; `EXPLAIN ANALYZE`.
- Cache: Spring Cache + Redis/Caffeine; HTTP caching/CDN.
- Async: `@Async`/virtual threads (Java 25), queues for heavy work.
- Batch: Spring Batch for imports/exports.
- Deploy: Docker, health/readiness probes, Flyway on startup or a job, backups.
- Observability: Micrometer, OpenTelemetry, structured logs, Sentry.

### Pitfalls

- `ddl-auto=update` in production.
- Entities in controllers → over-posting/mass assignment.
- `th:utext` on user content.
- Actuator endpoints public.
- N+1 from lazy loading.
- Missing tenant filter in repositories.
- No 2FA on admin.
- Heavy JVM memory without tuning; slow cold start on serverless.

---

## Cross-cutting: Persian / RTL

- `<html lang="fa" dir="rtl">`, logical CSS, Vazirmatn (self-hosted, subset).
- Shamsi dates in UI, UTC/ISO in DB; tested Jalali libraries per stack:
  - Rails: `jalali`/`persian-calendar` gems.
  - Phoenix: `ex_jalali`/custom conversion; test DST/time zones.
  - Spring: `java.time.chrono.HijrahDate` is not Jalali; use a tested Jalali library or convert at the edge.
- Persian digits for UI; Latin for IDs/prices/technical values.
- Normalize ی/ک and ZWNJ for search.
- Admin translation: check framework locale coverage; budget for missing strings.
- Email/SMS templates: RTL, Persian fonts, plain-text fallback.

## Productization / marketplace notes

- **Rails**: good for vertical SaaS/back-office scripts; package with Docker/Kamal, seeds, docs. Smaller Iranian buyer pool.
- **Phoenix**: niche, real-time products; price higher, support fewer buyers. LiveView reduces frontend cost.
- **Spring**: enterprise/on-prem; longer sales cycles, higher ticket, procurement/compliance. Not a RastChin impulse buy.
- **General**: installer/one-command setup, demo data, `.env.example`, migrations, docs, license/support terms. A custom CMS is a service product; price the maintenance.

## Definition of done

- [ ] Object-level authorization tested for every role/tenant.
- [ ] 2FA/SSO for admins; rate limits on auth.
- [ ] CSRF, secure cookies, HTTPS/HSTS, CSP.
- [ ] Rich text sanitized; uploads validated/re-encoded/private.
- [ ] Background jobs supervised; retries/idempotency.
- [ ] Migrations versioned; backup/restore tested.
- [ ] N+1/indexes/caching reviewed; p95 measured.
- [ ] Persian/RTL/Shamsi verified.
- [ ] Deploy/rollback/health checks documented.
- [ ] Dependencies patched; framework LTS tracked.

## References

- Rails 8 guides: Active Record, Action Mailer, Active Job, Hotwire, security, Kamal.
- Phoenix 1.8 guides: contexts, Ecto, LiveView, auth generators, Oban, releases.
- Spring Boot 4.2 / Spring Security 7 docs: authorization, OAuth2, Actuator, Flyway.
- OWASP Top 10 / ASVS; framework security guides.
