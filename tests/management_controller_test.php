<?php
declare(strict_types=1);
// Integration test for ManagementController against a mock v8 Management API.

namespace OPNsense\Base {
    class BaseModel
    {
        public static array $defaults = [];
        public function __get($name)
        {
            return self::$defaults[$name] ?? '';
        }
        public function __set($name, $value)
        {
            self::$defaults[$name] = $value;
        }
    }
    class ApiControllerBase
    {
        public $request;
    }
}

namespace OPNsense\CliProxyApi {
    // default General values before requiring General.php
}

namespace {
    require_once __DIR__ . '/../src/opnsense/mvc/app/models/OPNsense/CliProxyApi/General.php';
    require_once __DIR__ . '/../src/opnsense/mvc/app/library/OPNsense/CliProxyApi/ManagementClient.php';
    require_once __DIR__ . '/../src/opnsense/mvc/app/library/OPNsense/CliProxyApi/OAuthProviders.php';
    require_once __DIR__ . '/../src/opnsense/mvc/app/library/OPNsense/CliProxyApi/Capabilities.php';
    require_once __DIR__ . '/../src/opnsense/mvc/app/library/OPNsense/CliProxyApi/ProviderCatalog.php';
    require_once __DIR__ . '/../src/opnsense/mvc/app/controllers/OPNsense/CliProxyApi/Api/ManagementController.php';

    class FakeRequest
    {
        public array $post = [];
        public array $query = [];
        public bool $postFlag = true;
        public function isPost(): bool { return $this->postFlag; }
        public function getPost($name = null, $filter = null, $default = null) { return $this->post[$name] ?? $default; }
        public function getQuery($name = null, $filter = null, $default = null) { return $this->query[$name] ?? $default; }
    }

    function tassert(bool $cond, string $msg): void
    {
        if (!$cond) {
            fwrite(STDERR, "FAIL: {$msg}\n");
            exit(1);
        }
    }

    $sock = stream_socket_server('tcp://127.0.0.1:0', $errno, $errstr);
    tassert($sock !== false, 'bind ephemeral port');
    $name = stream_socket_get_name($sock, false);
    fclose($sock);
    $port = (int)substr((string)$name, strrpos((string)$name, ':') + 1);

    $router = sys_get_temp_dir() . '/cp_mock_controller_router_' . getmypid() . '.php';
    file_put_contents($router, <<<'PHP'
<?php
$path = parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH) ?: '/';
$query = $_SERVER['QUERY_STRING'] ?? '';
$path = preg_replace('#^/v8/management/?$#', '', $path) ?? $path;
$path = preg_replace('#^/v8/management/#', '', $path) ?? $path;
$path = ltrim($path, '/');
$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
$raw = file_get_contents('php://input');
$auth = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
header('Content-Type: application/json');
if ($auth !== 'Bearer ctrlkey') {
    http_response_code(401);
    echo json_encode(['error' => 'missing management key']);
    exit;
}
$json = function ($data, $code = 200) { http_response_code($code); echo json_encode($data); exit; };
if ($path === 'config.yaml') {
    if ($method === 'GET') { header('Content-Type: application/yaml'); echo "config-version: 8\nserver:\n  port: 8317\n"; exit; }
    if ($method === 'PUT') { $json(['status' => 'ok', 'config-version' => 8, 'len' => strlen((string)$raw)]); }
}
if ($path === 'config/server/port') { $json(['port' => 8317]); }
if ($path === 'server/latest-version') { $json(['latest-version' => 'v8.9.9']); }
if ($path === 'credentials' && $method === 'GET') { $json(['files' => [['name' => 'a.json', 'provider' => 'claude', 'auth_index' => 'idx1', 'status' => 'ready']]]); }
if ($path === 'credentials/status') { $json(['status' => 'ok', 'body' => json_decode($raw, true)]); }
if ($path === 'credentials/refresh') { $json(['status' => 'ok', 'body' => json_decode($raw, true)]); }
if ($path === 'credentials' && $method === 'DELETE') { $json(['status' => 'ok', 'query' => $query]); }
if ($path === 'credentials' && $method === 'POST') { $json(['status' => 'ok', 'query' => $query, 'body' => $raw]); }
if ($path === 'credentials/download') { echo json_encode(['type' => 'claude', 'access_token' => 'SECRET_TOKEN']); exit; }
if ($path === 'credentials/fields') { $json(['status' => 'ok', 'body' => json_decode($raw, true)]); }
if ($path === 'credentials/models') { $json(['models' => [['id' => 'claude-sonnet-4-5']]]); }
if ($path === 'credentials/verify') { $json(['status' => 'ok', 'body' => json_decode($raw, true)]); }
if ($path === 'routing/cooldown/reset') { $json(['status' => 'ok', 'body' => json_decode($raw, true)]); }
if ($path === 'config/api-keys' && $method === 'GET') { $json(['codex' => [['name' => 'g1']], 'claude' => []]); }
if ($path === 'config/oauth/model-alias' && $method === 'GET') { $json(['codex' => [['name' => 'gpt-5', 'alias' => 'g5']]]); }
if (str_starts_with($path, 'config/api-keys/') && $method === 'PUT') { $json(['status' => 'ok', 'method' => 'PUT', 'body' => $raw, 'path' => $path]); }
if (str_starts_with($path, 'config/api-keys/') && $method === 'DELETE') { $json(['status' => 'ok', 'method' => 'DELETE', 'path' => $path]); }
if ($path === 'config/oauth/model-alias' && $method === 'PUT') { $json(['status' => 'ok', 'method' => 'PUT', 'body' => $raw]); }
if (str_starts_with($path, 'config/') && in_array($method, ['GET', 'PUT', 'PATCH', 'DELETE'], true)) {
    if ($method === 'GET') { $json(['path' => $path, 'value' => 'round-robin']); }
    $json(['status' => 'ok', 'method' => $method, 'path' => $path, 'body' => $raw, 'ct' => $_SERVER['CONTENT_TYPE'] ?? '']);
}
if (str_starts_with($path, 'oauth/auth-url')) { $json(['status' => 'ok', 'url' => 'https://auth.example/start', 'state' => 'st-123']); }
if (str_starts_with($path, 'oauth/status')) { $json(['status' => 'wait']); }
if (str_starts_with($path, 'oauth/session')) { $json(['status' => 'ok', 'cancelled' => true]); }
if (str_starts_with($path, 'oauth/callback')) { $json(['status' => 'ok', 'body' => json_decode($raw, true)]); }
if (str_starts_with($path, 'oauth/siwc/bind')) { $json(['status' => 'ok', 'url' => 'https://siwc.example', 'state' => 'sw-1']); }
if (str_starts_with($path, 'oauth/import')) { $json(['status' => 'ok', 'query' => $query, 'file' => $_FILES['file']['name'] ?? null, 'location' => $_POST['location'] ?? null]); }
if ($path === 'oauth/siwc/status') { $json(['status' => 'off']); }
if (str_starts_with($path, 'observability/logs/errors/')) { header('Content-Type: text/plain'); echo "error log body\n"; exit; }
if ($path === 'observability/logs/errors') { $json(['files' => [['name' => 'error-1.log']]]); }
if (str_starts_with($path, 'observability/logs/requests/')) { header('Content-Type: text/plain'); echo "request log\n"; exit; }
if ($path === 'observability/logs') {
    if ($method === 'DELETE') { $json(['success' => true, 'removed' => 2]); }
    $json(['lines' => ['line1', 'line2'], 'line-count' => 2]);
}
if ($path === 'observability/usage/api-keys') { $json(['openai' => ['k' => ['success' => 1]]]); }
if (str_starts_with($path, 'routing/model-definitions/')) { $json(['channel' => basename($path), 'models' => []]); }
if ($path === 'plugins') { $json(['plugins_enabled' => true, 'plugins_dir' => '/x', 'plugins' => [['id' => 'p1', 'enabled' => true]]]); }
if ($path === 'plugins/store') { $json(['plugins' => [['id' => 'p1', 'version' => '1.0']]]); }
if (str_starts_with($path, 'plugins/store/') && str_ends_with($path, '/install')) { $json(['status' => 'installed', 'body' => json_decode($raw, true), 'query' => $query]); }
if (str_starts_with($path, 'plugins/') && $method === 'DELETE') { $json(['status' => 'deleted', 'path' => $path]); }
$json(['status' => 'ok', 'generic' => true, 'path' => $path, 'method' => $method, 'body' => $raw]);
PHP
    );

    $proc = proc_open([PHP_BINARY, '-S', '127.0.0.1:' . $port, $router],
        [0 => ['file', '/dev/null', 'r'], 1 => ['file', '/dev/null', 'w'], 2 => ['file', '/dev/null', 'w']], $pipes);
    tassert(is_resource($proc), 'mock controller server started');
    $ready = false;
    for ($i = 0; $i < 60; $i++) {
        $fp = @fsockopen('127.0.0.1', $port, $e1, $e2, 0.2);
        if ($fp) { fclose($fp); $ready = true; break; }
        usleep(100000);
    }
    tassert($ready, 'mock controller server ready');
    register_shutdown_function(static function () use ($proc, $router) {
        if (is_resource($proc)) { proc_terminate($proc); proc_close($proc); }
        @unlink($router);
    });

    \OPNsense\Base\BaseModel::$defaults = [
        'management_secret_key' => 'ctrlkey', 'bind_host' => '127.0.0.1', 'port' => (string)$port,
        'tls_enable' => '0', 'variant' => 'main', 'enabled' => '1',
    ];

    $c = new \OPNsense\CliProxyApi\Api\ManagementController();
    $call = static function (string $method, array $post = [], array $query = [], bool $isPost = true) use ($c) {
        $r = new FakeRequest();
        $r->post = $post; $r->query = $query; $r->postFlag = $isPost;
        $c->request = $r;
        return $c->$method();
    };

    // status / summary
    $r = $call('statusAction', [], [], false);
    tassert($r['configured'] === true && $r['connected'] === true, 'status connected');
    $r = $call('summaryAction', [], [], false);
    tassert($r['ok'] === true && $r['credentials']['total'] === 1 && $r['provider_groups'] === 1, 'summary counts');
    $r = $call('latestVersionAction', [], [], false);
    tassert($r['ok'] === true && $r['result']['latest-version'] === 'v8.9.9', 'latest version via management');

    // providers
    $r = $call('providerTypesAction', [], [], false);
    tassert($r['ok'] === true && count($r['result']) === 8, 'provider types');
    $r = $call('providersAction', [], [], false);
    tassert($r['ok'] === true && isset($r['result']['api_keys']['codex']) && isset($r['result']['model_alias']['codex']), 'providers action');
    $r = $call('providerSaveAction', ['provider' => 'codex', 'groups_json' => '[{"name":"g1","keys":[{"api-key":"sk"}]}]']);
    tassert($r['ok'] === true && $r['result']['path'] === 'config/api-keys/codex' && str_contains($r['result']['body'], 'sk'), 'provider save forwards body');
    $r = $call('providerSaveAction', ['provider' => 'BAD ID', 'groups_json' => '[]']);
    tassert($r['ok'] === false, 'invalid provider rejected');
    $r = $call('providerSaveAction', ['provider' => 'codex', 'groups_json' => '{"not":"array"}']);
    tassert($r['ok'] === false, 'non-array provider groups rejected');
    $r = $call('providerDeleteAction', ['provider' => 'codex']);
    tassert($r['ok'] === true && $r['result']['method'] === 'DELETE', 'provider delete forwards');
    $r = $call('modelAliasesSaveAction', ['aliases_json' => '{}']);
    tassert($r['ok'] === true && $r['result']['body'] === '{}', 'empty alias object preserved');
    $r = $call('modelAliasesSaveAction', ['aliases_json' => '[]']);
    tassert($r['ok'] === false, 'array aliases rejected');

    // config
    $r = $call('configYamlAction', [], [], false);
    tassert($r['ok'] === true && str_contains($r['result'], 'config-version: 8'), 'config yaml get');
    $r = $call('configYamlSaveAction', ['yaml' => "config-version: 8\n"]);
    tassert($r['ok'] === true && $r['result']['config-version'] === 8, 'config yaml save');
    $r = $call('configGetAction', [], ['path' => 'routing/strategy'], false);
    tassert($r['ok'] === true && $r['result']['path'] === 'config/routing/strategy', 'config path get');
    $r = $call('configGetAction', [], ['path' => '../bad'], false);
    tassert($r['ok'] === false, 'invalid config path rejected');
    $r = $call('configSetAction', ['path' => 'requests/proxy-url', 'method' => 'PUT', 'body' => '"direct"']);
    tassert($r['ok'] === true && $r['result']['body'] === '"direct"' && $r['result']['ct'] === 'application/json', 'config path put raw json');
    $r = $call('configSetAction', ['path' => 'requests/proxy-url', 'method' => 'PUT', 'body' => 'not json']);
    tassert($r['ok'] === false, 'invalid config body rejected');
    $r = $call('configSetAction', ['path' => 'requests/proxy-url', 'method' => 'DELETE', 'body' => '']);
    tassert($r['ok'] === true && $r['result']['method'] === 'DELETE', 'config delete');

    // credentials
    $r = $call('credentialsAction', [], [], false);
    tassert($r['ok'] === true && count($r['result']['files']) === 1, 'credentials list');
    $r = $call('credentialStatusAction', ['name' => 'a.json', 'disabled' => '1']);
    tassert($r['ok'] === true && $r['result']['body']['disabled'] === true, 'credential status bool');
    $r = $call('credentialRefreshAction', ['name' => 'a.json']);
    tassert($r['ok'] === true && $r['result']['body']['name'] === 'a.json', 'credential refresh one');
    $r = $call('credentialRefreshAction', []);
    tassert($r['ok'] === true && $r['result']['body']['all'] === true, 'credential refresh all');
    $r = $call('credentialDeleteAction', ['name' => 'a.json']);
    tassert($r['ok'] === true && str_contains($r['result']['query'], 'name=a.json'), 'credential delete');
    $r = $call('credentialDeleteAllAction', []);
    tassert($r['ok'] === true, 'credential delete all');
    $r = $call('credentialUploadAction', ['name' => 'new.json', 'content' => '{"type":"claude"}']);
    tassert($r['ok'] === true && $r['result']['body'] === '{"type":"claude"}', 'credential upload');
    $r = $call('credentialUploadAction', ['name' => '../evil.json', 'content' => '{}']);
    tassert($r['ok'] === false, 'credential upload path traversal rejected');
    $r = $call('credentialUploadAction', ['name' => 'ok.txt', 'content' => '{}']);
    tassert($r['ok'] === false, 'credential upload non-json rejected');
    $r = $call('credentialDownloadAction', [], ['name' => 'a.json'], false);
    tassert($r['ok'] === true && str_contains((string)$r['result'], 'SECRET_TOKEN'), 'credential download raw');
    $r = $call('credentialFieldsAction', ['name' => 'a.json', 'fields_json' => '{"headers.X-Team":"prod"}']);
    tassert($r['ok'] === true && $r['result']['body']['headers.X-Team'] === 'prod', 'credential fields');
    $r = $call('credentialModelsAction', [], ['name' => 'a.json'], false);
    tassert($r['ok'] === true && $r['result']['models'][0]['id'] === 'claude-sonnet-4-5', 'credential models');
    $r = $call('credentialVerifyAction', ['name' => 'a.json', 'model' => 'x']);
    tassert($r['ok'] === true && $r['result']['body']['model'] === 'x', 'credential verify');
    $r = $call('resetCooldownAction', ['auth_index' => 'idx1']);
    tassert($r['ok'] === true && $r['result']['body']['auth_index'] === 'idx1', 'reset cooldown');
    $r = $call('resetCooldownAction', ['auth_index' => 'bad idx']);
    tassert($r['ok'] === false, 'invalid auth index rejected');

    // oauth
    $r = $call('oauthStartAction', ['provider' => 'claude']);
    tassert($r['ok'] === true && $r['result']['state'] === 'st-123' && str_contains($r['result']['url'], 'auth'), 'oauth start');
    $r = $call('oauthStartAction', ['provider' => 'qoder']);
    tassert($r['ok'] === false, 'main rejects plus-only oauth provider');
    $r = $call('oauthStatusAction', [], ['state' => 'st-123'], false);
    tassert($r['ok'] === true && $r['result']['status'] === 'wait', 'oauth status');
    $r = $call('oauthCancelAction', ['state' => 'st-123']);
    tassert($r['ok'] === true && $r['result']['cancelled'] === true, 'oauth cancel');
    $r = $call('oauthCallbackAction', ['redirect_url' => 'http://127.0.0.1:1455/auth/callback?state=st-123&code=abc']);
    tassert($r['ok'] === true && $r['result']['body']['redirect_url'] === 'http://127.0.0.1:1455/auth/callback?state=st-123&code=abc', 'oauth callback raw url');
    $r = $call('oauthCallbackAction', []);
    tassert($r['ok'] === false, 'oauth callback empty rejected');
    $r = $call('siwcBindAction', ['name' => 'codex.json']);
    tassert($r['ok'] === true && $r['result']['state'] === 'sw-1', 'siwc bind');
    $r = $call('siwcStatusAction', [], ['name' => 'codex.json'], false);
    tassert($r['ok'] === true && $r['result']['status'] === 'off', 'siwc status');
    $r = $call('oauthImportVertexAction', ['content' => '{"type":"service_account","project_id":"p"}', 'location' => 'us-central1', 'filename' => 'sa.json']);
    tassert($r['ok'] === true && $r['result']['file'] === 'sa.json' && str_contains((string)$r['result']['query'], 'provider=vertex'), 'vertex import multipart');

    // logs/usage/models/plugins
    $r = $call('appLogsAction', [], ['limit' => 10], false);
    tassert($r['ok'] === true && count($r['result']['lines']) === 2, 'app logs');
    $r = $call('appLogsClearAction', []);
    tassert($r['ok'] === true && $r['result']['removed'] === 2, 'app logs clear');
    $r = $call('errorLogsAction', [], [], false);
    tassert($r['ok'] === true && $r['result']['files'][0]['name'] === 'error-1.log', 'error logs');
    $r = $call('errorLogDownloadAction', [], ['name' => 'error-1.log'], false);
    tassert($r['ok'] === true && str_contains((string)$r['result'], 'error log body'), 'error log download');
    $r = $call('errorLogDownloadAction', [], ['name' => '../bad.log'], false);
    tassert($r['ok'] === false, 'invalid error log name rejected');
    $r = $call('requestLogAction', [], ['id' => 'req_1'], false);
    tassert($r['ok'] === true && str_contains((string)$r['result'], 'request log'), 'request log');
    $r = $call('usageApiKeysAction', [], [], false);
    tassert($r['ok'] === true && isset($r['result']['openai']), 'usage api keys');
    $r = $call('modelDefinitionsAction', [], ['channel' => 'codex'], false);
    tassert($r['ok'] === true && $r['result']['channel'] === 'codex', 'model definitions');
    $r = $call('pluginsAction', [], [], false);
    tassert($r['ok'] === true && $r['result']['plugins'][0]['id'] === 'p1', 'plugins list');
    $r = $call('pluginStoreAction', [], [], false);
    tassert($r['ok'] === true && $r['result']['plugins'][0]['version'] === '1.0', 'plugin store');
    $r = $call('pluginInstallAction', ['id' => 'p1', 'source' => 'official', 'version' => '1.0']);
    tassert($r['ok'] === true && $r['result']['body']['version'] === '1.0' && str_contains((string)$r['result']['query'], 'source=official'), 'plugin install');
    $r = $call('pluginDeleteAction', ['id' => 'p1']);
    tassert($r['ok'] === true && str_contains((string)$r['result']['path'], 'plugins/p1'), 'plugin delete');

    // POST-required enforcement
    $r = $call('providerSaveAction', [], [], false);
    tassert($r['ok'] === false && str_contains((string)$r['error'], 'POST'), 'POST required enforced');

    echo "OK: ManagementController harness passed all assertions.\n";
}
