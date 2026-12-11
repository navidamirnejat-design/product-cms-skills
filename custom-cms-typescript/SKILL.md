---
name: Custom CMS — TypeScript / Node
description: "Build, audit, and ship bespoke CMS/content applications in TypeScript with Next.js, Payload, NestJS, or Fastify. Use when asked to build a custom CMS, admin panel, headless backend, SaaS content app, or a TypeScript back office; to choose between Payload, Directus, Strapi, and a fully custom Next.js app; or to review one for access control, multi-tenancy, uploads, performance, deployment, or marketplace packaging. Persian triggers: «سی‌ام‌اس اختصاصی تایپ‌اسکریپت»، «پنل ادمین Next.js»، «بک‌اند headless»، «سیستم مدیریت محتوا با نود»، «امنیت پنل Next.js»."
---

# Custom CMS — TypeScript / Node

A TypeScript CMS is not a WordPress replacement by default. It wins when content modeling and access control are part of the product, when the frontend is React, or when the CMS is a feature inside a larger app. It loses when a non-technical editor needs revisions, preview, media, roles, and a page builder next week.

The stack moves fast. Pin versions, read every major upgrade guide, and treat framework majors as migrations, not `pnpm up`.

## When to use this skill

- Building a bespoke CMS, admin panel, headless content API, or SaaS back office in TypeScript.
- Choosing between Payload, Directus, Strapi, a custom Next.js app, or WordPress.
- Adding a CMS backend to an existing Next.js/NestJS/Fastify product.
- Auditing access control, multi-tenancy, uploads, CSP, caching, or deployment.
- Packaging a vertical CMS as a product for RastChin, Zhaket, agencies, or direct clients.

### Two products that get confused

| | Build a CMS | Build an app with a CMS backend |
|---|---|---|
| The product | The admin and editing workflow | The app; content is one feature |
| Users | Editors, translators, multiple clients | Internal staff, developers |
| Must have | Revisions, preview, scheduling, media, RBAC, audit | A few collections, an API, auth |
| Default | Payload or Directus | Payload embedded, Directus, or 3 tables |
| Wrong move | A page builder for every screen | A 40-screen admin nobody asked for |
| Success | An editor publishes without a developer | The app ships and content never blocks it |

Rule: if 80% of the work is content editing and you have no editing-workflow differentiator, buy. If the content model, tenancy, or workflow is the product, build on Payload rather than from zero.

## Non-negotiables

1. **The server is the authority.** Every mutation is authorized and validated server-side; client checks are UX only.
2. **Tenant and owner come from the session**, never from the request body, query string, or a hidden form field.
3. **Deny by default.** Every collection, field, route, and server action has an explicit access rule; test with a second tenant.
4. **Admin is separated.** Separate hostname, 2FA or SSO, no public signup, rate-limited login, no admin links on the public site.
5. **Rich text is structured or sanitized.** Store editor JSON, render to React; if you store HTML, sanitize with an allowlist before saving and before rendering.
6. **Uploads never trust the client.** Signed, size-limited, type-checked, re-encoded, private by default.
7. **Secrets stay server-side.** Validated at boot; never in `NEXT_PUBLIC_*`, never in the repo, never in logs.
8. **Migrations are versioned** and run as a release step; no `db push` or auto-sync in production.
9. **Every list is paginated and scoped.** No unbounded `findMany`, no cross-tenant cache keys.
10. **Backups, audit log, and error tracking are deliverables**, not phase-two ideas.
11. **Dependencies are pinned and patched.** A custom CMS is only safer while the attack surface stays small; a stale custom build is worse than a maintained mature CMS.
12. **Persian/RTL and Shamsi dates are acceptance criteria**, not a theme applied at the end.

## Stack and version baseline

| Layer | Default | Notes |
|---|---|---|
| Runtime | Node 26 LTS, pnpm 10 | Pin in `.nvmrc`/`packageManager`; one package manager |
| Language | TypeScript 7.0+ (or 5.9 for legacy toolchains), `strict: true` | `noUncheckedIndexedAccess`, `exactOptionalPropertyTypes`; pin and test the compiler |
| Framework | Next.js 16.5 App Router, React 19 | Server Components by default; `proxy.ts` replaced `middleware.ts` in Next 16 |
| CMS framework | Payload 3.96 | Runs inside Next; MIT; code-first access control |
| API-only alternative | NestJS 12+ or Fastify 5 | Guards/DTOs or schema validation; keep the admin separate |
| ORM | Prisma 7 or Drizzle 0.4x+ | Pick one. If Payload owns the schema, use Payload's local API, not a second ORM on the same tables |
| Database | Postgres 17/18 | Neon, Supabase, or self-hosted; pooler for serverless |
| Auth | Better Auth 1.x (default) or Auth.js 5 | Separate admin identity from public users |
| Validation | Zod 4 | `z.strictObject`, `z.iso.datetime()`, `z.treeifyError` |
| UI | Tailwind CSS 4 + shadcn/ui | Payload's admin for CMS screens; custom UI only where it pays |
| Editor | Lexical (Payload default) or TipTap | Store JSON, not HTML |
| Storage | S3-compatible: S3, R2, MinIO | Presigned POST with size/type conditions |
| Cache / limits | Redis (Upstash or self-hosted) | Rate limits, sessions, locks. Next cache for pages |
| Tests | Vitest + Playwright | `tsc --noEmit` and lint in CI |

Rules: pin exact versions; upgrade Node within six months of LTS; check Payload ↔ Next compatibility before upgrading either; do not run Prisma and Drizzle over the same tables; do not put `experimental` flags in production without a rollback plan.

## Architecture and folder structure

```text
acme-cms/
├── src/
│   ├── app/
│   │   ├── (site)/[...slug]/page.tsx
│   │   ├── (payload)/admin/[[...segments]]/page.tsx
│   │   ├── (payload)/api/[...slug]/route.ts
│   │   ├── api/health/route.ts
│   │   └── api/uploads/presign/route.ts
│   ├── collections/          # Posts, Pages, Media, Users, Tenants
│   ├── globals/              # Settings, navigation, redirects
│   ├── blocks/               # Hero, RichText, CTA, Gallery
│   ├── access/               # tenantScoped, isAdmin, field access
│   ├── hooks/                # stamp tenant, slug, audit, purge cache
│   ├── lib/                  # env, db, auth, rbac, storage, rate-limit
│   ├── components/           # site UI + small admin widgets
│   ├── messages/             # fa.json, en.json
│   └── payload.config.ts
├── migrations/
├── tests/                    # unit, e2e, tenancy
├── scripts/                  # seed, create-admin, backup
├── Dockerfile
├── next.config.ts
├── .env.example
└── docs/
```

Rules:

- Route handlers are thin; domain logic lives in `lib/<domain>/service.ts`.
- Server Components read through a repository. Do not `fetch()` your own API from the server.
- Server Actions for same-origin mutations; Route Handlers for webhooks, uploads, and the public API.
- `lib/env.ts` validates the environment once with Zod and imports `server-only`.
- `lib/tenancy.ts` is the only place that resolves a tenant. Everything else receives `tenantId` as an argument.
- Feature folders by domain after ~20 files; no barrel file that drags server code into a client bundle.
- Modular monolith boundaries: identity, content, media, tenancy, notifications, audit, billing.

## Content modeling

- Write a content inventory first: types, fields, relationships, owners, lifecycle, and who can publish.
- Model **content types**, not pages. A landing page is a composition of blocks, not a table with 40 nullable columns.
- Every document: `id`, `tenant`, `locale`, `slug`, `status`, `publishedAt`, `author`, `createdAt`, `updatedAt`.
- Status is an enum (`draft`, `in_review`, `published`, `archived`), never a free string or a boolean.
- Revisions and drafts from day one: Payload `versions: { drafts: true }`, preview URL, restore, scheduled publish.
- Localization: one document per locale with a translation group, or Payload field localization. Do not duplicate collections per language.
- Slugs: unique per `(tenant, locale, slug)`, generated from a title, transliterated or Unicode-normalized, with reserved words blocked.
- Blocks: a closed set with a schema each; max depth 2 and max 200 blocks; no arbitrary HTML or script block.
- SEO is a reusable group (`title`, `description`, `ogImage`, `canonical`, `noindex`), not five fields copied into every collection.
- Relationships store IDs; cap read `depth`; avoid cycles and unbounded population.
- Delete means trash/soft delete with retention; hard delete is an explicit permission.
- Every schema change ships with a migration and a backfill. JSONB is for block payloads, not for avoiding schema design.
- The public API exposes only published documents and an allowlisted field set. Preview uses a signed, expiring token and `noindex`.

## Auth and authorization

- Two identity realms: admin/staff users and public/customer users. Never one table with `isAdmin`.
- Invite-only admin. No self-signup, no shared accounts, 2FA or passkeys for everyone who can publish or delete.
- Sessions: database-backed or Better Auth managed; rotate on login and privilege change; revoke all on password reset.
- Roles: owner, admin, editor, author, translator, viewer. Permissions are verbs (`post:publish`, `media:delete`).
- Enforce at three layers: route/action, collection access function, and query scoping. The UI is not a security layer.
- Stamp `tenant` and `createdBy` in a `beforeChange` hook. Reject any attempt to move a document between tenants.
- By-ID reads use `(id, tenantId)` and return **404** for another tenant's document, not 403.
- API keys and service tokens are scoped, hashed at rest, expiring, and never granted admin.
- Audit: actor, action, collection, document ID, redacted diff, IP, user agent, request ID.

```ts
// src/access/tenantScoped.ts
import type { Access, Where } from 'payload'
import { can } from '@/lib/rbac'
export const tenantScoped: Access = ({ req: { user } }) => {
  if (!user) return false
  if (user.roles?.includes('super-admin')) return true
  const tenant = typeof user.tenant === 'object' ? user.tenant?.id : user.tenant
  return tenant ? ({ tenant: { equals: tenant } } satisfies Where) : false
}
export const canCreate: Access = ({ req: { user } }) => Boolean(user && can(user.role, 'post:create'))
```

```ts
// src/lib/rbac.ts
export type Role = 'super-admin' | 'owner' | 'admin' | 'editor' | 'author' | 'viewer'
const grants: Record<Role, readonly string[]> = {
  'super-admin': ['*'],
  owner: ['*'],
  admin: ['post:*', 'media:*', 'user:invite'],
  editor: ['post:read', 'post:create', 'post:update', 'post:publish', 'media:create'],
  author: ['post:read', 'post:create', 'post:update', 'media:create'],
  viewer: ['post:read'],
}
export function can(role: Role, permission: string): boolean {
  const list = grants[role] ?? []
  return list.includes('*') || list.includes(permission) ||
    list.some((g) => g.endsWith(':*') && permission.startsWith(g.slice(0, -1)))
}
export function requirePermission(user: SessionUser | null, permission: string): SessionUser {
  if (!user?.active) throw new UnauthorizedError()
  if (!can(user.role, permission)) throw new ForbiddenError()
  return user
}
```

Wire Payload explicitly, including the field and the stamping hook:

```ts
// src/collections/Posts.ts (excerpt)
access: { read: tenantScoped, create: canCreate, update: tenantScoped, delete: tenantScoped },
fields: [
  { name: 'tenant', type: 'relationship', relationTo: 'tenants', required: true, index: true, access: { update: () => false } },
  { name: 'status', type: 'select', options: ['draft', 'in_review', 'published', 'archived'], required: true },
],
hooks: { beforeChange: [stampTenant] },
```

## Security checklist

A custom CMS is only safer than a mature CMS while the attack surface stays small, every dependency is patched, and someone owns the security process. Otherwise WordPress/Payload/Directus — with a maintained plugin set — wins on disclosed-and-fixed vulnerabilities.

| Threat | Control |
|---|---|
| IDOR / BOLA | Scope every by-ID query by tenant and permission; return 404 across tenants; test with two accounts |
| Mass assignment | Zod `strictObject`, explicit DTOs, allowlisted update fields; never spread `req.body` into an ORM write |
| XSS in rich text | Store JSON; render React nodes; sanitize HTML with DOMPurify + jsdom or `sanitize-html` on write **and** read; CSP |
| Unsafe uploads | Presigned POST with `content-length-range`; server-side MIME sniff, image decode/re-encode, strip EXIF, no SVG, private bucket |
| SSRF | Allowlist outbound hosts; block private, loopback, link-local, and metadata IPs; re-check after redirects; timeout |
| CSRF | SameSite=Lax, Origin/Sec-Fetch-Site check on cookie-auth mutations; double-submit token for non-Next forms; Server Actions keep their origin check enabled |
| Session/cookies | `HttpOnly`, `Secure`, `SameSite=Lax`, `__Host-` prefix, server-side revocation, rotation, no tokens in URLs |
| Secrets | Boot-time env validation, `server-only` imports, secret manager, rotation; grep the client bundle in CI |
| Debug mode | `NODE_ENV=production`, no stack traces to clients, GraphQL playground off, source maps private |
| Admin exposure | `admin.example.com` behind SSO/Cloudflare Access/VPN + 2FA + rate limit; `noindex`; custom path is not security |
| Rate limits | Login 5/min/IP + 10/hour/account; reset 3/hour; presign 20/hour/user; public API 60/min/IP; 429 + `Retry-After` |
| npm supply chain | Lockfile, `--frozen-lockfile`, `minimumReleaseAge`, `onlyBuiltDependencies`, `pnpm audit`, dependency review, no untrusted `npx` |
| Multi-tenant leaks | Tenant from session only; tenant-prefixed cache tags and storage keys; RLS as defense-in-depth; tenant-aware jobs |
| SQL injection | Parameterized Drizzle/Prisma only; `sql` template for raw fragments; allowlist `orderBy` and filter columns |
| Webhooks | HMAC signature, timestamp tolerance, replay protection, idempotency key |
| Headers | CSP with nonces, HSTS, `nosniff`, `Referrer-Policy`, `Permissions-Policy` |

```ts
// src/lib/validation/post.ts
import { z } from 'zod'
const block = z.discriminatedUnion('type', [
  z.strictObject({ type: z.literal('paragraph'), text: z.string().max(10_000) }),
  z.strictObject({ type: z.literal('image'), mediaId: z.uuid(), alt: z.string().min(1).max(300) }),
  z.strictObject({ type: z.literal('cta'), label: z.string().max(80), href: z.url() }),
])
export const postInput = z.strictObject({
  title: z.string().trim().min(3).max(160),
  slug: z.string().trim().toLowerCase().regex(/^[a-z0-9]+(?:-[a-z0-9]+)*$/).max(80),
  status: z.enum(['draft', 'in_review', 'published', 'archived']),
  locale: z.enum(['fa', 'en']),
  publishedAt: z.iso.datetime().optional(),
  blocks: z.array(block).min(1).max(200),
  seo: z.strictObject({ title: z.string().max(70), description: z.string().max(160) }).optional(),
})
```

```ts
// route handler: reject unknown keys, report field errors, never echo internals
const parsed = postInput.safeParse(await req.json())
if (!parsed.success) return Response.json({ error: 'invalid', issues: z.treeifyError(parsed.error) }, { status: 422 })
```

```ts
// src/app/api/uploads/presign/route.ts
import { createPresignedPost } from '@aws-sdk/s3-presigned-post'
const input = z.strictObject({
  filename: z.string().max(200),
  contentType: z.enum(['image/jpeg', 'image/png', 'image/webp', 'application/pdf']),
  size: z.number().int().positive().max(25 * 1024 * 1024),
})

export async function POST(req: Request) {
  const user = requirePermission(await getSession(), 'media:create')
  const { contentType, size } = input.parse(await req.json())
  const key = `tenants/${user.tenantId}/incoming/${crypto.randomUUID()}`
  const { url, fields } = await createPresignedPost(s3, {
    Bucket: process.env.S3_BUCKET!, Key: key, Expires: 300,
    Conditions: [['content-length-range', 1, size], ['eq', '$Content-Type', contentType]],
    Fields: { 'Content-Type': contentType, 'x-amz-meta-tenant': user.tenantId },
  })
  return Response.json({ url, fields, key })
}
// Then finalize: HeadObject, verify size/type/tenant, re-encode with sharp, write media row, delete on mismatch.
```

```ts
// src/lib/rate-limit.ts — atomic counter; use @upstash/ratelimit on serverless
const lua = `local n=redis.call('INCR',KEYS[1]) if n==1 then redis.call('PEXPIRE',KEYS[1],ARGV[1]) end return n`
export async function rateLimit(key: string, limit: number, windowMs: number) {
  const n = Number(await redis.eval(lua, 1, `rl:${key}`, windowMs))
  return { ok: n <= limit, retryAfter: Math.ceil(windowMs / 1000) }
}
```

```ts
// src/lib/content/posts.ts — tenantId comes from the session, never from searchParams
export async function listPublishedPosts(tenantId: string, locale: 'fa' | 'en', cursor?: Date) {
  return db.select({ id: posts.id, slug: posts.slug, title: posts.title })
    .from(posts)
    .where(and(eq(posts.tenantId, tenantId), eq(posts.locale, locale), eq(posts.status, 'published'), cursor ? lt(posts.publishedAt, cursor) : undefined))
    .orderBy(desc(posts.publishedAt))
    .limit(20)
}
```

```ts
// src/lib/session.ts
export async function setSession(token: string) {
  const jar = await cookies()
  jar.set(process.env.NODE_ENV === 'production' ? '__Host-session' : 'session', token, {
    httpOnly: true, secure: process.env.NODE_ENV === 'production',
    sameSite: 'lax', path: '/', maxAge: 60 * 60 * 24 * 7,
  })
}
```

```ts
// src/lib/csrf.ts — for custom cookie-auth routes; Server Actions already check Origin
export function assertCsrf(req: Request, formToken: string) {
  const cookieToken = parseCookie(req.headers.get('cookie'), 'csrf') ?? ''
  const a = Buffer.from(cookieToken), b = Buffer.from(formToken)
  if (a.length !== b.length || !timingSafeEqual(a, b)) throw new CsrfError()
  const origin = req.headers.get('origin')
  if (origin && origin !== new URL(process.env.APP_URL!).origin) throw new CsrfError()
}
```

## Performance

- Server Components first; client components only at interactive leaves. Watch the client bundle in CI.
- Stream with `<Suspense>`; parallelize independent reads with `Promise.all`; avoid request waterfalls.
- Use Next cache primitives (`use cache`, `cacheLife`, `cacheTag`) and CDN caching for public pages; purge by tenant-prefixed tags on publish.
- Indexes: `(tenant_id, status, published_at desc)`, unique `(tenant_id, locale, slug)`, GIN for search. Run `EXPLAIN ANALYZE`.
- Keyset pagination, not `OFFSET` on large tables. Cap page size at 50–100.
- Avoid N+1: Drizzle `with`, Prisma `include` with `select`, Payload `depth: 1`. Measure query counts in tests.
- Images: responsive sizes, AVIF/WebP, width/height, lazy loading, CDN transforms; never serve a 6 MB original.
- Search: Postgres full-text (`tsvector` + GIN) or Meilisearch/Typesense; avoid `ILIKE '%term%'` on large tables.
- Limits: JSON body 1 MB, upload 25 MB, 200 blocks, depth 2, admin export page size 1,000 with streaming.
- Load test public reads and the publish flow with k6: cached p95 < 300 ms, uncached < 800 ms, admin p95 < 1 s.
- Monitor slow queries, cache hit rate, function duration, and error rate; alert on publish failures.

## Persian / RTL and i18n

- `<html lang="fa" dir="rtl">`; locale in the path (`/fa/...`, `/en/...`) or domain; correct `hreflang` and canonical.
- Vazirmatn variable, self-hosted via `next/font/local`, `display: swap`, subset Arabic + Latin; no nine weights.
- Tailwind logical utilities: `ms-*`, `me-*`, `ps-*`, `pe-*`, `start-*`, `end-*`; never `ml-*`/`mr-*` for layout direction.
- Store timestamps as UTC `timestamptz`; display with `Intl.DateTimeFormat('fa-IR-u-ca-persian')`; use `date-fns-jalali` for pickers, never hand-rolled leap-year math.
- Numbers with `Intl.NumberFormat('fa-IR')`; keep IDs, API values, and CSV exports in Latin digits.
- Persian typography: line-height 1.7–1.9, no letter-spacing, `text-align: start`, ZWNJ (نیم‌فاصله) in labels.
- Mixed direction: wrap URLs, emails, and code in `<bdi>` or `dir="ltr"`; test the rich-text editor with mixed content.
- Search normalization: ی/ي, ک/ك, آ/ا, diacritics, ZWNJ, Persian/Arabic digits; normalize at write and query time.
- Admin: Persian labels, RTL forms, Shamsi date picker, Persian validation messages, Persian slug or a transliteration rule.
- Email/SMS: RTL HTML with inline CSS, Shamsi dates, plain-text fallback; abstract the SMS/payment provider behind an interface.
- Translation workflow: per-locale status, fallback to the default locale, no machine translation published without review.

## Deployment and operations

- **Node VPS (recommended for Iranian clients):** Docker, Caddy/Nginx, Postgres, Redis, S3; full control, predictable cost.
- **Vercel:** fastest start, but serverless limits, no local disk, connection pooling required, and billing/access constraints from Iran. Use S3 and a pooled database.
- **Cloudflare:** OpenNext on Workers with Hyperdrive; no `sharp` or local FS; image transforms and S3 only. Test Node compatibility before committing.
- Node hosting is less common and more expensive than PHP in Iran. Do not sell a Next.js CMS as a shared-host install; budget a VPS with 2–4 GB RAM.
- Build with `output: 'standalone'`; multi-stage Docker, non-root user, `NODE_ENV=production`, healthcheck, read-only root where possible.
- Migrations run in a release job (`payload migrate`, `prisma migrate deploy`, `drizzle-kit migrate`), never concurrently at app boot; backup first; expand/contract for zero-downtime.
- Secrets in the platform store or a vault; `.env.example` complete; boot fails fast on missing values; rotate keys on staff departure.
- Postgres: managed with PITR, pooler for serverless, max connections tuned; separate staging database; no production data in previews.
- Jobs: scheduled publish, thumbnails, email, webhooks; idempotent, retried with backoff, dead-letter visible.
- Observability: Sentry, structured logs with `requestId`/`tenantId` (no PII), uptime, DB and queue metrics.
- Backups: nightly DB + object-storage versioning; restore drill; document RPO/RTO.
- Release: preview deploy per PR, smoke test, canary or blue/green, rollback image plus a backward-compatible migration plan.
- Patch SLA: critical ≤ 48 h, high ≤ 7 days; subscribe to Next.js, Payload, and npm advisories; `pnpm audit` in CI.

```bash
pnpm create next-app@latest acme-cms --ts --app --tailwind --src-dir
pnpm add payload @payloadcms/next @payloadcms/db-postgres @payloadcms/richtext-lexical
pnpm add better-auth zod @aws-sdk/client-s3 @aws-sdk/s3-presigned-post
pnpm payload migrate:create && pnpm payload migrate
pnpm build && pnpm start
docker build -t acme-cms:$(git rev-parse --short HEAD) .
```

## Admin panel / editor UX

- The editor is the product. Optimize list load, save, preview, and publish; everything else is secondary.
- List: saved views, filters, search, sort, bulk publish/unpublish/delete, CSV export, clear empty states.
- Editor: title, slug preview, status, schedule, locale tabs, SEO panel with SERP preview, revision diff/restore, preview link.
- Publish checklist: alt text, broken links, SEO title/description, canonical, noindex, required fields.
- Autosave with a visible state; warn on conflicts; keep a local draft backup so a failed request never loses work.
- Blocks: drag-and-drop, collapsed previews, duplicate, delete confirmation, max depth enforced in the UI and the API.
- Media: search, alt text required, focal point/crop, dimensions, usage list, replace, private/public flag.
- Review workflow: authors submit for review, editors publish; the UI reflects permissions but the server decides.
- Accessibility: labels, focus rings, keyboard navigation, contrast, error announcements; test RTL and mobile.
- Onboarding: sample content, Persian microcopy, help text, and a “what happens when I publish” explanation.
- Do not build a page builder for every screen, a WYSIWYG from scratch, or real-time collaboration before product-market fit.

## Build vs buy

| Option | Best at | Cost / risk | Choose when |
|---|---|---|---|
| WordPress | Content sites, non-technical editors, cheap Iranian hosting | Plugin vulnerabilities, maintenance, PHP | The job is publishing and budget/hosting is tight |
| Payload 3.96 | TS-native CMS inside Next, code-first access, self-hosted | You own ops, backups, upgrades; smaller ecosystem | Your team is TS/React and content model matters |
| Directus | Instant admin over an existing SQL schema | BSL license terms; JS extensions; less code-first | You already have a database and want an admin now |
| Strapi 5 | Plugin ecosystem, content-type builder | Node memory, plugin quality, enterprise features | You want a conventional Node CMS and will keep plugins minimal |
| Sanity / Contentful | Hosted editor, CDN, collaboration | USD pricing, vendor lock-in, data residency | A large content team, no ops, budget in USD |
| Custom Next.js | Total control, one app, no CMS ceiling | 2–4 months to match basic CMS features, forever maintenance | The admin workflow itself is the differentiator |

Default for a new TS content product: **Payload**. Default for a marketing site with a small budget: **WordPress**. Default for “we have six weeks and no CMS team”: **buy**.

A credible custom admin includes auth, invites, roles, media, revisions, preview, scheduling, audit, i18n, search, and tests. Budget 8–16 weeks for a small team, then a permanent patch owner. Payload gives you 60–80% of that on day one; build only the differentiator.

## Marketplace / productization notes

- RastChin/Zhaket buyers mostly expect PHP and shared hosting. A Node CMS is an agency, VPS, or SaaS product; price and document it that way.
- Product forms: vertical CMS starter (news, clinic, real estate, docs) with Docker Compose and seed data; multi-tenant SaaS; Payload plugin/field pack; frontend theme for Payload/Directus; installation and customization service.
- Sell the **workflow and frontend**, not a raw Payload admin. A buyer can install Payload; they cannot model their business or ship a Persian frontend.
- Price: 4–15M toman for a vertical starter with docs, seed, Docker, and one deployment; SaaS monthly; addons for SMS, payments, Shamsi toolkit, SEO, backups.
- Deliverables: `docker compose up`, `.env.example`, seed script, create-admin command, Persian admin guide with screenshots, editor guide, upgrade notes, changelog, license, healthcheck, backup script.
- Licensing: per-domain or per-instance commercial license; update token; offline grace; no phone-home that bricks the install; no PII in license checks.
- Demo: reset nightly, read-only or sandboxed admin, no real secrets, `noindex`, separate demo database.
- Support: sell a maintenance plan. Next.js/Payload majors land yearly; the buyer will not patch, and an unpatched custom CMS is a liability.
- Marketplace acceptance: lockfile included, build works on Node 26, Docker option, no `node_modules`, no licensed assets, Persian docs, screenshots, changelog.
- Do not sell a Node CMS to a buyer who only has cPanel. Offer a managed deployment or choose Laravel/WordPress instead.

## Common pitfalls

- Building an admin from scratch “because Payload is heavy”, then rebuilding revisions, media, and RBAC badly.
- Trusting `tenantId` from the request; one forgotten `where` becomes a cross-tenant leak.
- Checking roles in the UI and not in the server action.
- Storing rich text as raw HTML and rendering it with `dangerouslySetInnerHTML`.
- Public S3 buckets, unsigned uploads, client-supplied MIME types, SVG uploads.
- `NEXT_PUBLIC_` secrets, `.env` committed, debug errors in production.
- `findMany()` without `take`, `OFFSET` pagination on 500k rows, missing composite indexes.
- Cache keys and `revalidateTag` values that ignore the tenant.
- Server Actions without Zod validation, or spreading `FormData` into an update.
- No revision history, no preview, no scheduled publish; editors work around the CMS.
- Retrofitting i18n and RTL after launch; Shamsi dates computed by hand.
- Local disk uploads on Vercel or Workers.
- Treating a page builder as the product and shipping a slow, inaccessible editor.
- No audit log, no backup restore test, no named security owner.

## Definition of done

- [ ] Content model documented: types, fields, relations, validation, owners, lifecycle.
- [ ] Roles and permissions mapped to real people; second-tenant tests pass for read, update, delete.
- [ ] Every mutation validated server-side with Zod; mass assignment tests pass.
- [ ] Admin separated, 2FA enforced, login/reset rate-limited, no public signup.
- [ ] Sessions have HttpOnly/Secure/SameSite/`__Host-`, rotate on login, revoke on reset.
- [ ] Uploads are presigned, size/type limited, re-encoded, private, and served safely.
- [ ] Rich text is structured or sanitized; CSP and XSS tests pass.
- [ ] CSRF/Origin checks on cookie-auth mutations; webhooks signed and replay-safe.
- [ ] Tenant scoping proven by tests; cache tags and storage keys are tenant-prefixed.
- [ ] DB indexes and keyset pagination on every list; no N+1 on the top pages.
- [ ] Migrations run in a release job; rollback and backup restore tested.
- [ ] Public pages cached and purged on publish; images responsive.
- [ ] Persian/RTL verified with real content; Shamsi dates and numbers correct.
- [ ] Admin UX: revisions, preview, schedule, media alt text, publish checklist.
- [ ] Audit log, error tracking, uptime, and alerting live.
- [ ] `pnpm audit`, `tsc --noEmit`, tests, and a production build pass in CI.
- [ ] Docs: install, env, admin guide, editor guide, upgrade, backup, incident contacts.
- [ ] If sold: Docker/demo, license, changelog, support SLA, no secrets in the package.

## References

- Next.js docs and security: https://nextjs.org/docs · https://nextjs.org/docs/app/guides/security
- Payload docs and access control: https://payloadcms.com/docs · https://payloadcms.com/docs/access-control/overview
- Prisma and Drizzle: https://www.prisma.io/docs · https://orm.drizzle.team/docs/overview
- Better Auth and Auth.js: https://www.better-auth.com/docs · https://authjs.dev
- Zod: https://zod.dev
- OWASP Top 10 and ASVS: https://owasp.org/www-project-top-ten/ · https://owasp.org/www-project-application-security-verification-standard/
- OWASP File Upload Cheat Sheet: https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html
- AWS S3 presigned POST: https://docs.aws.amazon.com/AmazonS3/latest/userguide/PresignedUrlUploadObject.html
- Vazirmatn: https://github.com/rastikerdar/vazirmatn
- RastChin: https://www.rtl-theme.com/category/script/
- Zhaket: https://www.zhaket.com/web/category/script

## Skill maintenance

1. Add a dated entry to `CHANGELOG.md`.
2. Update the version table when Node/Next/Payload majors ship; verify the upgrade notes.
3. Add new threats to the security table with a concrete test.
4. Keep marketplace pricing and hosting notes current; never delete a security rule without recording why.
