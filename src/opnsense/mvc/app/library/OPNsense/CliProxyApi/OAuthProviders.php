<?php

namespace OPNsense\CliProxyApi;

class OAuthProviders
{
    public static function common(): array
    {
        return [
            ['id' => 'claude', 'label' => 'Claude Code (OAuth)'],
            ['id' => 'codex', 'label' => 'OpenAI Codex (OAuth)'],
            ['id' => 'codex-device', 'label' => 'OpenAI Codex (Device Code)'],
            ['id' => 'antigravity', 'label' => 'Google Antigravity (OAuth)'],
            ['id' => 'kimi', 'label' => 'Kimi (.com) (OAuth)'],
            ['id' => 'kimi-ai', 'label' => 'Kimi.ai (OAuth)'],
            ['id' => 'xai', 'label' => 'xAI Grok (OAuth)'],
            ['id' => 'copilot', 'label' => 'GitHub Copilot (Device OAuth)'],
            ['id' => 'devin', 'label' => 'Devin (OAuth)'],
            ['id' => 'meta', 'label' => 'Meta Muse (OAuth)'],
            ['id' => 'google-ultra', 'label' => 'Google AI Ultra (OAuth)'],
        ];
    }

    public static function plusOnly(): array
    {
        return [
            ['id' => 'google', 'label' => 'Google Account Login'],
            ['id' => 'kilo', 'label' => 'Kilo AI (Device Flow)'],
            ['id' => 'iflow', 'label' => 'iFlow (OAuth)'],
            ['id' => 'iflow-cookie', 'label' => 'iFlow (Cookie)'],
            ['id' => 'gitlab', 'label' => 'GitLab Duo (OAuth)'],
            ['id' => 'gitlab-token', 'label' => 'GitLab Duo (Personal Access Token)'],
            ['id' => 'cursor', 'label' => 'Cursor (OAuth)'],
            ['id' => 'kiro', 'label' => 'Kiro (Google OAuth)'],
            ['id' => 'kiro-google', 'label' => 'Kiro (Google OAuth alias)'],
            ['id' => 'kiro-aws', 'label' => 'Kiro (AWS Builder ID Device Flow)'],
            ['id' => 'kiro-aws-authcode', 'label' => 'Kiro (AWS Builder ID Auth Code)'],
            ['id' => 'github-copilot', 'label' => 'GitHub Copilot (Device Flow)'],
            ['id' => 'codebuddy', 'label' => 'CodeBuddy (OAuth)'],
            ['id' => 'qoder', 'label' => 'Qoder (PAT / Device Flow)'],
        ];
    }

    public static function forVariant(string $variant): array
    {
        return $variant === 'plus' ? array_merge(self::common(), self::plusOnly()) : self::common();
    }

    public static function isAllowed(string $variant, string $provider): bool
    {
        foreach (self::forVariant($variant) as $item) {
            if ($item['id'] === $provider) {
                return true;
            }
        }
        return false;
    }
}
