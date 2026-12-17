<?php
// Integration test for ManagementClient against a local mock v8 Management API.
declare(strict_types=1);

namespace OPNsense\Base {
    class BaseModel
    {
        public string $management_secret_key = '';
        public string $bind_host = '';
        public string $port = '8317';
        public string $tls_enable = '0';
    }
}

namespace {
    require_once __DIR__ . '/../src/opnsense/mvc/app/models/OPNsense/CliProxyApi/General.php';
    require_once __DIR__ . '/../src/opnsense/mvc/app/library/OPNsense/CliProxyApi/ManagementClient.php';

    use OPNsense\CliProxyApi\General;
    use OPNsense\CliProxyApi\ManagementClient;

    function massert(bool $cond, string $msg): void
    {
        if (!$cond) {
            fwrite(STDERR, "FAIL: {$msg}\n");
            exit(1);
        }
    }

    // Pick a free local port.
    $sock = stream_socket_server('tcp://127.0.0.1:0', $errno, $errstr);
    massert($sock !== false, 'could bind ephemeral port: ' . $errstr);
    $name = stream_socket_get_name($sock, false);
    fclose($sock);
    $port = (int)substr((string)$name, strrpos((string)$name, ':') + 1);
    massert($port > 0, 'ephemeral port resolved');

    $router = __DIR__ . '/mock_v8_router.php';
    $cmd = [PHP_BINARY, '-S', '127.0.0.1:' . $port, $router];
    $descriptors = [
        0 => ['file', '/dev/null', 'r'],
        1 => ['file', '/dev/null', 'w'],
        2 => ['file', '/dev/null', 'w'],
    ];
    $proc = proc_open($cmd, $descriptors, $pipes);
    massert(is_resource($proc), 'mock server started');

    $ready = false;
    for ($i = 0; $i < 60; $i++) {
        $fp = @fsockopen('127.0.0.1', $port, $e1, $e2, 0.2);
        if ($fp) {
            fclose($fp);
            $ready = true;
            break;
        }
        usleep(100000);
    }
    massert($ready, 'mock server became ready');

    $cleanup = static function () use ($proc) {
        if (is_resource($proc)) {
            proc_terminate($proc);
            proc_close($proc);
        }
    };
    register_shutdown_function($cleanup);

    // Unconfigured key returns configured=false without network access.
    $g0 = new General();
    $g0->bind_host = '127.0.0.1';
    $g0->port = (string)$port;
    $g0->management_secret_key = '';
    $c0 = new ManagementClient($g0);
    massert($c0->configured() === false, 'empty key is unconfigured');
    $r0 = $c0->request('GET', 'config/server/port');
    massert($r0['ok'] === false && ($r0['configured'] ?? true) === false, 'unconfigured request fails without configured flag');
    massert(str_contains((string)$r0['error'], 'Management API secret key'), 'unconfigured error message');

    $g = new General();
    $g->bind_host = '127.0.0.1';
    $g->port = (string)$port;
    $g->tls_enable = '0';
    $g->management_secret_key = 'testkey';
    $c = new ManagementClient($g);
    massert($c->configured() === true, 'key configured');
    massert(str_ends_with($c->baseUrl(), '/v8/management'), 'base url ends with /v8/management');
    massert(str_contains($c->baseUrl(), '127.0.0.1:' . $port), 'base url uses bind host and port');

    // JSON GET + auth.
    $r = $c->request('GET', 'config/server/port');
    massert($r['ok'] === true && $r['status'] === 200, 'GET config/server/port ok');
    massert(is_array($r['data']) && $r['data']['port'] === 8317, 'JSON response decoded');

    // Bad key -> 401 with decoded error.
    $gBad = new General();
    $gBad->bind_host = '127.0.0.1';
    $gBad->port = (string)$port;
    $gBad->management_secret_key = 'wrong';
    $cb = new ManagementClient($gBad);
    $rb = $cb->request('GET', 'config/server/port');
    massert($rb['ok'] === false && $rb['status'] === 401, 'wrong key yields 401');
    massert(is_array($rb['data']) && $rb['data']['error'] === 'missing management key', '401 error decoded');

    // Raw YAML GET preserves bytes/content type.
    $yaml = "config-version: 8\nserver:\n  port: 8317\n";
    $ry = $c->request('GET', 'config.yaml?raw=true', null, 'application/json', 'application/yaml');
    massert($ry['ok'] === true, 'GET config.yaml ok');
    massert($ry['raw'] === $yaml, 'YAML raw bytes preserved');
    massert(stripos($ry['content_type'], 'yaml') !== false, 'YAML content type detected');

    // Raw YAML PUT.
    $newYaml = "config-version: 8\nrouting:\n  strategy: soonest-reset\n";
    $rp = $c->request('PUT', 'config.yaml', $newYaml, 'application/yaml');
    massert($rp['ok'] === true, 'PUT config.yaml ok');
    massert($rp['data']['config-version'] === 8, 'PUT config.yaml returns version');
    massert($rp['data']['bytes'] === strlen($newYaml), 'PUT config.yaml preserves raw text length');

    // Raw JSON POST preserves quotes (no HTML escaping).
    $payload = json_encode(['hello' => 'world', 'quote' => 'a"b<>&']);
    $re = $c->request('POST', 'echo', $payload, 'application/json');
    massert($re['ok'] === true, 'POST echo ok');
    massert($re['data']['body'] === $payload, 'JSON POST body not escaped/mangled');
    massert($re['data']['method'] === 'POST', 'POST method forwarded');
    massert(stripos($re['data']['content_type'], 'application/json') !== false, 'JSON content-type forwarded');

    // Array body is JSON encoded automatically.
    $ra = $c->request('PUT', 'echo', ['a' => 1, 'b' => ['c' => true]], 'application/json');
    massert($ra['ok'] === true, 'array body PUT ok');
    $sent = json_decode($ra['data']['body'], true);
    massert(is_array($sent) && $sent['a'] === 1 && $sent['b']['c'] === true, 'array body json encoded');

    // Error decoding.
    $rerr = $c->request('GET', 'error');
    massert($rerr['ok'] === false && $rerr['status'] === 400, '400 error detected');
    massert(is_array($rerr['data']) && $rerr['data']['error'] === 'invalid_json', 'error payload decoded');

    // 404 handling.
    $r404 = $c->request('GET', 'missing');
    massert($r404['ok'] === false && $r404['status'] === 404, '404 detected');
    massert(is_array($r404['data']) && $r404['data']['error'] === 'not_found', '404 payload decoded');

    // Credential list shape.
    $rc = $c->request('GET', 'credentials');
    massert($rc['ok'] === true && count($rc['data']['files']) === 1, 'credentials list decoded');
    massert($rc['data']['files'][0]['provider'] === 'claude', 'credential fields decoded');

    $cleanup();
    echo "OK: ManagementClient integration test passed (port {$port}).\n";
}
