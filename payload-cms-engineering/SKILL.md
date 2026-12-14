---
name: payload-cms-engineering
description: "Build, secure, deploy, and sell content backends and apps with Payload CMS (TypeScript/Next.js). Use when asked to build a Payload collection, global, field, access-control rule, auth flow, versions/drafts setup, localization, plugin, hook, REST/GraphQL API, admin UI, or to review one for security, multi-tenancy, uploads, performance, deployment, or marketplace packaging. Also use when comparing Payload with Directus, Strapi, WordPress, or a custom Next.js app. Persian triggers: «پی‌لود سی‌ام‌اس»، «Payload»، «بک‌اند headless»، «سی‌ام‌اس تایپ‌اسکریپت»، «امنیت Payload»، «اکسس کنترل Payload»."
---

# Payload CMS Engineering

Payload is a code-first CMS and application backend for TypeScript. Collections, fields, access control, hooks, and the admin UI are all defined in `payload.config.ts`, so the schema is versioned with your code. It runs inside Next.js or as a standalone Node service, uses Postgres/MongoDB/SQLite, and is MIT licensed.

**Current baseline (verify):** Payload 3.96.x, Node 26 LTS (20+ supported), Next.js 16.5, React 19, TypeScript strict. Payload moves fast; pin the minor and read the upgrade guide.

## When to use this skill

- Building a content backend, admin panel, or SaaS app in TypeScript.
- Modeling collections/globals/fields and access control.
- Auth, roles, multi-tenancy, versions/drafts, localization.
- Custom admin components, hooks, plugins, jobs.
- REST/GraphQL/Local API integration with Next.js.
- Auditing security, uploads, performance, or deployment.
- Choosing between Payload, Directus, Strapi, and a custom app.

## Non-negotiables

1. **Access control is mandatory.** Payload is secure by default for the admin collection, but every new collection/field needs an explicit policy.
2. **Never use `overrideAccess: true` casually.** It bypasses access control, especially in Local API calls, hooks, and scripts.
3. **Validate every input.** TypeScript types are not runtime validation; use field validation + Zod at boundaries.
4. **Uploads are validated and served safely.** MIME, size, extension, storage, and `Content-Disposition`.
5. **Rate-limit auth and public APIs.** `maxLoginAttempts`/`lockTime` are not enough at the edge.
6. **Disable GraphQL if unused; cap complexity/depth if used.**
7. **Migrations are code.** Generate, review, and run them in CI/production; never rely on dev auto-push.
8. **Secrets are environment variables**, not config files.
9. **Transactions share `req`.** Pass `req` to nested operations in hooks.
10. **Pin versions and test upgrades.** Payload's speed means breaking changes.

---

## Stack baseline

| Layer | Default | Notes |
|---|---|---|
| Runtime | Node 26 LTS | 20+ supported |
| Framework | Next.js 16.5 App Router | Or standalone Node |
| Language | TypeScript strict | Generate types from Payload |
| Database | PostgreSQL 16/17 | MongoDB/SQLite supported |
| ORM/query | Payload + Drizzle (Postgres) | Migrations generated |
| Auth | Payload auth collections | Email/password, API keys, JWT/cookies |
| Storage | S3/R2 adapter | Local disk for dev only |
| Cache | Next.js cache + Redis (optional) | Invalidate on publish |
| Deployment | Vercel, Cloudflare, Node/VPS | Postgres + object storage |

### Project structure

```
my-app/
├── src/
│   ├── app/
│   │   ├── (payload)/
│   │   │   ├── admin/
│   │   │   └── api/
│   │   └── (frontend)/
│   ├── collections/
│   │   ├── Users.ts
│   │   ├── Posts.ts
│   │   └── Media.ts
│   ├── globals/
│   ├── fields/
│   ├── access/
│   ├── hooks/
│   ├── plugins/
│   └── payload.config.ts
├── migrations/
├── package.json
└── .env
```

### Useful commands

```bash
npx create-payload-app@latest
pnpm payload generate:types
pnpm payload generate:db-schema
pnpm payload migrate:create
pnpm payload migrate
pnpm payload run
pnpm build
```

---

## Build workflow

1. **Model the domain** — collections, globals, relationships, roles, locales, drafts.
2. **Config first** — write collections/fields/access in code; generate types.
3. **Admin UX** — field layout, tabs, labels, descriptions, preview, custom components.
4. **Auth/roles** — admin users, app users, API keys, multi-tenant scoping.
5. **Hooks/jobs** — side effects, emails, webhooks, image processing, imports.
6. **APIs** — REST/GraphQL/Local API; select fields, depth, pagination.
7. **Security pass** — access control, rate limits, uploads, CORS/CSRF, GraphQL.
8. **Performance pass** — indexes, select, depth, caching, DB proximity.
9. **Migrations** — generate, review, test, run in deploy.
10. **Handoff** — docs, roles, backup/restore, upgrade procedure.

### `payload.config.ts` baseline

```ts
import { buildConfig } from 'payload'
import { postgresAdapter } from '@payloadcms/db-postgres'
import { s3Storage } from '@payloadcms/storage-s3'
import { Users } from './collections/Users'
import { Posts } from './collections/Posts'
import { Media } from './collections/Media'

export default buildConfig({
  serverURL: process.env.PAYLOAD_PUBLIC_SERVER_URL,
  secret: process.env.PAYLOAD_SECRET!,
  admin: {
    user: Users.slug,
    importMap: { baseDir: path.resolve(dirname) },
  },
  collections: [Users, Posts, Media],
  db: postgresAdapter({
    pool: { connectionString: process.env.DATABASE_URL },
  }),
  cors: [process.env.FRONTEND_URL!],
  csrf: [process.env.FRONTEND_URL!],
  maxDepth: 5,
  graphQL: {
    disable: true, // enable only if needed
    maxComplexity: 1000,
  },
  plugins: [
    s3Storage({
      collections: { media: true },
      bucket: process.env.S3_BUCKET!,
    }),
  ],
  typescript: { outputFile: path.resolve(dirname, 'payload-types.ts') },
})
```

---

## Content modeling

1. **Collections are tables/domains**, globals are singleton settings.
2. **Fields are explicit**: `text`, `textarea`, `richText`, `number`, `date`, `select`, `relationship`, `upload`, `array`, `blocks`, `group`, `json`, `join`.
3. **Blocks for page builders**, arrays for repeatable structured lists, groups for nested objects.
4. **Relationships are IDs**, not embedded documents; choose `relationTo` deliberately.
5. **Versions/drafts** for editorial content: `versions: { drafts: true }`.
6. **Localization** at field level or config level; plan fallbacks.
7. **Hooks** for side effects, not for core validation if a field validation can do it.
8. **Indexes** for fields used in filters/sorts (`index: true`).
9. **Access control at collection + field level**; do not rely on admin UI hiding.
10. **Types generated** from config; never hand-write duplicate interfaces.

Collection example with access control:

```ts
import type { CollectionConfig } from 'payload'

export const Posts: CollectionConfig = {
  slug: 'posts',
  access: {
    read: ({ req: { user } }) => {
      if (user) return true
      return { status: { equals: 'published' } }
    },
    create: ({ req: { user } }) => Boolean(user),
    update: ({ req: { user } }) => Boolean(user),
    delete: ({ req: { user } }) => user?.role === 'admin',
  },
  versions: { drafts: true },
  fields: [
    { name: 'title', type: 'text', required: true, index: true },
    { name: 'slug', type: 'text', required: true, unique: true, index: true },
    {
      name: 'status',
      type: 'select',
      options: ['draft', 'published'],
      defaultValue: 'draft',
      required: true,
    },
    { name: 'content', type: 'richText' },
    { name: 'author', type: 'relationship', relationTo: 'users' },
    {
      name: 'internalNote',
      type: 'textarea',
      access: {
        read: ({ req: { user } }) => user?.role === 'admin',
        update: ({ req: { user } }) => user?.role === 'admin',
      },
    },
  ],
}
```

---

## Auth and authorization

- **Admin user collection**: `admin.user` points to the collection used for the admin panel.
- **App users**: enable `auth: true` on any collection; add roles/tenant fields.
- **API keys**: enable `auth: { useAPIKey: true }` for server-to-server.
- **JWT/cookies**: configure token expiration and cookie security; use HttpOnly/Secure/SameSite.
- **Roles**: a `role` field + access functions; or a separate roles collection for granular RBAC.
- **Multi-tenancy**: a `tenant` relationship on every tenant-scoped collection + access functions that filter by `req.user.tenant`. Test cross-tenant reads/writes.
- **Field-level access**: hide internal notes, costs, PII from non-admins.
- **Local API**: respects access by default; `overrideAccess: true` is for trusted server code only.
- **Rate limits**: `maxLoginAttempts`, `lockTime`, plus proxy/edge rate limiting.
- **Password reset/verification**: configure email adapter; expire tokens; rate-limit.

```ts
export const Users: CollectionConfig = {
  slug: 'users',
  auth: {
    tokenExpiration: 60 * 60 * 2,
    maxLoginAttempts: 5,
    lockTime: 10 * 60 * 1000,
    useAPIKey: true,
  },
  access: {
    admin: ({ req: { user } }) => user?.role === 'admin',
    read: ({ req: { user } }) => Boolean(user),
    create: ({ req: { user } }) => user?.role === 'admin',
    update: ({ req: { user } }) => user?.id === req.user?.id || user?.role === 'admin',
    delete: ({ req: { user } }) => user?.role === 'admin',
  },
  fields: [
    { name: 'role', type: 'select', options: ['admin', 'editor', 'viewer'], required: true },
  ],
}
```

---

## Security

### Access control

- Default deny for new collections unless intentionally public.
- Public read must be filtered (`status = published`, `tenant = ...`), not `true`.
- Never trust client-provided `user`, `tenant`, or `role` fields.
- Test with anonymous, editor, and admin requests; automate it.
- Audit `overrideAccess` in hooks/scripts; it is the most common bypass.

### API and transport

- `cors` and `csrf` must list exact origins, not `*`.
- Disable GraphQL if unused; if used, set `maxComplexity` and `maxDepth`.
- Set `maxDepth` globally; cap `depth` in queries.
- Rate-limit login, registration, password reset, search, and public write endpoints at the proxy (Nginx/Cloudflare) and app layer.
- Use HTTPS only; secure cookies; HSTS.
- Add security headers at the edge: CSP, `X-Content-Type-Options`, `Referrer-Policy`, `frame-ancestors`.

### Uploads

- Validate MIME + extension + size; allowlist images/documents.
- Store in S3/R2; serve via signed URLs or a CDN with `Content-Disposition`.
- Never execute uploaded files; never serve from the app's public root.
- Scan public uploads for malware if the use case allows untrusted files.
- Limit image dimensions and processing to avoid decompression bombs.

### Application

- `PAYLOAD_SECRET` long/random, rotated with a plan.
- `NODE_ENV=production`; no dev endpoints.
- Admin route protected by auth; consider IP allowlist/VPN for sensitive sites.
- Email verification for public registration; bot protection (Turnstile/hCaptcha).
- Sanitize rich text on render; React escapes by default, but `dangerouslySetInnerHTML` is a decision.
- SSRF: remote import/webhook features need allowlists and private-IP blocking.
- Dependency supply chain: lockfile, `npm audit`/Socket, Renovate, review new packages.

### Headers example (Nginx/edge)

```
Strict-Transport-Security: max-age=31536000; includeSubDomains
X-Content-Type-Options: nosniff
Referrer-Policy: strict-origin-when-cross-origin
Content-Security-Policy: default-src 'self'; img-src 'self' data: https:; script-src 'self'
```

---

## Performance

1. **Indexes**: `index: true` on filter/sort fields; composite indexes for tenant+status.
2. **Select**: use `select` to limit fields, especially in lists and APIs.
3. **Depth**: cap `depth`; avoid deep population of relationships; use `maxDepth`.
4. **Pagination**: always `limit` + `page`; never return unbounded collections.
5. **Transactions**: pass `req` to nested writes; keep hooks short; avoid un-awaited writes.
6. **Jobs queue**: emails, thumbnails, imports, webhooks; don't block requests.
7. **Caching**: Next.js `revalidate`/`use cache`; invalidate on publish via hooks; CDN for public pages.
8. **Database proximity**: app and DB in the same region; connection pooling (PgBouncer/Neon).
9. **Admin bundle**: lazy-load custom components; avoid heavy client components.
10. **Cold starts**: on serverless, keep the DB connection warm; consider a Node/VPS for steady traffic.

Query example:

```ts
const posts = await payload.find({
  collection: 'posts',
  where: {
    and: [
      { status: { equals: 'published' } },
      { tenant: { equals: tenantId } },
    ],
  },
  select: { title: true, slug: true, publishedAt: true },
  depth: 1,
  limit: 20,
  page: 1,
  sort: '-publishedAt',
})
```

---

## Versions, drafts, localization

- `versions: { drafts: true }` enables drafts/autosave; publish is explicit.
- `versions: { maxPerDoc: 20 }` to cap revision growth.
- Localization: `localization: { locales: ['fa', 'en'], defaultLocale: 'fa', fallback: true }`.
- Field-level `localized: true` for translatable fields; shared fields stay global.
- Preview: configure `admin.preview` and live preview; secure preview URLs.
- Scheduled publish via jobs/cron; test time zones (store UTC).

---

## Deployment and operations

### Standard deploy

```bash
pnpm install --frozen-lockfile
pnpm payload migrate
pnpm build
pnpm start
```

- Run migrations before switching traffic; back up the DB.
- Build without a DB connection if your host requires it (see Payload docs).
- Environment: `DATABASE_URL`, `PAYLOAD_SECRET`, `PAYLOAD_PUBLIC_SERVER_URL`, S3/R2 keys, email keys.
- Health check: `/api/health` or a custom route checking DB + storage.
- Backups: Postgres PITR/daily + object storage versioning; test restore.
- Logs/metrics: structured logs, Sentry, slow query log, queue depth.
- Upgrade: read the Payload upgrade guide, update in a branch, run migrations in staging, test admin/API, then deploy.

### Hosting notes

- **Vercel**: great DX; watch function duration, DB connections, and cold starts. Use Neon/Supabase pooler.
- **Cloudflare**: Workers + Hyperdrive + R2; check Payload adapter compatibility.
- **Node/VPS**: simplest for steady traffic; Docker + Postgres + Redis + S3; Nginx reverse proxy.
- **Iran**: Node hosting is less common than PHP; a VPS/Docker is usually the practical option. Object storage may need a local S3-compatible service (MinIO) if foreign S3 is impractical.

---

## Productization and marketplace notes

- **License**: MIT, free. No per-site fee; you own support/security.
- **What sells**: SaaS starters, admin panels, booking/CRM/LMS backends, headless content platforms. The Iranian buyer pool is smaller than WordPress/Laravel but growing; price for setup and support.
- **Packaging**: one-command setup, seed data, `.env.example`, Docker Compose, admin guide, API docs, upgrade path.
- **Positioning**: "Next.js + Payload" is a strong modern stack; emphasize typed schema, admin UX, and API-first.
- **Support**: Node/Postgres hosting and migrations are the main support burden; document them.

---

## Common pitfalls

1. `overrideAccess: true` in a hook/script → silent permission bypass.
2. Public read returning all statuses/tenants.
3. Field-level access configured but admin UI still shows the field (server enforces; UI should hide).
4. Unbounded `depth`/relationships → slow queries and huge payloads.
5. Missing indexes on filter/sort fields.
6. Migrations generated but not reviewed; schema drift.
7. Upload MIME check only on the client.
8. GraphQL enabled with no complexity limit.
9. CORS/CSRF `*` or missing origins.
10. Secrets committed in `payload.config.ts`.
11. Breaking changes from a minor upgrade; no pinning.
12. Serverless cold starts/connection exhaustion.

---

## Definition of done

- [ ] Every collection/global has explicit access control; tested anonymous/editor/admin.
- [ ] `overrideAccess` audited; no accidental bypass.
- [ ] Auth rate limits + proxy rate limits; 2FA/SSO if available via plugin/provider.
- [ ] Uploads validated, stored in S3/R2, served safely.
- [ ] GraphQL disabled or complexity-capped; CORS/CSRF exact origins.
- [ ] Indexes, select, depth, pagination tuned; slow queries reviewed.
- [ ] Migrations in CI; backup/restore tested.
- [ ] Admin protected; secrets in env; `NODE_ENV=production`.
- [ ] Persian/RTL content and admin labels verified.
- [ ] Health checks, logs, Sentry, queue worker monitored.
- [ ] Upgrade procedure and pinned versions documented.

## References

- Payload 3.x docs: collections, fields, access control, authentication, versions, localization, hooks, plugins, REST/GraphQL/Local API, database, upload, production, performance.
- Payload 3.96 release notes and upgrade guides.
- Next.js 16 docs: App Router, server actions, caching, deployment.
- OWASP Top 10 / ASVS; file upload cheat sheet.
