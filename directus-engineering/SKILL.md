---
name: Directus Engineering
description: "Build, secure, deploy, and extend data backends and admin apps with Directus. Use when asked to set up Directus, model collections/fields/relations, design roles and policies, build Flows, write extensions, expose REST/GraphQL, connect an existing SQL database, or review one for security, public-role exposure, performance, deployment, BSL licensing, or Persian/RTL. Also use when comparing Directus with Payload, Strapi, WordPress, or a custom admin panel. Persian triggers: «دایرکتوس»، «Directus»، «پنل ادمین دیتابیس»، «مدل داده دایرکتوس»، «دسترسی‌ها در دایرکتوس»، «امنیت دایرکتوس»."
---

# Directus Engineering

Directus is a data-first backend and admin app: it wraps an existing SQL database, exposes REST/GraphQL, and gives non-technical teams a Data Studio to manage content and operations. It is not a classic page-building CMS; it is a strong choice when the database already exists, when you need granular permissions, or when you want a headless backend without writing CRUD.

**Current baseline (verify):** Directus 12.7.x (platform), Node 22/24 LTS, PostgreSQL 16/17 or MySQL 8/MariaDB. License: BSL 1.1 with a free tier below the revenue threshold (historically $5M; confirm current terms).

## When to use this skill

- Putting an admin UI/API in front of an existing SQL database.
- Modeling collections, fields, relations, and translations.
- Designing roles, policies, and field-level permissions.
- Building Flows (automation) or extensions.
- REST/GraphQL/real-time integrations.
- Auditing security (especially the public role), performance, or deployment.
- Choosing between Directus, Payload, Strapi, and a custom admin.

## Non-negotiables

1. **The public role is world-readable/writable.** Grant only what anonymous users truly need, with item/field filters.
2. **System collections are admin-only.** `directus_users`, `directus_roles`, `directus_policies`, `directus_permissions`, `directus_settings`, `directus_flows`, `directus_operations`, `directus_fields`, `directus_collections`, `directus_relations`.
3. **2FA for every administrator.** A compromised admin is the whole project.
4. **Policies are additive.** Design least privilege; test the union, not each policy alone.
5. **Flows run with elevated permissions.** Treat webhook triggers as public endpoints; validate tokens/payloads.
6. **Extensions are server code.** Review/vet; install via deployment, not the Data Studio, in production.
7. **Uploads are limited and public files are folder-scoped.**
8. **Schema is code.** Snapshot/apply or migrations; no production clicking without a plan.
9. **Backups include DB + uploads + env/secrets.**
10. **BSL compliance is a business decision.** Check the revenue threshold before shipping.

---

## Stack baseline

| Layer | Default | Notes |
|---|---|---|
| Runtime | Node 22/24 LTS | Check Directus 12 requirements |
| Database | PostgreSQL 16/17 | MySQL/MariaDB/SQLite/MSSQL/Oracle/CockroachDB supported |
| Cache | Redis | Required for multi-instance/scale |
| Storage | S3/R2/MinIO | Local disk for dev only |
| API | REST + GraphQL + WebSockets | Scope fields/filters |
| Admin | Data Studio | Persian (`fa-IR`) UI available |
| Deployment | Docker Compose + Nginx | Or Directus Cloud |
| License | BSL 1.1 | Free tier below revenue threshold |

### Project structure (self-hosted)

```
directus/
├── docker-compose.yml
├── .env
├── uploads/            # only if local storage (dev)
├── extensions/         # endpoints, hooks, operations, panels, interfaces
│   └── my-extension/
│       ├── package.json
│       └── src/
├── snapshots/
│   └── schema.yaml
└── backups/
```

### Useful commands

```bash
npx directus-template-cli@latest init
npx directus bootstrap
npx directus database migrate:latest
npx directus schema snapshot ./snapshots/schema.yaml
npx directus schema apply ./snapshots/schema.yaml
npx directus users create
```

---

## Build workflow

1. **Start from the data model** — existing DB or new collections; map relations and translations.
2. **Collections/fields** — types, interfaces, validation, display, notes, hidden fields.
3. **Relations** — M2O/O2M/M2M, junction tables, sort fields.
4. **Roles/policies** — least privilege, field-level access, item rules, IP allowlists.
5. **Flows** — triggers, conditions, operations, error handling, logging.
6. **APIs** — REST/GraphQL fields/filters, pagination, rate limits.
7. **Admin UX** — translations, field grouping, presets, bookmarks, insights.
8. **Security pass** — public role, system collections, uploads, SSRF, CSP, 2FA.
9. **Performance pass** — indexes, query shape, caching, pooling.
10. **Deploy** — schema snapshot/apply, migrations, backups, health checks.

---

## Content/data modeling

- **Collections map to SQL tables.** Directus is not a document store; design tables/relations properly.
- **Fields** have a type + interface + display + validation. Use `note` and `conditions` to guide editors.
- **Relations**: M2O stores the foreign key on the parent; O2M/M2M use junction tables. Add sort fields for manual ordering.
- **Translations**: use `directus_translations` or a dedicated translations collection with a locale field; decide between field-level and row-level translation.
- **Versions/drafts**: enable content versioning for editorial collections; scope version permissions.
- **Flows**: use for webhooks, notifications, enrichment, sync, approvals. Keep hot-path logic out of flows.
- **Folders**: organize files; public assets live in a dedicated public folder.
- **Presets/bookmarks**: save editor views; do not grant system collection access to achieve UX.
- **Schema as code**: snapshot after changes; apply in CI/staging; review diffs.

### Permission design (Directus 11+)

- A **policy** is a set of permissions; **roles** group policies; users can have multiple roles/policies.
- Permissions are per collection + action (`create`, `read`, `update`, `delete`, `share`).
- **Item rules** filter rows (`user_created = $CURRENT_USER`); **field rules** limit columns.
- **Additive**: multiple policies union their access; IP restrictions remove a policy from evaluation if the IP doesn't match.
- **2FA** can be required per policy (and per IP allowlist).
- **Public role**: no permissions by default; if enabled, scope by item + field.
- **Junction tables**: restrict create/update; otherwise users can attach any related item.
- **System collections**: admin-only; never expose `directus_settings` (contains AI keys, auth policy, theming).

---

## Security

### Environment baseline

```ini
KEY=<random-32-bytes>
SECRET=<random-32-bytes>
ADMIN_EMAIL=admin@example.com
ADMIN_PASSWORD=<strong>
DB_CLIENT=pg
DB_HOST=db
DB_PORT=5432
DB_DATABASE=directus
DB_USER=directus
DB_PASSWORD=<strong>
REDIS=redis://redis:6379
STORAGE_LOCATIONS=s3
STORAGE_S3_DRIVER=s3
STORAGE_S3_BUCKET=directus
STORAGE_S3_REGION=...
STORAGE_S3_KEY=...
STORAGE_S3_SECRET=...
PUBLIC_URL=https://cms.example.com
CORS_ENABLED=true
CORS_ORIGIN=https://example.com
MARKETPLACE_TRUST=sandbox
IMPORT_IP_DENY_LIST=0.0.0.0,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,169.254.0.0/16,fc00::/7,fe80::/10
FILES_MAX_UPLOAD_SIZE=20mb
FILES_MIME_TYPE_ALLOW_LIST=image/jpeg,image/png,image/webp,application/pdf
```

- `KEY`/`SECRET` long/random; rotating `SECRET` invalidates sessions/tokens — plan it.
- Set `PUBLIC_URL`; behind a proxy, configure trusted proxies so IPs/HTTPS are correct.
- CORS exact origins; cookies secure/SameSite; rate limits at proxy + app.
- CSP: restrict `img-src`, `connect-src`, `style-src`; assets have a separate CSP.
- `MARKETPLACE_TRUST=sandbox` unless you vet every extension; prefer deployment-time extensions.
- `IMPORT_IP_DENY_LIST` must cover private ranges (SSRF via `/files/import`).
- `FILES_MIME_TYPE_ALLOW_LIST` + max size; public uploads off by default.

### Access control audit

- [ ] Public role has zero permissions unless required; every public read has an item rule.
- [ ] `directus_files` public read is scoped to a public folder (otherwise all files/exports leak).
- [ ] No public permissions on `directus_*` system collections.
- [ ] System collection write is admin-only (users/roles/policies/permissions/settings/flows/extensions/schema).
- [ ] Admin users have 2FA; admin list reviewed.
- [ ] Policies use IP allowlists for sensitive roles; 2FA required for admins.
- [ ] Junction table permissions mirror the related collections.
- [ ] Flow webhooks require a token/shared secret; payload validated.
- [ ] Run Script operations are audited; no secrets in logs.
- [ ] Activity/revisions/sessions/shares access scoped (they can bypass normal permissions).
- [ ] Extensions installed via code review; no untrusted marketplace installs.
- [ ] Password policy uses built-in presets; custom regex has no catastrophic backtracking.
- [ ] Asset requests use `Authorization` headers, not long-lived query tokens.

### Flows

- Treat **Webhook** triggers as public endpoints: require a secret/token, validate schema, rate-limit.
- **Run Script** executes in an isolated sandbox (no filesystem/network), but it runs with the flow's accountability; review it.
- **Manual** trigger flows expose target collection names in options; separate flows by privilege.
- Use **Log to Console** for debugging; redact secrets.
- Handle errors explicitly; blocking event hooks can cancel the original DB transaction.
- Keep flows idempotent; retries are possible.

### Extensions

- Endpoint/hook/operation extensions run inside the Directus server with full Node access.
- Review code, pin versions, and deploy via `extensions/` or a mounted volume; do not let editors install arbitrary extensions.
- Register permissions for custom endpoints; do not rely on the admin session alone.
- `MARKETPLACE_TRUST=all` is only for fully vetted environments.

---

## Performance

1. **Indexes** on filter/sort/relation columns; composite indexes for common queries.
2. **Query shape**: request only needed fields (`fields=id,title`), filters, `limit`, `page`, `sort`; avoid `deep` on large relations.
3. **Pagination**: default limits; never return entire collections to a public endpoint.
4. **Caching**: Redis for cache/rate-limit; CDN for public assets; cache GraphQL/REST GETs at the edge where safe.
5. **Connection pooling**: PgBouncer/ProxySQL at scale; size the pool to the DB.
6. **Read replicas** for reporting/read-heavy workloads; route reads deliberately.
7. **Flows**: keep hot-path logic out; batch operations; avoid N+1 API calls inside loops.
8. **Files**: image transformations/CDN; do not serve originals to lists.
9. **Real-time**: WebSockets consume connections; scale with Redis and monitor.
10. **Insights**: heavy panels can hit the DB; cache or materialize reporting tables.

Measure: p95 API latency, slow query log, DB connections, cache hit rate, flow failures.

---

## Deployment and operations

### Docker Compose baseline

```yaml
services:
  database:
    image: postgres:17
    environment:
      POSTGRES_DB: directus
      POSTGRES_USER: directus
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - db_data:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U directus"]
      interval: 10s
      retries: 5

  redis:
    image: redis:7-alpine

  directus:
    image: directus/directus:12
    ports:
      - "8055:8055"
    env_file: .env
    depends_on:
      database:
        condition: service_healthy
      redis:
        condition: service_started
    volumes:
      - ./uploads:/directus/uploads
      - ./extensions:/directus/extensions
      - ./snapshots:/directus/snapshots
```

- Run behind Nginx/Caddy with TLS; do not expose 8055 publicly without a proxy.
- `directus bootstrap` for first install; `directus database migrate:latest` on upgrade.
- Schema: snapshot in staging, commit, apply in production; review diffs.
- Backups: Postgres daily/PITR + uploads + `.env`/secrets.
- Health: `/server/health`; monitor DB/Redis/storage.
- Logs: ship to a central store; audit admin actions and failed logins.
- Zero-downtime: rolling containers with a shared DB/Redis; run migrations before switch; keep previous image.

---

## Licensing and productization

- **BSL 1.1**: free below the revenue threshold; above requires a commercial license. Check the current terms before selling a product built on Directus.
- **What sells**: admin panels for existing databases, internal tools, headless content backends, data portals. Directus is less "site builder" and more "data backend".
- **Packaging**: Docker Compose, seed schema, demo data, roles/policies, docs, upgrade path.
- **Client handoff**: explain the BSL, admin roles, backups, and schema change process.
- **Iran**: self-hosting is straightforward; Docker + Postgres + MinIO works on a VPS. Confirm the license terms for the client's revenue.

---

## Common pitfalls

1. Public role with broad read (all items/fields) → data leak.
2. Public `directus_files` read without a folder filter → exports and private files exposed.
3. System collection write granted to non-admins → privilege escalation.
4. Flows with full access + public webhook → unauthenticated automation.
5. Untrusted extension installed from the marketplace → server compromise.
6. `IMPORT_IP_DENY_LIST` missing private ranges → SSRF.
7. Schema changed in the Studio without a snapshot → drift and failed deploys.
8. Admin accounts without 2FA.
9. `SECRET` rotated without invalidating sessions → broken auth or stale tokens.
10. BSL threshold ignored for a commercial product.
11. Unbounded `deep`/fields → slow API and huge payloads.
12. No DB backup before `database migrate`.

---

## Definition of done

- [ ] Public role reviewed; every permission scoped by item/field.
- [ ] System collections admin-only; users/roles/policies/permissions audited.
- [ ] Admin 2FA enforced; admin list reviewed; IP allowlists where appropriate.
- [ ] Flows reviewed; webhook triggers authenticated; Run Script audited.
- [ ] Extensions vetted and deployed via code, `MARKETPLACE_TRUST=sandbox`.
- [ ] Upload limits/MIME allowlist; public files folder-scoped.
- [ ] SSRF deny list, CSP, CORS, rate limits, secure cookies.
- [ ] Schema snapshot/apply in CI; migrations tested; backups restore-tested.
- [ ] Indexes/query shape/caching tuned; p95 latency measured.
- [ ] Persian/RTL admin and content verified.
- [ ] BSL compliance confirmed; handoff docs complete.

## References

- Directus 12 docs: data model, access control/policies, Flows, extensions, security best practices, deployment, schema snapshots.
- Directus 12.7 release notes; BSL 1.1 terms.
- PostgreSQL/Redis/S3 operations; OWASP Top 10 / ASVS.
