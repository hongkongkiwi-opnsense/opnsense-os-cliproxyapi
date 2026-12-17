<?php
// Delete one OAuth auth JSON file from the configured auth directory.
declare(strict_types=1);

$rcPath = '/etc/rc.conf.d/cliproxyapi';
$rc = @file_get_contents($rcPath);
if ($rc === false) {
    $rc = '';
}

function rcVar(string $rc, string $name, string $default): string
{
    if (preg_match('/^' . preg_quote($name, '/') . '=(.*)$/m', $rc, $m)) {
        $v = trim($m[1]);
        if (strlen($v) >= 2 && $v[0] === '"' && substr($v, -1) === '"') {
            $v = substr($v, 1, -1);
        }
        return $v;
    }
    return $default;
}

$authDir = rcVar($rc, 'cliproxyapi_auth_dir', '/var/db/cliproxyapi/auths');
$name = isset($argv[1]) ? basename((string)$argv[1]) : '';

if ($name === '' || !preg_match('/^[A-Za-z0-9._-]+\.json$/', $name)) {
    echo json_encode(['ok' => false, 'error' => 'Invalid auth filename'], JSON_UNESCAPED_SLASHES), "\n";
    exit(0);
}

$realDir = realpath($authDir);
$path = $authDir . '/' . $name;
if ($realDir === false || !is_file($path)) {
    echo json_encode(['ok' => false, 'error' => 'Auth file not found'], JSON_UNESCAPED_SLASHES), "\n";
    exit(0);
}
$realPath = realpath($path);
if ($realPath === false || dirname($realPath) !== $realDir) {
    echo json_encode(['ok' => false, 'error' => 'Auth file is outside the auth directory'], JSON_UNESCAPED_SLASHES), "\n";
    exit(0);
}

if (@unlink($realPath)) {
    echo json_encode(['ok' => true, 'deleted' => $name], JSON_UNESCAPED_SLASHES), "\n";
} else {
    echo json_encode(['ok' => false, 'error' => 'Failed to delete auth file'], JSON_UNESCAPED_SLASHES), "\n";
}
