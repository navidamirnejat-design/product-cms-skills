# Guide — Product & CMS Engineering Skills

This is the operating manual for the pack. It explains what each skill is for, how OpenCode finds and loads it, how to choose the right one, how to install/update it, and how to add a new one without lowering the quality bar.

---

## 1. What this pack is

A private library of **20 skills**:

- **4 product skills** — WordPress themes, WordPress plugins, static HTML templates, standalone marketplace scripts.
- **9 CMS skills** — a router (`cms-engineering`) plus October, Statamic, Craft, Wagtail, Payload, Directus, EmDash, and Winter.
- **7 custom-CMS skills** — Laravel, TypeScript, Django, Go, Rust, .NET, and a combined Rails/Phoenix/Spring skill.

A skill is not documentation. It is an **operating procedure**: when to use it, what the non-negotiables are, how to model the domain, which security gates apply, how to deploy, and what "done" means.

---

## 2. How OpenCode discovers skills

OpenCode scans the skills directory (default `~/.config/opencode/skills`), reads each `SKILL.md` frontmatter, and exposes the `name` + `description`. The description is the trigger surface: it should contain the English and Persian phrases a user would actually say.

Rules:

- One folder per skill; folder name is the skill id.
- `SKILL.md` must start with YAML frontmatter:
  ```yaml
  ---
  name: Human Readable Name
  description: "One paragraph with English + Persian triggers."
  ---
  ```
- Keep the description specific enough to route correctly, but broad enough to catch natural phrasing.
- After adding or editing a skill, start a new session (or reload skills) so the description is re-indexed.
- The body can be long; only the description is used for routing. Load the skill when the task matches, then follow its phases.

---

## 3. Which skill for which task

### Decision tree

```
Is the job publishing/editing content on an existing CMS?
├── Yes → which platform?
│   ├── October       → october-cms-engineering
│   ├── Statamic     → statamic-engineering
│   ├── Craft        → craft-cms-engineering
│   ├── Wagtail      → wagtail-engineering
│   ├── Payload      → payload-cms-engineering
│   ├── Directus     → directus-engineering
│   ├── EmDash       → emdash-engineering
│   ├── Winter       → winter-cms-engineering
│   └── undecided    → cms-engineering (router), then the platform skill
│
Is the core value a custom workflow, tenancy, or integration?
├── Yes → build custom → pick the team's language skill
│   ├── PHP/Laravel  → custom-cms-php-laravel
│   ├── TS/Next      → custom-cms-typescript
│   ├── Python       → custom-cms-python-django
│   ├── Go           → custom-cms-go
│   ├── Rust         → custom-cms-rust
│   ├── C#/.NET      → custom-cms-dotnet
│   └── Rails/Phoenix/Spring → custom-cms-other-stacks
│
Is the job a WordPress theme/plugin or a static template?
├── Theme   → wordpress-theme-engineering
├── Plugin  → wordpress-plugin-engineering
├── HTML    → html-template-engineering
└── Script  → marketplace-script-engineering
```

### CMS selection cheat sheet

| Need | First choice | Alternatives | Avoid |
|---|---|---|---|
| Marketing/content site, PHP team, Pro budget | Statamic | Craft, October | WordPress with many plugins |
| Sensitive workflow/registry/correspondence | Craft or October + Tailor | Custom Laravel + Filament | WordPress, flat-file CMS |
| Headless backend for a TS app | Payload | Directus | Strapi if security is the top criterion |
| Existing SQL database + admin panel | Directus | Payload | Rebuilding CRUD by hand |
| Max security for a content site | Static (Astro/Hugo) + Git CMS | EmDash (watch) | Runtime CMS with many plugins |
| Python team, editorial CMS | Wagtail | Django + custom admin | PHP CMS you cannot maintain |
| .NET enterprise | Orchard Core or Umbraco | Custom ASP.NET Core | PHP CMS in a .NET shop |
| Zero license budget | Payload, Directus (BSL tier), Wagtail, EmDash | Winter (Laravel 9 EOL risk), October free tier | LavaLite, Grav for exposed sites |
| Multi-tenant SaaS | Custom app | Directus/Payload as backend | Statamic multi-site (not multi-tenant) |

Full matrix and reasoning: `cms-engineering`.

---

## 4. The shared build workflow

Every CMS/custom skill follows the same shape:

```
Intake → Content model → Security baseline → Build in slices → QA gates → Deploy → Handoff → Patch
```

### Intake

Answer the 8 questions in `cms-engineering`:

1. Primary job (publish, workflow, API, app).
2. Who edits.
3. Team language.
4. Budget (license + updates + hosting + time).
5. Data sensitivity.
6. Scale (pages, entries, assets, locales, tenants).
7. Hosting location/constraints.
8. Who maintains it in 12 months.

### Content model

- Model content types, not pages.
- Separate structured data from presentation.
- Make relationships explicit.
- Draft/publish/revision from day one.
- Localization from day one if a second language is possible.
- Every content type needs an owner and lifecycle.
- Export must be possible.

### Security baseline

- 2FA/passkeys for every admin; no shared accounts.
- Admin behind VPN/IP allowlist/separate domain.
- Patch SLA: critical ≤ 24–48h, high ≤ 7 days.
- Minimum plugins; every plugin is code execution.
- Debug off, secrets out of the repo/webroot, least-privilege DB.
- Uploads validated, non-executable, object storage.
- CSRF, secure cookies, rate limits, audit log.
- Backups 3-2-1; restore tested.
- WAF/CDN, block `.env`, `.git`, backups, config files.
- Dependency updates automated with a review gate.

### Performance

1. HTTP/CDN cache.
2. Full-page cache.
3. Object cache (Redis/Memcached).
4. Query optimization (eager-loading, indexes, pagination).
5. Image pipeline.
6. Asset pipeline.
7. Background jobs.

Measure before optimizing: Lighthouse, TTFB, slow query log, queue depth.

### Deploy

- Immutable releases (artifact/container + symlink).
- Config as code (Craft Project Config, Statamic Git, October plugins/migrations, Payload migrations, Directus schema snapshots).
- Migrations before traffic; backup first.
- Queue workers + scheduler supervised.
- Health checks, logs, rollback plan.
- Backups: DB + uploads + config, off-site, restore-tested.

### Handoff

- Login/roles, publish flow, backup/restore, update procedure, emergency contacts.
- License/renewal calendar; advisory subscription; patch owner named.
- Do not hand over an admin account without 2FA and a password manager entry.

---

## 5. Custom CMS: language choice

| Language/stack | Best for | Main cost |
|---|---|---|
| PHP/Laravel + Filament | Iranian hosting, fastest delivery, biggest talent pool | PHP runtime; you own security |
| TypeScript/Next + Payload | Modern UI, SaaS, headless | Node hosting, npm supply chain, churn |
| Python/Django + Wagtail | Editorial CMS, data/AI integration | Smaller Iranian talent pool |
| Go | High-throughput APIs, single binary | No CMS/admin ecosystem; build more |
| Rust | Performance/safety-critical services | Compile time, ecosystem churn, hiring |
| C#/.NET | Enterprise, Microsoft shops | Hosting/licensing, heavier stack |
| Rails/Phoenix/Spring | Teams already on those stacks | Smaller local talent pool |

Rules:

- A custom CMS is only safer while the attack surface stays small and dependencies stay patched.
- Do not write auth, uploads, rich-text sanitization, and RBAC from scratch.
- The admin is usually 60–70% of the project; budget accordingly.
- If editors need a page builder/revisions/media on day one, buy a CMS.

---

## 6. Install

### Copy (recommended for stable use)

```bash
git clone git@github.com:navidamirnejat-design/opencode-product-skills.git
cd opencode-product-skills
./install.sh copy
```

Default target: `~/.config/opencode/skills`. Override:

```bash
OPENCODE_SKILLS_DIR=/path/to/skills ./install.sh copy
```

### Symlink (recommended while editing)

```bash
./install.sh link
```

This links each skill folder into the target, so edits in the repo are live. Do not mix copy and link for the same skill; remove the old folder first.

### Manual

```bash
cp -R cms-engineering ~/.config/opencode/skills/
cp -R craft-cms-engineering ~/.config/opencode/skills/
# ...
```

Start a new OpenCode session after installing.

### Verify

```bash
ls ~/.config/opencode/skills | sort
```

You should see the 20 skill folders. If a skill is not discoverable, check:

- `SKILL.md` exists at the folder root.
- Frontmatter starts on line 1 with `---`.
- `name` and `description` are present.
- The folder name is lowercase/hyphenated.
- You restarted the session.

---

## 7. Using skills

Natural language is enough:

- «برای راست‌چین یک قالب فروشگاهی بساز»
- «ساختار اصولی این قالب وردپرس را بررسی کن»
- «یک قالب HTML داشبورد مدیریتی بساز»
- «یک افزونه فاکتور ووکامرس بساز»
- «یک اسکریپت لاراول فروشگاهی با installer بساز»
- «چه سی‌ام‌اسی برای نامه‌نگاری مناسب است؟»
- «با October CMS یک سایت شرکتی بساز و امنیتش را چک کن»
- «یک CMS اختصاصی با Django و Wagtail بساز»
- «Access control های Payload را audit کن»

Explicit invocation is useful when routing is ambiguous:

```
use craft-cms-engineering
use custom-cms-python-django
```

---

## 8. Update protocol

1. Edit the relevant `SKILL.md`.
2. Add a dated entry to that skill's `CHANGELOG.md` (SemVer: major = workflow/security gate change, minor = new section, patch = wording/links).
3. If the change is a release gate, update the "Definition of done" checklist.
4. Run the QA checklist below.
5. Commit and push.
6. Start a new OpenCode session.

### QA checklist for a skill change

- [ ] Frontmatter parses; `name`/`description` present.
- [ ] Description includes English + Persian triggers and is not duplicated by another skill.
- [ ] Version claims are dated or sourced.
- [ ] Security guidance is specific (not "be secure").
- [ ] Commands are real and tested against the pinned version.
- [ ] Code snippets are syntactically plausible and free of secrets.
- [ ] "When not to use" exists.
- [ ] Definition of done is actionable.
- [ ] Changelog updated.
- [ ] No customer data, keys, or licensed assets.

### Adding a new platform skill

Copy an existing skill folder, then replace:

1. Frontmatter `name`/`description` (include Persian triggers).
2. "Current baseline" (version + license + PHP/Node/Python requirements).
3. Core concepts and project structure.
4. Build workflow and commands.
5. Content modeling.
6. Security (platform-specific).
7. Performance.
8. i18n/RTL.
9. Deployment/operations.
10. Productization/marketplace notes.
11. Common pitfalls.
12. Definition of done and references.
13. `CHANGELOG.md` entry.

Keep it 250–450 lines. A skill that repeats the framework docs is too long; a skill that only lists links is too short.

---

## 9. Troubleshooting

| Problem | Cause | Fix |
|---|---|---|
| Skill not discovered | Wrong folder/frontmatter | `SKILL.md` at root; `---` on line 1; restart session |
| Wrong skill selected | Overlapping descriptions | Narrow the description; add "use when" and "not for" |
| Skill body ignored | Task didn't match description | Invoke explicitly by id |
| Stale content | Edited after session start | Restart/reload skills |
| Duplicate skill ids | Copied folder with same name | Keep one; remove the old folder |
| Symlink loop | Linked into itself | Link from repo to target, not target to repo |
| Permission denied | Target dir ownership | `chmod`/`sudo` only if you own the target |

---

## 10. Privacy and repository rules

- The repo is private. Do not commit customer data, API keys, licensed assets, or client credentials.
- Use placeholders in examples: `example.com`, `<redacted>`, `sk_test_...`.
- Skills are generic. Project-specific decisions belong in the project repo.
- If a skill needs a real case study, anonymize it and remove identifiers.
- Rotate any secret that was accidentally committed; deleting the file is not enough.

---

## 11. Maintenance calendar

| Cadence | Task |
|---|---|
| Monthly | Review security advisories for the CMSs you actually run; patch criticals ≤ 48h |
| Quarterly | Re-check pinned versions and vendor pricing/EULA; update "Current baseline" |
| Quarterly | Run a restore drill on one production backup |
| Twice a year | Review the decision matrix; add/remove platforms based on real usage |
| On every change | Changelog + QA checklist |

---

## 12. شروع سریع (فارسی)

```bash
git clone git@github.com:navidamirnejat-design/opencode-product-skills.git
cd opencode-product-skills
./install.sh copy
```

بعد یک نشست جدید OpenCode باز کن. سپس کافی است طبیعی بپرسی:

- «چه سی‌ام‌اسی برای این پروژه مناسب است؟»
- «با October CMS سایت بساز و امنیتش را بررسی کن»
- «یک CMS اختصاصی با Laravel و Filament بساز»
- «پنل ادمین Django برای یک مجله بساز»
- «امنیت این نصب Directus را audit کن»

برای کارهای حساس، اول `cms-engineering` را لود کن تا تصمیم و چک‌لیست امنیتی یکسان بماند؛ بعد اسکیل پلتفرم را.

---

## 13. Glossary

- **CMS** — content management system; here, self-hosted platforms and custom builds.
- **Headless** — content backend with an API, no fixed front-end.
- **Flat-file** — content stored in files (Markdown/YAML), not a database.
- **Stache** — Statamic's file-content index.
- **Project Config** — Craft's YAML schema/settings layer.
- **StreamField** — Wagtail's block-based content field.
- **Capability manifest** — EmDash plugin permission declaration.
- **Policy** — Directus permission bundle applied to roles/users.
- **Threat model** — who can do what to which data, and what stops them.
- **RTO/RPO** — recovery time/point objectives for backups.
