---
name: Custom CMS — Rust
description: "Build, audit, and ship bespoke CMS/content applications in Rust. Use when asked to build a custom CMS, admin panel, API, or content service in Rust with Axum, Actix, Askama, Maud, Leptos, sqlx, Diesel, or SeaORM; or to review one for auth, CSRF, uploads, SQL safety, performance, deployment, or i18n/RTL. Persian triggers: «سی‌ام‌اس اختصاصی راست»، «پنل ادمین Rust»، «بک‌اند راست»، «سیستم مدیریت محتوا با Rust»، «امنیت API راست»."
---

# Custom CMS — Rust

Rust is a good CMS language when the **public content path, media pipeline, or multi-tenant API** is the hard part — not when the hard part is 40 admin CRUD screens. You get memory safety, predictable latency, and a single static binary; you pay with compile times, a thin CMS/admin ecosystem, and framework churn. There is no Filament, Django admin, or Orchard Core for Rust: every list, filter, editor, media library, revision, and permission screen is yours.

**The security rule that governs this skill:** a custom CMS is only safer than a mature CMS while its attack surface stays small and its dependencies stay patched. Add a plugin API, a page builder, public uploads, and five integrations and you have rebuilt WordPress with fewer reviewers. Rust prevents memory bugs; it does not prevent IDOR, SSRF, XSS, or a leaked admin session.

## When to use

- A high-traffic public content API or renderer where p95 latency and memory headroom are measured requirements.
- A media/image/video pipeline, search service, or multi-tenant content backend that feeds web and mobile clients.
- On-premises or regulated deployments that want one static binary, no runtime, and a small container image.
- A security-sensitive content service where a small team can audit every dependency and keep the surface closed.
- Extending an existing Rust product with a small editorial backend, or running on constrained hardware (2 vCPU, 512 MB) without a JVM/Node/PHP runtime.

### When not to build this

| Requirement | Choose instead | Why |
|---|---|---|
| Editors, page builders, plugins, 20 content types | WordPress, Statamic, October, Craft | Years of admin UX you would rebuild badly |
| A 6-week marketing site or normal CRUD back office | WordPress, Astro/Zola, Laravel/Filament, Django admin | Compile time and admin scaffolding eat the budget |
| A team with no production Rust experience | Any mature CMS | Borrow-checker deadlines are not a strategy |
| Need SSO, audit, revisions, media, i18n on day one | Headless CMS + Rust renderer | Buy the admin, own the hot path |

Decision rule: build the Rust CMS only when **at least two** are true — measured performance/memory need, single-binary/on-prem requirement, a genuinely small and closed feature set, a Rust-fluent team, and 24+ months of ownership. Otherwise pair a headless CMS (Payload, Directus, Strapi) with a Rust public service.

## Non-negotiables

1. **Threat model before schema.** Classify data, list actors, write the tenant boundary, and name the admin hostname.
2. **Authorization at two layers:** an extractor/policy for intent, a tenant-scoped query for data. Policy without scoping still leaks via IDOR.
3. **Tenant and owner come from the session or claims**, never from the body, query string, or hidden field.
4. **Every unsafe method has CSRF protection** — forms, JSON, HTMX, and API-cookie routes. `SameSite` is not a CSRF strategy by itself.
5. **Rich text is untrusted HTML.** Sanitize with an allowlist (`ammonia`) on write; templates auto-escape; `|safe` only after sanitizing.
6. **Uploads never execute and never trust the client.** Sniff magic bytes, decode and re-encode images, cap pixels, random names, private storage, safe `Content-Type`/`Content-Disposition`.
7. **Sessions are server-side, rotated on login, revocable, and cookie-flagged** (`__Host-`, Secure, HttpOnly, SameSite=Lax).
8. **No `unwrap()`/`expect()` on a request path.** Map errors to RFC 9457 problem+json without internals.
9. **Migrations are forward-only, embedded, and run as a deploy step** with a Postgres advisory lock — not racing on every replica boot.
10. **Dependencies are pinned and audited.** `Cargo.lock` committed, `--locked` builds, `cargo audit` and `cargo deny` in CI, minimal features.
11. **The admin scope is timeboxed.** If the roadmap needs a page builder, stop and buy a CMS; custom stays safer only while it stays small — no plugin marketplace, no user-supplied templates.

## Stack and version baseline

| Layer | Baseline (Dec 2026) | Notes |
|---|---|---|
| Language | Rust 1.100, edition 2024 | Pin in `rust-toolchain.toml`; MSRV policy in README |
| Web | Axum 0.8.x + tower 0.5 + tower-http 0.6 | Path syntax is `/{id}`; extractors are `async fn`; Actix Web 4 is the alternative, don't mix |
| Templates | Askama 0.14 or Maud 0.27 | Compile-time templates, auto-escaping; HTMX for interactivity |
| Full-stack UI | Leptos 0.8 (SSR + hydration) | Pick only if reactive admin is core; majors break |
| Database | PostgreSQL 17/18 | `timestamptz`, JSONB, row-value keyset pagination, `pg_trgm` |
| Data access | sqlx 0.8 (default), Diesel 2, SeaORM 1 | sqlx async + checked queries + offline cache; Refinery for framework-agnostic migrations |
| Sessions | tower-sessions (current) + Postgres/Redis store | axum-login (matching release) if you need multiple auth backends |
| Passwords | argon2 0.5 (`Argon2id`, 19 MiB/t=2/p=1) | Rehash on login when parameters change |
| CSRF | axum-csrf or a small synchronizer token | Constant-time compare with `subtle` |
| HTML/media | ammonia 4, image 0.25, infer 0.19 | `image` needs explicit `webp/jpeg/png` features |
| Observability | tracing + tracing-subscriber JSON, OTel OTLP | Prometheus metrics via `metrics`/`axum-prometheus` |

```bash
rustup toolchain install 1.100.0 && rustup override set 1.100.0
cargo new --bin cms && cd cms
cargo add axum@0.8 tokio@1 --features tokio/rt-multi-thread,tokio/macros,tokio/signal
cargo add sqlx@0.8 --features runtime-tokio-rustls,postgres,uuid,chrono,migrate
cargo add tower-http@0.6 --features trace,compression-br,timeout,request-id,limit,set-header
cargo add tower-sessions tower-sessions-sqlx-store argon2@0.5 askama@0.14 ammonia@4 image@0.25 infer@0.19 time@0.3
cargo add serde@1 uuid@1 subtle@2 tracing tracing-subscriber redis --features serde/derive,uuid/v7,uuid/serde,redis/tokio-comp
cargo install sqlx-cli --no-default-features --features rustls,postgres
cargo sqlx prepare --workspace     # writes .sqlx/ for offline CI
cargo deny check && cargo audit
```

Pin exact minor versions in `Cargo.toml`, commit `Cargo.lock`, and build with `--locked`. Rust 1.100 is young; verify crate MSRVs before upgrading. Expect 5–15 min clean release builds on an M-series laptop and 20–40 min on a 2 vCPU CI runner — cache `target/` or use `sccache`/`cargo-chef`, and split the workspace so `cargo check -p cms-web` stays fast.

## Architecture and folder structure

A modular monolith as a Cargo workspace, one deployable binary. Boundaries are crates, not microservices.

```text
cms/
├── Cargo.toml                 # workspace, shared lints/profile
├── crates/
│   ├── cms-bin/  cms-web/     # main, config, routers, middleware, errors
│   ├── cms-domain/  cms-store/ # pure types, policies, sqlx queries
│   ├── cms-admin/             # admin routes + Askama/Maud templates
│   └── cms-integrations/      # payment, SMS, storage, mail, search
├── migrations/  templates/    # embedded at compile time
├── static/                    # compiled assets, embedded with rust-embed
├── tests/                     # API, tenancy, auth, upload tests
├── Dockerfile  .env.example  docs/
```

Rules: handlers stay under ~50 lines; SQL lives only in `cms-store`; `cms-domain` has no Axum/sqlx types; transactions belong to a service method; one cheap-clone `AppState` (PgPool, Arc config, Redis, storage, HTTP client); errors implement `IntoResponse` and never leak `sqlx::Error` or backtraces. Build order: config/telemetry → migrations + auth → content schema + revisions → admin CRUD → public renderer → uploads/media → integrations → hardening/load test.

Request path: TLS proxy → `ServeDir`/router → request-id, trace, timeout, body limit, security headers → session → auth/CSRF extractor → handler → service → repository → Postgres/object storage.

## Content modeling

Model the **workflow and relationships**, not the page. A page is a rendering of a content record.

- Write a content inventory: types, fields, relations, owners, lifecycle, publish authority.
- Use explicit tables for core types (`posts`, `pages`, `media`, `users`, `tenants`, `revisions`, `redirects`, `settings`, `audit_events`). JSONB is only for block payloads.
- Structured fields stay typed columns: `tenant_id`, `locale`, `slug`, `status`, `published_at`, `author_id`, `deleted_at`.
- Status is an enum in Rust **and** a `CHECK`; revisions snapshot on publish and every N edits; restoring writes a new revision.
- Slugs are unique per `(tenant_id, locale, slug)`, Unicode-normalized, with a 301 redirect row on change.
- Translations use one row per locale plus `translation_group_id`, with a fallback chain; never duplicate tables per language.
- Soft delete content; hard delete only through a privileged, audited action. Blocks are a closed enum: max 200, depth 2, no HTML/script block.

```sql
CREATE TABLE posts (
    id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id     uuid NOT NULL REFERENCES tenants(id),
    translation_group_id uuid NOT NULL,
    locale        text NOT NULL DEFAULT 'fa' CHECK (locale IN ('fa','en')),
    slug          text NOT NULL,
    title         text NOT NULL CHECK (char_length(title) BETWEEN 1 AND 180),
    body_html     text NOT NULL DEFAULT '',
    blocks        jsonb NOT NULL DEFAULT '[]'::jsonb,
    status        text NOT NULL DEFAULT 'draft'
                  CHECK (status IN ('draft','in_review','published','archived')),
    author_id     uuid NOT NULL REFERENCES users(id),
    published_at  timestamptz,
    deleted_at    timestamptz,
    created_at    timestamptz NOT NULL DEFAULT now(),
    updated_at    timestamptz NOT NULL DEFAULT now(),
    UNIQUE (tenant_id, locale, slug)
);
CREATE INDEX posts_listing_idx
    ON posts (tenant_id, locale, status, published_at DESC, id DESC)
    WHERE deleted_at IS NULL;
```

```rust
#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(tag = "type", rename_all = "snake_case")]
pub enum Block {
    Paragraph { text: String },
    Image { media_id: Uuid, alt: String },
    Cta { label: String, href: String },
}

impl Block {
    pub fn validate(&self) -> Result<(), DomainError> {
        match self {
            Self::Paragraph { text } if text.len() <= 10_000 => Ok(()),
            Self::Image { alt, .. } if !alt.trim().is_empty() && alt.len() <= 300 => Ok(()),
            Self::Cta { label, href } if label.len() <= 80 && href.starts_with("https://") => Ok(()),
            _ => Err(DomainError::InvalidBlock),
        }
    }
}
```

Validate the whole block list on write (count, depth, per-variant limits). Do not rely on serde alone; unknown fields in top-level DTOs use `#[serde(deny_unknown_fields)]`.

## Auth and authorization

- Separate admin and public identities (separate table, or separate routes/hostname); invite-only admins, no public signup.
- Password hashing: Argon2id, OWASP baseline 19 MiB/t=2/p=1; store the PHC string and rehash on login when parameters change.
- Sessions: server-side store, ID rotated on login, idle/absolute timeouts (8 h/7 d), revoked on password/role change; cookie `__Host-cms_sid`, Secure, HttpOnly, SameSite=Lax, Path=/. `__Host-` needs HTTPS — plain name locally.
- CSRF: synchronizer token in the session, `X-CSRF-Token` or hidden `_csrf`, constant-time compare (`self.token.as_bytes().ct_eq(sent.as_bytes())`), plus an Origin check on every unsafe method.
- Authorization: `AdminUser` extractor for intent, a resource check in the service, and `tenant_id` in every by-ID query. Hiding UI is not control.
- Mass assignment: separate create/update DTOs; never deserialize into a DB row; explicit `UPDATE` columns.
- API tokens: store a SHA-256 hash, scope and expire them, never grant admin. Audit auth, role, publish, delete, export, impersonation, and settings changes.

```rust
use time::Duration;
use tower_sessions::{Expiry, SessionManagerLayer, cookie::SameSite};
let store = PostgresStore::new(pool.clone());
store.migrate().await?;
let sessions = SessionManagerLayer::new(store)
    .with_name("__Host-cms_sid")
    .with_secure(true)
    .with_http_only(true)
    .with_same_site(SameSite::Lax)
    .with_path("/")
    .with_expiry(Expiry::OnInactivity(Duration::hours(8)));
// Multi-replica: configure a shared signing key; the default is per-process.
```

```rust
pub async fn login(
    State(state): State<AppState>, session: Session, Form(form): Form<LoginForm>,
) -> Result<Redirect, AppError> {
    let row = sqlx::query_as::<_, LoginRow>(
        "SELECT id, password_hash, tenant_id, role, is_active FROM users
         WHERE lower(email) = lower($1) AND role IN ('admin','editor')",
    )
    .bind(form.email.trim()).fetch_optional(&state.pool).await?;

    // Verify a dummy hash for unknown users to blunt account enumeration.
    let hash = row.as_ref().map(|r| r.password_hash.as_str()).unwrap_or(DUMMY_HASH);
    let parsed = PasswordHash::new(hash).map_err(|_| AppError::Internal)?;
    let ok = Argon2::default().verify_password(form.password.as_bytes(), &parsed).is_ok();

    let Some(user) = row.filter(|u| u.is_active && ok) else {
        tracing::warn!("failed admin login");
        return Err(AppError::InvalidCredentials);
    };
    session.cycle_id().await?; // fixation defence
    session.insert("uid", user.id).await?;
    session.insert("tenant_id", user.tenant_id).await?;
    Ok(Redirect::to("/admin"))
}
```

```rust
pub struct AdminUser(pub CurrentUser);

impl FromRequestParts<AppState> for AdminUser {
    type Rejection = AppError;
    async fn from_request_parts(parts: &mut Parts, state: &AppState) -> Result<Self, Self::Rejection> {
        let session = Session::from_request_parts(parts, state).await?;
        let uid: Uuid = session.get("uid").await?.ok_or(AppError::Unauthorized)?;
        let user = sqlx::query_as::<_, CurrentUser>(
            "SELECT id, tenant_id, role FROM users
             WHERE id = $1 AND is_active AND role IN ('admin','editor')",
        )
        .bind(uid).fetch_optional(&state.pool).await?
        .ok_or(AppError::Unauthorized)?;
        Ok(AdminUser(user))
    }
}
```

```rust
// Tenant scoping is part of the query, not a post-fetch check.
let post = sqlx::query_as::<_, Post>(
    "SELECT id, tenant_id, author_id, status, title FROM posts
     WHERE id = $1 AND tenant_id = $2 AND deleted_at IS NULL FOR UPDATE",
)
.bind(id).bind(actor.tenant_id)
.fetch_optional(&mut *tx).await?
.ok_or(AppError::NotFound)?; // 404 across tenants, not 403
if !actor.can_edit(&post) {
    return Err(AppError::Forbidden);
}
```

Add a two-tenant integration test for every write route: tenant B must receive 404 for tenant A's IDs, and a role-less user must receive 403.

## Security checklist

| Threat | Rust-specific control |
|---|---|
| IDOR / BOLA | `WHERE id = $1 AND tenant_id = $2`; 404 across tenants; resource policy in the service |
| Mass assignment/over-posting | Input DTOs with `deny_unknown_fields`; no `FromRow` inputs; explicit `UPDATE` columns |
| XSS in rich text | Askama/Maud auto-escape; `ammonia` allowlist on write; CSP; `|safe` only after sanitize |
| Unsafe uploads | `infer` magic bytes; `image` decode/re-encode; pixel cap; no SVG; random key; private bucket |
| SSRF | Host allowlist; block private/loopback/link-local/metadata IPs; no redirects; 5 s timeout |
| CSRF/session | Synchronizer token + Origin check + `SameSite=Lax`; `__Host-`, Secure, HttpOnly, rotation, revocation |
| Secrets/debug | Env/secret manager; `secrecy::SecretString`; redacted `Debug`; no internals in responses; `RUST_LOG=info` in prod |
| Admin/rate limits | Separate host, 2FA, VPN/IP allowlist; login 5/15 min/IP+account, reset 3/h, upload 30/h, API 120/min; 429 + `Retry-After` |
| Supply chain | `cargo audit`, `cargo deny check advisories bans licenses sources`; `--locked`; minimal features |
| Multi-tenant leaks | Tenant in session/claims; tenant-prefixed cache and storage keys; tenant in job payloads |
| SQL injection | Bind parameters only; enum-allowlist `ORDER BY`; never `format!` into SQL |

- **Uploads:** serve from a private bucket or non-public directory through an authenticated handler. Client `Content-Type` is a hint, never a fact. Re-encode to strip EXIF/polyglots and cap dimensions before decoding to avoid decompression bombs.
- **SSRF:** any "import from URL", oEmbed, webhook test, or remote image fetch is an SSRF primitive. Resolve DNS, reject `10/8`, `172.16/12`, `192.168/16`, `127/8`, `169.254/16`, `::1`, `fc00::/7`, connect to the resolved IP, disable redirects, 5 s timeout.
- **Rich text:** allowlist `p,h2,h3,strong,em,a,ul,ol,li,blockquote,img`, force `rel="noopener noreferrer"`, block `javascript:`/`data:` URLs, and test `<img onerror=...>`/`<script>`.
- **CSRF/supply chain:** cookie-auth JSON endpoints need the header token too. Rust `build.rs` runs code at build time; review new crates, use `cargo vet` for high assurance, and vendor deps if CI egress is unreliable.
- **Admin:** `admin.example.com` behind 2FA and an optional IP allowlist; rate-limit login at the proxy **and** in the app.

```rust
pub async fn store_image(state: &AppState, tenant: Uuid, bytes: Vec<u8>) -> Result<Uuid, AppError> {
    if bytes.len() > 10 * 1024 * 1024 {
        return Err(AppError::PayloadTooLarge);
    }
    let kind = infer::get(&bytes).ok_or(AppError::UnsupportedMedia)?;
    if !matches!(kind.mime_type(), "image/jpeg" | "image/png" | "image/webp") {
        return Err(AppError::UnsupportedMedia);
    }
    let id = Uuid::now_v7();
    let encoded = tokio::task::spawn_blocking(move || -> Result<Vec<u8>, AppError> {
        let img = image::load_from_memory(&bytes)?;
        if img.width() > 12_000 || img.height() > 12_000 {
            return Err(AppError::UnsupportedMedia); // dimension guard; set decoder Limits too
        }
        let mut out = std::io::Cursor::new(Vec::new());
        img.to_rgb8().write_to(&mut out, image::ImageFormat::WebP)?;
        Ok(out.into_inner())
    }).await.map_err(|_| AppError::Internal)??;
    state.storage.put(&format!("{tenant}/{id}.webp"), encoded, "image/webp").await?;
    Ok(id)
}
```

```rust
const HIT: &str = r#"
local n = redis.call('INCR', KEYS[1])
if n == 1 then redis.call('PEXPIRE', KEYS[1], ARGV[1]) end
return n
"#;

pub async fn rate_limit(
    redis: &redis::Client, key: &str, limit: u64, window: std::time::Duration,
) -> Result<(), AppError> {
    let mut conn = redis.get_multiplexed_async_connection().await?;
    let n: u64 = redis::Script::new(HIT).key(format!("rl:{key}"))
        .arg(window.as_millis() as u64).invoke_async(&mut conn).await?;
    if n > limit {
        return Err(AppError::TooManyRequests { retry_after: window.as_secs() });
    }
    Ok(())
}
```

Use Postgres `pg_advisory_xact_lock` or a Redis counter for distributed limits; in-process `tower_governor` is fine for one replica, not a cluster.

## Performance

- Rust does not fix a bad query. Enable `EXPLAIN (ANALYZE, BUFFERS)` on the top 10 queries and index every predicate/order column.
- Keyset pagination, not `OFFSET`: `WHERE (published_at, id) < ($2, $3) ORDER BY published_at DESC, id DESC LIMIT $4`. Cap page size at 50–100.
- Pool sizing: start `max_connections = 10–20` per replica, `acquire_timeout = 3s`, Postgres `statement_timeout = 5s` for web roles. Put PgBouncer in transaction mode before scaling replicas.
- `sqlx` compile-time queries are a build-time feature, not a runtime cost. Commit `.sqlx/` and set `SQLX_OFFLINE=true` in CI/Docker; otherwise `cargo build` needs a live database.
- Cache settings, menus, and rendered fragments in-process (`moka`) with a version counter; use Redis when multiple replicas must agree. Every key includes tenant + locale + schema version.
- Compress with Brotli/gzip at `tower-http` or the proxy; set `Cache-Control`/ETag for immutable assets; serve `/static` from the binary with `rust-embed` and long-lived hashed filenames.
- Image decode/encode is CPU-bound: use `spawn_blocking` or a worker queue with a semaphore (e.g., `min(cores, 4)`); never block the async runtime with `std::fs`, `reqwest::blocking`, or a `std::sync::Mutex` held across `.await`.
- Profile before micro-optimizing: `cargo flamegraph`, `tracing` spans, `metrics` histograms. Budget: cached public p95 < 100 ms app time, admin p95 < 300 ms, 10–20 queries per admin page.
- Release profile: `lto = "thin"`, `codegen-units = 1`, `strip = true`, `panic = "abort"`; measure binary size and RSS. A 20 MB binary is normal, 200 MB is a dependency problem.

## Persian/RTL and i18n

- `<html lang="fa" dir="rtl">` on the admin and Persian front end; locale from the URL or session, not a guess from `Accept-Language` alone.
- Self-host Vazirmatn variable woff2 in `static/fonts`; `font-display: swap`; subset Arabic + Latin. Do not depend on Google Fonts from Iran.
- CSS logical properties (`margin-inline-start`, `padding-inline`, `inset-inline`) — never `margin-left` for layout direction.
- Store UTC `timestamptz`; display Shamsi. Use ICU4X (`icu_calendar::cal::Persian`) or a well-tested Jalali crate; never store Jalali strings and never hand-roll leap-year math. Timezone `Asia/Tehran` via `chrono-tz` (embedded tzdata, so distroless needs none).
- Separate Persian/Arabic digits for display; keep IDs, API values, slugs, and CSV exports in Latin digits. Explicitly label **Toman vs Rial** — a 10x bug is a support incident.
- Content i18n: `locale` + `translation_group_id`, per-locale slugs, fallback to `fa`, `hreflang` links, locale-aware sitemap. UI strings via a typed enum or `fluent`/`rust-i18n`; no string concatenation for grammar.
- Persian search: normalize ي→ی, ك→ک, آ/ا, diacritics, ZWNJ, and Arabic-Indic digits into a `search_text` column; index with `pg_trgm` GIN. Test with real content, not "سلام دنیا".
- Email/SMS/payments: RTL HTML with inline CSS, Shamsi dates, plain-text fallback; provider traits (`SmsProvider`, `PaymentGateway`) with Kavenegar/Melipayamak/SMS.ir and Zarinpal/Zibal/IDPay drivers. Integer Rial (or explicit Toman), verify callback signature/amount/order, idempotency on authority/transaction ID, redacted payloads.
- Iranian hosting: ArvanCloud/Parspack/HostIran VPS or a nearby region; build in CI (crates.io access is unreliable from some networks), ship a binary or vendor deps. Do not build sanctions circumvention into the product; take legal advice for provider terms.

## Deployment and operations

- Ship one static binary: `x86_64-unknown-linux-musl` with `rustls` (no OpenSSL), migrations and templates embedded, assets via `rust-embed`. Config from env; no config file secrets.
- Multi-stage Docker with `cargo-chef`, then distroless static non-root. The binary must not need a shell, libc, or timezone files.

```dockerfile
FROM rust:1.100-slim AS chef
RUN apt-get update && apt-get install -y --no-install-recommends musl-tools \
    && rustup target add x86_64-unknown-linux-musl && cargo install cargo-chef --locked
WORKDIR /src
COPY . .
RUN cargo chef prepare --recipe-path recipe.json
FROM chef AS build
WORKDIR /src
COPY --from=chef /src/recipe.json .
RUN cargo chef cook --release --target x86_64-unknown-linux-musl --recipe-path recipe.json
COPY . .
RUN cargo build --release --locked --target x86_64-unknown-linux-musl --bin cms

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /src/target/x86_64-unknown-linux-musl/release/cms /usr/local/bin/cms
USER nonroot:nonroot
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/cms"]
```

- Graceful shutdown: listen for SIGTERM/SIGINT, stop accepting, drain in-flight requests, then cancel background tasks.

```rust
let listener = tokio::net::TcpListener::bind(("0.0.0.0", 8080)).await?;
axum::serve(listener, app.into_make_service_with_connect_info::<SocketAddr>())
    .with_graceful_shutdown(shutdown_signal(cancel.clone())).await?;
cancel.cancel();
tasks.close().await; // tokio-util TaskTracker
```

- Migrations: run `sqlx migrate run` as a release job (or `sqlx::migrate!().run()` in a one-shot init container) under `pg_advisory_lock`; back up first; expand/contract for zero downtime. Never let every replica migrate at boot.
- Health: `/healthz` liveness (process only), `/readyz` DB + migration version + storage write; keep details off the public internet. `tower-http` `TimeoutLayer` for request budgets; set proxy `terminationGracePeriodSeconds` above the drain time.
- Observability: JSON logs with request ID, tenant ID, route, status, latency (no PII/tokens); OTel traces to an OTLP collector; Prometheus histograms; alerts on 5xx rate, p95, pool saturation, migration drift, disk > 85%.
- Proxy: Caddy/Nginx terminates TLS, enforces body size and timeouts, adds HSTS. Configure trusted proxy IPs (`axum-client-ip`) — otherwise every request shares the proxy IP and rate limits break.
- Backups: Postgres PITR/WAL or nightly `pg_dump` + object-storage versioning; restore drill quarterly; document RPO/RTO.
- Releases: build amd64 + arm64 in CI, produce an SBOM (`cargo cyclonedx`), sign the image, publish checksums, keep the previous binary for rollback. Read Axum/tower-sessions/sqlx changelogs; minors can break traits and cookie key wiring.

## Admin panel/editor UX

- Default to **server-rendered Askama/Maud + HTMX**. It keeps the binary small, works without a JS build, and is fast on Iranian mobile networks. Choose Leptos only when the editor is genuinely app-like and the team knows its SSR/hydration model.
- Navigate by task (Content, Media, Taxonomy, People, Settings, Integrations, Reports), not by database table. Lists need search, query-string filters, saved views, sort allowlist, bulk actions, streamed CSV, and pagination.
- Editor: title/slug preview, status, schedule, locale tabs, SEO fields, revision diff/restore, preview token, unsaved-changes warning, publish checklist.
- Autosave drafts every 10–20 s as an idempotent revision; explicit Publish; optimistic concurrency (`updated_at`/version) so two editors do not silently overwrite each other.
- Media: alt text required, dimensions, variants, usage count, replace-in-place, no orphans. Forms: server validation with field errors, old input, CSRF token, disabled submit, and `422` returning the form fragment for HTMX.
- Permissions-aware UI **and** server enforcement. Hiding a button is not authorization.
- Scope discipline: no page builder, no WYSIWYG from scratch, no real-time co-editing before product-market fit. Use a proven editor (TipTap/ProseMirror) and sanitize its HTML server-side.

## Build vs buy

| Option | Pick when | Cost | Admin UX | Ops burden |
|---|---|---|---|---|
| WordPress/Statamic/October/Craft | Content site, editors, plugins | Low–medium | Mature | Low–medium |
| Headless CMS + Rust renderer | You need an admin now, Rust for the hot path | CMS subscription/ops | Mature | Medium |
| Axum + Askama/Maud | Small closed CMS, perf/on-prem, Rust team | Build + forever maintenance | You own it | High |

Rule: if more than half the work is CRUD/admin, buy the admin and keep Rust for the API. If the content workflow itself is the product and you can fund two years of maintenance, build. A hybrid — Directus/Payload admin, Rust public service and image pipeline — is usually the honest answer; a static Astro/Zola site wins when there is no workflow at all.

## Marketplace/productization notes

- RastChin/Zhaket buyers expect PHP and cPanel. A Rust CMS is an agency/enterprise/on-prem product; do not market it as a shared-host script.
- Product forms: vertical content API appliance (Docker), high-performance headless backend, media pipeline, on-prem CMS for regulated clients, license/update server, search service.
- Price the deployment, not the framework: 10–30M toman for a vertical starter with docs, seed, Docker, migrations, and one deployment; maintenance 15–25%/year. Custom projects priced by scope.
- Deliverables: prebuilt `x86_64`/`aarch64` musl binaries, Docker image, `.env.example`, `cms admin create` CLI, seed data, embedded migrations, health endpoints, backup script, Persian docs, changelog, SBOM, checksums.
- Licensing: Ed25519-signed license file with domain/instance/expiry, public key embedded, offline grace 14–30 days, never brick when the license server is down, no PII in checks. Source escrow optional.
- Selling source? Include `rust-toolchain.toml`, `Cargo.lock`, build docs, CI, and marketplace acceptance checks (clean Linux build, `--locked`, vendored deps or a mirror, no proprietary assets). Rust source without toolchain knowledge becomes a support burden; offer a supported binary or a managed deploy.
- Demo: nightly reset, seeded Persian content, no secrets, `noindex`, rate-limited, separate database. Support: Rust talent is scarce; sell a maintenance plan — framework minors and advisories are your responsibility.
- Marketplace acceptance: clean Linux build with `--locked`, vendored deps or a mirror, no proprietary assets, license file, screenshots, Persian install guide.

## Common pitfalls

- Choosing Rust for the admin, then rebuilding Filament badly for three months.
- `unwrap()`/`expect()` in handlers; one panic kills a connection and leaks a 500.
- `sqlx::query(&format!("... {sort}"))` — SQL injection through a sort/filter parameter.
- One forgotten `tenant_id` in a query or cache key; a cross-tenant leak.
- CSRF only on HTML forms; JSON/HTMX endpoints remain vulnerable.
- Rich text rendered with `|safe` without `ammonia`; stored XSS from a phished editor.
- `sqlx::query!` builds locally but fails in CI because `.sqlx/` was not committed.
- Migrations run on every replica boot with no advisory lock; staging/production drift.
- Assuming memory safety equals application security. IDOR/SSRF/XSS are logic bugs.
- An admin panel on the public hostname with no 2FA and no rate limit.
- A "small" CMS that grows a plugin API and 30 crates with no patch owner — now it is less safe than WordPress.

## Definition of done

- [ ] Threat model, data classification, tenant boundary, and admin hostname documented.
- [ ] `cargo fmt --check`, `cargo clippy -- -D warnings`, `cargo test`, `cargo audit`, `cargo deny check`, and `cargo build --locked` pass in CI.
- [ ] Argon2id hashing, 2FA for admins, login/reset/OTP rate limits, no user enumeration.
- [ ] Sessions server-side, rotated, revocable; `__Host-`/Secure/HttpOnly/SameSite verified; CSRF + Origin check on every unsafe method.
- [ ] Policies + tenant-scoped queries on every resource; two-tenant tests return 404, not 403; DTOs reject unknown fields; no mass assignment.
- [ ] Rich text sanitized with `ammonia`; `<script>`/`onerror` tests fail safely; CSP/HSTS/nosniff configured.
- [ ] Uploads sniffed, decoded/re-encoded, pixel-capped, private, non-executable, served with safe headers.
- [ ] SQLx offline cache committed; migrations forward-only, advisory-locked, restore drill passed.
- [ ] Top queries `EXPLAIN`-reviewed; keyset pagination; no blocking in async; p95 budgets met.
- [ ] RTL admin, Vazirmatn self-hosted, Shamsi display, Toman/Rial labels, Persian validation.
- [ ] Graceful shutdown drains requests and tasks; `/healthz` + `/readyz` live.
- [ ] Distroless non-root image, SBOM/checksums, secrets from env, no debug logging; backup + restore tested with documented RPO/RTO.
- [ ] Admin UX: revisions, preview, schedule, media alt text, publish checklist.
- [ ] Docs: install, env, admin guide, editor guide, upgrade, backup, incident contacts.
- [ ] If sold: binaries/Docker, license with offline grace, demo reset, support SLA, no secrets in the package.

## References

- Rust book: https://doc.rust-lang.org/book/ · Axum: https://docs.rs/axum/latest/axum/
- tower-sessions: https://docs.rs/tower-sessions/latest/tower_sessions/ · sqlx: https://docs.rs/sqlx/latest/sqlx/
- Askama: https://docs.rs/askama/latest/askama/ · Maud: https://docs.rs/maud/latest/maud/
- ammonia (HTML sanitizer): https://docs.rs/ammonia/latest/ammonia/
- ICU4X calendar: https://docs.rs/icu_calendar/latest/icu_calendar/
- OWASP Top 10: https://owasp.org/www-project-top-ten/ · ASVS: https://owasp.org/www-project-application-security-verification-standard/
- OWASP File Upload: https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html · SSRF: https://cheatsheetseries.owasp.org/cheatsheets/Server_Side_Request_Forgery_Prevention_Cheat_Sheet.html
- Vazirmatn: https://github.com/rastikerdar/vazirmatn · RastChin: https://www.rtl-theme.com/category/script/ · Zhaket: https://www.zhaket.com/web/category/script
