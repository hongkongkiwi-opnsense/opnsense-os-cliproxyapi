<?php

namespace OPNsense\CliProxyApi\Api;

use OPNsense\Base\ApiMutableModelControllerBase;
use OPNsense\Core\Backend;
use OPNsense\CliProxyApi\Capabilities;
use OPNsense\CliProxyApi\ClientKey;
use OPNsense\CliProxyApi\General;
use OPNsense\CliProxyApi\OAuthProviders;

class ServiceController extends ApiMutableModelControllerBase
{
    protected static $internalModelName = 'general';
    protected static $internalModelClass = 'OPNsense\CliProxyApi\General';

    private function localHost(): string
    {
        $g = new General();
        $host = trim((string)$g->bind_host);
        if ($host === '' || $host === '0.0.0.0' || $host === '::' || $host === '*' || $host === '[::]') {
            $host = '127.0.0.1';
        }
        $parts = explode(',', $host);
        $host = trim($parts[0]);
        if (str_contains($host, ':') && $host[0] !== '[') {
            $host = '[' . $host . ']';
        }
        return $host;
    }

    public function statsAction()
    {
        $backend = new Backend();
        $raw = trim((string)$backend->configdRun('cliproxyapi stats'));
        $stats = json_decode($raw, true);
        if (!is_array($stats)) {
            $stats = ['running' => false, 'pid' => ''];
        }

        $g = new General();
        $keys = new ClientKey();
        $enabledKeys = 0;
        foreach ($keys->keys->key->iterateItems() as $item) {
            if ((string)$item->enabled === '1') {
                $enabledKeys++;
            }
        }

        $variant = Capabilities::normalizeVariant((string)$g->variant);
        $scheme = (string)$g->tls_enable === '1' ? 'https' : 'http';
        $host = trim((string)$g->bind_host);
        $port = (int)$g->port;

        return [
            'ok' => true,
            'enabled' => (string)$g->enabled === '1',
            'running' => !empty($stats['running']),
            'pid' => isset($stats['pid']) ? (string)$stats['pid'] : '',
            'variant' => $variant,
            'variant_label' => Capabilities::label($variant),
            'binary' => isset($stats['binary']) && $stats['binary'] !== ''
                ? (string)$stats['binary']
                : Capabilities::binaryPath($variant),
            'versions' => is_array($stats['versions'] ?? null) ? $stats['versions'] : [],
            'capabilities' => Capabilities::forVariant($variant),
            'port' => $port,
            'bind_host' => $host,
            'endpoint' => $scheme . '://' . $this->localHost() . ':' . $port,
            'config_mode' => (string)$g->config_mode,
            'config_path' => isset($stats['config_path']) ? (string)$stats['config_path'] : '',
            'auth_dir' => isset($stats['auth_dir']) ? (string)$stats['auth_dir'] : (string)$g->oauth_auth_dir,
            'auth_files' => isset($stats['auth_files']) ? (int)$stats['auth_files'] : 0,
            'client_keys' => $enabledKeys,
            'tls' => (string)$g->tls_enable === '1',
            'management_configured' => trim((string)$g->management_secret_key) !== '',
            'management_allow_remote' => (string)$g->management_allow_remote === '1',
            'panel_path' => '/management.html',
            'panel_available' => (string)$g->management_disable_control_panel !== '1',
        ];
    }

    public function reconfigureAction()
    {
        if (!$this->request->isPost()) {
            return ['ok' => false, 'error' => 'POST required'];
        }
        $backend = new Backend();
        $raw = trim((string)$backend->configdRun('cliproxyapi reconfigure'));
        return ['ok' => true, 'output' => $raw];
    }

    public function startAction()
    {
        if (!$this->request->isPost()) {
            return ['ok' => false, 'error' => 'POST required'];
        }
        $backend = new Backend();
        $raw = trim((string)$backend->configdRun('cliproxyapi start'));
        return ['ok' => true, 'output' => $raw];
    }

    public function stopAction()
    {
        if (!$this->request->isPost()) {
            return ['ok' => false, 'error' => 'POST required'];
        }
        $backend = new Backend();
        $raw = trim((string)$backend->configdRun('cliproxyapi stop'));
        return ['ok' => true, 'output' => $raw];
    }

    public function restartAction()
    {
        if (!$this->request->isPost()) {
            return ['ok' => false, 'error' => 'POST required'];
        }
        $backend = new Backend();
        $raw = trim((string)$backend->configdRun('cliproxyapi restart'));
        return ['ok' => true, 'output' => $raw];
    }

    public function logsAction()
    {
        $target = trim((string)$this->request->getQuery('target', 'string', 'service'));
        if (!in_array($target, ['service', 'oauth', 'file'], true)) {
            $target = 'service';
        }
        $lines = (int)$this->request->getQuery('lines', 'int', 120);
        if ($lines < 1) {
            $lines = 120;
        } elseif ($lines > 500) {
            $lines = 500;
        }
        $backend = new Backend();
        $raw = (string)$backend->configdpRun('cliproxyapi logs', [$target, (string)$lines]);
        return ['ok' => true, 'target' => $target, 'lines' => $lines, 'logs' => $raw];
    }

    public function authFilesAction()
    {
        $backend = new Backend();
        $raw = trim((string)$backend->configdRun('cliproxyapi authfiles'));
        $decoded = json_decode($raw, true);
        return is_array($decoded) ? $decoded : ['ok' => false, 'error' => $raw !== '' ? $raw : 'No output from auth file listing'];
    }

    public function deleteAuthFileAction()
    {
        if (!$this->request->isPost()) {
            return ['ok' => false, 'error' => 'POST required'];
        }
        $filename = trim((string)$this->request->getPost('filename', 'string', ''));
        if (!preg_match('/^[A-Za-z0-9._-]+\.json$/', $filename)) {
            return ['ok' => false, 'error' => 'Invalid auth filename'];
        }
        $backend = new Backend();
        $raw = trim((string)$backend->configdpRun('cliproxyapi deleteauthfile', [$filename]));
        $decoded = json_decode($raw, true);
        return is_array($decoded) ? $decoded : ['ok' => false, 'error' => $raw !== '' ? $raw : 'No output from auth file delete'];
    }

    public function oauthLoginAction()
    {
        if (!$this->request->isPost()) {
            return ['ok' => false, 'error' => 'POST required'];
        }
        $provider = trim((string)$this->request->getPost('provider', 'string', ''));
        $g = new General();
        $variant = (string)$g->variant === 'plus' ? 'plus' : 'main';
        if (!$this->validProvider($variant, $provider)) {
            return ['ok' => false, 'error' => 'Provider not available for the selected variant'];
        }
        $backend = new Backend();
        $raw = (string)$backend->configdpRun('cliproxyapi oauthlogin', [$provider]);
        return ['ok' => true, 'provider' => $provider, 'output' => $raw];
    }

    private function validProvider(string $variant, string $provider): bool
    {
        return OAuthProviders::isAllowed($variant, $provider);
    }

    public function healthAction()
    {
        $g = new General();
        $scheme = (string)$g->tls_enable === '1' ? 'https' : 'http';
        $url = $scheme . '://' . $this->localHost() . ':' . (int)$g->port . '/v1/models';

        $apiKey = '';
        $keys = new ClientKey();
        foreach ($keys->keys->key->iterateItems() as $item) {
            if ((string)$item->enabled === '1' && trim((string)$item->key) !== '') {
                $apiKey = trim((string)$item->key);
                break;
            }
        }
        $headers = ['Accept: application/json'];
        if ($apiKey !== '') {
            $headers[] = 'Authorization: Bearer ' . $apiKey;
        }

        $code = 0;
        $body = '';
        $err = '';
        if (function_exists('curl_init')) {
            $ch = curl_init($url);
            curl_setopt_array($ch, [
                CURLOPT_RETURNTRANSFER => true,
                CURLOPT_CONNECTTIMEOUT => 3,
                CURLOPT_TIMEOUT => 5,
                CURLOPT_HTTPHEADER => $headers,
                CURLOPT_SSL_VERIFYPEER => false,
                CURLOPT_SSL_VERIFYHOST => 0,
            ]);
            $result = curl_exec($ch);
            $code = (int)curl_getinfo($ch, CURLINFO_HTTP_CODE);
            if ($result === false) {
                $err = curl_error($ch);
            } else {
                $body = (string)$result;
            }
            curl_close($ch);
        } else {
            $ctx = stream_context_create([
                'http' => ['method' => 'GET', 'header' => implode("\r\n", $headers), 'timeout' => 5, 'ignore_errors' => true],
                'ssl' => ['verify_peer' => false, 'verify_peer_name' => false],
            ]);
            $result = @file_get_contents($url, false, $ctx);
            if ($result === false) {
                $err = 'request failed';
            } else {
                $body = $result;
                $code = 200;
            }
        }

        $models = [];
        $decoded = json_decode($body, true);
        if (is_array($decoded) && isset($decoded['data']) && is_array($decoded['data'])) {
            foreach ($decoded['data'] as $m) {
                if (is_array($m) && isset($m['id'])) {
                    $models[] = (string)$m['id'];
                }
            }
        }
        $ok = $err === '' && $code >= 200 && $code < 300;
        return [
            'ok' => $ok,
            'http_status' => $code,
            'url' => $url,
            'api_key_used' => $apiKey !== '',
            'model_count' => count($models),
            'models' => array_slice($models, 0, 60),
            'error' => $err,
        ];
    }
}
