---
name: EmDash Engineering
description: "Build, secure, deploy, and extend sites, themes, and plugins on EmDash (Astro/TypeScript CMS). Use when asked to build an EmDash site, collection, Portable Text editor, theme, sandboxed plugin, native plugin, MCP integration, Cloudflare/Node deployment, or to review one for plugin sandboxing, capabilities, uploads, performance, i18n/RTL, or marketplace packaging. Also use when comparing EmDash with WordPress, Payload, Directus, or a static Astro site. Persian triggers: «ام‌دش»، «EmDash»، «سی‌ام‌اس آسترو»، «پلاگین EmDash»، «سندباکس پلاگین»، «امنیت EmDash»، «قالب EmDash»."
---

# EmDash Engineering

EmDash is a full-stack TypeScript CMS built on Astro. It takes WordPress's admin/content/plugin model and rebuilds it on a typed schema, Portable Text, Astro rendering, and **sandboxed plugins with declared capabilities**. It runs on Cloudflare (D1 + R2 + Workers) or Node (SQLite/Postgres), and is MIT licensed.

**Current baseline (verify):** EmDash 1.7.x, Astro 7.x (check the peer dependency), Node 22/24, TypeScript strict. EmDash launched in 2026 and moves fast; pin the version and read the upgrade notes.

## When to use this skill

- Building a content site, blog, marketing site, or small storefront on EmDash.
- Modeling collections/fields, Portable Text, taxonomies, menus, widgets, layouts.
- Building a sandboxed or native plugin.
- Porting a WordPress theme/plugin or importing content.
- Deploying to Cloudflare or Node.
- Auditing plugin security, capabilities, uploads, or performance.
- Choosing between EmDash, WordPress, Payload, Directus, and static Astro.

## Non-negotiables

1. **Sandboxed plugins by default.** Native plugins are full-trust code; require code review.
2. **Capabilities are a contract.** Declare the minimum; review the consent screen with the site owner.
3. **`allowedHosts` for network access.** No wildcard egress.
4. **The admin is privileged.** Protect it with strong auth, passkeys/2FA where available, and IP allowlist for sensitive sites.
5. **Secrets stay in the platform secret store**, never in plugin code or the repo.
6. **Uploads are validated and served safely.** MIME/size/extension, object storage, no execution.
7. **Pin EmDash and plugin versions.** The ecosystem is young; breaking changes happen.
8. **Migrations are part of deploy.** Test on a copy; back up D1/SQLite/Postgres first.
9. **Watch advisories.** EmDash published a batch of security fixes in December 2026, including sandbox-related issues; patch promptly.
10. **Do not assume WordPress parity.** Verify plugin/theme compatibility before promising a migration.

---

## Stack baseline

| Layer | Default | Notes |
|---|---|---|
| Framework | Astro 7.x (check EmDash's peer dependency) | EmDash is an Astro integration; pin the supported Astro major |
| Language | TypeScript strict | Typed schema + generated types |
| Runtime | Cloudflare Workers or Node 22/24 | Deno compatibility exists |
| Database | D1/SQLite/Postgres/libSQL | Choose by host |
| Storage | R2/S3/MinIO/local | Object storage for production |
| Content | Portable Text (JSON) | Structured, render-anywhere |
| Auth | Passkeys, magic links, OAuth | GitHub/Google/Microsoft/Atmosphere |
| Plugins | Sandboxed (workerd) or native | Capability manifest |
| License | MIT | Free; you own support/security |

### Project structure

```
my-emdash-site/
├── src/
│   ├── pages/
│   ├── layouts/
│   ├── components/
│   ├── plugins/
│   │   └── my-plugin/
│   │       ├── emdash-plugin.jsonc
│   │       └── src/
│   ├── styles/
│   └── content/
├── public/
├── astro.config.mjs
├── wrangler.jsonc          # Cloudflare
├── package.json
└── .env
```

### Useful commands

```bash
npm create emdash@latest
npm run dev
npx emdash types
npx emdash migrate
pnpm exec emdash-plugin build
npm run build
npx wrangler deploy
```

---

## Build workflow

1. **Content model** — collections, fields, Portable Text, taxonomies, relations, menus, layouts.
2. **Scaffold** — `npm create emdash@latest`; choose Cloudflare or Node template.
3. **Schema** — define collections/fields in the admin or config; generate types.
4. **Templates** — Astro pages/layouts; query content with the EmDash API.
5. **Admin UX** — field groups, help text, preview, roles.
6. **Plugins** — sandboxed for integrations; native only when the sandbox cannot do it.
7. **i18n** — locales, translations, slugs, fallback.
8. **Security pass** — auth, capabilities, uploads, secrets, sandbox.
9. **Performance pass** — route caching, object cache, images, CDN.
10. **Deploy** — migrations, secrets, backups, health checks.

### Astro integration

```js
// astro.config.mjs
import { defineConfig } from 'astro/config'
import emdash from 'emdash/astro'
import { d1 } from 'emdash/db'

export default defineConfig({
  integrations: [
    emdash({
      database: d1(),
    }),
  ],
})
```

### Query content

```astro
---
import { getEmDashCollection, getEmDashEntry } from 'emdash'

const { entries: posts } = await getEmDashCollection('posts', {
  status: 'published',
  limit: 12,
  sort: '-publishedAt',
})

const { entry: post } = await getEmDashEntry('posts', Astro.params.slug)
---
```

- Use generated types (`npx emdash types`) in templates and plugins.
- Portable Text renders through components; do not `set:html` raw user content.
- Keep queries selective; avoid loading full collections into memory.

---

## Content modeling

1. **Collections are content types** (posts, pages, products); fields define the schema.
2. **Portable Text for rich content**, not raw HTML. Render with a component map.
3. **Blocks/sections for layouts**, taxonomies for classification, relations for real relationships.
4. **Menus/widgets/site settings** are first-class; use them instead of hardcoding.
5. **i18n from day one** if a second locale is likely; slugs and fallbacks need planning.
6. **Validation** in fields; do not rely on the editor UI.
7. **Drafts/revisions** for editorial content; preview before publish.
8. **Every collection needs an owner and lifecycle** (create, review, publish, archive).
9. **Export**: content is in the DB; plan a JSON/CSV export for portability.
10. **Avoid WordPress-style "everything is a post"**; model the domain.

---

## Plugins and capabilities

EmDash plugins have two formats:

| Format | Trust | Use for |
|---|---|---|
| Sandboxed | Isolated workerd; declared capabilities | Integrations, hooks, API routes, content automation |
| Native | Full server/React access | Admin UI extensions, custom blocks, deep integration |

Sandboxed plugin manifest:

```jsonc
// emdash-plugin.jsonc
{
  "slug": "plugin-slack-notify",
  "name": "Slack Notify",
  "version": "1.0.0",
  "capabilities": ["content:read", "network:request"],
  "allowedHosts": ["hooks.slack.com"],
  "hooks": {
    "content:afterPublish": "./src/after-publish.js"
  }
}
```

```js
// src/after-publish.js
export default async function (event, ctx) {
  if (event.content.status !== 'published') return
  await ctx.http.fetch('https://hooks.slack.com/services/...', {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ text: `Published: ${event.content.title}` }),
  })
}
```

Rules:

- Declare only the capabilities you need; every extra capability is shown to the operator for consent.
- `allowedHosts` is an allowlist; no wildcard egress.
- Sandboxed plugins cannot read env vars, the filesystem, other plugins' storage, or arbitrary hosts.
- Native plugins run with full trust: review code, pin versions, deploy via code review.
- Sandbox escapes are possible in any isolation layer; keep EmDash patched and monitor advisories.
- Plugin storage/KV is per-plugin; do not use it for secrets.
- Test the plugin with the sandbox enabled on both Cloudflare and Node (workerd setup differs).
- For marketplace plugins: manifest, README, screenshots, changelog, support terms, capability justification.

### Capability examples

- `content:read`, `content:write`, `content:publish`, `content:revisions:read`
- `comments:read`, `comments:moderate`
- `taxonomies:read`, `taxonomies:write`
- `redirects:read`, `redirects:write`
- `schema:read`
- `network:request` + `allowedHosts`
- `hooks.content-policy:register` for publish/schedule/unpublish policies

---

## Security

### Auth and admin

- First user setup: create the admin immediately; do not leave setup routes open.
- Prefer passkeys or magic links over passwords; enable OAuth providers with verified emails.
- Restrict admin access by role; subscribers should not see drafts.
- Sessions: secure cookies, expiration, rotation on privilege change.
- OAuth consent: verify the origin; EmDash had a clickjacking/consent advisory in 2026 — keep patched.
- Put the admin behind VPN/IP allowlist for sensitive sites.
- Audit admin actions; ship logs off-box.

### Secrets

- Use the platform secret store (Cloudflare secrets, Node env); never commit keys.
- Separate secrets per environment; rotate on staff change.
- Do not expose AI/search/provider keys to client components.
- Plugin settings that contain secrets should be masked and encrypted at rest where supported.

### Uploads

- Validate MIME + extension + size; allowlist images/documents.
- Store in R2/S3/MinIO; serve via CDN with correct `Content-Type` and `Content-Disposition`.
- Do not serve uploaded SVG/HTML as active documents; sanitize or force download.
- Limit image dimensions to avoid decompression bombs.
- Scan public uploads if untrusted users can upload.

### Sandbox and native plugins

- Keep `sandbox` enabled; do not fall back to in-process execution on Node without understanding the risk.
- Review native plugin code; it can read env/files/DB.
- Plugin capability consent is a security boundary; do not auto-approve.
- Monitor plugin updates; a compromised registry/marketplace is a supply-chain risk.
- Pin plugin versions; deploy from lockfile.

### Web/API

- HTTPS/HSTS; security headers (CSP, `X-Content-Type-Options`, `Referrer-Policy`, `frame-ancestors`).
- Rate-limit login, magic links, OAuth callbacks, public APIs, and AI endpoints.
- CORS exact origins for headless use.
- Validate all input at API routes; never trust Portable Text JSON from clients.
- SSRF: network allowlists, private-IP blocking for imports/webhooks.
- Disable dev-only endpoints in production; verify `NODE_ENV=production` builds.

---

## Performance

1. **Route caching**: cache public pages at the edge/CDN; invalidate on publish.
2. **Object cache**: Redis/KV for repeated queries and sessions.
3. **Astro output**: static where possible; SSR only for personalized pages.
4. **Images**: optimized formats, responsive sizes, CDN; avoid large originals.
5. **DB**: indexes, selective queries, pagination; D1 has limits—batch and cache.
6. **Portable Text**: render only needed blocks; avoid deep component trees.
7. **Plugins**: sandbox startup cost; lazy-load, limit hooks, and avoid heavy work on hot paths.
8. **MCP/AI**: rate-limit and cache; never let an agent run unbounded queries.
9. **Build**: split bundles, lazy-load admin components, keep client JS small.
10. **Measure**: Lighthouse, TTFB, cache hit ratio, D1 query time, plugin latency.

---

## Internationalization and RTL

- Configure locales; translate entries, menus, taxonomies, and slugs.
- Fallback chain: locale → default locale; test missing translations.
- Language switcher: preserve the entry, use localized URLs.
- Admin UI translation: check the current locale coverage; contribute missing strings.
- Persian/RTL: `lang="fa" dir="rtl"`, Vazirmatn, logical CSS, Shamsi dates, Persian digits.
- Portable Text: direction per block; mixed LTR code/URLs need `dir="ltr"` spans.
- SEO: `hreflang`, canonical per locale, localized sitemaps.

---

## Deployment and operations

### Cloudflare

```bash
npx wrangler d1 create my-emdash-db
npx wrangler r2 bucket create my-emdash-media
npx wrangler secret put EMDASH_SECRET
npx wrangler deploy
```

- Bind D1, R2, and the Worker Loader for the plugin sandbox.
- Run migrations before deploy; back up D1 (`wrangler d1 export`).
- Use route caching and Cloudflare cache rules; purge on publish.
- Monitor Workers logs, D1 errors, and sandbox failures.

### Node

```bash
npm ci
npx emdash migrate
npm run build
NODE_ENV=production node ./dist/server/entry.mjs
```

- SQLite: back up the file + WAL; use a persistent volume.
- Postgres: connection pooling, daily backups/PITR.
- Object storage: S3/R2/MinIO; do not use local disk in production.
- Reverse proxy (Nginx/Caddy) with TLS, gzip/brotli, and security headers.
- Sandbox on Node requires workerd/Worker Loader setup; verify it starts and limits resources.
- Health check: home page, admin login, DB, storage, sandbox.

### Upgrades

1. Read EmDash release notes and breaking changes.
2. Back up DB + uploads + secrets.
3. Update in staging; run migrations; test admin, content, plugins, sandbox.
4. Deploy; run migrations; clear caches; verify plugin capabilities.
5. Keep the previous release for rollback.

---

## WordPress migration and porting

- **Content import**: use the built-in WordPress importer; map authors, categories, tags, media, and slugs.
- **Themes**: port templates to Astro layouts/components; do not copy PHP.
- **Plugins**: rewrite as sandboxed plugins where possible; native only for admin UI.
- **SEO**: preserve permalinks or add redirects; migrate meta titles/descriptions; submit a new sitemap.
- **Media**: re-upload to R2/S3; update URLs; keep alt text.
- **Test**: compare rendered pages, redirects, forms, search, and feeds before cutover.
- **Do not promise 1:1 plugin parity**; EmDash's ecosystem is young.

---

## Productization and marketplace notes

- **License**: MIT, free. No per-site fee; you own support/security.
- **What sells**: EmDash themes, starter kits, sandboxed plugins, WordPress-to-EmDash migration services. The market is early; early movers can define categories.
- **Packaging**: theme with seed content, plugin with manifest/capabilities/docs, one-command setup, demo, changelog, support terms.
- **Positioning**: "WordPress-like admin, Astro performance, sandboxed plugins" — strong for agencies and security-conscious clients.
- **Iran**: Cloudflare Workers may be impractical for some clients; Node + SQLite/Postgres is the fallback. Object storage may need MinIO or a local S3-compatible service.
- **Support**: the ecosystem is young; expect API churn and plugin gaps. Price for migration and support.

---

## Common pitfalls

1. Installing native plugins without code review (full trust).
2. Granting broad capabilities/`allowedHosts` because it is easier.
3. Leaving setup/admin routes exposed.
4. Assuming WordPress plugin/theme parity.
5. Cloudflare-only assumptions; Node sandbox differs.
6. Ignoring EmDash advisories; the project had a December 2026 security batch.
7. Serving uploaded SVG/HTML as active content.
8. Unbounded AI/MCP queries or public API calls.
9. Migrating content without redirects/SEO mapping.
10. No D1/SQLite backup before migrations.
11. Plugin storage used for secrets.
12. Young API churn without pinned versions.

---

## Definition of done

- [ ] Admin user created; setup routes closed; passkeys/2FA/OAuth configured.
- [ ] Roles and capabilities reviewed; sandbox enabled; native plugins vetted.
- [ ] `allowedHosts` minimal; secrets in platform store.
- [ ] Uploads validated/stored in R2/S3; served safely.
- [ ] Rate limits, CORS, security headers, HTTPS.
- [ ] Route/object caching configured; images optimized.
- [ ] Persian/RTL and locales verified; slugs/fallbacks correct.
- [ ] Backups (DB + media + secrets) restore-tested.
- [ ] Migrations tested; deploy/rollback documented.
- [ ] Advisories subscribed; version pinned; upgrade procedure documented.
- [ ] Handoff docs: roles, publish flow, plugins, backups, support.

## References

- EmDash 1.7 docs: collections, content model, plugins (sandboxed/native), capabilities, deployment (Cloudflare/Node/Deno), database/storage, i18n, auth, themes, MCP.
- EmDash GitHub security advisories (December 2026 batch) and release notes.
- Astro docs; Cloudflare Workers/D1/R2; OWASP Top 10 / ASVS.
