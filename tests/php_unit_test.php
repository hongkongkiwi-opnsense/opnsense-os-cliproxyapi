<?php
declare(strict_types=1);

require_once __DIR__ . '/../src/opnsense/mvc/app/library/OPNsense/CliProxyApi/OAuthProviders.php';

use OPNsense\CliProxyApi\OAuthProviders;

$root = __DIR__ . '/..';

function assertTrue(bool $cond, string $msg): void
{
    if (!$cond) {
        fwrite(STDERR, "FAIL: {$msg}\n");
        exit(1);
    }
}

// 1. All model/form/menu/ACL/widget XML files parse and required models exist.
$xmlFiles = array_merge(
    glob($root . '/src/opnsense/mvc/app/models/OPNsense/CliProxyApi/*.xml') ?: [],
    glob($root . '/src/opnsense/mvc/app/models/OPNsense/CliProxyApi/*/*.xml') ?: [],
    glob($root . '/src/opnsense/mvc/app/controllers/OPNsense/CliProxyApi/forms/*.xml') ?: [],
    glob($root . '/src/opnsense/www/js/widgets/Metadata/*.xml') ?: []
);
assertTrue(count($xmlFiles) >= 6, 'expected at least 6 XML files');
foreach ($xmlFiles as $xf) {
    $doc = @simplexml_load_file($xf);
    assertTrue($doc !== false, "valid XML: {$xf}");
}

// 2. General model: variant supports both variants + safe defaults.
$general = simplexml_load_file($root . '/src/opnsense/mvc/app/models/OPNsense/CliProxyApi/General.xml');
assertTrue($general !== false, 'valid General.xml');
assertTrue(isset($general->items->variant), 'General.xml declares variant');
$variantOptions = array_map('strval', array_keys(iterator_to_array($general->items->variant->OptionValues->children())));
assertTrue($variantOptions === ['main', 'plus'], 'variant options are main and plus');
assertTrue((string)$general->items->enabled->Default === '0', 'enabled defaults off');
assertTrue((string)$general->items->bind_host->Default === '127.0.0.1', 'bind_host defaults to loopback');
assertTrue((string)$general->items->port->Default === '8317', 'port defaults to 8317');
assertTrue((string)$general->items->config_mode->Default === 'managed', 'config_mode defaults managed');
assertTrue((string)$general->items->oauth_auth_dir->Default === '/var/db/cliproxyapi/auths', 'auth dir default');
assertTrue(isset($general->items->extra_yaml), 'extra_yaml field exists');
assertTrue((string)$general->items->logs_logging_to_file->Default === '0', 'logging to file defaults off');

// 3. ClientKey model + form fields.
$clientKey = simplexml_load_file($root . '/src/opnsense/mvc/app/models/OPNsense/CliProxyApi/ClientKey.xml');
assertTrue($clientKey !== false, 'valid ClientKey.xml');
assertTrue((string)$clientKey->mount === '//OPNsense/CliProxyApi/keys', 'ClientKey mount path');
assertTrue(isset($clientKey->items->keys->key->key), 'ClientKey key field exists');

$formGeneral = simplexml_load_file($root . '/src/opnsense/mvc/app/controllers/OPNsense/CliProxyApi/forms/general.xml');
assertTrue($formGeneral !== false, 'valid general form XML');
$formIds = [];
foreach ($formGeneral->field as $field) {
    $formIds[] = (string)$field->id;
}
foreach (['general.enabled', 'general.variant', 'general.bind_host', 'general.port', 'general.management_secret_key', 'general.extra_yaml'] as $id) {
    assertTrue(in_array($id, $formIds, true), "general form has {$id}");
}
// every non-advanced important scalar field in model should have a form id
foreach ([
    'enabled', 'variant', 'config_mode', 'custom_config_path', 'bind_host', 'port', 'server_id',
    'management_allow_remote', 'management_secret_key', 'oauth_auth_dir', 'requests_proxy_url',
    'routing_strategy', 'logs_debug', 'logs_logging_to_file', 'extra_yaml'
] as $field) {
    assertTrue(in_array('general.' . $field, $formIds, true), "model field has form entry: {$field}");
}

// 4. Menu: Services -> CLIProxyAPI with 5 pages; ACL patterns.
$menu = simplexml_load_file($root . '/src/opnsense/mvc/app/models/OPNsense/CliProxyApi/Menu/Menu.xml');
assertTrue($menu !== false, 'valid Menu.xml');
assertTrue(isset($menu->Services->CliProxyApi), 'menu under Services -> CLIProxyAPI');
$leaves = array_values(array_map(static fn($n) => $n->getName(), iterator_to_array($menu->Services->CliProxyApi->children())));
assertTrue($leaves === ['CliProxyApiOverview', 'CliProxyApiKeys', 'CliProxyApiProviders', 'CliProxyApiSettings', 'CliProxyApiDiagnostics'], 'menu pages order');
foreach ($menu->Services->CliProxyApi->children() as $leaf) {
    assertTrue(str_starts_with((string)$leaf['url'], '/ui/cliproxyapi/'), 'menu url under /ui/cliproxyapi/: ' . $leaf->getName());
    assertTrue($leaf->count() === 0, 'no fourth menu level: ' . $leaf->getName());
}
$acl = simplexml_load_file($root . '/src/opnsense/mvc/app/models/OPNsense/CliProxyApi/ACL/ACL.xml');
assertTrue($acl !== false, 'valid ACL.xml');
$patterns = array_map('strval', iterator_to_array($acl->{'page-services-cliproxyapi'}->patterns->children(), false));
assertTrue(in_array('ui/cliproxyapi/*', $patterns, true), 'ACL ui pattern');
assertTrue(in_array('api/cliproxyapi/*', $patterns, true), 'ACL api pattern');

// 5. Version / Makefile consistency.
$version = json_decode((string)file_get_contents($root . '/src/opnsense/version/cliproxyapi'), true);
assertTrue(is_array($version), 'valid version JSON');
assertTrue($version['product_id'] === 'os-cliproxyapi', 'product_id');
assertTrue($version['product_version'] === '1.0.0', 'product_version');
$makefile = (string)file_get_contents($root . '/Makefile');
assertTrue(str_contains($makefile, 'PLUGIN_NAME='), 'Makefile declares PLUGIN_NAME');
assertTrue(preg_match('/PLUGIN_VERSION=\s*1\.0\.0/', $makefile) === 1, 'Makefile version matches version JSON');

// 6. Templates + targets.
$targets = (string)file_get_contents($root . '/src/opnsense/service/templates/OPNsense/CliProxyApi/+TARGETS');
assertTrue(str_contains($targets, 'cliproxyapi:/etc/rc.conf.d/cliproxyapi'), '+TARGETS rc.conf');
assertTrue(str_contains($targets, 'config.yaml:/usr/local/etc/cliproxyapi/config.yaml'), '+TARGETS config.yaml');
$rcTemplate = (string)file_get_contents($root . '/src/opnsense/service/templates/OPNsense/CliProxyApi/cliproxyapi');
assertTrue(str_contains($rcTemplate, 'cliproxyapi_enable'), 'rc template enable flag');
assertTrue(str_contains($rcTemplate, '/usr/local/bin/cliproxyapi'), 'rc template main binary');
assertTrue(str_contains($rcTemplate, '/usr/local/bin/cliproxyapi-plus'), 'rc template plus binary');
assertTrue(str_contains($rcTemplate, 'cliproxyapi_variant'), 'rc template variant');
$cfgTemplate = (string)file_get_contents($root . '/src/opnsense/service/templates/OPNsense/CliProxyApi/config.yaml');
foreach (['config-version: 8', 'server:', 'management:', 'access:', 'routing:', 'requests:', 'oauth:', 'observability:', 'extra_yaml'] as $needle) {
    assertTrue(str_contains($cfgTemplate, $needle), "config template contains {$needle}");
}
assertTrue(!str_contains($cfgTemplate, 'password'), 'config template does not hardcode secrets');

// 7. actions.conf contains required actions and commands.
$actions = (string)file_get_contents($root . '/src/opnsense/service/conf/actions.d/actions_cliproxyapi.conf');
foreach (['reconfigure', 'start', 'restart', 'stop', 'status', 'stats', 'logs', 'oauthlogin', 'authfiles', 'deleteauthfile'] as $act) {
    assertTrue(str_contains($actions, "[{$act}]"), "configd action [{$act}] exists");
}
assertTrue(str_contains($actions, 'oauth_login.sh'), 'oauth login action uses helper');
assertTrue(str_contains($actions, 'auth_files.php'), 'auth files action exists');

// 8. rc.d / syshook / plugins.inc / scripts.
assertTrue(is_file($root . '/src/etc/rc.d/cliproxyapi'), 'rc.d script exists');
$rcd = (string)file_get_contents($root . '/src/etc/rc.d/cliproxyapi');
assertTrue(str_contains($rcd, 'run_service.sh'), 'rc.d uses run_service.sh');
assertTrue(str_contains($rcd, 'cliproxyapi_enable'), 'rc.d rcvar');
assertTrue(is_file($root . '/src/etc/rc.syshook.d/start/90-cliproxyapi'), 'syshook exists');
$pluginsInc = (string)file_get_contents($root . '/src/etc/inc/plugins.inc.d/cliproxyapi.inc');
assertTrue(str_contains($pluginsInc, 'cliproxyapi_services'), 'plugins.inc services');
assertTrue(str_contains($pluginsInc, 'cliproxyapi_syslog'), 'plugins.inc syslog');
$syslog = (string)file_get_contents($root . '/src/opnsense/service/templates/OPNsense/Syslog/local/cliproxyapi.conf');
assertTrue(str_contains($syslog, 'program("cliproxyapi")'), 'syslog filter');

foreach (['reconfigure.sh', 'run_service.sh', 'stats.sh', 'read_logs.sh', 'oauth_login.sh'] as $s) {
    assertTrue(is_file($root . '/src/opnsense/scripts/OPNsense/CliProxyApi/' . $s), "script exists: {$s}");
}
$oauth = (string)file_get_contents($root . '/src/opnsense/scripts/OPNsense/CliProxyApi/oauth_login.sh');
foreach (['--claude-login', '--codex-login', '--antigravity-login', '--qoder-login', '--cursor-login'] as $flag) {
    assertTrue(str_contains($oauth, $flag), "oauth helper maps {$flag}");
}
assertTrue(str_contains($oauth, '"$cliproxyapi_variant" != "plus"'), 'oauth helper gates plus-only providers');
$stats = (string)file_get_contents($root . '/src/opnsense/scripts/OPNsense/CliProxyApi/stats.sh');
assertTrue(str_contains($stats, 'upstream-versions.json'), 'stats includes upstream versions');

// 9. PHP library providers include both variant lists.
assertTrue(OAuthProviders::isAllowed('main', 'claude'), 'main allows claude');
assertTrue(!OAuthProviders::isAllowed('main', 'qoder'), 'main rejects plus-only qoder');
assertTrue(OAuthProviders::isAllowed('plus', 'qoder'), 'plus allows qoder');
assertTrue(count(OAuthProviders::forVariant('plus')) > count(OAuthProviders::forVariant('main')), 'plus has extra providers');

// 10. Widget metadata & JS.
$widgetMetaPath = $root . '/src/opnsense/www/js/widgets/Metadata/CliProxyApi.xml';
$widgetMetaRaw = (string)file_get_contents($widgetMetaPath);
$widgetMeta = @simplexml_load_string($widgetMetaRaw);
assertTrue($widgetMeta !== false, 'valid widget metadata XML');
assertTrue(preg_match('/<translations>.*?<!--.*?<\/translations>/s', $widgetMetaRaw) === 0, 'no XML comments inside <translations>');
assertTrue(str_starts_with((string)$widgetMeta->cliproxyapi->link, '/ui/'), 'widget link starts with /ui/');
assertTrue(is_file($root . '/src/opnsense/www/js/widgets/CliProxyApi.js'), 'widget JS exists');
assertTrue((string)$widgetMeta->cliproxyapi->endpoints->endpoint === '/api/cliproxyapi/service/stats', 'widget endpoint');

// 11. Build tooling fetches and bundles both variants.
$fetch = (string)file_get_contents($root . '/scripts/fetch-binaries.sh');
assertTrue(str_contains($fetch, 'router-for-me/CLIProxyAPI'), 'fetch script references upstream repo');
assertTrue(str_contains($fetch, 'kaitranntt/CLIProxyAPIPlus'), 'fetch script references plus repo');
assertTrue(str_contains($fetch, 'cliproxyapi-plus-freebsd-amd64'), 'fetch script outputs plus binary');
$build = (string)file_get_contents($root . '/scripts/build-pkg.sh');
assertTrue(str_contains($build, 'install -m 0755 "$MAIN_BIN" "$STAGE/usr/local/bin/cliproxyapi"'), 'build bundles main binary');
assertTrue(str_contains($build, 'install -m 0755 "$PLUS_BIN" "$STAGE/usr/local/bin/cliproxyapi-plus"'), 'build bundles plus binary');
assertTrue(str_contains($build, 'os-cliproxyapi'), 'build manifest package name');
assertTrue(str_contains($build, 'upstream-versions.json'), 'build stages upstream versions');

// 12. Config docs mention both variants and config v8.
$readme = (string)file_get_contents($root . '/README.md');
assertTrue(str_contains($readme, 'router-for-me/CLIProxyAPI'), 'README mentions upstream');
assertTrue(str_contains($readme, 'kaitranntt/CLIProxyAPIPlus'), 'README mentions plus fork');
assertTrue(str_contains($readme, 'opnsense-packages'), 'README mentions package repo');
assertTrue(str_contains($readme, 'os-cliproxyapi'), 'README mentions package name');

echo "OK: all PHP unit tests and XML/tooling checks passed.\n";
