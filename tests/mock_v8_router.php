<?php
// Mock CLIProxyAPI v8 Management API router for tests/management_client_test.php
declare(strict_types=1);

$path = parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH) ?: '/';
$path = preg_replace('#^/v8/management/?$#', '', $path) ?? $path;
$path = preg_replace('#^/v8/management/#', '', $path) ?? $path;
$path = ltrim($path, '/');

$auth = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
if ($auth === '' && function_exists('getallheaders')) {
    $h = getallheaders();
    $auth = $h['Authorization'] ?? $h['authorization'] ?? '';
}
header('Content-Type: application/json');
if ($auth !== 'Bearer testkey') {
    http_response_code(401);
    echo json_encode(['error' => 'missing management key']);
    exit;
}

$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
$raw = file_get_contents('php://input');

switch ($path) {
    case 'config/server/port':
        echo json_encode(['port' => 8317]);
        break;
    case 'config.yaml':
        if ($method === 'GET') {
            header('Content-Type: application/yaml; charset=utf-8');
            echo "config-version: 8\nserver:\n  port: 8317\n";
        } elseif ($method === 'PUT') {
            echo json_encode(['status' => 'ok', 'config-version' => 8, 'bytes' => strlen((string)$raw)]);
        } else {
            http_response_code(405);
            echo json_encode(['error' => 'method_not_allowed']);
        }
        break;
    case 'echo':
        echo json_encode([
            'method' => $method,
            'content_type' => $_SERVER['CONTENT_TYPE'] ?? '',
            'body' => $raw,
        ]);
        break;
    case 'error':
        http_response_code(400);
        echo json_encode(['error' => 'invalid_json', 'message' => 'bad body']);
        break;
    case 'credentials':
        echo json_encode(['files' => [['name' => 'a.json', 'provider' => 'claude']]]);
        break;
    case 'missing':
        http_response_code(404);
        echo json_encode(['error' => 'not_found']);
        break;
    default:
        http_response_code(404);
        echo json_encode(['error' => 'not_found', 'path' => $path]);
        break;
}
