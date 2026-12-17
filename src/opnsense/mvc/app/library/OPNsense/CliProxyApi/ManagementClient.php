<?php

namespace OPNsense\CliProxyApi;

class ManagementClient
{
    private string $baseUrl;
    private string $key;
    private bool $configured;

    public function __construct(?General $model = null)
    {
        $model = $model ?: new General();
        $this->key = trim((string)$model->management_secret_key);
        $this->configured = $this->key !== '';

        $host = trim((string)$model->bind_host);
        if ($host === '' || $host === '0.0.0.0' || $host === '::' || $host === '*' || $host === '[::]') {
            $host = '127.0.0.1';
        }
        $parts = explode(',', $host);
        $host = trim($parts[0]);
        if (str_contains($host, ':') && $host[0] !== '[') {
            $host = '[' . $host . ']';
        }
        $scheme = (string)$model->tls_enable === '1' ? 'https' : 'http';
        $port = (int)$model->port;
        $this->baseUrl = $scheme . '://' . $host . ':' . $port . '/v8/management';
    }

    public function configured(): bool
    {
        return $this->configured;
    }

    public function baseUrl(): string
    {
        return $this->baseUrl;
    }

    public function request(
        string $method,
        string $path,
        $body = null,
        string $contentType = 'application/json',
        string $accept = 'application/json',
        ?int $timeout = null
    ): array {
        if (!$this->configured) {
            return [
                'ok' => false,
                'configured' => false,
                'status' => 0,
                'data' => null,
                'raw' => '',
                'error' => 'Management API secret key is not configured (Settings → Management Secret Key).',
                'network_error' => false,
                'content_type' => '',
            ];
        }

        $method = strtoupper($method);
        $url = $this->baseUrl . '/' . ltrim($path, '/');
        $isMultipart = $contentType === 'multipart/form-data';
        $payload = null;
        if ($body !== null) {
            if ($isMultipart) {
                $payload = $body;
            } elseif (is_string($body)) {
                $payload = $body;
            } else {
                $payload = json_encode($body, JSON_UNESCAPED_SLASHES);
            }
        }

        $headers = ['Authorization: Bearer ' . $this->key, 'Accept: ' . $accept];
        if ($payload !== null && !$isMultipart) {
            $headers[] = 'Content-Type: ' . $contentType;
        }

        $timeout = $timeout ?: 15;
        if (function_exists('curl_init')) {
            $ch = curl_init($url);
            $opts = [
                CURLOPT_CUSTOMREQUEST => $method,
                CURLOPT_RETURNTRANSFER => true,
                CURLOPT_CONNECTTIMEOUT => 3,
                CURLOPT_TIMEOUT => $timeout,
                CURLOPT_HTTPHEADER => $headers,
                CURLOPT_SSL_VERIFYPEER => false,
                CURLOPT_SSL_VERIFYHOST => 0,
                CURLOPT_FOLLOWLOCATION => false,
            ];
            if ($payload !== null) {
                $opts[CURLOPT_POSTFIELDS] = $payload;
            }
            curl_setopt_array($ch, $opts);
            $raw = curl_exec($ch);
            $status = (int)curl_getinfo($ch, CURLINFO_HTTP_CODE);
            $ctype = (string)curl_getinfo($ch, CURLINFO_CONTENT_TYPE);
            $networkError = $raw === false;
            $error = $networkError ? (curl_error($ch) ?: 'Connection failed') : '';
            if ($networkError) {
                $raw = '';
            }
            curl_close($ch);
        } else {
            $hdr = implode("\r\n", $headers);
            $http = ['method' => $method, 'header' => $hdr, 'timeout' => $timeout, 'ignore_errors' => true];
            if ($payload !== null) {
                $http['content'] = $payload;
            }
            $ctx = stream_context_create([
                'http' => $http,
                'ssl' => ['verify_peer' => false, 'verify_peer_name' => false],
            ]);
            $raw = @file_get_contents($url, false, $ctx);
            $networkError = $raw === false;
            $error = $networkError ? 'Connection failed' : '';
            if ($networkError) {
                $raw = '';
            }
            $status = 0;
            $ctype = '';
            foreach (($http_response_header ?? []) as $line) {
                if (preg_match('#^HTTP/\S+\s+(\d{3})#', $line, $m)) {
                    $status = (int)$m[1];
                } elseif (stripos($line, 'Content-Type:') === 0) {
                    $ctype = trim(substr($line, strlen('Content-Type:')));
                }
            }
            if ($status === 0 && !$networkError) {
                $status = 200;
            }
        }

        $data = null;
        if ($raw !== '' && (stripos($ctype, 'json') !== false || preg_match('/^\s*[\[{"0-9tfn-]/', $raw))) {
            $decoded = json_decode($raw, true);
            if (json_last_error() === JSON_ERROR_NONE) {
                $data = $decoded;
            }
        }

        return [
            'ok' => !$networkError && $status >= 200 && $status < 300,
            'configured' => true,
            'status' => $status,
            'data' => $data,
            'raw' => $raw,
            'error' => $error,
            'network_error' => $networkError,
            'content_type' => $ctype,
        ];
    }
}
