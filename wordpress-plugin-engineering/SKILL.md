---
name: WordPress Plugin Engineering
description: "Build, audit, package, and sell production WordPress plugins and WooCommerce extensions with AI. Use when asked to create or improve a WordPress plugin, WooCommerce extension, payment gateway, SMS/OTP plugin, invoice plugin, SEO/speed plugin, AI content plugin, user panel, wallet, booking plugin, or to review one for security, activation/deactivation/uninstall, database migrations, Settings API, REST/AJAX, cron, HPOS compatibility, Plugin Check, PHPCS, licensing, or marketplace acceptance on RastChin/Zhaket/WordPress.org. Also use for Persian requests like «افزونه وردپرس بساز»، «افزونه ووکامرس»، «افزونه پیامکی»، «افزونه درگاه پرداخت»، «افزونه فاکتور»، «افزونه راستچین»، «ساختار اصولی افزونه وردپرس»، «امنیت افزونه»."
---

# WordPress Plugin Engineering

A plugin is a small application that lives inside someone else's site. It must boot safely, coexist with 30 other plugins, survive updates, clean up after itself, and never take the site down. AI makes the first draft cheap; the lifecycle, security, and compatibility work is what makes it sellable.

## When to use this skill

- Building any WordPress plugin from scratch.
- Building a WooCommerce extension: payment gateway, shipping method, product type, checkout field, invoice, SMS, wallet, affiliate, multi-vendor addon.
- Auditing a plugin for security, performance, lifecycle, or WordPress.org/marketplace acceptance.
- Adding a settings page, REST endpoint, AJAX handler, cron job, custom table, or migration.
- Packaging for RastChin, Zhaket, WordPress.org, or a direct store.
- Persian/Iranian integrations: SMS panels, OTP, Shahkar, Iranian gateways, Shamsi dates, invoice.

## Non-negotiables

1. **Unique prefix and namespace.** A 4+ letter prefix for functions, hooks, options, tables, meta keys, handles, and constants. PSR-4 namespace for classes.
2. **Every file guards against direct access:** `defined( 'ABSPATH' ) || exit;`.
3. **Activation does not run business logic.** Activation only sets defaults, adds capabilities, creates tables, and schedules cron. No redirects, no remote calls, no demo import.
4. **Deactivation cleans temporary state** (cron, transients, cache). **Uninstall removes persistent data** only with the user's consent (a setting or a constant).
5. **Escape output, sanitize input, nonce intent, check capabilities.** Same rules as themes, with more surface area.
6. **REST/AJAX endpoints always have `permission_callback`.** No public write endpoints without a nonce or a deliberate public token design.
7. **Database changes are versioned and migrated.** `dbDelta()` for schema, a `db_version` option, idempotent upgrades.
8. **Do not load everything everywhere.** Conditional loading is the difference between a plugin that scales and one that gets disabled.
9. **WooCommerce extensions must declare HPOS compatibility** and test with HPOS on/off, block checkout, and the latest WooCommerce.
10. **A plugin is a product:** readme, changelog, license, updates, support, and an uninstall path. Ship all of it.

---

## Phase 0 — Product strategy

The plugin market has two very different games:

| Game | Examples on RastChin/Zhaket | Economics |
|---|---|---|
| Localized/original popular plugin | Elementor Pro, Yoast, WP Rocket, Rank Math, Digits, Gravity Forms, WPML, Wordfence, Slider Revolution, Dokan, Booking | High volume (5K–43K sales), low price (395K–1.9M), brutal price competition, support burden |
| Own niche plugin | iFact invoice (12K sales at 2.75M), SMS/OTP, wallet, Shahkar, invoice, Iranian gateway, AI content | Lower volume, higher price, defensible if it solves a local workflow |
| Free/freemium infrastructure | Zhaket Smart Updater (57K), Saman gateway (9.8K), Smart Hub (8.2K) | Distribution + upsell; not direct revenue |
| Addon for a script/theme | Asanyab modules, Perfex SMS module, Dokan addons | Captive audience; sell to existing users |

**Recommendation:** do not compete with localized Elementor/Yoast/WP Rocket on price. Build a **niche workflow plugin** where the local integration is the moat: invoice + postal label, SMS/OTP + Shahkar, wallet/cashback, Iranian gateway, booking for clinics, LMS addon, AI content for WooCommerce. Charge 1.5–3M toman and support it properly.

### Deliverable: product spec

Write `docs/PRODUCT-SPEC.md`:

- One-sentence positioning.
- Target user and the job-to-be-done.
- The 3 workflows the plugin must nail.
- Integrations (WooCommerce, Elementor, Dokan, SMS providers, gateways).
- Free vs paid boundary (if freemium).
- Pricing, support term, renewal.
- Non-goals.
- Acceptance criteria.

---

## Phase 1 — Architecture

### Reference file tree

```
plugin-slug/
├── plugin-slug.php               # main file: header + bootstrap only
├── uninstall.php                 # optional, if not using register_uninstall_hook
├── readme.txt
├── README.md
├── CHANGELOG.md
├── LICENSE
├── composer.json                 # PSR-4 autoload + dev tools
├── phpcs.xml.dist
├── phpunit.xml.dist
├── package.json                  # admin UI build, if React
├── includes/
│   ├── class-plugin.php          # singleton/bootstrap
│   ├── class-activator.php
│   ├── class-deactivator.php
│   ├── class-installer.php       # dbDelta + migrations
│   ├── class-capabilities.php
│   ├── class-i18n.php
│   ├── Admin/
│   │   ├── class-admin-menu.php
│   │   ├── class-settings.php
│   │   └── views/
│   ├── Frontend/
│   │   ├── class-shortcodes.php
│   │   ├── class-blocks.php
│   │   └── views/
│   ├── Rest/
│   │   ├── class-controller.php
│   │   └── class-items-controller.php
│   ├── Ajax/
│   │   └── class-handler.php
│   ├── Cron/
│   │   └── class-scheduler.php
│   ├── Data/
│   │   ├── class-repository.php
│   │   └── class-migrator.php
│   ├── Integrations/
│   │   ├── class-woocommerce.php
│   │   ├── class-elementor.php
│   │   ├── class-sms.php
│   │   └── class-gateway.php
│   └── Support/
│       ├── class-helpers.php
│       └── class-logger.php
├── assets/
│   ├── css/
│   ├── js/
│   ├── images/
│   └── build/                    # compiled admin app
├── languages/
│   └── plugin-slug.pot
├── templates/                    # front-end templates, overridable by themes
└── tests/
    ├── unit/
    └── e2e/
```

Rules:
- Main file contains the header, constants, autoload, and `Plugin::instance()`; nothing else.
- One class per file, one responsibility. No 3,000-line god class.
- Use a container or a simple registry if the plugin has more than ~10 services; do not over-engineer a 5-file plugin.
- Namespace: `Vendor\Plugin_Slug\`.
- Text domain = plugin slug; load on `init` (or `plugins_loaded` for early strings).

### Main file

```php
<?php
/**
 * Plugin Name:       Plugin Slug
 * Plugin URI:        https://example.com/plugin-slug
 * Description:       One clear sentence.
 * Version:           1.0.0
 * Requires at least: 6.4
 * Requires PHP:      7.4
 * Author:            Vendor
 * Author URI:        https://example.com
 * License:           GPL-2.0-or-later
 * License URI:       https://www.gnu.org/licenses/gpl-2.0.html
 * Text Domain:       plugin-slug
 * Domain Path:       /languages
 * Requires Plugins:  woocommerce
 * WC requires at least: 8.0
 * WC tested up to:   9.9
 *
 * @package Plugin_Slug
 */

defined( 'ABSPATH' ) || exit;

define( 'PLUGIN_SLUG_VERSION', '1.0.0' );
define( 'PLUGIN_SLUG_FILE', __FILE__ );
define( 'PLUGIN_SLUG_DIR', plugin_dir_path( __FILE__ ) );
define( 'PLUGIN_SLUG_URL', plugin_dir_url( __FILE__ ) );

require_once PLUGIN_SLUG_DIR . 'vendor/autoload.php';

register_activation_hook( __FILE__, array( 'Vendor\\Plugin_Slug\\Activator', 'activate' ) );
register_deactivation_hook( __FILE__, array( 'Vendor\\Plugin_Slug\\Deactivator', 'deactivate' ) );

add_action( 'plugins_loaded', function () {
	\Vendor\Plugin_Slug\Plugin::instance()->boot();
} );
```

`composer.json` autoload:

```json
{
  "name": "vendor/plugin-slug",
  "type": "wordpress-plugin",
  "require": { "php": ">=7.4" },
  "autoload": {
    "psr-4": { "Vendor\\Plugin_Slug\\": "includes/" }
  },
  "require-dev": {
    "wp-coding-standards/wpcs": "^3",
    "phpcompatibility/phpcompatibility-wp": "^2",
    "dealerdirect/phpcodesniffer-composer-installer": "^1",
    "phpunit/phpunit": "^9",
    "yoast/phpunit-polyfills": "^2"
  }
}
```

If the buyer cannot run Composer, ship a generated `vendor/` or a small custom autoloader. Document it.

---

## Phase 2 — Lifecycle

### Activation

Do:
- Check requirements (PHP, WP, WooCommerce) and bail with a clear admin notice if unmet.
- Set default options (one array, prefixed).
- Add custom capabilities to roles (or use `activate_plugin`-safe logic).
- Create custom tables with `dbDelta()`.
- Schedule cron events.
- Store `plugin_slug_version` and `plugin_slug_db_version`.

Do not:
- Redirect, import demo content, call remote APIs, send email, or run heavy queries.
- Flush rewrite rules on every request; only on activation after registering CPTs/rules.

```php
namespace Vendor\Plugin_Slug;

class Activator {
	public static function activate() {
		if ( version_compare( PHP_VERSION, '7.4', '<' ) ) {
			deactivate_plugins( plugin_basename( PLUGIN_SLUG_FILE ) );
			wp_die( esc_html__( 'This plugin requires PHP 7.4 or higher.', 'plugin-slug' ) );
		}

		require_once ABSPATH . 'wp-admin/includes/upgrade.php';
		self::create_tables();

		add_option( 'plugin_slug_settings', self::defaults() );
		update_option( 'plugin_slug_version', PLUGIN_SLUG_VERSION );

		if ( ! wp_next_scheduled( 'plugin_slug_daily_maintenance' ) ) {
			wp_schedule_event( time() + HOUR_IN_SECONDS, 'daily', 'plugin_slug_daily_maintenance' );
		}
	}

	private static function create_tables() {
		global $wpdb;
		$table   = $wpdb->prefix . 'plugin_slug_items';
		$charset = $wpdb->get_charset_collate();
		$sql     = "CREATE TABLE {$table} (
			id bigint(20) unsigned NOT NULL AUTO_INCREMENT,
			user_id bigint(20) unsigned NOT NULL DEFAULT 0,
			title varchar(191) NOT NULL,
			status varchar(20) NOT NULL DEFAULT 'pending',
			meta longtext NULL,
			created_at datetime NOT NULL,
			updated_at datetime NOT NULL,
			PRIMARY KEY  (id),
			KEY user_id (user_id),
			KEY status (status)
		) {$charset};";
		dbDelta( $sql );
		update_option( 'plugin_slug_db_version', '1.0.0' );
	}
}
```

### Deactivation

```php
class Deactivator {
	public static function deactivate() {
		wp_clear_scheduled_hook( 'plugin_slug_daily_maintenance' );
		delete_transients_with_prefix( 'plugin_slug_' ); // custom helper
		flush_rewrite_rules();
	}
}
```

### Uninstall

- If the plugin stores user data, ask during uninstall (a setting `remove_data_on_uninstall`) or respect a constant.
- `uninstall.php` is preferred for multi-file cleanup; `register_uninstall_hook()` must point to a static method and cannot use closures.
- Delete options, tables, caps, transients, cron, user meta, post meta that belongs to the plugin.
- Do not delete shared data (orders, posts) that the user may still need; document what is removed.

```php
// uninstall.php
defined( 'WP_UNINSTALL_PLUGIN' ) || exit;

$settings = get_option( 'plugin_slug_settings', array() );
if ( empty( $settings['remove_data_on_uninstall'] ) ) {
	return;
}

global $wpdb;
$wpdb->query( "DROP TABLE IF EXISTS {$wpdb->prefix}plugin_slug_items" );
delete_option( 'plugin_slug_settings' );
delete_option( 'plugin_slug_version' );
delete_option( 'plugin_slug_db_version' );
```

### Migrations

- Compare `plugin_slug_db_version` with the code version on `plugins_loaded`/`admin_init`.
- Run migrations in order, idempotently, with a lock (`get_transient` or an option) to avoid concurrent runs.
- Never run migrations on every request.
- Test upgrade from the previous 2 versions, not just fresh install.

---

## Phase 3 — Admin UI

### Settings API (simple settings)

- One option array, `plugin_slug_settings`.
- `register_setting()` with `sanitize_callback`.
- `add_settings_section()` + `add_settings_field()`.
- Capability: `manage_options` (or a custom cap).
- Nonce is handled by `settings_fields()`.
- Show validation errors with `add_settings_error()`.

```php
add_action( 'admin_init', function () {
	register_setting( 'plugin_slug', 'plugin_slug_settings', array(
		'type'              => 'array',
		'sanitize_callback' => 'plugin_slug_sanitize_settings',
		'default'           => array(),
	) );

	add_settings_section( 'general', __( 'General', 'plugin-slug' ), '__return_null', 'plugin-slug' );

	add_settings_field( 'api_key', __( 'API key', 'plugin-slug' ), function () {
		$opts = get_option( 'plugin_slug_settings', array() );
		printf(
			'<input type="password" name="plugin_slug_settings[api_key]" value="%s" class="regular-text" autocomplete="off" />',
			esc_attr( $opts['api_key'] ?? '' )
		);
	}, 'plugin-slug', 'general' );
} );
```

### React admin app (complex UI)

- Build with `@wordpress/scripts` and `@wordpress/components`.
- Enqueue only on your screen: `admin_enqueue_scripts` + `$hook_suffix`.
- Use `wp_localize_script` for REST root, nonce, and settings.
- Use `@wordpress/api-fetch` with the `X-WP-Nonce` header.
- Do not build a separate SPA router for a settings page; use tabs/sections.
- Respect `prefers-reduced-motion`, RTL, and WordPress admin color schemes.

### Notices

- `admin_notices` only; dismissible; escape output.
- Do not nag on every page; store dismissal.
- No popups on activation.

---

## Phase 4 — Data layer

### Options

- One array per feature, prefixed.
- `autoload = no` for large arrays (`add_option( ..., '', 'no' )`).
- Never store secrets in plain text if you can avoid it; document that WordPress options are not a vault.

### Custom tables

- `dbDelta()` for schema; one table per entity; indexes on foreign keys and status columns.
- Use `$wpdb->prepare()` for every query with variables.
- Use `$wpdb->insert()`, `$wpdb->update()`, `$wpdb->delete()` for simple CRUD; they handle escaping.
- Paginate with `LIMIT/OFFSET`; never `SELECT *` on a large table without a limit.
- Add `created_at`, `updated_at`, and a `status` index.
- For high-volume data, consider a custom table instead of post meta; for low-volume, use CPT/meta and the CRUD API.

### Repository pattern

Wrap queries in a repository class; the rest of the plugin never touches `$wpdb` directly. This makes testing and future schema changes sane.

```php
class Item_Repository {
	public function find( int $id ): ?array {
		global $wpdb;
		$row = $wpdb->get_row(
			$wpdb->prepare( "SELECT * FROM {$wpdb->prefix}plugin_slug_items WHERE id = %d", $id ),
			ARRAY_A
		);
		return $row ?: null;
	}

	public function paginate( int $page = 1, int $per_page = 20 ): array {
		global $wpdb;
		$offset = max( 0, ( $page - 1 ) * $per_page );
		return $wpdb->get_results(
			$wpdb->prepare(
				"SELECT * FROM {$wpdb->prefix}plugin_slug_items ORDER BY id DESC LIMIT %d OFFSET %d",
				$per_page,
				$offset
			),
			ARRAY_A
		);
	}
}
```

---

## Phase 5 — REST and AJAX

### REST

- Namespace + version: `plugin-slug/v1`.
- `permission_callback` on every route. `__return_true` only for deliberately public read endpoints.
- `args` with `sanitize_callback`, `validate_callback`, `required`, `type`.
- Return `WP_Error` with proper status codes.
- Use `wp_rest_server`/`rest_do_request` in tests.
- Rate-limit expensive endpoints (transient counter per user/IP).
- For cookie auth, WordPress handles the nonce; for application passwords/tokens, design scopes.

```php
add_action( 'rest_api_init', function () {
	register_rest_route( 'plugin-slug/v1', '/items/(?P<id>\d+)', array(
		'methods'             => 'GET',
		'callback'            => function ( WP_REST_Request $request ) {
			$item = ( new Item_Repository() )->find( (int) $request['id'] );
			if ( ! $item ) {
				return new WP_Error( 'not_found', __( 'Item not found.', 'plugin-slug' ), array( 'status' => 404 ) );
			}
			return rest_ensure_response( $item );
		},
		'permission_callback' => function () {
			return current_user_can( 'edit_posts' );
		},
		'args'                => array(
			'id' => array(
				'required'          => true,
				'validate_callback' => function ( $value ) { return ctype_digit( (string) $value ); },
				'sanitize_callback' => 'absint',
			),
		),
	) );
} );
```

### AJAX

- `wp_ajax_` for logged-in, `wp_ajax_nopriv_` only when necessary.
- `check_ajax_referer( 'plugin_slug_nonce', 'nonce' )`.
- `current_user_can()`.
- `wp_send_json_success()` / `wp_send_json_error()`.
- Never trust `$_POST` keys; use `filter_input` or explicit isset checks.
- For public forms, add rate limiting + honeypot; a nonce is not a spam solution.

---

## Phase 6 — Cron, queues, background work

- Use `wp_schedule_event()` for simple recurring tasks; `wp_schedule_single_event()` for one-offs.
- Clear cron on deactivation.
- For large batches, use Action Scheduler (bundled with WooCommerce) or a custom queue with a lock; never process 10,000 rows in one request.
- Store a `last_run` and a `status` for observability.
- Use `wp_remote_*` with timeouts and retries; log failures.
- Avoid cron for anything that must be exact-time; WP-Cron is traffic-driven.

---

## Phase 7 — WooCommerce extension

### Declare compatibility

```php
add_action( 'before_woocommerce_init', function () {
	if ( class_exists( \Automattic\WooCommerce\Utilities\FeaturesUtil::class ) ) {
		\Automattic\WooCommerce\Utilities\FeaturesUtil::declare_compatibility( 'custom_order_tables', __FILE__, true );
		\Automattic\WooCommerce\Utilities\FeaturesUtil::declare_compatibility( 'cart_checkout_blocks', __FILE__, true );
	}
} );
```

### Use CRUD, not post meta

- Orders: `wc_get_order()`, `$order->get_meta()`, `$order->update_meta_data()`, `$order->save()`.
- Products: `wc_get_product()`, `$product->get_*()`, `$product->save()`.
- Never query `_posts`/`_postmeta` for orders; HPOS may store them elsewhere.
- For custom order data, use order meta via CRUD; for high-volume reporting, use a custom table with a sync.

### Payment gateway skeleton

```php
add_filter( 'woocommerce_payment_gateways', function ( $gateways ) {
	$gateways[] = 'Plugin_Slug_Gateway';
	return $gateways;
} );

add_action( 'plugins_loaded', function () {
	if ( ! class_exists( 'WC_Payment_Gateway' ) ) {
		return;
	}

	class Plugin_Slug_Gateway extends WC_Payment_Gateway {
		public function __construct() {
			$this->id                 = 'plugin_slug';
			$this->method_title       = __( 'Plugin Slug', 'plugin-slug' );
			$this->method_description = __( 'Pay via Plugin Slug.', 'plugin-slug' );
			$this->has_fields         = false;
			$this->init_form_fields();
			$this->init_settings();
			$this->title       = $this->get_option( 'title' );
			$this->description = $this->get_option( 'description' );
			add_action( 'woocommerce_update_options_payment_gateways_' . $this->id, array( $this, 'process_admin_options' ) );
			add_action( 'woocommerce_api_plugin_slug', array( $this, 'handle_callback' ) );
		}

		public function process_payment( $order_id ) {
			$order = wc_get_order( $order_id );
			// Create a payment request, store a token, redirect to the gateway.
			return array( 'result' => 'success', 'redirect' => $this->get_request_url( $order ) );
		}

		public function handle_callback() {
			// Verify the gateway signature, amount, order, and status.
			// Use $order->payment_complete( $transaction_id ) only after verification.
		}
	}
} );
```

Payment rules:
- Verify the callback signature and the amount; never trust the return URL alone.
- Use the order's currency/amount, not a posted amount.
- Make callbacks idempotent (same transaction ID twice = success).
- Log requests/responses without secrets.
- Support test mode and sandbox.
- Handle failed/cancelled/refunded states.
- Test with the gateway sandbox and a real small transaction.

### Product types, checkout fields, shipping

- Product type: extend `WC_Product`, register with `product_type` taxonomy, add admin tabs, and use CRUD.
- Checkout fields: `woocommerce_checkout_fields`, `woocommerce_after_checkout_validation`, `woocommerce_checkout_create_order`.
- Shipping: extend `WC_Shipping_Method`, register via `woocommerce_shipping_methods`.
- Blocks: if you add checkout fields, support the Checkout Block via `woocommerce_blocks_register_checkout_field` (or document classic-only).

---

## Phase 8 — Security

The full checklist:

- [ ] `defined( 'ABSPATH' ) || exit;` in every PHP file.
- [ ] Every input sanitized (`sanitize_text_field`, `sanitize_email`, `absint`, `wp_kses_post`, `rest_sanitize_boolean`).
- [ ] Every output escaped (`esc_html`, `esc_attr`, `esc_url`, `wp_kses_post`, `wp_json_encode`).
- [ ] Every state-changing action has a nonce and a capability check.
- [ ] Every REST route has `permission_callback`.
- [ ] Every SQL query with variables uses `$wpdb->prepare()`.
- [ ] No `eval`, `extract`, `create_function`, backticks, `unserialize` of untrusted data.
- [ ] File uploads: `wp_handle_upload`, allowed MIME, size limits, no executable uploads, no path traversal.
- [ ] Remote requests: `wp_remote_*`, HTTPS, timeout, response code check, no SSRF to internal IPs.
- [ ] Secrets: not in JS, not in logs, not in the readme; masked in admin.
- [ ] Capability checks use the plugin's own caps, not `administrator` by name.
- [ ] Multisite: `is_network_admin`, network options, per-site tables.
- [ ] Privacy: exporter/eraser for personal data; no tracking without consent.
- [ ] Dependency updates: no abandoned libraries; `composer audit`; pin major versions.

Threat checklist: XSS, SQLi, CSRF, privilege escalation, IDOR, SSRF, arbitrary file upload/download, PHP object injection, open redirect, race conditions in payments.

---

## Phase 9 — Performance

- Load admin code only in admin; front-end code only on the front end.
- Do not run queries on every page load; cache with transients/object cache.
- `autoload = no` for large options.
- Add indexes for frequent `WHERE`/`ORDER BY`.
- Batch imports/exports; use `LIMIT` and a queue.
- Avoid `posts_per_page => -1`; use pagination or `fields => 'ids'`.
- Defer/async non-critical scripts; enqueue only on the plugin's screens.
- Test with Query Monitor: query count, duplicates, slow queries, 404 assets.
- Test with 10K/100K rows, not 10.

---

## Phase 10 — i18n, RTL, Persian

- `load_plugin_textdomain( 'plugin-slug', false, dirname( plugin_basename( __FILE__ ) ) . '/languages' );`
- Every string uses `__()`, `_e()`, `esc_html__()`, `_n()`, `_x()`.
- Use `number_format_i18n()` and `date_i18n()`/`wp_date()`.
- Jalali dates: one helper, `IntlDateFormatter` (`fa_IR@calendar=persian`) or a maintained library.
- RTL admin CSS: use logical properties; test the settings page and list tables in RTL.
- Persian fonts in admin only if the product requires it; do not override the admin globally.
- SMS templates: support Unicode, placeholders, and a test send.
- Iranian gateways/SMS: abstract providers behind an interface; do not hardcode one vendor.

---

## Phase 11 — Licensing, updates, and the business

### License & updates

- GPLv2+ for WordPress.org.
- For commercial: a license server (EDD Software Licensing, Freemius, WooCommerce Subscriptions, or custom) with:
  - Activation/deactivation per domain.
  - Update checks (plugin update transient).
  - Download authentication.
  - Grace period/offline cache.
  - Renewal reminders.
- Do not phone home with site data without consent; document what is sent.
- Support `WP_DEBUG` and staging/local domains in the license rules (or provide a dev license).

### Free vs paid

- Free: the core workflow, a clear upgrade path, no crippling.
- Paid: automation, integrations, priority support, addons, white-label.
- Do not put essential security fixes behind a paywall.
- Trial/demo: a demo site with reset, not a nulled plugin.

### Pricing & support

- Niche plugin: 1.5–3M toman/year, 6–12 months support, renewal discount.
- Gateway/SMS/invoice: often one-time with a support renewal.
- Support policy: bugs and compatibility included; customizations and third-party conflicts not.
- Response SLA: 2 business hours for the first reply.
- Refund policy: 7–14 days, documented.

### Marketplace listing

- Title: problem + outcome ("افزونه فاکتور و برچسب پستی ووکامرس").
- Screenshots: settings, workflow, result, mobile.
- Feature list: integrations, compatibility, support, changelog.
- Demo: a real site with test data.
- Docs: install, configure, troubleshoot, hooks, changelog.
- Support: ticket system, knowledge base, video.

---

## Phase 12 — Testing and QA gates

### Static

```bash
composer install
vendor/bin/phpcs --standard=phpcs.xml.dist .
vendor/bin/phpstan analyse includes --level=6   # if configured
composer audit
npx @wordpress/scripts lint-js
npx @wordpress/scripts lint-style
```

- WordPress Coding Standards (PHPCS) clean.
- PHPCompatibility for the declared minimum PHP.
- Plugin Check: zero errors; warnings reviewed.
- No debug code, `var_dump`, `error_log` left in production.

### Unit/integration

- PHPUnit with the WordPress test suite (`WP_TESTS_DIR`).
- Test activation, migration, repository, sanitizers, REST permissions, payment callback verification.
- Test uninstall (data removed only when opted in).
- Test multisite activation.

### E2E

- Playwright: activate, configure, run the primary workflow, check the front end, deactivate, uninstall.
- Test with WooCommerce HPOS on/off, block checkout, and a default theme (Twenty Twenty-Five).
- Test with another popular plugin active (Elementor, Yoast, WP Rocket) for conflicts.

### Manual

- Fresh install + upgrade from previous version.
- PHP 7.4, 8.1, 8.2, 8.3.
- WP latest + previous.
- Multisite.
- RTL admin.
- Slow connection; large dataset.
- Payment sandbox and callback replay.
- Cron runs; logs are readable; errors are handled.

### Definition of done

- [ ] Plugin Check clean; PHPCS clean; no PHP notices.
- [ ] Activation/deactivation/uninstall are safe and idempotent.
- [ ] Migrations work from the previous 2 versions.
- [ ] Every form/AJAX/REST has nonce + capability + sanitization + escaping.
- [ ] Every query uses `$wpdb->prepare()` or CRUD.
- [ ] WooCommerce HPOS + block checkout pass (if applicable).
- [ ] Cron and background jobs are idempotent and observable.
- [ ] RTL/Persian pass; translations load.
- [ ] License/update path works; no data leaks.
- [ ] Readme, changelog, docs, screenshots, license complete.
- [ ] Tested on a clean site with a default theme and with Elementor/WooCommerce.

---

## AI workflow rules

1. **Spec + schema first.** Write the product spec, data model, and route list before code.
2. **Build the lifecycle first.** Activation, tables, options, caps, uninstall. Then features.
3. **One feature per slice.** Repository → service → REST/AJAX → admin UI → front end → tests.
4. **Review every query and every endpoint.** AI often forgets `permission_callback`, `prepare()`, and capability checks.
5. **Use AI for:** boilerplate, CRUD, settings pages, tests, docs, translations, migration scripts.
6. **Do not use AI for:** unreviewed payment callbacks, license enforcement, or SQL with user input.
7. **Keep a decision log.** Why a custom table vs meta, why a queue, why a provider abstraction.

### Prompt contract

```
You are building a WordPress plugin. Follow the skill `WordPress Plugin Engineering`.
Product: <one sentence>; target: <RastChin/Zhaket/WordPress.org>.
Integrations: <WooCommerce/SMS/gateway/...>.
Deliver: product spec, data model, route list, then implement slice <n> only.
Constraints: PHP <version>, WP <version>, prefix <slug>, GPL, no remote calls without consent.
Definition of done: Plugin Check clean, PHPCS clean, nonce/capability on every write, HPOS tested.
Ask only for missing credentials/API docs; otherwise state assumptions and proceed.
```

---

## Anti-patterns

- A 5,000-line main file with every feature in it.
- Running migrations or remote calls on every request.
- `permission_callback => '__return_true'` on a write endpoint.
- Direct `$_POST` in SQL/HTML.
- Deleting user data on deactivation.
- Hardcoding one SMS/gateway provider.
- Querying `_posts` for orders under HPOS.
- Loading the admin app on every admin page.
- `posts_per_page => -1` and no pagination.
- A license server that phones home without consent.
- Shipping without uninstall, docs, or changelog.
- Trusting AI-generated payment code without a review.

---

## References

- Plugin Handbook: https://developer.wordpress.org/plugins/
- Plugin best practices: https://developer.wordpress.org/plugins/plugin-basics/best-practices/
- Activation/deactivation: https://developer.wordpress.org/plugins/plugin-basics/activation-deactivation-hooks/
- Uninstall: https://developer.wordpress.org/plugins/plugin-basics/uninstall-methods/
- Settings API: https://developer.wordpress.org/plugins/settings/
- Security: https://developer.wordpress.org/apis/security/
- REST API: https://developer.wordpress.org/rest-api/
- WordPress Coding Standards: https://developer.wordpress.org/coding-standards/
- Plugin Check: https://wordpress.org/plugins/plugin-check/
- WooCommerce HPOS: https://developer.woocommerce.com/docs/features/high-performance-order-storage/
- WooCommerce payment gateway API: https://developer.woocommerce.com/docs/payment-gateway-api/
- OWASP Top 10: https://owasp.org/www-project-top-ten/
- RastChin plugins: https://www.rtl-theme.com/category/wordpress-plugin/
- Zhaket plugins: https://www.zhaket.com/web/category/wordpress-plugins

---

## Skill maintenance

1. Add a dated entry to `CHANGELOG.md`.
2. Put new rules in the correct phase; update the definition of done.
3. Add new integrations under `Integrations/` with their own test checklist.
4. Keep the marketplace-specific pricing/support notes current.
5. Never delete a security rule without recording why.
