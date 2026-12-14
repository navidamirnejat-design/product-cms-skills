---
name: wordpress-theme-engineering
description: "Build, audit, package, and sell production WordPress themes with AI. Use when asked to create or improve a WordPress theme, classic theme, block theme, hybrid theme, Elementor theme, WooCommerce theme, RTL/Persian theme, demo importer, theme options, theme marketplace product for RastChin/Zhaket/rtl-theme, or to review a theme for security, performance, accessibility, WordPress Coding Standards, Theme Check, WooCommerce HPOS, or WordPress.org submission. Also use for Persian requests like «قالب وردپرس بساز»، «قالب رو بهینه کن»، «قالب فروشگاهی»، «قالب راستچین»، «برای راست چین قالب بساز»، «ساختار اصولی قالب وردپرس»، «امنیت قالب»، «سرعت قالب»."
---

# WordPress Theme Engineering

A theme is a product with a lifecycle: discovery → architecture → build → QA → package → sell → support → update. AI can compress the build, but it cannot skip the architecture, the security review, the compatibility matrix, or the support debt. This skill is the operating system for doing all of it properly.

## When to use this skill

Use it for any of these:

- Building a new WordPress theme from a brief, a Figma file, a demo site, or a marketplace category.
- Converting a static HTML template into a WordPress theme.
- Adding WooCommerce, Elementor, LMS, booking, real-estate, or multi-vendor features.
- Auditing an existing theme for security, performance, accessibility, code quality, or marketplace acceptance.
- Packaging a theme for RastChin (rtl-theme.com), Zhaket, WordPress.org, ThemeForest, or a direct store.
- Creating a demo importer, theme options panel, companion plugin, or update mechanism.
- Persian/RTL localization: fonts, Shamsi dates, SMS OTP, Iranian gateways, invoice, wallet, Shahkar.

## Non-negotiables

1. **Never generate a whole theme in one shot.** Spec first, file tree second, one module at a time, review + lint after every slice.
2. **Escape on output, sanitize on input, verify intent with nonces, check capabilities.** No exceptions.
3. **No plugin territory in the theme.** Custom post types, shortcodes, SEO, analytics, forms, tracking, and business logic belong in a companion plugin. (WordPress.org forbids them in themes; marketplaces may tolerate bundling, but the clean architecture is the same.)
4. **No remote calls without explicit user consent.** No CDN, no phone-home, no tracking, no auto-downloading plugins.
5. **Every string is translatable.** Text domain = theme slug. RTL must be tested, not assumed.
6. **Every template must survive the Theme Unit Test Data**: long titles, no title, huge images, nested comments, password-protected posts, paginated posts, sticky posts, empty archives.
7. **Zero PHP notices, zero JS console errors, zero deprecations** with `WP_DEBUG=true`.
8. **Performance is a feature.** Budgets: LCP ≤ 2.5s, INP ≤ 200ms, CLS ≤ 0.1 on mobile 4G. A theme that loads 2 MB of JS fails the product, even if it looks good.
9. **Support is part of the product.** A marketplace theme needs 6–12 months of support, updates, and a 2-hour first-response SLA (RastChin's "پشتیبانی سریع" badge). Price the support into the product.
10. **License cleanly.** GPLv2+ for WordPress.org; for marketplaces, respect the original theme/plugin license and your reseller agreement. Never ship pirated code, fonts, or images.

---

## Phase 0 — Intake (ask only what you cannot infer)

Collect or infer:

| Field | Why it matters |
|---|---|
| Market | WordPress.org vs RastChin/Zhaket vs ThemeForest vs direct. Rules differ. |
| Theme type | Classic, block, hybrid, Elementor-first, WooCommerce-first. |
| Niche | Shop, education/LMS, medical, real estate, restaurant, corporate, news, personal. |
| Business model | One theme, theme + companion plugin, theme + ready site, theme + app. |
| Must-have integrations | WooCommerce, Elementor, Dokan, LMS, booking, SMS, gateways, Shahkar, wallet. |
| Demos | How many, which verticals, Persian/English/RTL. |
| Price & support | 1.5–2.5M toman niche theme; 5–9M ready site; support term. |
| Assets | Logo, fonts (licensed), images, Figma, copy. |
| Deadline & team | Solo or team; who handles support. |

If the user gives only "make me a shop theme", infer the rest from the niche and state assumptions in the spec. Do not block on questions.

### Deliverable: one-page product spec

Write `docs/PRODUCT-SPEC.md` before code:

- Positioning sentence: "A fast, Persian-first WooCommerce theme for ___."
- Target buyer and top 3 jobs-to-be-done.
- 5–12 demo map (name, vertical, key sections).
- Feature matrix: must / should / later.
- Differentiators (3 max): speed, built-in Iranian stack, niche workflow, app/PWA, no plugin dependency.
- Non-goals.
- Acceptance criteria and launch date.

---

## Phase 1 — Architecture decision

### Classic vs block vs hybrid

| Criterion | Classic (PHP templates) | Block / FSE | Hybrid |
|---|---|---|---|
| Iranian marketplace fit | Best (Elementor + WooCommerce norm) | Weak today | Good |
| Editing experience | Elementor/Customizer | Site Editor | Both |
| Build speed | Fast | Medium | Medium |
| WooCommerce maturity | Best | Improving | Good |
| Theme.json tokens | Optional | Required | Recommended |
| Support burden | Lower | Medium | Higher |
| Choose when | RastChin/Zhaket, Elementor buyer | WordPress.org, modern editorial | You need both |

**Default for RastChin/Zhaket:** classic theme shell + `theme.json` for editor tokens + Elementor + WooCommerce. **Default for WordPress.org:** block theme with `templates/index.html`, `parts/`, `patterns/`, `theme.json` v3. **Hybrid** only when the product genuinely needs both; it doubles the test matrix.

### Reference file tree (classic + Elementor + WooCommerce)

```
theme-slug/
├── style.css                     # required headers + minimal CSS
├── functions.php                 # bootstrap only, no business logic
├── theme.json                    # tokens, layout, editor styles
├── screenshot.png                # 1200x900, 4:3
├── readme.txt
├── CHANGELOG.md
├── LICENSE
├── composer.json                 # dev tooling only
├── package.json
├── phpcs.xml.dist
├── .editorconfig
├── inc/
│   ├── setup.php                 # after_setup_theme, menus, supports
│   ├── enqueue.php               # conditional assets
│   ├── template-tags.php
│   ├── template-functions.php
│   ├── customizer.php            # or admin/options.php
│   ├── class-nav-walker.php
│   ├── demo-importer.php
│   ├── updater.php
│   └── integrations/
│       ├── woocommerce.php
│       ├── elementor.php
│       └── companion.php
├── template-parts/
│   ├── header/
│   ├── footer/
│   ├── content/
│   ├── blog/
│   └── woocommerce/
├── templates/                    # custom page templates
├── woocommerce/                  # only when a hook cannot do it
├── assets/
│   ├── css/
│   ├── js/
│   ├── fonts/
│   ├── images/
│   └── icons/
├── languages/
│   └── theme-slug.pot
├── patterns/                     # block/hybrid only
├── parts/                        # block/hybrid only
└── docs/
    ├── PRODUCT-SPEC.md
    ├── ARCHITECTURE.md
    ├── DEMO-MAP.md
    └── QA-REPORT.md
```

Rules:
- `functions.php` only requires files and boots the theme. No 2,000-line god file.
- Prefix everything with a 4+ letter unique prefix. Namespace PHP classes (`Vendor\Theme\...`).
- **Post type names must stay ≤ 20 characters** (WordPress 6.8+ rejects longer names in `register_post_type()` with `_doing_it_wrong`, failing silently in production). With long brand prefixes use a shortened CPT prefix (e.g. `amoozeshbaz_` for functions/meta but `amooz_` for CPT slugs); taxonomies ≤ 32 chars. Assert lengths in any scripted rename.
- One class per file, PSR-4 autoload for `inc/` if the theme is large.
- Template parts are dumb: receive data via `get_template_part()` args or `$args`, no queries inside.
- Keep companion-plugin features out of the theme folder.
- Child-theme ready: use `get_template_directory()` for PHP includes and `get_stylesheet_directory()`/`get_stylesheet_directory_uri()` for assets and overridable templates when child themes are supported.

---

## Phase 2 — Scaffold

Use a local environment, not a live site:

```bash
# Option A: wp-env (Docker)
npx @wordpress/env start

# Option B: plain docker compose (when wp-env hangs or you need control)
# wordpress:latest + mysql:8.4 + wordpress:cli (entrypoint: sleep infinity),
# theme/plugin bind-mounted into wp-content; pick a free high port (local
# proxies often squat low ones). Run wp-cli as www-data
# (`docker compose exec -u www-data cli wp ...`) and chown as root when needed.

# Option C: LocalWP / Laragon / Valet + a clean WP install

# Dev tooling
composer require --dev wp-coding-standards/wpcs \
  phpcompatibility/phpcompatibility-wp \
  dealerdirect/phpcodesniffer-composer-installer
composer require --dev phpunit/phpunit

npm init -y
npm install --save-dev @wordpress/scripts \
  eslint prettier stylelint @wordpress/eslint-plugin \
  @wordpress/stylelint-config
```

`phpcs.xml.dist` baseline:

```xml
<?xml version="1.0"?>
<ruleset name="Theme">
  <file>.</file>
  <exclude-pattern>vendor/*</exclude-pattern>
  <exclude-pattern>node_modules/*</exclude-pattern>
  <exclude-pattern>assets/build/*</exclude-pattern>
  <arg name="extensions" value="php"/>
  <arg value="sp"/>
  <rule ref="WordPress"/>
  <rule ref="WordPress-Extra"/>
  <rule ref="WordPress-Docs"/>
  <rule ref="PHPCompatibilityWP"/>
  <config name="testVersion" value="7.4-"/>
  <config name="minimum_supported_wp_version" value="6.4"/>
</ruleset>
```

Minimum versions: support the oldest WordPress the product promises (`Requires at least`), test on the latest (7.2 at time of writing) and the previous major. PHP: claim 7.4+ only if you actually test it; recommend 8.1–8.3 for new products. Test 8.3/8.4.

---

## Phase 3 — Implementation slices

Build in this order. Each slice ends with lint + a manual check + a commit.

### 3.1 Bootstrap

`functions.php`:

```php
<?php
/**
 * Theme bootstrap.
 *
 * @package Theme_Slug
 */

defined( 'ABSPATH' ) || exit;

define( 'THEME_SLUG_VERSION', '1.0.0' );
define( 'THEME_SLUG_DIR', get_template_directory() );
define( 'THEME_SLUG_URI', get_template_directory_uri() );

require_once THEME_SLUG_DIR . '/inc/setup.php';
require_once THEME_SLUG_DIR . '/inc/enqueue.php';
require_once THEME_SLUG_DIR . '/inc/template-tags.php';
require_once THEME_SLUG_DIR . '/inc/template-functions.php';

if ( is_admin() ) {
	require_once THEME_SLUG_DIR . '/inc/customizer.php';
}

if ( class_exists( 'WooCommerce' ) ) {
	require_once THEME_SLUG_DIR . '/inc/integrations/woocommerce.php';
}

if ( did_action( 'elementor/loaded' ) ) {
	require_once THEME_SLUG_DIR . '/inc/integrations/elementor.php';
}
```

`inc/setup.php`:

```php
<?php
defined( 'ABSPATH' ) || exit;

add_action( 'after_setup_theme', 'theme_slug_setup' );
function theme_slug_setup() {
	load_theme_textdomain( 'theme-slug', get_template_directory() . '/languages' );

	add_theme_support( 'title-tag' );
	add_theme_support( 'automatic-feed-links' );
	add_theme_support( 'post-thumbnails' );
	add_theme_support( 'html5', array( 'search-form', 'comment-form', 'comment-list', 'gallery', 'caption', 'style', 'script' ) );
	add_theme_support( 'custom-logo', array( 'height' => 80, 'width' => 240, 'flex-height' => true, 'flex-width' => true ) );
	add_theme_support( 'align-wide' );
	add_theme_support( 'responsive-embeds' );
	add_theme_support( 'editor-styles' );
	add_editor_style( 'assets/css/editor.css' );

	register_nav_menus( array(
		'primary' => __( 'Primary Menu', 'theme-slug' ),
		'footer'  => __( 'Footer Menu', 'theme-slug' ),
	) );
}
```

Do not remove core hooks (`wp_generator`, `rsd_link`, etc.) just to "clean" the head; that is plugin territory and breaks things. If the product needs it, make it an explicit option in a companion plugin.

### 3.2 Design tokens

Use `theme.json` v3 for palette, typography, spacing, layout, and block styles. Even classic themes benefit: the block editor and reusable blocks inherit the tokens. Minimal:

```json
{
  "$schema": "https://schemas.wp.org/trunk/theme.json",
  "version": 3,
  "settings": {
    "appearanceTools": true,
    "layout": { "contentSize": "760px", "wideSize": "1200px" },
    "color": {
      "palette": [
        { "slug": "ink", "color": "#111827", "name": "Ink" },
        { "slug": "paper", "color": "#ffffff", "name": "Paper" },
        { "slug": "brand", "color": "#0f766e", "name": "Brand" },
        { "slug": "muted", "color": "#6b7280", "name": "Muted" }
      ]
    },
    "typography": {
      "fluid": true,
      "fontFamilies": [
        {
          "slug": "body",
          "name": "Body",
          "fontFamily": "\"Vazirmatn\", system-ui, sans-serif",
          "fontFace": [
            { "fontFamily": "Vazirmatn", "fontWeight": "400", "fontStyle": "normal", "src": [ "file:./assets/fonts/Vazirmatn-Regular.woff2" ] }
          ]
        }
      ],
      "fontSizes": [
        { "slug": "small", "size": "0.875rem", "name": "Small" },
        { "slug": "medium", "size": "1rem", "name": "Medium" },
        { "slug": "large", "size": "1.5rem", "name": "Large" },
        { "slug": "x-large", "size": "2.25rem", "name": "Extra Large" }
      ]
    },
    "spacing": { "units": [ "px", "em", "rem", "vh", "vw", "%" ] }
  },
  "styles": {
    "color": { "background": "var(--wp--preset--color--paper)", "text": "var(--wp--preset--color--ink)" },
    "typography": { "fontFamily": "var(--wp--preset--font-family--body)", "lineHeight": "1.7" },
    "elements": {
      "link": { "color": { "text": "var(--wp--preset--color--brand)" } },
      "button": { "color": { "background": "var(--wp--preset--color--brand)", "text": "#fff" } }
    }
  }
}
```

Rules:
- Tokens are the single source of truth. Do not duplicate hex values in 40 CSS files.
- Use `var(--wp--preset--...)` in CSS; fall back to custom properties for non-block themes.
- Keep palette ≤ 8 colors; typography ≤ 6 sizes. More choices = worse design and worse performance.
- Self-host fonts. `font-display: swap`. Preload only the one weight used above the fold.

### 3.3 Template hierarchy

Know the order; do not create a template you do not need. Core order (classic):

```
front-page.php → home.php → page.php → singular.php → index.php
single-{post_type}.php → single.php → singular.php
category-{slug}.php → category-{id}.php → category.php → archive.php
taxonomy-{tax}-{term}.php → taxonomy-{tax}.php → taxonomy.php → archive.php
author-{nicename}.php → author-{id}.php → author.php → archive.php
archive-{post_type}.php → archive.php
search.php
404.php
```

Use `get_template_part( 'template-parts/content', get_post_type() )` and pass args:

```php
get_template_part( 'template-parts/card', 'post', array( 'show_excerpt' => true ) );
```

Block themes: `templates/index.html` is required; `templates/single.html`, `archive.html`, `404.html`, `search.html`; `parts/header.html`, `parts/footer.html`. Use `wp:template-part`, `wp:post-template`, `wp:query`. Do not mix PHP templates into a block theme unless you know the fallback rules.

### 3.4 CSS architecture

- Layers: `@layer reset, tokens, base, layout, components, utilities;`
- Naming: BEM for components (`.c-card__title`), utilities for spacing/visibility.
- Logical properties for RTL: `margin-inline-start`, `padding-inline-end`, `inset-inline-start`, `border-inline-start`.
- Fluid type: `clamp(1rem, 0.9rem + 0.5vw, 1.125rem)`.
- Dark mode: `@media (prefers-color-scheme: dark)` + a manual `[data-theme="dark"]` override. Test contrast in both.
- Focus: `:focus-visible` with a 2px outline and offset; never `outline: none` without a replacement.
- Reduced motion: `@media (prefers-reduced-motion: reduce) { *, *::before, *::after { animation-duration: .01ms !important; transition-duration: .01ms !important; } }`
- No `!important` except utilities or third-party overrides with a comment.
- Keep CSS under ~120 KB uncompressed for the main bundle; split WooCommerce/Elementor styles.

### 3.5 JavaScript

- ES modules, bundled with `@wordpress/scripts` or Vite. No jQuery unless the dependency is already in WordPress and you genuinely need it.
- Enqueue with `defer` or the WP 6.3+ `strategy` arg:

```php
wp_enqueue_script(
	'theme-slug-main',
	THEME_SLUG_URI . '/assets/js/main.js',
	array(),
	THEME_SLUG_VERSION,
	array( 'in_footer' => true, 'strategy' => 'defer' )
);
```

- Pass data with `wp_localize_script` or `wp_add_inline_script`; escape and validate everything on the PHP side.
- Progressive enhancement: navigation, filters, and forms must work without JS where feasible.
- No global namespace pollution; one IIFE/module entry.
- No `eval`, no `innerHTML` with untrusted data, no `document.write`.

### 3.6 Security

Every dynamic output:

```php
echo esc_html( $title );
echo esc_attr( $class );
echo esc_url( $url );
echo wp_kses_post( $rich_text );
echo wp_json_encode( $data );
```

Every input:

```php
$name  = isset( $_POST['name'] ) ? sanitize_text_field( wp_unslash( $_POST['name'] ) ) : '';
$email = isset( $_POST['email'] ) ? sanitize_email( wp_unslash( $_POST['email'] ) ) : '';
$id    = isset( $_POST['id'] ) ? absint( $_POST['id'] ) : 0;
```

Nonce + capability:

```php
if ( ! isset( $_POST['theme_slug_nonce'] ) || ! wp_verify_nonce( sanitize_key( $_POST['theme_slug_nonce'] ), 'theme_slug_save' ) ) {
	wp_die( esc_html__( 'Security check failed.', 'theme-slug' ) );
}
if ( ! current_user_can( 'edit_theme_options' ) ) {
	wp_die( esc_html__( 'You are not allowed to do this.', 'theme-slug' ) );
}
```

Database:

```php
global $wpdb;
$rows = $wpdb->get_results(
	$wpdb->prepare( "SELECT * FROM {$wpdb->prefix}theme_slug_items WHERE status = %s AND id > %d", $status, $id )
);
```

Never: `eval()`, `extract()`, `create_function()`, backticks, `@` to hide errors, `unserialize()` on untrusted data, direct `$_GET`/`$_POST` in SQL/HTML, `file_get_contents()` on a remote URL without `wp_remote_get()`, arbitrary file writes, `include` of a user-controlled path.

### 3.7 Performance

- Conditional enqueue: only load shop CSS/JS on shop pages, Elementor widget assets only when the widget is used.
- `wp_enqueue_style`/`script` with a version; no `filemtime()` in production.
- Images: `wp_get_attachment_image()` with `sizes`/`srcset`; `loading="lazy"` except the LCP image; `fetchpriority="high"` on the hero.
- Fonts: self-hosted, subset, `font-display: swap`, preload one weight.
- Critical CSS: inline the above-the-fold CSS for the home/shop templates; defer the rest.
- Queries: `no_found_rows => true`, `fields => 'ids'`, `update_post_meta_cache => false`, `update_term_meta_cache => false` when you do not need them. Avoid `query_posts()`. Use `WP_Query` and `wp_reset_postdata()`.
- Transients for expensive menus/megamenu/related products; object cache compatible.
- No sliders with 10 libraries; one small slider or CSS scroll-snap.
- Measure: Lighthouse mobile, WebPageTest, Chrome DevTools performance profile. Budget: JS ≤ 200 KB gzip for the home page, CSS ≤ 80 KB gzip, LCP ≤ 2.5s.

### 3.8 Accessibility

- Skip link first focusable, visible on focus, targets `#main`.
- Landmarks: `header`, `nav`, `main`, `aside`, `footer`; one `h1` per page; logical heading order.
- Every form control has a `<label>`; errors are text, not color-only.
- Keyboard: menus, modals, tabs, sliders, mobile nav; Esc closes; focus returns.
- `aria-expanded`, `aria-controls`, `aria-hidden` only when needed; no ARIA that duplicates native semantics.
- Contrast 4.5:1 (normal text), 3:1 (large text/UI). Target size 24×24 px minimum (WCAG 2.2).
- `prefers-reduced-motion`; no autoplay with sound; pause controls for carousels.
- Test with axe DevTools, WAVE, keyboard only, and a screen reader (VoiceOver/NVDA) on the main flows.

### 3.9 i18n, RTL, Persian

```php
load_theme_textdomain( 'theme-slug', get_template_directory() . '/languages' );
esc_html_e( 'Read more', 'theme-slug' );
printf( esc_html__( 'Showing %s results', 'theme-slug' ), esc_html( number_format_i18n( $count ) ) );
```

- Use `number_format_i18n()` and `date_i18n()`/`wp_date()`; never hardcode formats.
- For Jalali dates, use `IntlDateFormatter` with `fa_IR@calendar=persian` when `intl` is available, or a maintained PHP Jalali library. Wrap it in one helper (`theme_slug_jalali_date()`), never scatter the logic.
- RTL: `is_rtl()`, `wp_style_add_data( 'theme-slug-style', 'rtl', 'replace' )` for classic stylesheets, logical CSS properties, and test the mobile menu/direction-sensitive icons.
- Persian fonts: license them (Vazirmatn, Estedad, Shabnam, Yekan Bakh — check each license), subset to Arabic/Persian glyphs, and set `font-feature-settings: "ss01"` only if the font supports it.
- Persian numerals: use `number_format_i18n()`; do not convert digits in CSS.

### 3.10 WooCommerce integration

Declare support:

```php
add_action( 'after_setup_theme', function () {
	add_theme_support( 'woocommerce' );
	add_theme_support( 'wc-product-gallery-zoom' );
	add_theme_support( 'wc-product-gallery-lightbox' );
	add_theme_support( 'wc-product-gallery-slider' );
} );
```

HPOS compatibility (required for modern WooCommerce):

```php
add_action( 'before_woocommerce_init', function () {
	if ( class_exists( \Automattic\WooCommerce\Utilities\FeaturesUtil::class ) ) {
		\Automattic\WooCommerce\Utilities\FeaturesUtil::declare_compatibility( 'custom_order_tables', __FILE__, true );
	}
} );
```

Template overrides:
- Copy only the templates you must change into `woocommerce/`.
- Keep the `@version` header and update it when WooCommerce changes.
- Prefer hooks: `woocommerce_before_shop_loop`, `woocommerce_after_shop_loop_item`, `woocommerce_single_product_summary`, `woocommerce_cart_collaterals`.
- Never override `checkout/form-checkout.php` or `cart/cart.php` unless you are prepared to maintain the block checkout too. WooCommerce 8.3+ uses block cart/checkout by default; style them with theme.json/global styles, and keep the classic shortcode pages working.
- Test with HPOS enabled and disabled, and with the cart/checkout blocks and shortcodes.
- Test variable products, grouped products, virtual/downloadable, out-of-stock, sale prices, coupons, shipping zones, taxes, and guest checkout.

Iranian shop features (companion plugin or explicit integration):
- 7+ gateways (Zarinpal, Zibal, IDPay, Digipay, SnappPay, Saman, Mellat, Parsian).
- SMS OTP + 5–6 SMS providers + 38 order events.
- Invoice, proforma, postal label, order tracking, wallet, cashback, abandoned cart.
- Shahkar identity verification, national ID, postal code.
- Shamsi date, Persian numerals, Iranian map, Aparat embeds.
- Multi-vendor (Dokan/WCFM) only if you will support it; it doubles the test matrix.

### 3.11 Elementor integration

Register a category:

```php
add_action( 'elementor/elements/categories_registered', function ( $elements_manager ) {
	$elements_manager->add_category( 'theme-slug', array(
		'title' => esc_html__( 'Theme Slug', 'theme-slug' ),
		'icon'  => 'fa fa-plug',
	) );
} );
```

Register widgets:

```php
add_action( 'elementor/widgets/register', function ( $widgets_manager ) {
	require_once THEME_SLUG_DIR . '/inc/elementor/class-theme-slug-products.php';
	$widgets_manager->register( new \Theme_Slug\Elementor\Products_Widget() );
} );
```

Widget skeleton:

```php
namespace Theme_Slug\Elementor;

use Elementor\Widget_Base;
use Elementor\Controls_Manager;

class Products_Widget extends Widget_Base {
	public function get_name() { return 'theme-slug-products'; }
	public function get_title() { return esc_html__( 'Products', 'theme-slug' ); }
	public function get_icon() { return 'eicon-products'; }
	public function get_categories() { return array( 'theme-slug' ); }
	public function get_style_depends() { return array( 'theme-slug-shop' ); }

	protected function register_controls() {
		$this->start_controls_section( 'content', array( 'label' => esc_html__( 'Content', 'theme-slug' ) ) );
		$this->add_control( 'limit', array(
			'label'   => esc_html__( 'Limit', 'theme-slug' ),
			'type'    => Controls_Manager::NUMBER,
			'default' => 8,
			'min'     => 1,
			'max'     => 24,
		) );
		$this->end_controls_section();
	}

	protected function render() {
		$settings = $this->get_settings_for_display();
		$limit    = absint( $settings['limit'] );
		$query    = new \WP_Query( array(
			'post_type'      => 'product',
			'posts_per_page' => $limit,
			'post_status'    => 'publish',
			'no_found_rows'  => true,
		) );
		if ( $query->have_posts() ) {
			echo '<div class="theme-slug-products">';
			while ( $query->have_posts() ) {
				$query->the_post();
				wc_get_template_part( 'content', 'product' );
			}
			echo '</div>';
			wp_reset_postdata();
		}
	}
}
```

Rules:
- Escape every control value on render.
- Use `get_style_depends()`/`get_script_depends()` so assets load only when the widget is used.
- Do not require Elementor Pro. Test with free Elementor and with Pro.
- Keep widget CSS scoped; Elementor's editor is fragile.
- Add editor preview styles if the widget looks broken in the panel.
- **Coverage rule for marketplace themes:** every page section the theme ships (hero, listings, curriculum, teachers, webinars, FAQ, testimonials, pricing, stats, player, CTA, contact…) must exist as its own widget with a Content tab AND a Style tab (colors/typography via `selectors`), so buyers can rebuild any page natively in Elementor. Ship a widget-coverage list in the docs and keep it in sync with the register map.
- Demo home pages should be seeded as real Elementor documents (`_elementor_data` + `_elementor_edit_mode=builder` + `_elementor_template_type=wp-page`) composed of your own widgets — never as HTML blobs.

### 3.12 Demo importer

Requirements:
- One-click, idempotent, resumable, and reversible.
- Import: content (WXR or JSON), menus, widgets/block patterns, Customizer/options, front page + reading settings, images, and demo-specific CSS.
- Never overwrite existing user content without confirmation.
- Record `theme_slug_demo_imported` and `theme_slug_demo_version`.
- Use `WP_Import` or WP-CLI `wp import`; for images use `download_url()` + `media_handle_sideload()`.
- Provide a "Reset demo" tool with a clear warning.
- Do not import on every activation; activation should only register menus/options.

Pseudo-flow:

```php
if ( ! current_user_can( 'manage_options' ) ) { wp_die(); }
check_admin_referer( 'theme_slug_import_demo' );
if ( get_option( 'theme_slug_demo_imported' ) ) { /* ask to reset */ }
// 1. import content, 2. map menus, 3. set front page, 4. import widgets/options, 5. flush cache.
update_option( 'theme_slug_demo_imported', time() );
```

#### Multi-demo registry (marketplace default)

A marketplace theme ships 4–6 demos, not one. Model each demo as a config entry in one registry class:

- `slug, label, desc` — shown as a radio list on the demo admin page with an "apply" button (nonce + `manage_options`).
- `palette` + `font` + `toggles` — written to the single settings option; the theme must consume these as CSS custom properties in inline `:root` CSS, otherwise per-demo palettes silently do nothing (verify the wiring, don't assume).
- `products` — demo-only catalog entries, idempotent by slug.
- `home` + `pages` — widget stacks (`[widget_type, settings]`) applied as Elementor documents; the demo home becomes `page_on_front`.
- Applying a demo must be repeatable and must not delete user content; keep a `theme_slug_active_demo` option so the panel can badge the active demo.

### 3.13 Theme options

- Simple settings → Customizer. Complex settings → a single admin page under Appearance.
- Store one option array with a unique prefix: `theme_slug_settings`.
- Sanitize every field with the correct callback; use `add_settings_error()` for validation.
- Capability: `edit_theme_options`. Nonce every form.
- No remote calls, no tracking, no hidden affiliate links.
- Dismissible admin notices only; no popups on activation.
- Provide sensible defaults; the theme must look good with zero configuration.

### 3.14 Companion plugin, not plugin territory

Move these to a companion plugin:
- Custom post types/taxonomies (LMS courses, properties, doctors, restaurants).
- Shortcodes, custom blocks, roles, user contact methods, custom mime types.
- SEO, analytics, forms, tracking, resource caching, social share buttons.
- Payment gateways, SMS providers, Shahkar, invoice, wallet.

Why: WordPress.org forbids them in themes; even on marketplaces, a companion plugin lets you update features without reshipping the theme and keeps the theme review clean. The theme can recommend the plugin and detect it, but must not auto-install or bundle it silently.

### 3.15 Iranian marketplace feature checklist

For a theme to compete on RastChin/Zhaket, the product page must be able to claim:

- [ ] Persian/RTL, 20–40 licensed Persian fonts, Shamsi date, Persian numerals.
- [ ] 5–12 Persian demos, including a Digikala-style shop demo if it is a shop theme.
- [ ] Elementor + 50–230 custom widgets; header/footer builder; mega menu; mobile bottom nav.
- [ ] WooCommerce: ajax search/filter, quick view, compare, wishlist, variable swatches, mini cart, user panel.
- [ ] 7+ Iranian gateways, OTP login, 5–6 SMS providers, order SMS events.
- [ ] Invoice/proforma/postal label, order tracking, wallet, cashback, abandoned cart.
- [ ] Shahkar identity verification (if the niche needs it), national ID/postal code validation.
- [ ] Demo importer, documentation, video tutorials, 6–12 months support, 2-hour SLA.
- [ ] Speed: no plugin bloat, internal cache, optimized images, 90+ mobile PageSpeed on the demo.
- [ ] Update mechanism + changelog + compatibility with the latest WP/WooCommerce/Elementor/PHP.

Do not claim a feature you have not tested end-to-end. Buyers will test the demo and open a ticket.

---

## Phase 4 — QA gates

Run every gate before packaging. A theme is not "done" because it activates.

### Code quality

```bash
vendor/bin/phpcs --standard=phpcs.xml.dist .
vendor/bin/phpcbf --standard=phpcs.xml.dist .   # auto-fix, then review
npx @wordpress/scripts lint-js
npx @wordpress/scripts lint-style
npx prettier --check "assets/**/*.{css,js,json}"
```

- Theme Check plugin: zero required errors.
- PHPCompatibility: no errors for the declared minimum PHP.
- PHPUnit for pure logic (template tags, sanitizers, importers).
- Playwright for critical flows (home, shop, product, cart, checkout, login, search, 404, RTL mobile).

### Runtime

- `WP_DEBUG`, `WP_DEBUG_LOG`, `WP_DEBUG_DISPLAY`, `SCRIPT_DEBUG` true. Zero notices/warnings/deprecations.
- Query Monitor: no duplicate queries, no slow queries, no 404 assets.
- Debug Bar + Log Deprecated Notices.
- Theme Unit Test Data imported; inspect long titles, no title, huge images, nested comments, paginated posts, password-protected posts, sticky posts, empty archives.
- Test with 0 posts, 1 post, 1,000 posts; with and without WooCommerce; with and without Elementor; with a fresh site and an existing site.
- Multisite activation.
- PHP 7.4, 8.1, 8.2, 8.3; WP latest + previous; WooCommerce latest with HPOS on/off; Elementor free + Pro.
- Browsers: Chrome, Firefox, Safari, Edge; iOS Safari, Android Chrome; 320px, 375px, 768px, 1024px, 1440px, 1920px.
- RTL: entire site, mobile menu, forms, tables, icons, sliders, WooCommerce pages.
- Keyboard-only and screen-reader pass on the main flows.
- **Per-demo pass:** apply every demo variant, then load its home + one archive + one single: HTTP 200, page builder content renders, palette/font actually applied in output, zero entries in `debug.log`.
- **Client-leftover sweep (rebranded codebases):** grep the final zip contents and filenames for the previous brand, trust-seal IDs (eNamad etc.), real phone numbers/addresses, and real people's names in demo content; replace with fictional personas or empty defaults.

### Performance

- Lighthouse mobile: Performance ≥ 90 on the demo home/shop; LCP ≤ 2.5s; CLS ≤ 0.1; INP ≤ 200ms.
- No render-blocking third-party assets; no 2 MB hero video; no uncompressed images.
- Check the number of CSS/JS requests and total bytes; compare with a default theme.
- Test with a cache plugin and without; the theme must not depend on a specific cache plugin.

### Security

- Every form: nonce + capability + sanitization + escaping.
- Every AJAX/REST endpoint: `permission_callback`, nonce or capability, schema/sanitization.
- No direct file access (`defined( 'ABSPATH' ) || exit;` in every PHP file).
- No `$_REQUEST` without explicit intent; no `extract()`; no `eval()`.
- No remote resources without consent; no hidden tracking.
- Run a static scan (PHPCS security sniffs) and a manual review of every `echo`, `$_POST`, `$_GET`, `$wpdb`, `include`, `file_*`, `wp_remote_*`.

---

## Phase 5 — Package & release

### Required files

- `style.css` with headers: Theme Name, Theme URI (optional), Author, Author URI (optional), Description, Version, Requires at least, Tested up to, Requires PHP, License, License URI, Text Domain, Tags (for WordPress.org).
- `readme.txt` with description, installation, FAQ, changelog, upgrade notice, resources/licenses.
- `screenshot.png` 1200×900 (4:3), no advertisement.
- `languages/theme-slug.pot`.
- `LICENSE` (GPLv2+ for WordPress.org).
- `CHANGELOG.md` with semantic versions.
- `docs/` for the buyer (install, demo import, options, support, credits).

### Zip rules

- Exclude `.git`, `.svn`, `node_modules`, `vendor` (unless required at runtime), `tests`, `docs/internal`, `.DS_Store`, `*.zip`, `*.sql`, `error_log`.
- Include unminified sources if you ship minified assets (WordPress.org requirement).
- One type of line ending. No trailing whitespace. No BOM.
- Test the zip on a clean WordPress install: upload → activate → import demo → shop → checkout → RTL → mobile.
- Keep two changelogs: the repo's internal one (rebrand history, client origins) and a **public one inside the zip** that never mentions previous brands, clients, or internal history.

### Versioning & updates

- SemVer: `MAJOR.MINOR.PATCH`.
- Update server: a licensed updater (EDD Software Licensing, Freemius, or a custom JSON endpoint) or the marketplace's updater.
- Never phone home without consent; document what is sent.
- Changelog must list security fixes prominently.
- Keep a support policy: what is covered (bugs, compatibility), what is not (customizations, third-party plugin conflicts), response SLA, refund policy.

### Marketplace listing

- Title: niche + differentiator + demo count (e.g., "آکادمی‌پلاس | قالب آموزشی با پنل مدرس و ۱۲ دمو").
- Screenshots: home, shop/product, mobile, RTL, admin/options, demo importer.
- Feature list: mirror the buyer's checklist, not your code architecture.
- Demo: fast, real content, no lorem ipsum, all links work.
- Price: 1.5–2.5M toman for a niche theme; 5–9M for a ready site. Launch with a 20–30% early-bird, not a permanent discount.
- Support: 6 months included, 12 months paid; 2-hour first response during business hours.

---

## Phase 6 — Support & iteration

Support is where solo sellers lose. Budget it:

- Ticket triage template: environment (WP/PHP/WooCommerce/Elementor versions), steps, expected/actual, screenshot, `debug.log`, plugin list.
- Reproduce on a clean install before touching the customer's site.
- Fix root causes, not symptoms. Add a regression test if the bug is in your code.
- Monthly compatibility pass: latest WP, WooCommerce, Elementor, PHP. Update `Tested up to` and changelog.
- Track ticket categories; the top 3 become docs/videos or product fixes.
- Keep a public roadmap and a "known issues" page.
- Never ask for admin credentials in plain text; use a temporary admin user or a staging site.

---

## AI workflow rules

When using AI to build the theme:

1. **Spec first.** Write `PRODUCT-SPEC.md` and `ARCHITECTURE.md`; get the user's sign-off or state assumptions.
2. **File tree second.** Generate the tree and empty/stub files before filling them.
3. **One slice at a time.** Bootstrap → tokens → header/footer → blog → WooCommerce → Elementor → options → importer → docs. Lint and test after each.
4. **Review every diff.** AI writes plausible code that is often subtly insecure or incompatible. Check escaping, nonces, capabilities, query args, and hook names.
5. **Use AI for:** boilerplate, template parts, CSS/JS components, docs, translations, test data, changelog, code review checklists.
6. **Do not use AI for:** unreviewed security-critical code, license text, legal claims, payment logic, or "just make it work" hacks.
7. **Keep decisions written.** `docs/ARCHITECTURE.md` records why classic vs block, why a companion plugin, why a specific hook. Future you (and the next AI session) will need it.
8. **Never let AI invent APIs.** Verify function names, hook names, and template paths against the WordPress Code Reference or the installed source.

### Prompt contract for a build session

```
You are building a WordPress theme. Follow the skill `WordPress Theme Engineering`.
Product: <one sentence>.
Market: <RastChin/Zhaket/WordPress.org>.
Type: <classic/block/hybrid>; integrations: <WooCommerce/Elementor/...>.
Deliver: PRODUCT-SPEC.md, ARCHITECTURE.md, file tree, then implement slice <n> only.
Constraints: PHP <version>, WP <version>, no plugin territory, GPL, RTL/Persian.
Definition of done: phpcs clean, Theme Check clean, zero debug notices, Lighthouse mobile >= 90, RTL tested.
Ask only for missing assets; otherwise state assumptions and proceed.
```

---

## Definition of done

- [ ] Product spec, architecture, demo map, and QA report exist in `docs/`.
- [ ] `phpcs` (WordPress + Extra + Docs + PHPCompatibility) clean.
- [ ] Theme Check: no required errors.
- [ ] Zero PHP notices/warnings/deprecations with `WP_DEBUG`.
- [ ] Zero JS console errors; no 404 assets.
- [ ] Theme Unit Test Data passes; long titles, empty archives, nested comments, pagination.
- [ ] WooCommerce flows pass with HPOS on/off and block/shortcode checkout.
- [ ] Elementor widgets register, render, and load assets only when used.
- [ ] Demo importer is idempotent and reversible.
- [ ] RTL + Persian fonts + Shamsi dates + Persian numerals pass.
- [ ] Lighthouse mobile ≥ 90; LCP ≤ 2.5s; CLS ≤ 0.1; INP ≤ 200ms.
- [ ] axe/WAVE: no serious/critical issues; keyboard and screen-reader pass.
- [ ] Every form/AJAX/REST endpoint has nonce + capability + sanitization + escaping.
- [ ] No remote calls, tracking, or bundled plugins without consent.
- [ ] Zip installs cleanly on a fresh site; demo imports; shop checkout works.
- [ ] readme, changelog, license, screenshot, and docs are complete.
- [ ] Support policy and SLA are written and priced.

---

## Anti-patterns

- Generating a 5,000-line `functions.php` and calling it architecture.
- Enqueueing every asset on every page.
- Overriding WooCommerce templates "to make them pretty" and then breaking on updates.
- Putting CPTs, shortcodes, SEO, or payment logic in the theme.
- Hardcoded Persian strings, hardcoded dates, hardcoded prices.
- `outline: none`, `user-scalable=no`, autoplay audio, 10 MB hero video.
- Using `!important` to fight Elementor/WooCommerce instead of scoping.
- Shipping a demo that requires 12 plugins and a 5-minute import.
- Claiming "SEO optimized" without schema, semantic headings, and real performance.
- Selling a theme without an update path, docs, or support plan.
- Trusting AI-generated code without a security review.

---

## References (authoritative)

- Theme Handbook: https://developer.wordpress.org/themes/
- Theme structure: https://developer.wordpress.org/themes/core-concepts/theme-structure/
- Template hierarchy: https://developer.wordpress.org/themes/basics/template-hierarchy/
- Theme security: https://developer.wordpress.org/themes/advanced-topics/security/
- Theme testing: https://developer.wordpress.org/themes/advanced-topics/testing/
- Theme review requirements: https://make.wordpress.org/themes/handbook/review/required/
- theme.json v3 reference: https://developer.wordpress.org/block-editor/reference-guides/theme-json-reference/theme-json-living/
- WordPress Coding Standards (PHP): https://developer.wordpress.org/coding-standards/wordpress-coding-standards/php/
- Plugin Handbook (for companion plugins): https://developer.wordpress.org/plugins/
- WooCommerce HPOS: https://developer.woocommerce.com/docs/features/high-performance-order-storage/
- WCAG 2.2 quick reference: https://www.w3.org/WAI/WCAG22/quickref/
- OWASP Top 10: https://owasp.org/www-project-top-ten/
- RastChin seller page: https://www.rtl-theme.com/become-vendor/
- Zhaket seller page: https://www.zhaket.com/landing/become-seller/

---

## Skill maintenance

This skill is intentionally versioned by behavior, not by WordPress version. When the user adds new requirements:

1. Add a dated entry to `CHANGELOG.md` in this skill folder.
2. Add the rule to the closest phase, not a random appendix.
3. If it changes the definition of done, update the checklist.
4. If it is marketplace-specific, add it under "Iranian marketplace feature checklist" or a new market section.
5. Never delete a rule without recording why; compatibility rules age, but the reason matters.
