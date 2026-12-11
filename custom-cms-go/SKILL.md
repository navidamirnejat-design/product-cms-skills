---
name: Custom CMS — Go
description: "Build, audit, and ship bespoke CMS/content applications in Go. Use when asked to build a custom CMS, admin panel, API, internal tool, or content service in Go with net/http, chi, Echo, templ, HTMX, sqlc, pgx, or S3; or to review one for auth, CSRF, uploads, SQL safety, performance, deployment, or RTL/i18n. Persian triggers: «سی‌ام‌اس اختصاصی گو»، «پنل ادمین Go»، «بک‌اند گولنگ»، «سیستم مدیریت محتوا با Go»، «امنیت API گو»."
---

# Custom CMS — Go

Go is excellent for the content runtime and poor for “I need an admin panel by Friday”. There is no WordPress, Craft, or Payload equivalent in Go: no mature editor, media library, revisions UI, or plugin ecosystem. You will build the admin, and the admin is usually 60–70% of the project.

Use Go when the content service is API-first, the team already runs Go, the deployment must be a single binary, or the admin is an internal tool with a small, known set of screens. Pair Go with Directus or Payload when editors need a rich CMS and you need a Go service for the domain logic. Be honest about which product you are building: an app with a content backend, or a CMS whose admin is the product.

## When to use this skill

- A content API or headless backend in Go with a separate frontend (Next.js, Astro, mobile).
- An internal admin/tool where Go is the house language and the screens are bounded.
- A high-throughput content service, webhook receiver, or multi-tenant API.
- A single-binary, low-memory deployment on a VPS or in Docker.
- Auditing an existing Go CMS/API for auth, SQL safety, uploads, or tenancy.
- Productizing a vertical content service for agencies or technical buyers.

**Do not use Go when:** non-technical editors need revisions, preview, media, roles, and a page builder on day one; the job is a marketing site with a two-week deadline; or you need a plugin marketplace. Use WordPress, Statamic, Craft, or Payload/Directus. Pairing Go with Directus/Payload as the admin is a valid hybrid, not a defeat.

| What Go buys | What it costs |
|---|---|
| Single static binary, fast start, low memory | Every admin screen is yours to build |
| `net/http` + `html/template`/templ auto-escaping | No CMS editor, media library, or revisions UI |
| Strong stdlib and a small dependency graph | Rich text, blocks, preview, and RTL admin are custom work |

Rule: budget 2–4× the admin UI time you would spend in Payload. The backend is cheap; the admin is the project.

## Non-negotiables

1. **Escape by default.** `html/template` and templ auto-escape; `template.HTML` and `templ.Raw` are allowed only for content sanitized on the server.
2. **Parameterized SQL only.** sqlc/pgx or `database/sql` placeholders; no `fmt.Sprintf` into a query; allowlist sort and filter columns.
3. **Authorize every admin route.** Deny by default; RBAC check in middleware and tenant scoping in the query.
4. **Tenant comes from the session/context**, never from a query string, path, or JSON body.
5. **CSRF on every cookie-auth mutation**, including HTMX forms; SameSite alone is not enough.
6. **Secure sessions.** 32-byte random token, hash at rest, `HttpOnly`, `Secure`, `SameSite=Lax`, `__Host-` prefix, rotate and revoke.
7. **Argon2id** with tuned parameters; never MD5/SHA/bcrypt cost 4; constant-time verification.
8. **Uploads are hostile.** Cap the body, sniff MIME, decode images, re-encode, random keys, private bucket, no SVG.
9. **Server timeouts and graceful shutdown.** Never `http.ListenAndServe` with a bare `http.Server`.
10. **Versioned migrations** applied as a separate job; no auto-migrate at boot in a multi-instance deployment.
11. **Structured logs and a small supply chain.** `slog`, request IDs, no secrets/PII; `go mod verify`, `govulncheck`, pinned modules.
12. **Persian/RTL and Shamsi dates are acceptance criteria**, not a later theme.
13. **A custom CMS is only safer while the attack surface stays small and dependencies are patched.** Otherwise a mature CMS wins on disclosed-and-fixed vulnerabilities.

## Stack and version baseline

| Layer | Default | Notes |
|---|---|---|
| Language | Go 1.27 | Pin `toolchain` in `go.mod`; `GOTOOLCHAIN=local` in CI |
| Router | stdlib `net/http` ServeMux; chi v5 for larger apps | Method + wildcard patterns: `GET /posts/{slug}`; Echo v4 only if the team already uses it |
| Templates | templ 0.3.x + HTMX 2.x | Or `html/template` for simple pages/email; templ compiles to Go |
| Database | Postgres 17/18 | pgx v5 pool; sqlc 1.30+ for typed queries; sqlx for dynamic reports only |
| Migrations | goose v3 or Atlas | Embed SQL, run as `cmd/migrate`; Atlas for declarative schemas |
| Sessions / cache | scs v2 + Redis 8 | Postgres for low traffic; `gorilla/sessions` only for signed flash cookies |
| Auth | `x/crypto/argon2` + `pquerna/otp` | Argon2id PHC string; TOTP for every admin; hashed recovery codes |
| Storage | aws-sdk-go-v2 S3 / MinIO | Presigned POST with size/type conditions |
| Validation | `go-playground/validator` v10 or handwritten | JSON decoder with `DisallowUnknownFields` |
| Logging | `log/slog` JSON | Request ID, tenant ID, no secrets/PII |
| CSS | Tailwind 4 standalone CLI | Build at release; no Node at runtime |
| Tests | `testing`, `httptest`, testcontainers-go | `go test -race ./...`; Playwright only for critical editor flows |
| Deploy | distroless static image / systemd | `CGO_ENABLED=0`, single binary, Caddy or Nginx TLS |

Rules: stdlib + chi unless you need Echo's binding; do not mix routers; do not add GORM when sqlc gives readable SQL; keep the dependency graph small and pinned; `go mod tidy` must produce no diff in CI.

## Architecture and folder structure

```text
acme-cms/
├── cmd/
│   ├── server/main.go          # wiring, graceful shutdown
│   ├── migrate/main.go         # goose/atlas up/down
│   └── admin/main.go           # create-admin, rotate keys
├── internal/
│   ├── config/                 # env parsing + validation
│   ├── http/
│   │   ├── middleware/         # auth, csrf, ratelimit, recover, requestid
│   │   └── admin/              # posts, media, users, settings handlers
│   ├── content/                # domain: posts, pages, blocks
│   ├── auth/                   # sessions, passwords, rbac, invites
│   ├── media/                  # presign, finalize, derivatives
│   ├── tenancy/                # tenant from session, scoping helpers
│   └── audit/                  # append-only audit log
├── db/
│   ├── migrations/             # goose .sql, embedded
│   ├── queries/                # sqlc .sql
│   └── sqlc/                   # generated code, committed
├── web/
│   ├── templates/              # templ components + generated _templ.go
│   └── static/                 # built CSS, fonts, HTMX; assets/ for source
├── tests/                      # integration, tenancy, e2e
├── Dockerfile
├── go.mod
└── .env.example
```

Rules:

- `cmd/` only wires; no business logic.
- `internal/http` depends on domain packages; domain never imports HTTP.
- SQL lives in `db/queries`; handlers call repositories, never `db.Query` inline.
- Context carries request ID, session, and tenant. Never put a DB handle or mutable request data in it.
- Compile templ in CI and fail on a dirty diff; `go:embed` migrations, templates, and static assets.
- Feature slices by domain (content, media, auth, tenancy), not junk drawers (`models`, `services`, `utils`).

## Content modeling

- Tables, not EAV. Start with `posts`, `pages`, `blocks` (JSONB), `media`, `revisions`, `terms`, `post_terms`, `redirects`, `settings`, `audit_log`.
- Every document: `id uuid`, `tenant_id`, `locale`, `slug`, `status`, `published_at`, `created_by`, `updated_at`, `deleted_at`, `version`.
- `status` is a Postgres enum or a checked text column (`draft`, `in_review`, `published`, `archived`), never a boolean.
- Revisions are append-only rows (`document_id`, `snapshot jsonb`, `created_by`, `created_at`). Restore writes a new revision; it does not delete history.
- Draft/publish is status + `published_at`; public queries filter published + due; preview uses a signed token scoped to document + tenant + expiry, bypasses only with `post:read`, and sends `noindex`.
- Blocks: a closed union (`paragraph`, `image`, `cta`, `gallery`), validated on write, max depth 2 and max 200 blocks, no arbitrary HTML/script block.
- Localization: one row per locale with a `translation_group_id`, or JSONB only for short settings. Do not create `posts_fa`/`posts_en`.
- Slugs: unique partial index on `(tenant_id, locale, slug) WHERE deleted_at IS NULL`; normalize, transliterate, and reserve system words.
- Taxonomies use `terms` + `post_terms`; settings are a typed struct validated on write. Never comma-separated strings or client-invented keys.
- Search uses a generated `tsvector` with a GIN index and a Persian normalization function, or Meilisearch.

```sql
-- db/queries/posts.sql
-- name: ListPublishedPosts :many
SELECT id, slug, title, locale, published_at
FROM posts
WHERE tenant_id = $1 AND status = 'published' AND locale = $2
  AND ($3::timestamptz IS NULL OR published_at < $3)
ORDER BY published_at DESC, id DESC
LIMIT $4;
```

```go
tenantID, ok := tenancy.From(r.Context()) // set by auth; never read from the query string
if !ok { http.Error(w, "tenant", http.StatusForbidden); return }
rows, err := q.ListPublishedPosts(r.Context(), db.ListPublishedPostsParams{
	TenantID: tenantID, Locale: locale, Limit: 20,
	Cursor: pgtype.Timestamptz{Time: cursor, Valid: !cursor.IsZero()},
})
```

## Auth and authorization

- Separate `admin_users` from public users. Invite-only; no self-signup; no shared accounts.
- Argon2id with 64 MiB, t=3, p=2 as a starting point; tune to 100–500 ms on the target hardware and cap login concurrency.
- Sessions: 32-byte random token, store SHA-256 at rest (Postgres or Redis via scs), rotate on login and privilege change, revoke all on password reset.
- Roles: owner, admin, editor, author, translator, viewer; permissions are verbs (`post:publish`). Auth middleware loads the session/user, authorization middleware checks the permission before the handler.
- By-ID lookups include `tenant_id`; return **404** for another tenant's row, not 403.
- Login rate limit per IP and per account; identical error and timing for unknown user/wrong password; password reset token 32 bytes, 30 minutes, single use, hashed at rest.
- API keys are `prefix.secret`, hashed, scoped, expiring, never admin. Audit actor, action, entity/diff, IP, UA, request ID.

```go
// internal/http/middleware/rbac.go
type Permission string
func Require(perm Permission, next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		u, ok := auth.UserFrom(r.Context())
		if !ok { http.Redirect(w, r, "/login", http.StatusSeeOther); return }
		if !u.Can(perm) {
			http.Error(w, "forbidden", http.StatusForbidden)
			return
		}
		next.ServeHTTP(w, r)
	})
}
func (u *User) Can(p Permission) bool {
	for _, g := range u.Grants {
		if g == "*" || g == string(p) { return true }
		if strings.HasSuffix(g, ":*") && strings.HasPrefix(string(p), strings.TrimSuffix(g, "*")) { return true }
	}
	return false
}
```

```go
// internal/auth/password.go — store the PHC string; verify in constant time
func HashPassword(pw string) (string, error) {
	salt := make([]byte, 16)
	if _, err := rand.Read(salt); err != nil { return "", err }
	key := argon2.IDKey([]byte(pw), salt, 3, 64*1024, 2, 32)
	return fmt.Sprintf("$argon2id$v=19$m=65536,t=3,p=2$%s$%s", b64(salt), b64(key)), nil
}
// internal/auth/session.go — use "session" + Secure=false only in local dev
func SetSession(w http.ResponseWriter, token string) {
	http.SetCookie(w, &http.Cookie{
		Name: "__Host-session", Value: token, Path: "/",
		HttpOnly: true, Secure: true, SameSite: http.SameSiteLaxMode,
		MaxAge: 7 * 24 * 60 * 60,
	})
}
```

## Security checklist

A custom Go CMS is only safer than a mature CMS while the attack surface stays small, dependencies are patched, and an owner exists. A forgotten `WHERE tenant_id` is a breach; a stale CMS with a disclosed CVE is worse.

| Threat | Control |
|---|---|
| IDOR / BOLA | Tenant-scoped queries, 404 across tenants, permission check before load; test with two tenants |
| Mass assignment | Decode into an explicit DTO with `DisallowUnknownFields`; allowlist update columns; never bind JSON to a DB struct |
| XSS in rich text | templ/`html/template` auto-escape; sanitize HTML with bluemonday on write and read; CSP; prefer structured JSON |
| Unsafe uploads | `http.MaxBytesReader`, `DetectContentType`, image decode/re-encode, strip EXIF, no SVG, private bucket, `Content-Disposition` |
| SSRF | Webhook/import URLs: require https, resolve and reject private/loopback/link-local/metadata IPs, re-check redirects, timeout |
| CSRF / session | Session-bound token plus Origin/Sec-Fetch-Site check; SameSite=Lax; `__Host-` cookie, HttpOnly, Secure, server-side store, rotation, revocation |
| Secrets / debug | Env or secret manager, never flags/logs; no public `pprof`, no stack traces, no verbose SQL errors; `recover` logs and returns 500 |
| Admin / rate limits | Separate host, VPN/Cloudflare Access, 2FA, no signup; login 5/min/IP + 10/hour/account, reset 3/hour, upload 20/hour, API 60/min/IP, 429 |
| Go supply chain | `go mod verify`, `govulncheck ./...`, `GOFLAGS=-mod=readonly`, pinned modules, review new deps, rebuild base images |
| Multi-tenant leaks | Tenant from context only; repository signature requires tenant; RLS as defense; tenant-prefixed cache/object keys |
| SQL injection | sqlc/pgx placeholders; no `fmt.Sprintf`; allowlist `ORDER BY`; escape `%`/`_` in LIKE |
| Webhooks / headers | HMAC-SHA256, timestamp tolerance, replay protection; CSP with nonces, HSTS, `nosniff`, `Referrer-Policy`, `Permissions-Policy` |

```go
// internal/http/middleware/csrf.go
func CSRF(appURL string, next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Method == http.MethodGet || r.Method == http.MethodHead { next.ServeHTTP(w, r); return }
		c, err := r.Cookie("__Host-csrf")
		token := r.Header.Get("X-CSRF-Token")
		if token == "" { token = r.FormValue("csrf_token") }
		if err != nil || subtle.ConstantTimeCompare([]byte(c.Value), []byte(token)) != 1 {
			http.Error(w, "csrf token mismatch", http.StatusForbidden)
			return
		}
		if o := r.Header.Get("Origin"); o != "" && o != appURL {
			http.Error(w, "origin mismatch", http.StatusForbidden)
			return
		}
		next.ServeHTTP(w, r)
	})
}
```

Bind the CSRF cookie to the session, not just to a random value; on shared domains an attacker who can set cookies can otherwise double-submit their own token. Go 1.25+ `http.NewCrossOriginProtection()` is a useful additional layer, not a replacement for a token on older clients.

```go
// internal/platform/ratelimit.go
var allow = redis.NewScript(`local n=redis.call('INCR',KEYS[1]) if n==1 then redis.call('PEXPIRE',KEYS[1],ARGV[1]) end return n`)
func (l *Limiter) Allow(ctx context.Context, key string, limit int, window time.Duration) (bool, error) {
	n, err := allow.Run(ctx, l.rdb, []string{"rl:" + key}, window.Milliseconds()).Int64()
	if err != nil { return false, err }
	return n <= int64(limit), nil
}
```

```go
// internal/media/presign.go
func (s *Store) Presign(ctx context.Context, tenantID, contentType string, size int64) (string, map[string]string, error) {
	key := fmt.Sprintf("tenants/%s/incoming/%s", tenantID, uuid.NewString())
	req, err := s.presign.PresignPostObject(ctx, &s3.PutObjectInput{
		Bucket: aws.String(s.bucket), Key: aws.String(key),
	}, func(o *s3.PresignPostOptions) {
		o.Expires = 5 * time.Minute
		o.Conditions = []any{
			[]any{"content-length-range", 1, size},
			[]any{"eq", "$Content-Type", contentType},
		}
	})
	if err != nil { return "", nil, err }
	return req.URL, req.Values, nil
}
```

Finalize after upload: `HeadObject`, verify size/type/tenant, decode and re-encode images, write the media row, delete on mismatch. The browser posts `Values` plus `Content-Type` and the `file` field last; never trust the filename or MIME.

## Performance

- Size the pgx pool: max open ≈ 4× vCPU, bounded idle, lifetime under the pooler/Postgres timeout; PgBouncer for many app instances.
- Indexes: `(tenant_id, status, published_at DESC)`, unique `(tenant_id, locale, slug)`, GIN on `tsvector`, every FK used in joins. Read `EXPLAIN (ANALYZE, BUFFERS)`.
- Keyset pagination (`WHERE (published_at, id) < ($1, $2)`), not `OFFSET` on large tables; cap page size.
- Batch queries with `pgx.Batch` or `unnest`; project only needed columns; no `SELECT *`.
- Cache public pages with `ETag`/`Cache-Control` + a CDN; Redis for sessions/limits; hashed static assets, Brotli/gzip, immutable caching.
- Concurrency: `errgroup` with limits, context timeouts on outbound calls, no leaks, `-race` in CI; set `GOMEMLIMIT` ~80% of the container; `pprof` behind admin.
- Load test with k6/hey: cached p95 < 100 ms, DB-backed p95 < 300 ms; alert on slow queries and error rate.

## Persian / RTL and i18n

- `<html lang="fa" dir="rtl">` in the templ layout; use logical CSS (`margin-inline-start`, `padding-inline-end`), not left/right.
- Vazirmatn variable, self-hosted in `web/static/fonts`, `font-display: swap`, subset Arabic + Latin; preload one file; fallback Tahoma.
- Store `timestamptz` UTC, display `Asia/Tehran`; use `github.com/jalaali/go-jalaali` for Shamsi, never hand-rolled leap years. Admin dates are Shamsi, API/JSON is ISO-8601 UTC.
- Numbers with `golang.org/x/text/message` and `language.Persian`; IDs, API values, and CSV exports stay Latin.
- Persian typography: line-height 1.8, no letter-spacing, `text-align: start`, ZWNJ (نیم‌فاصله) in labels and validation messages.
- Mixed direction: `<bdi>` or `dir="ltr"` for URLs, code, emails; `dir="auto"` for user-generated titles.
- Search normalization: ی/ي, ک/ك, آ/ا, diacritics, ZWNJ, Persian/Arabic digits; normalize at write and query time in one function.
- i18n: `x/text/language` + `message.Printer`, message files embedded with `go:embed`, locale in the URL or `Accept-Language`, explicit fallback chain.
- Email/SMS: RTL HTML with inline CSS, Shamsi dates, plain-text fallback. Abstract Zarinpal/Zibal and Kavenegar/Melipayamak behind interfaces with timeouts, retries, and idempotency.

## Deployment and operations

- One binary: `CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o bin/server ./cmd/server`; embed templates, static assets, and migrations.
- Docker multi-stage: `golang:1.27` builder → `gcr.io/distroless/static-debian12:nonroot`; copy CA certs and tzdata; `USER nonroot`; `EXPOSE 8080`.
- Migrations run as `./migrate up` in a release job with an advisory lock, after a backup. Never race multiple app instances at boot.
- Config from env, validated at startup; `.env.example` complete; secrets never baked into the image or passed as CLI flags.
- Server timeouts: `ReadHeaderTimeout` 5s, `ReadTimeout` 15s, `WriteTimeout` 30s, `IdleTimeout` 60s, `MaxHeaderBytes` 1 MB; on SIGTERM stop accepting, drain 15–30s, close DB/Redis.
- Reverse proxy (Caddy/Nginx) terminates TLS, sets body limits, and forwards `X-Forwarded-For`; trust that header only from the proxy.
- Postgres: managed or self-hosted, PITR, nightly dump + WAL, restore drill; object storage versioned and private.
- Observability: `slog` JSON to stdout, request ID, Sentry/OTel, `/healthz` (process) and `/readyz` (DB, Redis, S3), Prometheus optional.
- Deploy blue/green or rolling; keep the previous binary and a backward-compatible migration path; systemd `Restart=on-failure` or Docker restart policy.
- Iran hosting: Go runs well on a VPS but not on shared hosting. Node hosting is less common than PHP, and Go is less common still; assume Docker/systemd, a 1–2 GB VPS, and a CDN. Patch weekly with `govulncheck`, Dependabot/Renovate, and rebuild on Go patch releases.

```go
func main() {
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()
	srv := &http.Server{
		Addr: ":8080", Handler: router(),
		ReadHeaderTimeout: 5 * time.Second, ReadTimeout: 15 * time.Second,
		WriteTimeout: 30 * time.Second, IdleTimeout: 60 * time.Second,
	}
	go func() {
		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) { slog.Error("listen", "err", err); os.Exit(1) }
	}()
	<-ctx.Done()
	shutdown, cancel := context.WithTimeout(context.Background(), 15*time.Second)
	defer cancel()
	_ = srv.Shutdown(shutdown)
}
```

```bash
go install github.com/sqlc-dev/sqlc/cmd/sqlc@latest
go install github.com/a-h/templ/cmd/templ@latest
go install github.com/pressly/goose/v3/cmd/goose@latest
templ generate && sqlc generate
goose -dir db/migrations postgres "$DATABASE_URL" up
CGO_ENABLED=0 go build -trimpath -o bin/server ./cmd/server
go test -race ./... && govulncheck ./...
docker build -t acme-cms:$(git rev-parse --short HEAD) .
```

## Admin panel / editor UX

- templ + HTMX: server-rendered lists and forms, partial swaps, no SPA. Core create/edit works without JavaScript; HTMX adds speed.
- Layout: sidebar (content, media, users, settings), breadcrumbs, search, locale switcher, RTL. List: server-side pagination/filter/sort, saved views, bulk publish/unpublish, inline status toggle, empty states.
- Editor: explicit save plus autosave debounce, optimistic locking with `version`, conflict warning, preview link, revision list/diff/restore, schedule, SEO fields.
- Blocks: build a small block picker with server-rendered fields per block, or embed TipTap/ProseMirror and store JSON. Do not build a full page builder unless it is the product.
- Media: upload progress, required alt text, caption, focal point/crop, dimensions, usage list, delete guarded by references.
- Auth UX: login, 2FA, forgot/reset, invite accept, active sessions with revoke, role-aware navigation. Accessibility: labels, focus rings, keyboard order, error announcements, contrast; test RTL and a 360 px viewport.
- Feedback: `HX-Redirect` after full navigations, partial re-render after inline actions, toast/error region, never lose a draft on a failed request.
- Do not build collaborative editing, a WYSIWYG from scratch, or a drag-drop page builder before the publishing workflow is solid.

```templ
// web/templates/admin/posts.templ
package admin
import "time"

templ PostRow(p Post, csrf string) {
	<tr id={ "post-" + p.ID }>
		<td>{ p.Title }</td>
		<td><time datetime={ p.PublishedAt.Format(time.RFC3339) }>{ p.PublishedLabel }</time></td>
		<td>
			if p.Status == "published" {
				<span>منتشرشده</span>
			} else {
				<form hx-post={ "/admin/posts/" + p.ID + "/publish" } hx-target={ "#post-" + p.ID } hx-swap="outerHTML">
					<input type="hidden" name="csrf_token" value={ csrf }/>
					<button type="submit">انتشار</button>
				</form>
			}
		</td>
	</tr>
}
```

templ escapes every interpolation. `templ.Raw` is for trusted, sanitized HTML only; never for editor output.

## Build vs buy

| Option | Best at | Cost | Choose when |
|---|---|---|---|
| WordPress | Content sites, non-technical editors, cheap Iranian hosting | Plugins, patching, PHP | The job is publishing, not software |
| Statamic / Craft | Editorial sites with a PHP team | License for Pro, learning curve | You need a mature admin and Twig/PHP |
| Payload / Directus | Headless admin + API, revisions, media, roles | Node/DB ops; license terms for Directus | Editors need a real CMS; your app can consume its API |
| Go + templ/HTMX | Internal tools, API-first content, single binary | You build every screen | Screens are bounded and the team owns UI |
| Go + React admin | Rich editor with a Go API | Two apps, two deploy pipelines | The editor is the product and you have frontend capacity |

Rules:

- Editors need revisions, preview, media, roles, and scheduling on day one → buy.
- The “CMS” is five tables behind an internal tool → Go is fine.
- You need a page builder → do not build it in Go; use Payload or WordPress.
- You need Go for domain logic at scale → run Go as the API and Directus/Payload as the admin; do not rebuild their admin.
- A custom CMS is only safer if the attack surface stays small and you patch it; otherwise the mature CMS wins.

## Marketplace / productization notes

- Go is an agency/developer stack, not a RastChin mass-market stack. Buyers there expect PHP and shared hosting; sell Go to agencies, SaaS, and internal-tool clients.
- Product forms: single-binary vertical CMS (news, docs, clinic, real estate) with an embedded admin; Docker appliance; multi-tenant SaaS; paid deployment and support.
- Price: 6–20M toman for a vertical binary with docs, seed, Docker, and one deployment; SaaS monthly; annual maintenance. The low ops cost is the pitch; the admin UI is the cost.
- Deliverables: `docker compose up`, seed data, `create-admin`, migrations, backup script, health endpoints, `.env.example`, Persian admin guide, changelog, license.
- Licensing: per-domain/per-instance, signed license file (Ed25519, public key embedded), offline grace, no phone-home that bricks the install; source escrow optional.
- Updates: signed binaries/checksums, migration compatibility, opt-in self-update. Demo resets nightly, read-only or sandboxed admin, no real secrets, `noindex`.
- Support: Go upgrades are easy, but buyers do not patch; sell a maintenance plan with a CVE response SLA. Acceptance: build from source, Docker, Persian docs, screenshots, demo, changelog, license, no secrets.
- Do not promise a WordPress-like admin. Be explicit about editor limits, and price custom screens separately. Do not design around sanctions; use providers you can legally contract with.

## Common pitfalls

- Choosing Go for the admin, then rebuilding a worse WordPress.
- `http.ListenAndServe` with no timeouts and no shutdown → Slowloris and dropped requests.
- `template.HTML` or `templ.Raw` on user content → stored XSS.
- `fmt.Sprintf` into SQL, or `ORDER BY` from a query parameter.
- Reading `tenant_id` from the URL/body; one missing `WHERE` leaks another tenant.
- No CSRF on HTMX forms, or relying on `SameSite` alone.
- Session tokens stored plaintext, never rotated, logout only clears the cookie.
- Uploads served from the app domain with the original content type; SVG uploads.
- Presigned URLs without size/type conditions; public buckets; trusting the filename.
- SSRF through webhook/import URLs; the default client follows redirects to metadata.
- `SELECT *`, `OFFSET` pagination on large tables, missing composite indexes.
- Retrofitting RTL/Shamsi; mixing Arabic/Persian characters; wrong dates.
- Selling a single-binary Go CMS to a buyer who only has cPanel.

## Definition of done

- [ ] Content model documented: tables, fields, relations, validation, lifecycle, owners.
- [ ] Roles/permissions mapped to real people; two-tenant tests pass for read, update, delete.
- [ ] Every mutation authorizes, validates, and rejects unknown fields; mass-assignment tests pass.
- [ ] Admin on a separate host, 2FA enforced, login/reset rate-limited, no signup.
- [ ] Sessions: `__Host-`, HttpOnly/Secure/SameSite, hash at rest, rotation, revocation.
- [ ] CSRF/Origin checks on forms and HTMX; JSON API uses a token/header.
- [ ] Uploads: body cap, MIME sniff, re-encode, private bucket, presign conditions, finalize check.
- [ ] Rich text sanitized or structured; CSP and XSS tests pass.
- [ ] Tenant scoping proven by tests; RLS or repository guard; cache/object keys prefixed.
- [ ] Indexes and keyset pagination on every list; no N+1 on top pages.
- [ ] Migrations run as a job; backup/restore and rollback tested.
- [ ] Health/readiness endpoints and server timeouts verified under load.
- [ ] Persian/RTL verified with real content; Shamsi dates and numbers correct.
- [ ] Admin UX: revisions, preview, schedule, media alt text, publish checklist.
- [ ] `go test -race`, `go vet`, `staticcheck`, `govulncheck`, and a clean build pass in CI.
- [ ] Docs and packaging: install, env, admin/editor guide, upgrade, backup, demo, license.

## References

- Go docs and security: https://go.dev/doc/ · https://go.dev/security/
- `net/http` ServeMux patterns: https://pkg.go.dev/net/http#ServeMux
- chi and Echo: https://github.com/go-chi/chi · https://echo.labstack.com/docs
- templ and HTMX: https://templ.guide · https://htmx.org/docs/
- sqlc and pgx: https://docs.sqlc.dev · https://github.com/jackc/pgx
- goose and Atlas: https://github.com/pressly/goose · https://atlasgo.io/docs
- scs: https://github.com/alexedwards/scs
- OWASP Top 10 and ASVS: https://owasp.org/www-project-top-ten/ · https://owasp.org/www-project-application-security-verification-standard/
- OWASP File Upload Cheat Sheet: https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html
- govulncheck: https://pkg.go.dev/golang.org/x/vuln/cmd/govulncheck
- Vazirmatn and jalaali: https://github.com/rastikerdar/vazirmatn · https://github.com/jalaali/go-jalaali
- RastChin and Zhaket: https://www.rtl-theme.com/category/script/ · https://www.zhaket.com/web/category/script

## Skill maintenance

1. Add a dated entry to `CHANGELOG.md`.
2. Review the version table when Go, templ, sqlc, or pgx ship majors; update the upgrade notes.
3. Add new threats to the security table with a concrete test.
4. Keep marketplace/hosting notes current; never delete a security rule without recording why.
