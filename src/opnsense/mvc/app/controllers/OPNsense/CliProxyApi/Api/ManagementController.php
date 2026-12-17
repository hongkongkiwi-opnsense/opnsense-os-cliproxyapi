<?php

namespace OPNsense\CliProxyApi\Api;

use OPNsense\Base\ApiControllerBase;
use OPNsense\CliProxyApi\Capabilities;
use OPNsense\CliProxyApi\General;
use OPNsense\CliProxyApi\ManagementClient;
use OPNsense\CliProxyApi\OAuthProviders;
use OPNsense\CliProxyApi\ProviderCatalog;

class ManagementController extends ApiControllerBase
{
    private function client(): ManagementClient
    {
        return new ManagementClient();
    }

    private function notConfigured(): array
    {
        return [
            'ok' => false,
            'configured' => false,
            'http_status' => 0,
            'error' => 'Management API secret key is not configured. Set it in Settings → Management Secret Key.',
        ];
    }

    private function errorMessage(array $res): string
    {
        if (!empty($res['network_error'])) {
            return (string)($res['error'] ?: 'Connection failed');
        }
        $data = $res['data'] ?? null;
        if (is_array($data)) {
            $err = $data['error'] ?? '';
            $msg = $data['message'] ?? '';
            if (is_string($err) && $err !== '') {
                return $msg !== '' ? ($err . ': ' . (string)$msg) : $err;
            }
            if (is_string($msg) && $msg !== '') {
                return $msg;
            }
        }
        if (!empty($res['error'])) {
            return (string)$res['error'];
        }
        $raw = trim((string)($res['raw'] ?? ''));
        if ($raw !== '') {
            return strlen($raw) > 500 ? substr($raw, 0, 500) . '…' : $raw;
        }
        return 'HTTP ' . (int)($res['status'] ?? 0);
    }

    private function bridge(array $res): array
    {
        $ok = (bool)($res['ok'] ?? false);
        $out = [
            'ok' => $ok,
            'configured' => (bool)($res['configured'] ?? true),
            'http_status' => (int)($res['status'] ?? 0),
            'result' => $res['data'] ?? null,
        ];
        if ($res['data'] === null && isset($res['raw']) && $res['raw'] !== '') {
            $out['raw'] = $res['raw'];
        }
        if (!$ok) {
            $out['error'] = $this->errorMessage($res);
        }
        return $out;
    }

    private function fail(string $message, int $status = 400, array $extra = []): array
    {
        return array_merge([
            'ok' => false,
            'configured' => $this->client()->configured(),
            'http_status' => $status,
            'error' => $message,
        ], $extra);
    }

    private function postString(string $name, string $default = ''): string
    {
        $value = $this->request->getPost($name);
        if (is_string($value)) {
            return $value;
        }
        if (is_scalar($value)) {
            return (string)$value;
        }
        return $default;
    }

    private function queryString(string $name, string $default = ''): string
    {
        $value = $this->request->getQuery($name);
        if (is_string($value)) {
            return $value;
        }
        if (is_scalar($value)) {
            return (string)$value;
        }
        return $default;
    }

    private function validName(string $name): bool
    {
        return $name !== '' && strlen($name) <= 512 && $name !== '.' && $name !== '..'
            && basename($name) === $name && !preg_match('/[\x00-\x1f\\\\\/]/', $name);
    }

    private function validProvider(string $provider): bool
    {
        return preg_match('/^[a-z][a-z0-9-]*$/', $provider) === 1;
    }

    private function validConfigPath(string $path): bool
    {
        if ($path === '' || strlen($path) > 1024
            || preg_match('/^[A-Za-z0-9._@-]+(\/[A-Za-z0-9._@-]+)*$/', $path) !== 1) {
            return false;
        }
        foreach (explode('/', $path) as $segment) {
            if ($segment === '.' || $segment === '..') {
                return false;
            }
        }
        return true;
    }

    private function encodePath(string $path): string
    {
        return implode('/', array_map('rawurlencode', explode('/', $path)));
    }

    private function validJson(string $body): bool
    {
        if (trim($body) === '') {
            return false;
        }
        json_decode($body, true);
        return json_last_error() === JSON_ERROR_NONE;
    }

    private function githubLatestTag(string $repo): string
    {
        $url = 'https://api.github.com/repos/' . $repo . '/releases/latest';
        $raw = false;
        if (function_exists('curl_init')) {
            $ch = curl_init($url);
            curl_setopt_array($ch, [
                CURLOPT_RETURNTRANSFER => true,
                CURLOPT_CONNECTTIMEOUT => 4,
                CURLOPT_TIMEOUT => 10,
                CURLOPT_HTTPHEADER => ['Accept: application/vnd.github+json', 'User-Agent: os-cliproxyapi'],
            ]);
            $raw = curl_exec($ch);
        } else {
            $ctx = stream_context_create([
                'http' => ['timeout' => 10, 'header' => "Accept: application/vnd.github+json\r\nUser-Agent: os-cliproxyapi\r\n"],
            ]);
            $raw = @file_get_contents($url, false, $ctx);
        }
        if (!is_string($raw) || $raw === '') {
            return '';
        }
        $decoded = json_decode($raw, true);
        if (!is_array($decoded) || empty($decoded['tag_name'])) {
            return '';
        }
        return (string)$decoded['tag_name'];
    }

    public function statusAction()
    {
        $c = $this->client();
        if (!$c->configured()) {
            return [
                'ok' => true,
                'configured' => false,
                'connected' => false,
                'http_status' => 0,
                'base_url' => $c->baseUrl(),
                'error' => 'Management API secret key is not configured. Set it in Settings → Management Secret Key.',
            ];
        }
        $res = $c->request('GET', 'config/server/port');
        return [
            'ok' => true,
            'configured' => true,
            'connected' => (bool)$res['ok'],
            'http_status' => (int)$res['status'],
            'base_url' => $c->baseUrl(),
            'error' => $res['ok'] ? '' : $this->errorMessage($res),
        ];
    }

    public function summaryAction()
    {
        $c = $this->client();
        if (!$c->configured()) {
            return array_merge($this->notConfigured(), [
                'credentials' => ['total' => 0, 'ready' => 0, 'disabled' => 0, 'unavailable' => 0],
                'provider_groups' => 0,
            ]);
        }
        $creds = $c->request('GET', 'credentials');
        $ak = $c->request('GET', 'config/api-keys');
        $files = [];
        if (is_array($creds['data'] ?? null) && isset($creds['data']['files']) && is_array($creds['data']['files'])) {
            $files = $creds['data']['files'];
        }
        $counts = ['total' => count($files), 'ready' => 0, 'disabled' => 0, 'unavailable' => 0];
        foreach ($files as $f) {
            if (!empty($f['disabled'])) {
                $counts['disabled']++;
            }
            if (!empty($f['unavailable'])) {
                $counts['unavailable']++;
            }
            if (($f['status'] ?? '') === 'ready' && empty($f['disabled'])) {
                $counts['ready']++;
            }
        }
        $groups = 0;
        if (is_array($ak['data'] ?? null)) {
            foreach ($ak['data'] as $providerGroups) {
                if (is_array($providerGroups)) {
                    $groups += count($providerGroups);
                }
            }
        }
        $connected = (bool)($creds['ok'] || $ak['ok']);
        $errors = [];
        if (!$creds['ok'] && $creds['status'] !== 404) {
            $errors[] = 'credentials: ' . $this->errorMessage($creds);
        }
        if (!$ak['ok'] && $ak['status'] !== 404) {
            $errors[] = 'api-keys: ' . $this->errorMessage($ak);
        }
        return [
            'ok' => true,
            'configured' => true,
            'connected' => $connected,
            'http_status' => (int)($creds['status'] ?: $ak['status']),
            'credentials' => $counts,
            'provider_groups' => $groups,
            'error' => implode('; ', $errors),
        ];
    }

    public function latestVersionAction()
    {
        $g = new General();
        $variant = Capabilities::normalizeVariant((string)$g->variant);
        $repos = [
            'main' => 'router-for-me/CLIProxyAPI',
            'plus' => 'kaitranntt/CLIProxyAPIPlus',
            'rs' => 'vayungodara/cliproxy-rs',
        ];
        $repo = $repos[$variant] ?? $repos['main'];
        if ($variant !== 'rs') {
            $c = $this->client();
            if ($c->configured()) {
                $res = $c->request('GET', 'server/latest-version');
                if ($res['ok']) {
                    $out = $this->bridge($res);
                    if (is_array($out['result'] ?? null)) {
                        $out['result']['repository'] = $repo;
                        $out['result']['source'] = 'management-api';
                    }
                    return $out;
                }
            }
        }
        $tag = $this->githubLatestTag($repo);
        if ($tag === '') {
            return ['ok' => false, 'configured' => $this->client()->configured(), 'http_status' => 0, 'error' => 'Could not fetch latest release for ' . $repo . ' from GitHub'];
        }
        return [
            'ok' => true,
            'configured' => $this->client()->configured(),
            'http_status' => 200,
            'result' => ['latest-version' => $tag, 'repository' => $repo, 'source' => 'github'],
        ];
    }

    public function configYamlAction()
    {
        $res = $this->client()->request('GET', 'config.yaml?raw=true', null, 'application/json', 'application/yaml');
        $out = $this->bridge($res);
        if ($res['ok']) {
            $out['result'] = $res['raw'];
        }
        return $out;
    }

    public function configYamlSaveAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        $yaml = $this->postString('yaml');
        if (trim($yaml) === '') {
            return $this->fail('YAML body is required');
        }
        $res = $this->client()->request('PUT', 'config.yaml', $yaml, 'application/yaml', 'application/json');
        return $this->bridge($res);
    }

    public function configGetAction()
    {
        $path = $this->queryString('path');
        if ($path !== '' && !$this->validConfigPath($path)) {
            return $this->fail('Invalid config path');
        }
        $endpoint = $path === '' ? 'config' : 'config/' . $this->encodePath($path);
        return $this->bridge($this->client()->request('GET', $endpoint));
    }

    public function configSetAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        $path = $this->postString('path');
        $method = strtoupper($this->postString('method', 'PUT'));
        $body = $this->postString('body');
        if ($path === '' || !$this->validConfigPath($path)) {
            return $this->fail('A valid config path is required (e.g. routing/strategy or api-keys/codex)');
        }
        if (!in_array($method, ['PUT', 'PATCH', 'DELETE'], true)) {
            return $this->fail('Method must be PUT, PATCH or DELETE');
        }
        if ($method !== 'DELETE' && !$this->validJson($body)) {
            return $this->fail('Body must be valid JSON (v8 raw value; strings must be quoted, e.g. "direct")');
        }
        $endpoint = 'config/' . $this->encodePath($path);
        $res = $this->client()->request($method, $endpoint, $method === 'DELETE' ? null : $body, 'application/json');
        return $this->bridge($res);
    }

    public function providerTypesAction()
    {
        return ['ok' => true, 'result' => ProviderCatalog::types()];
    }

    public function providersAction()
    {
        $c = $this->client();
        if (!$c->configured()) {
            return array_merge($this->notConfigured(), ['result' => ['api_keys' => [], 'model_alias' => []]]);
        }
        $ak = $c->request('GET', 'config/api-keys');
        $ma = $c->request('GET', 'config/oauth/model-alias');
        $akOk = $ak['ok'] || $ak['status'] === 404;
        $maOk = $ma['ok'] || $ma['status'] === 404;
        $errors = [];
        if (!$akOk) {
            $errors[] = 'api-keys: ' . $this->errorMessage($ak);
        }
        if (!$maOk) {
            $errors[] = 'model-alias: ' . $this->errorMessage($ma);
        }
        return [
            'ok' => $akOk && $maOk,
            'configured' => true,
            'http_status' => (int)($ak['status'] ?: $ma['status']),
            'result' => [
                'api_keys' => is_array($ak['data'] ?? null) ? $ak['data'] : [],
                'model_alias' => is_array($ma['data'] ?? null) ? $ma['data'] : [],
            ],
            'error' => implode('; ', $errors),
        ];
    }

    public function providerSaveAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        $provider = $this->postString('provider');
        $groupsJson = $this->postString('groups_json');
        if (!$this->validProvider($provider)) {
            return $this->fail('Invalid provider id');
        }
        $decoded = json_decode($groupsJson, true);
        if (json_last_error() !== JSON_ERROR_NONE || !is_array($decoded) || !array_is_list($decoded)) {
            return $this->fail('Provider groups must be a JSON array');
        }
        $res = $this->client()->request('PUT', 'config/api-keys/' . rawurlencode($provider), json_encode($decoded, JSON_UNESCAPED_SLASHES), 'application/json');
        return $this->bridge($res);
    }

    public function providerDeleteAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        $provider = $this->postString('provider');
        if (!$this->validProvider($provider)) {
            return $this->fail('Invalid provider id');
        }
        return $this->bridge($this->client()->request('DELETE', 'config/api-keys/' . rawurlencode($provider)));
    }

    public function modelAliasesSaveAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        $json = $this->postString('aliases_json');
        $decoded = json_decode($json);
        if (json_last_error() !== JSON_ERROR_NONE || !is_object($decoded)) {
            return $this->fail('Model aliases must be a JSON object');
        }
        $res = $this->client()->request('PUT', 'config/oauth/model-alias', json_encode($decoded, JSON_UNESCAPED_SLASHES), 'application/json');
        return $this->bridge($res);
    }

    public function credentialsAction()
    {
        return $this->bridge($this->client()->request('GET', 'credentials'));
    }

    public function credentialStatusAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        $name = $this->postString('name');
        if (!$this->validName($name)) {
            return $this->fail('Invalid credential name');
        }
        $disabled = in_array(strtolower($this->postString('disabled')), ['1', 'true', 'yes', 'on'], true);
        $body = json_encode(['name' => $name, 'disabled' => $disabled]);
        return $this->bridge($this->client()->request('PATCH', 'credentials/status', $body, 'application/json'));
    }

    public function credentialRefreshAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        $name = $this->postString('name');
        if ($name !== '' && !$this->validName($name)) {
            return $this->fail('Invalid credential name');
        }
        $body = $name !== '' ? ['name' => $name] : ['all' => true];
        return $this->bridge($this->client()->request('POST', 'credentials/refresh', json_encode($body), 'application/json', 'application/json', 120));
    }

    public function credentialDeleteAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        $name = $this->postString('name');
        if (!$this->validName($name)) {
            return $this->fail('Invalid credential name');
        }
        return $this->bridge($this->client()->request('DELETE', 'credentials?name=' . rawurlencode($name)));
    }

    public function credentialDeleteAllAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        return $this->bridge($this->client()->request('DELETE', 'credentials?all=true'));
    }

    public function credentialUploadAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        $name = $this->postString('name');
        $content = $this->postString('content');
        if (!$this->validName($name) || !str_ends_with($name, '.json')) {
            return $this->fail('Credential filename must be a single .json name');
        }
        if (!$this->validJson($content)) {
            return $this->fail('Credential content must be valid JSON');
        }
        return $this->bridge($this->client()->request('POST', 'credentials?name=' . rawurlencode($name), $content, 'application/json'));
    }

    public function credentialDownloadAction()
    {
        $name = $this->queryString('name');
        if (!$this->validName($name)) {
            return $this->fail('Invalid credential name');
        }
        $res = $this->client()->request('GET', 'credentials/download?name=' . rawurlencode($name), null, 'application/json', 'application/json');
        $out = $this->bridge($res);
        if ($res['ok']) {
            $out['result'] = $res['raw'];
        }
        return $out;
    }

    public function credentialFieldsAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        $name = $this->postString('name');
        $fieldsJson = $this->postString('fields_json');
        if (!$this->validName($name)) {
            return $this->fail('Invalid credential name');
        }
        $fields = json_decode($fieldsJson, true);
        if (json_last_error() !== JSON_ERROR_NONE || !is_array($fields)) {
            return $this->fail('Fields must be a JSON object');
        }
        $body = array_merge(['name' => $name], $fields);
        return $this->bridge($this->client()->request('PATCH', 'credentials/fields', json_encode($body, JSON_UNESCAPED_SLASHES), 'application/json'));
    }

    public function credentialModelsAction()
    {
        $name = $this->queryString('name');
        if (!$this->validName($name)) {
            return $this->fail('Invalid credential name');
        }
        return $this->bridge($this->client()->request('GET', 'credentials/models?name=' . rawurlencode($name)));
    }

    public function credentialVerifyAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        $name = $this->postString('name');
        $model = $this->postString('model');
        if (!$this->validName($name)) {
            return $this->fail('Invalid credential name');
        }
        $body = ['name' => $name];
        if ($model !== '') {
            $body['model'] = $model;
        }
        return $this->bridge($this->client()->request('POST', 'credentials/verify', json_encode($body), 'application/json', 'application/json', 120));
    }

    public function resetCooldownAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        $authIndex = $this->postString('auth_index');
        if ($authIndex === '' || !preg_match('/^[A-Za-z0-9._-]+$/', $authIndex)) {
            return $this->fail('Invalid auth_index');
        }
        return $this->bridge($this->client()->request('POST', 'routing/cooldown/reset', json_encode(['auth_index' => $authIndex]), 'application/json'));
    }

    public function siwcBindAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        $name = $this->postString('name');
        if (!$this->validName($name)) {
            return $this->fail('Invalid credential name');
        }
        return $this->bridge($this->client()->request('POST', 'oauth/siwc/bind', json_encode(['name' => $name]), 'application/json'));
    }

    public function siwcStatusAction()
    {
        $name = $this->queryString('name');
        $authIndex = $this->queryString('auth_index');
        if ($name === '' && $authIndex === '') {
            return $this->fail('name or auth_index is required');
        }
        $query = $name !== '' ? 'name=' . rawurlencode($name) : 'auth_index=' . rawurlencode($authIndex);
        return $this->bridge($this->client()->request('GET', 'oauth/siwc/status?' . $query));
    }

    public function oauthStartAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        $provider = $this->postString('provider');
        $g = new General();
        $variant = Capabilities::normalizeVariant((string)$g->variant);
        if ($provider === '' || !preg_match('/^[a-z0-9._-]+$/', $provider)) {
            return $this->fail('Invalid provider');
        }
        if (!OAuthProviders::isAllowed($variant, $provider)) {
            return $this->fail('Provider not available for the selected variant');
        }
        $params = ['provider' => $provider, 'is_webui' => 'true'];
        foreach (['name', 'auth_index', 'verify', 'verify_model'] as $opt) {
            $val = $this->postString($opt);
            if ($val !== '') {
                $params[$opt] = $val;
            }
        }
        $res = $this->client()->request('GET', 'oauth/auth-url?' . http_build_query($params));
        return $this->bridge($res);
    }

    public function oauthStatusAction()
    {
        $state = $this->queryString('state');
        if ($state === '') {
            return $this->fail('state is required');
        }
        return $this->bridge($this->client()->request('GET', 'oauth/status?state=' . rawurlencode($state)));
    }

    public function oauthCancelAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        $state = $this->postString('state');
        if ($state === '') {
            return $this->fail('state is required');
        }
        return $this->bridge($this->client()->request('DELETE', 'oauth/session?state=' . rawurlencode($state)));
    }

    public function oauthCallbackAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        $body = [];
        foreach (['redirect_url', 'provider', 'state', 'code', 'client_id', 'error', 'error_description'] as $field) {
            $val = $this->postString($field);
            if ($val !== '') {
                $body[$field] = $val;
            }
        }
        if (empty($body['redirect_url']) && empty($body['code']) && empty($body['error'])) {
            return $this->fail('Provide a callback URL, code, or error');
        }
        return $this->bridge($this->client()->request('POST', 'oauth/callback', json_encode($body, JSON_UNESCAPED_SLASHES), 'application/json'));
    }

    public function oauthImportVertexAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        $content = $this->postString('content');
        $location = $this->postString('location');
        $filename = $this->postString('filename', 'service-account.json');
        if (!$this->validJson($content)) {
            return $this->fail('Service account content must be valid JSON');
        }
        if (!class_exists('\\CURLFile')) {
            return $this->fail('PHP curl extension is required for multipart Vertex import');
        }
        $tmp = tempnam(sys_get_temp_dir(), 'cpa-vertex-');
        if ($tmp === false) {
            return $this->fail('Could not create temp file');
        }
        file_put_contents($tmp, $content);
        $safeName = $this->validName($filename) ? $filename : 'service-account.json';
        $fields = [
            'file' => new \CURLFile($tmp, 'application/json', $safeName),
            'location' => $location !== '' ? $location : 'us-central1',
        ];
        $res = $this->client()->request('POST', 'oauth/import?provider=vertex', $fields, 'multipart/form-data', 'application/json', 60);
        @unlink($tmp);
        return $this->bridge($res);
    }

    public function appLogsAction()
    {
        $params = [];
        $limit = $this->request->getQuery('limit', 'int', 200);
        if ($limit > 0) {
            $params['limit'] = min($limit, 2000);
        }
        foreach (['after', 'cursor'] as $key) {
            $val = $this->queryString($key);
            if ($val !== '') {
                $params[$key] = $val;
            }
        }
        $query = $params ? ('?' . http_build_query($params)) : '';
        return $this->bridge($this->client()->request('GET', 'observability/logs' . $query));
    }

    public function appLogsClearAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        return $this->bridge($this->client()->request('DELETE', 'observability/logs'));
    }

    public function errorLogsAction()
    {
        return $this->bridge($this->client()->request('GET', 'observability/logs/errors'));
    }

    public function errorLogDownloadAction()
    {
        $name = $this->queryString('name');
        if (preg_match('/^error-[A-Za-z0-9._-]+\.log$/', $name) !== 1) {
            return $this->fail('Invalid error log filename');
        }
        $res = $this->client()->request('GET', 'observability/logs/errors/' . rawurlencode($name), null, 'application/json', 'text/plain');
        $out = $this->bridge($res);
        if ($res['ok']) {
            $out['result'] = $res['raw'];
        }
        return $out;
    }

    public function requestLogAction()
    {
        $id = $this->queryString('id');
        if ($id === '' || !preg_match('/^[A-Za-z0-9._-]+$/', $id)) {
            return $this->fail('Invalid request id');
        }
        $res = $this->client()->request('GET', 'observability/logs/requests/' . rawurlencode($id), null, 'application/json', 'text/plain');
        $out = $this->bridge($res);
        if ($res['ok']) {
            $out['result'] = $res['raw'];
        }
        return $out;
    }

    public function usageApiKeysAction()
    {
        return $this->bridge($this->client()->request('GET', 'observability/usage/api-keys'));
    }

    public function modelDefinitionsAction()
    {
        $channel = $this->queryString('channel');
        if ($channel === '' || !preg_match('/^[A-Za-z0-9._-]+$/', $channel)) {
            return $this->fail('Invalid channel');
        }
        return $this->bridge($this->client()->request('GET', 'routing/model-definitions/' . rawurlencode($channel)));
    }

    public function pluginsAction()
    {
        return $this->bridge($this->client()->request('GET', 'plugins'));
    }

    public function pluginStoreAction()
    {
        $refresh = $this->queryString('refresh');
        $query = $refresh === '1' || strtolower($refresh) === 'true' ? '?refresh=true' : '';
        return $this->bridge($this->client()->request('GET', 'plugins/store' . $query, null, 'application/json', 'application/json', 60));
    }

    public function pluginInstallAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        $id = $this->postString('id');
        $source = $this->postString('source');
        $version = $this->postString('version');
        if ($id === '' || !preg_match('/^[A-Za-z0-9._-]+$/', $id)) {
            return $this->fail('Invalid plugin id');
        }
        $query = $source !== '' ? ('?source=' . rawurlencode($source)) : '';
        $body = $version !== '' ? json_encode(['version' => $version]) : '{}';
        return $this->bridge($this->client()->request('POST', 'plugins/store/' . rawurlencode($id) . '/install' . $query, $body, 'application/json', 'application/json', 180));
    }

    public function pluginDeleteAction()
    {
        if (!$this->request->isPost()) {
            return $this->fail('POST required');
        }
        $id = $this->postString('id');
        if ($id === '' || !preg_match('/^[A-Za-z0-9._-]+$/', $id)) {
            return $this->fail('Invalid plugin id');
        }
        return $this->bridge($this->client()->request('DELETE', 'plugins/' . rawurlencode($id)));
    }
}
