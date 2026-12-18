<?php
declare(strict_types=1);

require_once __DIR__ . '/../src/opnsense/mvc/app/library/OPNsense/CliProxyApi/OAuthProviders.php';
require_once __DIR__ . '/../src/opnsense/mvc/app/library/OPNsense/CliProxyApi/Capabilities.php';
require_once __DIR__ . '/../src/opnsense/mvc/app/library/OPNsense/CliProxyApi/ProviderCatalog.php';

use OPNsense\CliProxyApi\Capabilities;
use OPNsense\CliProxyApi\OAuthProviders;
use OPNsense\CliProxyApi\ProviderCatalog;

$root = __DIR__ . '/..';

function assertTrue(bool $cond, string $msg): void
{
    if (!$cond) {
        fwrite(STDERR, "FAIL: {$msg}\n");
        exit(1);
    }
}

// 1. All XML files parse.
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

// 2. General model: three variants + safe defaults.
$general = simplexml_load_file($root . '/src/opnsense/mvc/app/models/OPNsense/CliProxyApi/General.xml');
assertTrue($general !== false, 'valid General.xml');
$variantOptions = array_map('strval', array_keys(iterator_to_array($general->items->variant->OptionValues->children())));
assertTrue($variantOptions === ['main', 'plus', 'rs'], 'variant options are main, plus and rs');
$strategyOptions = array_map('strval', array_keys(iterator_to_array($general->items->routing_strategy->OptionValues->children())));
assertTrue(in_array('soonest-reset', $strategyOptions, true), 'soonest-reset routing option present');
assertTrue((string)$general->items->enabled->Default === '0', 'enabled defaults off');
assertTrue((string)$general->items->bind_host->Default === '127.0.0.1', 'bind_host defaults to loopback');
assertTrue((string)$general->items->port->Default === '8317', 'port defaults to 8317');
assertTrue((string)$general->items->config_mode->Default === 'managed', 'config_mode defaults managed');
assertTrue((string)$general->items->oauth_auth_dir->Default === '/var/db/cliproxyapi/auths', 'auth dir default');
assertTrue(isset($general->items->extra_yaml), 'extra_yaml field exists');
assertTrue(isset($general->items->management_secret_key), 'management secret key field exists');
assertTrue((string)$general->items->logs_logging_to_file->Default === '0', 'logging to file defaults off');

// 3. ClientKey model + forms.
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
foreach (['general.enabled', 'general.variant', 'general.bind_host', 'general.port', 'general.management_secret_key', 'general.extra_yaml', 'general.pprof_enable'] as $id) {
    assertTrue(in_array($id, $formIds, true), "general form has {$id}");
}

// 4. Menu: Services -> CLIProxyAPI with 7 pages; ACL patterns.
$menu = simplexml_load_file($root . '/src/opnsense/mvc/app/models/OPNsense/CliProxyApi/Menu/Menu.xml');
assertTrue($menu !== false, 'valid Menu.xml');
assertTrue(isset($menu->Services->CliProxyApi), 'menu under Services -> CLIProxyAPI');
$leaves = array_values(array_map(static fn($n) => $n->getName(), iterator_to_array($menu->Services->CliProxyApi->children())));
assertTrue($leaves === [
    'CliProxyApiOverview', 'CliProxyApiProviders', 'CliProxyApiAuth', 'CliProxyApiKeys',
    'CliProxyApiAdvanced', 'CliProxyApiSettings', 'CliProxyApiDiagnostics'
], 'menu pages order');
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
assertTrue($version['product_version'] === '1.1.2', 'product_version');
$makefile = (string)file_get_contents($root . '/Makefile');
assertTrue(str_contains($makefile, 'PLUGIN_NAME='), 'Makefile declares PLUGIN_NAME');
assertTrue(preg_match('/PLUGIN_VERSION=\s*1\.1\.2/', $makefile) === 1, 'Makefile version matches version JSON');

// 6. Templates + targets cover all three variants.
$targets = (string)file_get_contents($root . '/src/opnsense/service/templates/OPNsense/CliProxyApi/+TARGETS');
assertTrue(str_contains($targets, 'cliproxyapi:/etc/rc.conf.d/cliproxyapi'), '+TARGETS rc.conf');
assertTrue(str_contains($targets, 'config.yaml:/usr/local/etc/cliproxyapi/config.yaml'), '+TARGETS config.yaml');
$rcTemplate = (string)file_get_contents($root . '/src/opnsense/service/templates/OPNsense/CliProxyApi/cliproxyapi');
assertTrue(str_contains($rcTemplate, 'cliproxyapi_enable'), 'rc template enable flag');
assertTrue(str_contains($rcTemplate, '/usr/local/bin/cliproxyapi'), 'rc template main binary');
assertTrue(str_contains($rcTemplate, '/usr/local/bin/cliproxyapi-plus'), 'rc template plus binary');
assertTrue(str_contains($rcTemplate, '/usr/local/bin/cliproxy-rs'), 'rc template rs binary');
assertTrue(str_contains($rcTemplate, 'cliproxyapi_variant'), 'rc template variant');
$cfgTemplate = (string)file_get_contents($root . '/src/opnsense/service/templates/OPNsense/CliProxyApi/config.yaml');
foreach (['config-version: 8', 'server:', 'management:', 'access:', 'routing:', 'requests:', 'oauth:', 'observability:', 'extra_yaml'] as $needle) {
    assertTrue(str_contains($cfgTemplate, $needle), "config template contains {$needle}");
}
assertTrue(str_contains($cfgTemplate, 'variant != \'rs\''), 'config template handles rs pprof');
assertTrue(str_contains($cfgTemplate, "strategy = 'round-robin'"), 'config template guards soonest-reset for non-rs');
assertTrue(str_contains($cfgTemplate, 'strategy|tojson'), 'config template emits strategy');
assertTrue(!str_contains($cfgTemplate, 'password'), 'config template does not hardcode secrets');

// 7. actions.conf contains required actions and commands.
$actions = (string)file_get_contents($root . '/src/opnsense/service/conf/actions.d/actions_cliproxyapi.conf');
foreach (['reconfigure', 'start', 'restart', 'stop', 'status', 'stats', 'logs', 'oauthlogin', 'authfiles', 'deleteauthfile'] as $act) {
    assertTrue(str_contains($actions, "[{$act}]"), "configd action [{$act}] exists");
}
assertTrue(str_contains($actions, 'oauth_login.sh'), 'oauth login action uses helper');
assertTrue(str_contains($actions, 'auth_files.php'), 'auth files action exists');

// 8. rc.d / syshook / plugins.inc / scripts.
$rcd = (string)file_get_contents($root . '/src/etc/rc.d/cliproxyapi');
assertTrue(str_contains($rcd, 'run_service.sh'), 'rc.d uses run_service.sh');
assertTrue(str_contains($rcd, 'cliproxyapi_enable'), 'rc.d rcvar');
$pluginsInc = (string)file_get_contents($root . '/src/etc/inc/plugins.inc.d/cliproxyapi.inc');
assertTrue(str_contains($pluginsInc, 'cliproxyapi_services'), 'plugins.inc services');
assertTrue(str_contains($pluginsInc, 'cliproxyapi_syslog'), 'plugins.inc syslog');
$syslog = (string)file_get_contents($root . '/src/opnsense/service/templates/OPNsense/Syslog/local/cliproxyapi.conf');
assertTrue(str_contains($syslog, 'program("cliproxyapi")'), 'syslog filter');
foreach (['reconfigure.sh', 'run_service.sh', 'stats.sh', 'read_logs.sh', 'oauth_login.sh'] as $s) {
    assertTrue(is_file($root . '/src/opnsense/scripts/OPNsense/CliProxyApi/' . $s), "script exists: {$s}");
}
$oauth = (string)file_get_contents($root . '/src/opnsense/scripts/OPNsense/CliProxyApi/oauth_login.sh');
foreach (['--claude-login', '--codex-login', '--antigravity-login', '--qoder-login', '--cursor-login', '--copilot-login', '--google-ultra-login'] as $flag) {
    assertTrue(str_contains($oauth, $flag), "oauth helper maps {$flag}");
}
assertTrue(str_contains($oauth, '"$cliproxyapi_variant" != "plus"'), 'oauth helper gates plus-only providers');
assertTrue(str_contains($oauth, '"$cliproxyapi_variant" = "rs"'), 'oauth helper gates rs unsupported providers');
$stats = (string)file_get_contents($root . '/src/opnsense/scripts/OPNsense/CliProxyApi/stats.sh');
assertTrue(str_contains($stats, 'upstream-versions.json'), 'stats includes upstream versions');
$readLogs = (string)file_get_contents($root . '/src/opnsense/scripts/OPNsense/CliProxyApi/read_logs.sh');
assertTrue(str_contains($readLogs, '/var/log/cliproxyapi/cliproxyapi_*.log'), 'service log reader prefers OPNsense local syslog target');

// 9. OAuthProviders + Capabilities across all variants.
assertTrue(OAuthProviders::isAllowed('main', 'claude'), 'main allows claude');
assertTrue(OAuthProviders::isAllowed('main', 'copilot'), 'main allows copilot');
assertTrue(!OAuthProviders::isAllowed('main', 'qoder'), 'main rejects plus-only qoder');
assertTrue(OAuthProviders::isAllowed('plus', 'qoder'), 'plus allows qoder');
assertTrue(OAuthProviders::isAllowed('rs', 'claude'), 'rs allows claude');
assertTrue(!OAuthProviders::isAllowed('rs', 'copilot'), 'rs rejects copilot');
assertTrue(!OAuthProviders::isAllowed('rs', 'google-ultra'), 'rs rejects google-ultra');
assertTrue(!OAuthProviders::isAllowed('rs', 'qoder'), 'rs rejects qoder');
assertTrue(count(OAuthProviders::forVariant('plus')) > count(OAuthProviders::forVariant('main')), 'plus has extra providers');

$capsMain = Capabilities::forVariant('main');
$capsPlus = Capabilities::forVariant('plus');
$capsRs = Capabilities::forVariant('rs');
assertTrue($capsMain['features']['pprof'] === true, 'main supports pprof');
assertTrue($capsRs['features']['pprof'] === false, 'rs lacks pprof');
assertTrue($capsRs['features']['media_relay'] === false, 'rs lacks media relay');
assertTrue($capsRs['features']['credential_verify'] === false, 'rs lacks credentials/verify');
assertTrue($capsMain['features']['credential_verify'] === true, 'main has credentials/verify');
assertTrue(in_array('soonest-reset', $capsRs['routing_strategies'], true), 'rs supports soonest-reset');
assertTrue(!in_array('soonest-reset', $capsMain['routing_strategies'], true), 'main excludes soonest-reset');
assertTrue(count($capsRs['limitations']) > 0, 'rs exposes limitations');
assertTrue(in_array('media_relay', array_keys($capsRs['features']), true), 'capabilities feature map');
assertTrue(Capabilities::label('rs') === 'cliproxy-rs', 'rs label');
assertTrue(Capabilities::binaryPath('rs') === '/usr/local/bin/cliproxy-rs', 'rs binary path');
assertTrue(count(Capabilities::forVariant('plus')['oauth_providers']) > count(Capabilities::forVariant('main')['oauth_providers']), 'capabilities plus oauth list');

// 10. Provider catalog + management controller surface.
$types = ProviderCatalog::types();
$typeIds = array_map(static fn($t) => $t['id'], $types);
foreach (['openai-compatibility', 'claude', 'codex', 'gemini', 'interactions', 'vertex', 'xai', 'meta'] as $id) {
    assertTrue(in_array($id, $typeIds, true), "provider catalog has {$id}");
}
foreach ($types as $t) {
    assertTrue(is_array($t['example']) && count($t['example']) > 0, 'provider catalog example: ' . $t['id']);
}
$mgmtLib = (string)file_get_contents($root . '/src/opnsense/mvc/app/library/OPNsense/CliProxyApi/ManagementClient.php');
assertTrue(str_contains($mgmtLib, '/v8/management'), 'management client uses v8 base');
assertTrue(str_contains($mgmtLib, 'Authorization: Bearer'), 'management client sends bearer key');

$mgmtController = (string)file_get_contents($root . '/src/opnsense/mvc/app/controllers/OPNsense/CliProxyApi/Api/ManagementController.php');
foreach ([
    'statusAction', 'summaryAction', 'latestVersionAction', 'configYamlAction', 'configYamlSaveAction',
    'configGetAction', 'configSetAction', 'providersAction', 'providerSaveAction', 'providerDeleteAction',
    'providerTypesAction', 'modelAliasesSaveAction', 'credentialsAction', 'credentialStatusAction',
    'credentialRefreshAction', 'credentialDeleteAction', 'credentialDeleteAllAction', 'credentialUploadAction',
    'credentialDownloadAction', 'credentialFieldsAction', 'credentialModelsAction', 'credentialVerifyAction',
    'resetCooldownAction', 'siwcBindAction', 'siwcStatusAction', 'oauthStartAction', 'oauthStatusAction',
    'oauthCancelAction', 'oauthCallbackAction', 'oauthImportVertexAction', 'appLogsAction', 'appLogsClearAction',
    'errorLogsAction', 'errorLogDownloadAction', 'requestLogAction', 'usageApiKeysAction', 'modelDefinitionsAction',
    'pluginsAction', 'pluginStoreAction', 'pluginInstallAction', 'pluginDeleteAction'
] as $method) {
    assertTrue(str_contains($mgmtController, "function {$method}("), "management controller has {$method}");
}
assertTrue(str_contains($mgmtController, 'credentials/refresh'), 'controller wires credentials refresh');
assertTrue(str_contains($mgmtController, 'oauth/callback'), 'controller wires oauth callback');
assertTrue(str_contains($mgmtController, 'oauth/import?provider=vertex'), 'controller wires vertex import');
assertTrue(str_contains($mgmtController, 'observability/logs'), 'controller wires logs API');

$indexController = (string)file_get_contents($root . '/src/opnsense/mvc/app/controllers/OPNsense/CliProxyApi/IndexController.php');
foreach (['indexAction', 'providersAction', 'authAction', 'keysAction', 'advancedAction', 'settingsAction', 'diagnosticsAction'] as $m) {
    assertTrue(str_contains($indexController, "function {$m}("), "index controller has {$m}");
}
$serviceController = (string)file_get_contents($root . '/src/opnsense/mvc/app/controllers/OPNsense/CliProxyApi/Api/ServiceController.php');
assertTrue(str_contains($serviceController, 'Capabilities::forVariant'), 'stats include capabilities');
assertTrue(str_contains($serviceController, "'panel_available'"), 'stats panel availability');

// 11. Widget metadata & JS.
$widgetMetaPath = $root . '/src/opnsense/www/js/widgets/Metadata/CliProxyApi.xml';
$widgetMetaRaw = (string)file_get_contents($widgetMetaPath);
$widgetMeta = @simplexml_load_string($widgetMetaRaw);
assertTrue($widgetMeta !== false, 'valid widget metadata XML');
assertTrue(preg_match('/<translations>.*?<!--.*?<\/translations>/s', $widgetMetaRaw) === 0, 'no XML comments inside <translations>');
assertTrue(str_starts_with((string)$widgetMeta->cliproxyapi->link, '/ui/'), 'widget link starts with /ui/');
assertTrue(is_file($root . '/src/opnsense/www/js/widgets/CliProxyApi.js'), 'widget JS exists');
assertTrue((string)$widgetMeta->cliproxyapi->endpoints->endpoint === '/api/cliproxyapi/service/stats', 'widget endpoint');

// 12. View contains all console surfaces.
$volt = (string)file_get_contents($root . '/src/opnsense/mvc/app/views/OPNsense/CliProxyApi/index.volt');
foreach ([
    "curSection == 'overview'", "curSection == 'providers'", "curSection == 'auth'",
    "curSection == 'keys'", "curSection == 'advanced'", "curSection == 'settings'", "curSection == 'diagnostics'"
] as $needle) {
    assertTrue(str_contains($volt, $needle), "view section: {$needle}");
}
foreach ([
    '/api/cliproxyapi/management/', 'oauth_start', 'oauth_callback', 'credential_status', 'credential_refresh',
    'provider_save', 'model_aliases_save', 'config_yaml_save', 'config_set', 'plugin_store', 'plugin_install',
    'app_logs', 'usage_api_keys', 'latest_version', 'cp-snippet-pre', 'cp-creds-tbody'
] as $needle) {
    assertTrue(str_contains($volt, $needle), "view wires {$needle}");
}
// every mgmtCall endpoint in the view maps to a ManagementController action
preg_match_all("/mgmtCall\\('(GET|POST)',\\s*'([a-z0-9_]+)'/", $volt, $matches, PREG_SET_ORDER);
assertTrue(count($matches) >= 20, 'view has management endpoints wired');
$seen = [];
foreach ($matches as $m) {
    $endpoint = $m[2];
    if (isset($seen[$endpoint])) {
        continue;
    }
    $seen[$endpoint] = true;
    $method = preg_replace_callback('/_([a-z])/', static fn($x) => strtoupper($x[1]), $endpoint) . 'Action';
    assertTrue(str_contains($mgmtController, "function {$method}("), "view endpoint {$endpoint} maps to {$method}");
}
// service/health/oauth_login/logs endpoints exist in ServiceController
foreach (['statsAction', 'healthAction', 'startAction', 'stopAction', 'restartAction', 'reconfigureAction', 'logsAction', 'oauthLoginAction'] as $m) {
    assertTrue(str_contains($serviceController, "function {$m}("), "service controller has {$m}");
}

// 13. Build tooling fetches/builds and bundles all three variants.
$fetch = (string)file_get_contents($root . '/scripts/fetch-binaries.sh');
assertTrue(str_contains($fetch, 'router-for-me/CLIProxyAPI'), 'fetch script references upstream repo');
assertTrue(str_contains($fetch, 'kaitranntt/CLIProxyAPIPlus'), 'fetch script references plus repo');
assertTrue(str_contains($fetch, 'cliproxyapi-plus-freebsd-amd64'), 'fetch script outputs plus binary');
assertTrue(is_file($root . '/scripts/build-cliproxy-rs.sh'), 'rs build script exists');
$rsBuild = (string)file_get_contents($root . '/scripts/build-cliproxy-rs.sh');
assertTrue(str_contains($rsBuild, 'vayungodara/cliproxy-rs'), 'rs build references upstream repo');
assertTrue(str_contains($rsBuild, 'cargo build --release --locked -p cliproxy'), 'rs build uses cargo');
assertTrue(str_contains($rsBuild, 'cliproxy-rs-freebsd-amd64'), 'rs build outputs FreeBSD binary');
assertTrue(str_contains($rsBuild, 'LIBCLANG_PATH'), 'rs build locates libclang for bindgen');
$build = (string)file_get_contents($root . '/scripts/build-pkg.sh');
assertTrue(str_contains($build, 'install -m 0755 "$MAIN_BIN" "$STAGE/usr/local/bin/cliproxyapi"'), 'build bundles main binary');
assertTrue(str_contains($build, 'install -m 0755 "$PLUS_BIN" "$STAGE/usr/local/bin/cliproxyapi-plus"'), 'build bundles plus binary');
assertTrue(str_contains($build, 'install -m 0755 "$RS_BIN" "$STAGE/usr/local/bin/cliproxy-rs"'), 'build bundles rs binary');
assertTrue(str_contains($build, 'os-cliproxyapi'), 'build manifest package name');
assertTrue(str_contains($build, 'upstream-versions.json'), 'build stages upstream versions');
assertTrue(str_contains($build, '"rs":'), 'build versions JSON includes rs');
$workflow = (string)file_get_contents($root . '/.github/workflows/release.yml');
assertTrue(str_contains($workflow, 'build-cliproxy-rs.sh'), 'workflow builds rs variant');
assertTrue(str_contains($workflow, 'rust'), 'workflow installs rust');

// 14. Docs mention all variants and management console.
$readme = (string)file_get_contents($root . '/README.md');
foreach (['router-for-me/CLIProxyAPI', 'kaitranntt/CLIProxyAPIPlus', 'vayungodara/cliproxy-rs', 'opnsense-packages', 'os-cliproxyapi'] as $needle) {
    assertTrue(str_contains($readme, $needle), "README mentions {$needle}");
}
$configDocs = (string)file_get_contents($root . '/docs/CONFIGURATION.md');
assertTrue(str_contains($configDocs, 'Management API'), 'config docs cover management API');
assertTrue(str_contains($configDocs, 'cliproxy-rs'), 'config docs cover rs variant');

echo "OK: all PHP unit tests and XML/tooling checks passed.\n";
