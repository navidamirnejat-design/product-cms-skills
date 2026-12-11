---
name: Custom CMS — .NET / C#
description: "Build, audit, and ship bespoke CMS/content applications in C# with ASP.NET Core, EF Core, Blazor, Orchard Core, or Umbraco. Use when asked to build a custom CMS, admin panel, internal app, or .NET back office; to extend Orchard Core/Umbraco; or to review one for Identity/2FA, authorization, uploads, performance, deployment, or i18n/RTL. Persian triggers: «سی‌ام‌اس اختصاصی دات‌نت»، «پنل ادمین C#»، «اورچارد کور»، «آمبراکو»، «سیستم مدیریت محتوا با دات‌نت»، «امنیت پنل ASP.NET»."
---

# Custom CMS — .NET / C#

.NET is the strongest choice when the buyer already runs Microsoft infrastructure: Entra ID/AD, SQL Server, IIS, Azure, or an ERP with a .NET SDK. ASP.NET Core gives you Identity, authorization, configuration, DI, logging, health checks, and a mature ORM; Orchard Core and Umbraco add CMS primitives (content types, media, workflows, multi-tenancy, localization) that would take months to rebuild.

The trade-off is real: a bespoke .NET admin still costs 2–4 months for the basics (auth, users, roles, media, revisions, audit, search, exports), Blazor adds circuit and state complexity, and .NET hosting is less common and more expensive than PHP in Iran. Use a mature CMS when CMS breadth is the requirement; build custom when the workflow, SSO, or integration **is** the product.

**The security rule that governs this skill:** a custom CMS is only safer than a mature CMS while its attack surface stays small and its dependencies stay patched. Add a page builder, public uploads, a plugin API, and five integrations and you have rebuilt WordPress with fewer reviewers. Orchard Core and Umbraco win on disclosed-and-fixed vulnerabilities if you are not funding a patch owner.

## When to use

- An internal or enterprise back office with Entra ID/AD, SSO, granular approvals, or ERP/CRM integration.
- A team already on .NET, Windows/IIS, SQL Server, or Azure that must own the deployment.
- Extending Orchard Core for multi-tenant content, workflows, and modular features, or Umbraco for an editor-first site.
- A content app needing Identity, 2FA, resource-level authorization, audit, and background jobs.
- A vertical product (clinic, school, publisher, real-estate) sold to Microsoft-infrastructure companies, or a Blazor admin where server-rendered pages are too limited.

### When not to build this

| Requirement | Choose instead | Why |
|---|---|---|
| Marketing site, blog, 10–30 pages | WordPress, Statamic, Umbraco | Cheaper editors and hosting; no custom code |
| Tiny CRUD over five tables | Razor Pages + EF Core, no CMS layer | Don't build workflow you do not need |
| Non-technical editors or a 6-week launch | Umbraco, Orchard Core, WordPress | Admin UX/CMS primitives on day one |
| Buyer only has cPanel/shared PHP hosting | WordPress or Laravel | ASP.NET Core needs a VPS/IIS/Azure |
| Team is PHP/JS, no .NET ops | Laravel, Next.js, Payload | Hosting and talent fit matter |

Decision rule: build custom only when **at least two** are true — Microsoft identity/SSO is mandatory, the workflow is a differentiator, Orchard/Umbraco cannot express the model without fighting it, and you will own the app for 24+ months. Otherwise buy or start from a CMS starter.

## Non-negotiables

1. **Threat model before schema.** Classify data, list actors, define the tenant boundary, and name the admin hostname.
2. **Authorize the endpoint and the resource.** `[Authorize]` is not enough; run a resource handler or service check for every by-ID read/write.
3. **Tenant and owner come from claims**, never from the body, query string, or a hidden field. Cross-tenant access returns 404.
4. **Bind DTOs, never entities.** No over-posting of `TenantId`, `Role`, `IsAdmin`, `Status`, or `AuthorId`.
5. **Rich text is untrusted HTML.** Sanitize with an allowlist on write; Razor escapes by default; `Html.Raw`/`MarkupString` only after sanitizing.
6. **Uploads never execute.** Size limit, magic-byte decode, re-encode, pixel cap, no SVG, random key, private storage, safe response headers.
7. **Identity is configured, not assumed.** 2FA for admins, lockout, unique email, secure cookie, persisted Data Protection keys, security-stamp validation.
8. **Antiforgery on every cookie-auth write** — Razor Pages automatic, MVC global, Minimal APIs explicit with `UseAntiforgery` + `RequireAntiforgery`.
9. **Migrations are forward-only and reviewed.** No `EnsureCreated()` in production; no every-replica `Database.Migrate()`; back up before destructive changes.
10. **Patch monthly.** `dotnet list package --vulnerable --include-transitive`, lock files, central package versions, supported LTS.
11. **Custom stays safer only while it stays small.** No plugin marketplace or user-supplied Razor/Liquid; Persian/RTL and Shamsi are acceptance criteria, not a theme at the end.

## Stack and version baseline

| Layer | Baseline (Dec 2026) | Notes |
|---|---|---|
| Runtime | .NET 10 LTS, SDK 10.0.1xx, C# 14 | Supported through 2028; .NET 11 is STS — stay on 10 LTS for client work |
| Web | ASP.NET Core 10: Razor Pages, MVC, Minimal APIs, Blazor Web App, SignalR | Razor Pages is the default admin; Blazor for interactive islands |
| ORM | EF Core 10 LTS | Npgsql 10 or Microsoft.Data.SqlClient; `AddDbContextPool`, compiled queries |
| Database | PostgreSQL 17/18 or SQL Server 2022/2025 | Postgres for cost; SQL Server for Microsoft estates |
| Identity | ASP.NET Core Identity 10 | Cookie auth, TOTP authenticator, recovery codes, lockout |
| Authorization | Policy-based + resource handlers | `IAuthorizationService`, requirements, scoped handlers; OpenIddict/Duende for OIDC (Duende has commercial terms) |
| Validation | DataAnnotations + .NET 10 minimal-API validation, or FluentValidation 12 | Server-side always; client validation is UX |
| CMS | Orchard Core 3.0.1 (BSD-3-Clause) or Umbraco 19 (MIT core) | Orchard = modular/multi-tenant; Umbraco = editor-first |
| UI | Razor + htmx or Blazor; Bootstrap RTL/Tailwind | Vazirmatn self-hosted; no CDN dependency |
| Cache | `HybridCache`, output caching, Redis | Tags/eviction on publish; never cache authenticated admin |
| Jobs | `BackgroundService` + `Channel<T>`, Hangfire/Quartz | Durable jobs for email, thumbnails, exports, webhooks |
| Images | SkiaSharp (MIT) or Magick.NET | ImageSharp has a commercial license threshold; System.Drawing is Windows-only |
| Observability | Serilog 4 + OpenTelemetry .NET | JSON logs, OTLP traces/metrics, request IDs |
| Host | Kestrel behind Nginx/Caddy, IIS, Docker, Azure | TLS at the proxy; app enforces headers/limits; Azure App Service/Container Apps + Key Vault |

```bash
dotnet new webapp -n Acme.Cms.Web -o src/Acme.Cms.Web -f net10.0
dotnet new sln -n Acme.Cms && dotnet sln add src/Acme.Cms.Web
dotnet add src/Acme.Cms.Web package Microsoft.EntityFrameworkCore.Design --version 10.0.*
dotnet add src/Acme.Cms.Web package Npgsql.EntityFrameworkCore.PostgreSQL --version 10.0.* && dotnet add src/Acme.Cms.Web package Microsoft.AspNetCore.Identity.EntityFrameworkCore --version 10.0.*
dotnet tool install --global dotnet-ef --version 10.0.*
dotnet ef migrations add Initial -p src/Acme.Cms.Infrastructure -s src/Acme.Cms.Web
dotnet list package --vulnerable --include-transitive
```

Use Central Package Management (`Directory.Packages.props`), commit `packages.lock.json`, restore with `--locked-mode`, and pin exact versions in CI. `10.0.*` is for local scaffolding only.

## Architecture and folder structure

A modular monolith (or an Orchard Core solution with modules). One deployable, clear boundaries.

```text
src/
├── Acme.Cms.Web/  Acme.Cms.Admin/        # pages, endpoints, Razor/Blazor admin
├── Acme.Cms.Domain/  Acme.Cms.Contracts/ # entities, policies, DTOs
├── Acme.Cms.Infrastructure/              # EF Core, Identity, storage, integrations
├── Acme.Cms.Tests/                       # unit, integration, tenancy, Playwright
├── migrations/  recipes/  docs/
├── Directory.Packages.props  Directory.Build.props
├── Dockerfile  .env.example
```

Rules: pages/endpoints are thin; validation and authorization are explicit; EF Core lives in Infrastructure; `DbContext` is scoped per request and **never** shared across a Blazor circuit or parallel tasks (`IDbContextFactory` there); reads use `AsNoTracking`; transactions belong to an application service; options are validated at startup (`ValidateDataAnnotations().ValidateOnStart()`).

```csharp
var app = builder.Build();
app.UseForwardedHeaders();          // before IP/scheme consumers
app.UseExceptionHandler("/error");
app.UseHsts(); app.UseHttpsRedirection();
app.UseSerilogRequestLogging();
app.UseSecurityHeaders();           // CSP, nosniff, Referrer-Policy, frame denial
app.UseStaticFiles(); app.UseRouting();
app.UseAuthentication(); app.UseAuthorization(); app.UseRateLimiter(); app.UseAntiforgery();
app.MapRazorPages().RequireAuthorization(); app.MapControllers();
app.MapHealthChecks("/healthz");
app.Run();
```

`UseForwardedHeaders` must trust only your proxy (`KnownProxies`/`KnownNetworks`); otherwise rate limits and audit IPs are wrong. `ASPNETCORE_FORWARDEDHEADERS_ENABLED=true` trusts every proxy — use it only behind a trusted ingress.

## Content modeling

Model **content types and workflow**, not pages. A page is a composition.

- Write a content inventory: types, fields, relations, owners, lifecycle, publish authority.
- Explicit entities/tables for core types (`Post`, `Page`, `Media`, `Tenant`, `Revision`, `Redirect`, `Setting`, `AuditEvent`); JSON is for blocks, not for avoiding schema design. Every row has `Id, TenantId, Locale, Slug, Status, PublishedAt, AuthorId, CreatedAt, UpdatedAt, DeletedAt, Version`.
- Status is an enum stored as a string; revisions snapshot title/blocks/metadata on publish and every N edits, and restore writes a new revision.
- Slugs are unique per `(TenantId, Locale, Slug)`, Unicode-normalized, with 301 redirects on change; translations use a `TranslationGroupId` or translation table with a fallback chain.
- Soft delete with a query filter; hard delete only through a privileged, audited action. Blocks are a closed polymorphic DTO: max 200, depth 2, no raw HTML/script block.

```csharp
public sealed class PostConfig : IEntityTypeConfiguration<Post>
{
    public void Configure(EntityTypeBuilder<Post> b)
    {
        b.ToTable("posts"); b.HasKey(x => x.Id);
        b.Property(x => x.Slug).HasMaxLength(180).IsRequired();
        b.Property(x => x.Status).HasConversion<string>().HasMaxLength(20);
        b.Property(x => x.BlocksJson).HasColumnType("jsonb").IsRequired(); // nvarchar(max) on SQL Server
        b.HasIndex(x => new { x.TenantId, x.Locale, x.Slug }).IsUnique();
        b.HasIndex(x => new { x.TenantId, x.Locale, x.Status, x.PublishedAt }).IsDescending(false, false, false, true);
        b.HasQueryFilter(x => x.DeletedAt == null);
        b.Property(x => x.Version).IsRowVersion(); // xmin on Npgsql, rowversion on SQL Server
    }
}
```

```csharp
[JsonPolymorphic(TypeDiscriminatorPropertyName = "type")]
[JsonDerivedType(typeof(ParagraphBlock), "paragraph")]
[JsonDerivedType(typeof(ImageBlock), "image")]
public abstract record Block;

public sealed record ParagraphBlock(string Text) : Block;
public sealed record ImageBlock(Guid MediaId, string Alt) : Block;
[JsonUnmappedMemberHandling(JsonUnmappedMemberHandling.Disallow)]
public sealed record PostInput([property: Required, MaxLength(180)] string Title, [property: Required, MaxLength(180)] string Slug, PostStatus Status, string Body, IReadOnlyList<Block>? Blocks = null);
```

With Orchard Core, define Content Types, Parts, and Fields in the admin or a migration (`ContentDefinitionManager.AlterTypeDefinition`), and ship recipes for repeatable setup. Use its built-in versioning, `AutoroutePart`, `BodyPart`, localization, and workflows instead of reimplementing them. With Umbraco, model Document Types/compositions, use ModelsBuilder for strongly typed views, Block List/Grid for composition, and the Content Delivery API for headless clients. Do not fork either admin.

## Auth and authorization

- ASP.NET Core Identity cookie auth for the admin: invite-only, no public registration, confirmed email.
- Password length 12+ (no forced composition), lockout 5/15 min, no user enumeration; a breached-password check where available.
- 2FA TOTP + recovery codes, enforced for every admin (not merely available). Add an `amr=mfa` claim via a custom claims factory, or gate the admin until enrollment completes.
- Session/cookie `__Host-admin`, Secure, HttpOnly, SameSite=Lax, Path=/, 8 h, no sliding (plain name on local HTTP); rotate the security stamp on password/role change every 5 min.
- Data Protection keys persist outside the container and are shared by all replicas, protected at rest; otherwise cookies/antiforgery break on deploy or scale-out.
- Authorization: policies for coarse access, resource handlers for ownership/tenant, and a service re-check before writes. API tokens are scoped bearer tokens; no admin scope on integrations.
- Antiforgery: Razor Pages automatic, MVC global `[AutoValidateAntiforgeryToken]`, Minimal APIs explicit. Audit sign-in, 2FA, roles, publish, delete, export, impersonation, and settings changes (append-only).

```csharp
builder.Services.AddIdentity<AppUser, IdentityRole>(o =>
{
    o.Password.RequiredLength = 12; o.Password.RequireNonAlphanumeric = false;
    o.Password.RequireUppercase = false; o.Password.RequireLowercase = false; o.Password.RequireDigit = false;
    o.Lockout.MaxFailedAccessAttempts = 5; o.Lockout.DefaultLockoutTimeSpan = TimeSpan.FromMinutes(15);
    o.SignIn.RequireConfirmedEmail = true; o.User.RequireUniqueEmail = true;
})
.AddEntityFrameworkStores<AppDbContext>().AddDefaultTokenProviders();
builder.Services.ConfigureApplicationCookie(o =>
{
    o.Cookie.Name = "__Host-admin"; o.Cookie.Path = "/"; o.Cookie.HttpOnly = true;
    o.Cookie.SecurePolicy = CookieSecurePolicy.Always; o.Cookie.SameSite = SameSiteMode.Lax;
    o.ExpireTimeSpan = TimeSpan.FromHours(8); o.SlidingExpiration = false;
    o.LoginPath = "/admin/login"; o.AccessDeniedPath = "/admin/denied";
});
```

```csharp
builder.Services.AddDataProtection().PersistKeysToDbContext<KeysDbContext>()
    .SetApplicationName("Acme.Cms"); // stable across instances; protect keys at rest
builder.Services.Configure<SecurityStampValidatorOptions>(o => o.ValidationInterval = TimeSpan.FromMinutes(5));
```

```csharp
builder.Services.AddAuthorizationBuilder()
    .AddPolicy("AdminArea", p => p.RequireAuthenticatedUser().RequireRole("Admin", "Editor"))
    .AddPolicy("EditPost", p => p.AddRequirements(new EditPostRequirement()));
builder.Services.AddScoped<IAuthorizationHandler, EditPostHandler>();
public sealed class EditPostHandler(ITenantContext tenant) : AuthorizationHandler<EditPostRequirement, Post>
{
    protected override Task HandleRequirementAsync(
        AuthorizationHandlerContext ctx, EditPostRequirement req, Post post)
    {
        var userId = ctx.User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (tenant.Id == post.TenantId && (ctx.User.HasClaim("perm", "posts.edit.any")
            || post.AuthorId.ToString() == userId)) ctx.Succeed(req);
        return Task.CompletedTask;
    }
}
```

```cshtml
@page "/admin/posts/{id:long}/edit"
@model EditPostModel
@attribute [Authorize(Policy = "AdminArea")]
<form method="post" asp-antiforgery="true">
    <input asp-for="Input.Title" /><span asp-validation-for="Input.Title"></span>
    <textarea asp-for="Input.Body"></textarea><button type="submit">Save</button>
</form>
```

```csharp
[Authorize(Policy = "AdminArea")]
public sealed class EditPostModel(IPostService posts, IAuthorizationService authz) : PageModel
{
    [BindProperty] public PostInput Input { get; set; } = default!; // metadata form; blocks use the JSON endpoint
    public async Task<IActionResult> OnGetAsync(long id, CancellationToken ct)
    {
        var post = await posts.GetAsync(id, ct);
        if (post is null) return NotFound();
        if (!(await authz.AuthorizeAsync(User, post, "EditPost")).Succeeded) return Forbid();
        Input = PostInput.From(post); return Page();
    }
    public async Task<IActionResult> OnPostAsync(long id, CancellationToken ct)
    {
        if (!ModelState.IsValid) return Page();
        var result = await posts.UpdateAsync(User, id, Input, ct); // metadata-only; service re-checks
        return result switch { UpdateResult.NotFound => NotFound(),
            UpdateResult.Forbidden => Forbid(), _ => RedirectToPage("./Index") };
    }
}
```

```csharp
builder.Services.AddAntiforgery(o =>
{
    o.HeaderName = "X-CSRF-TOKEN"; o.Cookie.Name = "__Host-csrf";
    o.Cookie.SecurePolicy = CookieSecurePolicy.Always;
});
app.UseAntiforgery();
admin.MapPost("/posts", CreatePost).RequireAntiforgery().RequireRateLimiting("api");
```

For JSON clients, expose a `GET /api/admin/csrf` that calls `IAntiforgery.GetAndStoreTokens` and returns the request token; the client sends it in `X-CSRF-TOKEN`. Do not exempt `/api` from CSRF when it uses cookies.

## Security checklist

| Threat | .NET-specific control |
|---|---|
| IDOR / BOLA / tenants | Resource handler or service check on every by-ID route; tenant-scoped query; 404 across tenants; claims-only tenant; tenant-prefixed caches/jobs |
| Over-posting / mass assignment | DTOs + `[JsonUnmappedMemberHandling(Disallow)]`; `[BindNever]` on sensitive fields; never bind entities; System.Text.Json only |
| XSS/uploads | Razor encoding; `Html.Raw`/`MarkupString` only after sanitizing; size limit, decode/re-encode, pixel cap, no SVG, private storage, random key, `nosniff` |
| SSRF | Host allowlist, block private/link-local/metadata IPs, no auto-redirect, timeout; don't fetch arbitrary URLs |
| CSRF | Antiforgery tokens, `SameSite=Lax`, Origin check; Minimal APIs explicit; login CSRF too |
| Session/keys | `__Host-admin`, Secure, HttpOnly, SameSite, security-stamp revalidation; Data Protection keys persisted/shared/protected |
| Secrets/admin | User Secrets dev; env/Key Vault prod; no secrets in `appsettings.json`; Production env; Swagger off; separate host, 2FA, VPN/IP allowlist; login 5/15 min/IP, reset 3/h, upload 30/h, API 120/min; 429 + `Retry-After` |
| NuGet supply chain | Central versions, lock file, `--vulnerable`, package source mapping, signed/verified feeds |
| SQL injection | EF LINQ or parameterized `FromSqlInterpolated`; never `FromSqlRaw($"...")`; sort allowlist |

- **Uploads/rich text:** `IFormFile` length is client-declared and can lie; enforce at Kestrel/proxy and after reading. `ImageSharp` is good but check the Six Labors Split License; SkiaSharp (MIT) avoids the surprise, and `System.Drawing.Common` is Windows-only. Sanitize editor HTML with `Ganss.Xss`/HtmlSanitizer, force `rel="noopener noreferrer"`, block `javascript:`/`data:`, wrap decode in try/catch, and test `<img onerror>`/`<script>`.
- **SSRF:** block `10/8`, `172.16/12`, `192.168/16`, `127/8`, `169.254/16`, `::1`, `fc00::/7` after DNS resolution; use `SocketsHttpHandler.ConnectCallback` to pin the validated IP, disable redirects, 5 s timeout.
- **Data Protection/admin:** ephemeral keys log users out and break antiforgery after every deploy — persist and share them. Admin on a separate hostname, 2FA enforced, rate limit at the proxy **and** app, `noindex`, optional IP allowlist/VPN.

```csharp
[HttpPost("/admin/media"), Authorize(Policy = "AdminArea"), RequestSizeLimit(12 * 1024 * 1024)]
public async Task<IActionResult> Upload(IFormFile file, CancellationToken ct)
{
    if (file.Length is 0 or > 10 * 1024 * 1024) return BadRequest();
    await using var input = file.OpenReadStream();
    using var image = SKBitmap.Decode(input); // SkiaSharp; client contentType is ignored
    if (image is null || image.Width > 12_000 || image.Height > 12_000) return BadRequest();
    var key = $"{tenant.Id:N}/{Guid.NewGuid():N}.webp";
    var path = Path.Combine(_storage.PrivateRoot, key);
    Directory.CreateDirectory(Path.GetDirectoryName(path)!);
    using var data = SKImage.FromBitmap(image).Encode(SKEncodedImageFormat.Webp, 82);
    await using var output = System.IO.File.Create(path);
    data.SaveTo(output);
    await _media.CreateAsync(tenant.Id, key, ct);
    return Created($"/admin/media/{key}", null);
}
```

Serve files through an authenticated action with the correct `Content-Type` and `X-Content-Type-Options: nosniff`; use `File(stream, "application/octet-stream", safeName)` for attachments. Never serve originals from `wwwroot`.

```csharp
builder.Services.AddRateLimiter(o =>
{
    o.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    o.AddPolicy("login", ctx => RateLimitPartition.GetFixedWindowLimiter(
        ctx.Connection.RemoteIpAddress?.ToString() ?? "unknown",
        _ => new FixedWindowRateLimiterOptions
        { PermitLimit = 5, Window = TimeSpan.FromMinutes(15) }));
    o.AddPolicy("api", ctx => RateLimitPartition.GetSlidingWindowLimiter(
        ctx.User.FindFirstValue(ClaimTypes.NameIdentifier)
            ?? ctx.Connection.RemoteIpAddress?.ToString() ?? "anon",
        _ => new SlidingWindowRateLimiterOptions { PermitLimit = 120,
            Window = TimeSpan.FromMinutes(1), SegmentsPerWindow = 6 }));
    o.OnRejected = (ctx, _) => { ctx.HttpContext.Response.Headers.RetryAfter = "60";
        return ValueTask.CompletedTask; };
});
app.UseRateLimiter();
```

Per-account login throttling comes from Identity lockout; per-IP limits require correct `ForwardedHeaders`, or every request shares the proxy IP. Apply the `login` and `api` policies to their endpoints.

```csharp
var query = db.Posts.AsNoTracking()
    .Where(p => p.TenantId == tenantId && p.Locale == locale && p.Status == PostStatus.Published);
if (cursor is { } c) query = query.Where(p => p.PublishedAt < c.PublishedAt
    || (p.PublishedAt == c.PublishedAt && p.Id < c.Id));
var rows = await query.OrderByDescending(p => p.PublishedAt).ThenByDescending(p => p.Id)
    .Select(p => new PostListItem(p.Id, p.Slug, p.Title, p.PublishedAt)).Take(21).ToListAsync(ct);
```

## Performance

- EF Core: `AsNoTracking` for reads, project only needed columns, keyset pagination, `AddDbContextPool`, compiled queries for hot paths, `ExecuteUpdateAsync`/`ExecuteDeleteAsync` for bulk, `AsSplitQuery` only where needed, lazy loading off, `AutoInclude` off.
- Index the exact predicates and ordering: `(TenantId, Locale, Status, PublishedAt DESC)`; add filtered indexes for soft-deleted rows; verify with `EXPLAIN (ANALYZE, BUFFERS)` on Postgres or actual execution plans on SQL Server.
- Cache with `HybridCache` (memory + Redis) and output caching (`CacheOutput`, `EvictByTagAsync`) for anonymous public pages, tags evicted on publish. Vary by tenant/locale; never cache admin or `Set-Cookie` responses.
- Blazor Server: each circuit holds component state and a SignalR connection; memory and reconnection cost grow with users. Use streaming rendering, keep circuits small, and prefer WebAssembly or server-rendered pages for public traffic.
- Async all the way: no `.Result`/`.Wait()`, pass `CancellationToken`, keep long work in `BackgroundService`/Hangfire, and use `Channel<T>` for in-process queues.
- JSON: source-generated `JsonSerializerContext` for hot paths; response compression at the proxy. Budgets: cached public p95 < 200 ms, admin p95 < 500 ms, 10–20 queries per admin page; load test with k6/NBomber and watch thread-pool starvation and GC.

## Persian/RTL and i18n

- `<html lang="fa" dir="rtl">`; CSS logical properties (`margin-inline-start`, `inset-inline`); test mixed Persian/Latin/numbers. Self-host Vazirmatn woff2 in `wwwroot/fonts`; no Google Fonts dependency.
- Store UTC (`DateTimeOffset`/`timestamptz`); display with `PersianCalendar` or `CultureInfo("fa-IR")`. Never store Shamsi strings and never hand-roll leap years.
- Use `RequestLocalization` with `fa-IR`/`en-US`, `.resx` resources (`SharedResource.fa.resx`), and localized DataAnnotations messages. Keep `InvariantGlobalization=false`.
- Shamsi date picker: use a maintained JS component or a custom tag helper; the native `<input type="date">` is Gregorian. Convert at the edge, not in the database.
- Numbers/currency: `fa-IR` formatting for display; Latin digits for IDs/API/slugs/CSV; `decimal` money, integer minor units for payments, explicit **Toman vs Rial**. Content i18n: `Locale` + `TranslationGroupId`, per-locale slugs, `fa` fallback, `hreflang`, locale sitemap; UI strings in resources.
- Search: normalize ي→ی, ك→ک, آ/ا, diacritics, ZWNJ, Arabic-Indic digits; use a normalized column plus `pg_trgm` (Postgres) or a Persian collation/full-text index (SQL Server); test real content.
- Email/SMS/payments: RTL HTML with inline CSS, Shamsi dates, plain-text fallback; `ISmsProvider`/`IPaymentGateway` with Kavenegar/Melipayamak/SMS.ir and Zarinpal/Zibal/IDPay drivers. Verify callback signature/amount, idempotency, redacted payloads.
- Iran hosting: .NET is less common than PHP; Windows/IIS VPS or Linux Docker on ArvanCloud/Parspack/HostIran. Build/restore NuGet in CI (mirror or vendor if egress is unreliable), not on the production box. Do not build sanctions circumvention into the product; take legal advice on provider terms.

## Deployment and operations

- Publish framework-dependent (smaller, needs the ASP.NET runtime) or self-contained; `PublishReadyToRun` is optional. Do not use `PublishTrimmed` or Native AOT with EF Core/reflection-heavy CMS code.
- Docker: multi-stage SDK → `aspnet:10.0-noble-chiseled-extra` (the `-extra` tag keeps ICU/tzdata; plain chiseled breaks Persian culture and calendars), non-root `$APP_UID`, port 8080.

```dockerfile
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY Directory.Packages.props *.sln ./
COPY src/ src/
RUN dotnet restore --locked-mode
COPY . .
RUN dotnet publish src/Acme.Cms.Web/Acme.Cms.Web.csproj -c Release -o /app --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:10.0-noble-chiseled-extra AS final
WORKDIR /app
COPY --from=build /app .
USER $APP_UID
ENTRYPOINT ["dotnet", "Acme.Cms.Web.dll"]
```

- IIS: AspNetCoreModuleV2, in-process, app pool "No Managed Code", `web.config` from publish, HTTPS at IIS, `UseForwardedHeaders`. Nginx: `proxy_pass http://127.0.0.1:5000`, `X-Forwarded-For/Proto`, `client_max_body_size`, timeouts.
- Migrations: idempotent bundle (`dotnet ef migrations bundle`) in the release job with backup + lock; never `Database.Migrate()` on every replica at boot; expand/contract.
- Config/health: `appsettings.json` for non-secrets, env/Key Vault for secrets, `IOptions<T>` validated at startup; `/healthz` liveness, `/readyz` DB + storage + migration version (`AddDbContextCheck`), details internal only.
- Observability: Serilog JSON with request ID/tenant ID (no PII/tokens), OpenTelemetry OTLP, alerts on 5xx, p95, thread-pool starvation, failed jobs, disk > 85%.
- Backups/patch: Postgres PITR or SQL Server full/diff/log backups, media versioning, quarterly restore drill, RPO/RTO; monthly .NET/EF/Orchard/Umbraco updates on staging, keep the previous image.
- Zero downtime: two instances or slots, shared Data Protection keys, sticky sessions for Blazor Server, `HostOptions.ShutdownTimeout` and Kubernetes `terminationGracePeriodSeconds` above the drain time.

## Admin panel/editor UX

- Default to **Razor Pages + htmx** for CRUD and forms; add Blazor islands for the rich editor, media picker, or dashboard. Do not make the whole admin Blazor Server unless the team understands circuits, reconnection, and memory.
- Navigate by task (Content, Media, Taxonomy, People, Settings, Integrations, Reports), not by table. Lists need search, query-string filters, saved views, sort allowlist, bulk actions, streamed CSV, and pagination.
- Editor: title/slug preview, status, schedule, locale tabs, SEO fields, revision diff/restore, preview token, unsaved-changes warning, publish checklist, and 10–20 s autosave as an idempotent revision.
- Publish explicitly; use optimistic concurrency (`Version`/rowversion) so two editors do not overwrite each other silently.
- Media: alt text required, dimensions, variants, usage count, replace-in-place, no orphans. Forms: server validation, old input, antiforgery, disabled submit, `422` for htmx; permissions-aware UI plus server enforcement — hiding a button is not authorization.
- Orchard Core: extend with modules, themes, recipes, and workflows; customize the admin via permissions/placement, not a fork. Umbraco: use Document Types, Block List/Grid, ModelsBuilder, backoffice extensions/dashboards, and the Content Delivery API; do not fork Bellissima.

```razor
@attribute [Authorize(Policy = "AdminArea")]
@inject IPostService Posts
<AuthorizeView Policy="CanPublish">
    <Authorized><button @onclick="PublishAsync">Publish</button></Authorized>
</AuthorizeView>
@code {
    [Parameter] public long Id { get; set; }
    private Task PublishAsync() => Posts.PublishAsync(Id); // service re-checks permission
}
```

`AuthorizeView` is UX only; the service must re-check. Blazor Server auth state is fixed at circuit start — use a revalidating authentication state provider or force a refresh after role/2FA changes.

## Build vs buy

| Option | Pick when | License/cost | Admin UX | Ops burden |
|---|---|---|---|---|
| Orchard Core 3.0.1 | Multi-tenant CMS, content types, workflows, modules, Liquid | BSD-3-Clause | Good, developer-centric | Medium |
| Umbraco 19 | Editor-first sites, block editor, agency handoff | MIT core; some packages paid | Best-in-class for editors | Low–medium |
| Custom ASP.NET Core + EF | Workflow/SSO/ERP is the product; exact model | Your build cost | You own it | High |
| Headless CMS + .NET API | Need an admin now, .NET for domain/hot path | Subscription/ops | Mature | Medium |

Rule: CMS breadth with no differentiator → Orchard Core or Umbraco. Workflow is the product and you can fund 2+ years → build custom. Marketing/blog → WordPress. Do not build a CMS to get a blog.

## Marketplace/productization notes

- Iran reality: buyers expect PHP/cPanel; .NET hosting is a smaller, more expensive market. Sell to enterprises, banks, clinics, publishers, and Windows shops — not shared-host buyers.
- Product forms/pricing: vertical starter (clinic/school/publisher) on Orchard/Umbraco, custom admin template, packages/modules/themes, integration addons (SMS, payments, Shamsi, RTL); 8–25M toman for a starter with docs/seed/Docker/migrations and one deployment, modules/themes 1.5–6M, maintenance 15–20%/year.
- Deliverables: source or published binaries, `.sln`, `Directory.Packages.props`, lock files, Dockerfile, migration bundle, seed/recipe, admin-create CLI, `.env.example`, install/admin/developer/upgrade docs, Persian screenshots, changelog.
- Licensing: per-domain/per-instance, offline signed license (RSA/Ed25519) with 14–30 day grace, never brick when the license server is down, no PII; check Umbraco/Orchard package licenses and don't redistribute paid packages.
- Demo: nightly reset, seeded Persian content, no secrets, `noindex`, rate-limited, separate database. Support: sell a maintenance plan — .NET/EF/Orchard/Umbraco majors land on a schedule, and an unpatched CMS is a liability.
- Marketplace acceptance: `dotnet build --locked-mode` on a clean machine, SQL Server/Postgres option, Docker, no `bin/obj`, no secrets, license file, Persian install guide.

## Common pitfalls

- Binding EF entities to forms; over-posting `TenantId`, `Role`, `IsAdmin`, `AuthorId`.
- `[Authorize]` with no resource check — IDOR by design.
- `IgnoreQueryFilters()` sprinkled around; one call becomes a cross-tenant leak.
- Minimal APIs with cookie auth and no antiforgery; `/api` is not exempt because it is JSON.
- Ephemeral Data Protection keys in containers; random logouts and antiforgery failures after deploy.
- Identity 2FA enabled but not enforced for admins.
- A `DbContext` shared across a Blazor circuit or parallel tasks; crashes and stale data.
- `.Result`/`.Wait()` on async calls; thread-pool starvation under load.
- N+1 queries and lazy loading in admin lists; missing `AsNoTracking`.
- Chiseled image without ICU; `fa-IR`, `PersianCalendar`, and sorting break.
- A custom CMS with no named patch owner.

## Definition of done

- [ ] Threat model, data classification, tenancy boundary, and admin hostname documented.
- [ ] `dotnet build --locked-mode`, tests, `dotnet list package --vulnerable`, and a clean publish pass in CI.
- [ ] Identity: 2FA enforced, lockout, confirmed email, no public signup; `__Host-admin`/Secure/HttpOnly/SameSite verified; Data Protection keys persisted/shared.
- [ ] Resource authorization on every by-ID route (404 across tenants); DTO binding only, unknown JSON rejected, no over-posting.
- [ ] Antiforgery on every cookie-auth write (including Minimal APIs); login CSRF covered.
- [ ] Rich text sanitized with an allowlist; CSP/HSTS/nosniff/Referrer-Policy configured; uploads re-encoded, pixel-capped, private, non-executable, safely served.
- [ ] EF migrations reviewed, bundled, locked, restore-tested; no `EnsureCreated`; top queries planned/indexed, keyset pagination, no N+1, p95 budgets met.
- [ ] RTL admin, Vazirmatn self-hosted, `PersianCalendar` display, Toman/Rial labels, localized validation.
- [ ] `/healthz` + `/readyz`, Serilog/OTel, alerts, graceful shutdown; Docker/IIS reproducible; secrets from env/Key Vault; no debug mode; backup/restore drill passed with RPO/RTO.
- [ ] Admin UX: revisions, preview, schedule, media alt text, publish checklist.
- [ ] Orchard/Umbraco (if used) upgraded via supported paths; no forked admin.
- [ ] Docs: install, env, admin, editor, upgrade, backup, incident contacts.
- [ ] If sold: binaries/source, license with offline grace, demo reset, support SLA, no secrets in the package.

## References

- ASP.NET Core 10: https://learn.microsoft.com/aspnet/core/ · security: https://learn.microsoft.com/aspnet/core/security/ · Blazor: https://learn.microsoft.com/aspnet/core/blazor/
- Identity: https://learn.microsoft.com/aspnet/core/security/authentication/identity · Data Protection: https://learn.microsoft.com/aspnet/core/security/data-protection/
- Antiforgery: https://learn.microsoft.com/aspnet/core/security/anti-request-forgery · rate limiting: https://learn.microsoft.com/aspnet/core/performance/rate-limit
- Output caching: https://learn.microsoft.com/aspnet/core/performance/caching/output · EF Core 10: https://learn.microsoft.com/ef/core/
- Orchard Core: https://docs.orchardcore.net/ · Umbraco 19: https://docs.umbraco.com/
- OWASP Top 10: https://owasp.org/www-project-top-ten/ · ASVS: https://owasp.org/www-project-application-security-verification-standard/
- OWASP File Upload: https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html · SSRF: https://cheatsheetseries.owasp.org/cheatsheets/Server_Side_Request_Forgery_Prevention_Cheat_Sheet.html
- Vazirmatn: https://github.com/rastikerdar/vazirmatn · PersianCalendar: https://learn.microsoft.com/dotnet/api/system.globalization.persiancalendar
- RastChin: https://www.rtl-theme.com/category/script/ · Zhaket: https://www.zhaket.com/web/category/script
