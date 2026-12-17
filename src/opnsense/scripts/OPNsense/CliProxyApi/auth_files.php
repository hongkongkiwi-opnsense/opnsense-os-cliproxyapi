<?php
// List CLIProxyAPI OAuth auth files (metadata only; never tokens).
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
$files = [];

if (is_dir($authDir)) {
    foreach (scandir($authDir) ?: [] as $name) {
        if ($name === '.' || $name === '..' || !str_ends_with($name, '.json')) {
            continue;
        }
        $path = $authDir . '/' . $name;
        if (!is_file($path)) {
            continue;
        }
        $raw = @file_get_contents($path);
        $meta = is_string($raw) ? json_decode($raw, true) : null;
        if (!is_array($meta)) {
            $meta = [];
        }
        $email = '';
        foreach (['email', 'account', 'username', 'user'] as $k) {
            if (isset($meta[$k]) && is_string($meta[$k]) && $meta[$k] !== '') {
                $email = $meta[$k];
                break;
            }
        }
        $files[] = [
            'filename' => $name,
            'type' => isset($meta['type']) && is_string($meta['type']) ? $meta['type'] : '',
            'email' => $email,
            'size' => (int)@filesize($path),
            'modified' => (int)@filemtime($path),
            'disabled' => !empty($meta['disabled']) ? 1 : 0,
        ];
    }
}

usort($files, static function (array $a, array $b): int {
    return $b['modified'] <=> $a['modified'];
});

echo json_encode(['ok' => true, 'auth_dir' => $authDir, 'files' => $files], JSON_UNESCAPED_SLASHES), "\n";
