<?php

namespace OPNsense\CliProxyApi;

class Capabilities
{
    public static function normalizeVariant(string $variant): string
    {
        return in_array($variant, ['main', 'plus', 'rs'], true) ? $variant : 'main';
    }

    public static function label(string $variant): string
    {
        switch (self::normalizeVariant($variant)) {
            case 'plus':
                return 'CLIProxyAPIPlus';
            case 'rs':
                return 'cliproxy-rs';
            default:
                return 'CLIProxyAPI';
        }
    }

    public static function binaryPath(string $variant): string
    {
        switch (self::normalizeVariant($variant)) {
            case 'plus':
                return '/usr/local/bin/cliproxyapi-plus';
            case 'rs':
                return '/usr/local/bin/cliproxy-rs';
            default:
                return '/usr/local/bin/cliproxyapi';
        }
    }

    public static function forVariant(string $variant): array
    {
        $v = self::normalizeVariant($variant);
        $providers = OAuthProviders::forVariant($v);
        $isRs = $v === 'rs';

        $features = [
            'provider_groups' => true,
            'credentials' => true,
            'oauth_callback_paste' => true,
            'vertex_import' => true,
            'model_aliases' => true,
            'config_console' => true,
            'logs_api' => true,
            'usage_api' => true,
            'siwc_bind' => true,
            'credential_verify' => !$isRs,
            'plugins' => $isRs ? 'partial' : 'full',
            'plugin_store' => $isRs ? 'partial' : 'full',
            'latest_version_api' => !$isRs,
            'builtin_dashboard' => $isRs ? 'embedded' : 'downloadable',
            'pprof' => !$isRs,
            'media_relay' => !$isRs,
            'newer_v8_settings' => !$isRs,
        ];

        $limitations = [];
        $ignored = [];
        if ($isRs) {
            $limitations = [
                'cliproxy-rs targets CLIProxyAPI v8.0.35. Newer Go v8 settings are accepted and preserved, but many are ignored.',
                'No pprof debug endpoint; WebRTC live media relay is not included in the standard release build.',
                'Plugins and Home support are partial; plugin store support is partial.',
                'server/latest-version is not served by cliproxy-rs; this UI checks GitHub releases for the variant instead.',
                'POST /credentials/verify is a newer route not implemented by cliproxy-rs; the Verify button is hidden for this variant.',
                'No GitHub Copilot OAuth, Google AI Ultra, or CLIProxyAPIPlus-only providers.',
                'Built-in dashboard is served at /management.html; panel download settings are ignored.',
            ];
            $ignored = [
                'pprof.enable', 'pprof.addr', 'server.shutdown-timeout', 'server.kv-store',
                'server.response-compression', 'server.commercial-mode',
                'management.panel-github-repository', 'management.disable-auto-update-panel',
                'server.github-token', 'upstream.codex.live-media-relay',
            ];
        } elseif ($v === 'plus') {
            $limitations = [
                'CLIProxyAPIPlus is a community fork of CLIProxyAPI; extra OAuth providers and behavior may be ahead of upstream Go documentation.',
            ];
        }

        return [
            'variant' => $v,
            'variant_label' => self::label($v),
            'parity_target' => $isRs ? 'CLIProxyAPI v8.0.35' : 'CLIProxyAPI v8.1.x',
            'management_api' => true,
            'management_oauth' => true,
            'provider_groups' => ['openai-compatibility', 'claude', 'codex', 'gemini', 'interactions', 'vertex', 'xai', 'meta'],
            'oauth_providers' => $providers,
            'routing_strategies' => $isRs
                ? ['round-robin', 'weighted-round-robin', 'fill-first', 'soonest-reset']
                : ['round-robin', 'weighted-round-robin', 'fill-first'],
            'features' => $features,
            'limitations' => $limitations,
            'ignored_settings' => $ignored,
        ];
    }
}
