<?php

namespace OPNsense\CliProxyApi;

class ProviderCatalog
{
    public static function types(): array
    {
        return [
            [
                'id' => 'openai-compatibility',
                'label' => 'OpenAI-Compatible Providers',
                'description' => 'Custom or relay endpoints speaking OpenAI Chat Completions (OpenRouter, DeepSeek, GLM, Kimi, Ollama, vLLM, etc.).',
                'example' => [[
                    'name' => 'openrouter',
                    'base-url' => 'https://openrouter.ai/api/v1',
                    'keys' => [['api-key' => 'sk-or-v1-REPLACE_ME']],
                    'models' => [['name' => 'moonshotai/kimi-k2', 'alias' => 'kimi-k2']],
                    'headers' => new \stdClass(),
                ]],
            ],
            [
                'id' => 'claude',
                'label' => 'Claude API Keys',
                'description' => 'Anthropic Claude API-key groups (optional custom base URL, models, headers, proxies).',
                'example' => [[
                    'name' => 'claude-api',
                    'keys' => [['api-key' => 'sk-ant-REPLACE_ME']],
                    'models' => [],
                    'excluded-models' => [],
                ]],
            ],
            [
                'id' => 'codex',
                'label' => 'Codex API Keys',
                'description' => 'OpenAI Codex API-key groups (custom base URL, models/aliases, excluded models).',
                'example' => [[
                    'name' => 'codex-api',
                    'base-url' => 'https://api.openai.com/v1',
                    'keys' => [['api-key' => 'sk-REPLACE_ME']],
                    'models' => [],
                    'excluded-models' => [],
                ]],
            ],
            [
                'id' => 'gemini',
                'label' => 'Gemini API Keys',
                'description' => 'Google Gemini / AI Studio API-key groups.',
                'example' => [[
                    'name' => 'gemini-api',
                    'base-url' => 'https://generativelanguage.googleapis.com',
                    'keys' => [['api-key' => 'AIzaSyREPLACE_ME']],
                    'models' => [],
                    'excluded-models' => [],
                ]],
            ],
            [
                'id' => 'interactions',
                'label' => 'Gemini Interactions API Keys',
                'description' => 'Native Gemini Interactions API keys (/v1beta/interactions).',
                'example' => [[
                    'name' => 'interactions-api',
                    'base-url' => 'https://generativelanguage.googleapis.com',
                    'keys' => [['api-key' => 'AIzaSyREPLACE_ME']],
                    'models' => [],
                    'excluded-models' => [],
                ]],
            ],
            [
                'id' => 'vertex',
                'label' => 'Vertex AI API Keys',
                'description' => 'Vertex-compatible API-key groups (base-url optional for Google Vertex).',
                'example' => [[
                    'name' => 'vertex-api',
                    'keys' => [['api-key' => 'vk-REPLACE_ME']],
                    'models' => [],
                    'excluded-models' => [],
                ]],
            ],
            [
                'id' => 'xai',
                'label' => 'xAI API Keys',
                'description' => 'xAI Grok API-key groups.',
                'example' => [[
                    'name' => 'xai-api',
                    'base-url' => 'https://api.x.ai/v1',
                    'keys' => [['api-key' => 'xai-REPLACE_ME']],
                    'models' => [],
                    'excluded-models' => [],
                ]],
            ],
            [
                'id' => 'meta',
                'label' => 'Meta API Keys',
                'description' => 'Meta Muse Code API-key groups.',
                'example' => [[
                    'name' => 'meta-api',
                    'base-url' => 'https://api.meta.ai/v1',
                    'keys' => [['api-key' => 'REPLACE_ME']],
                    'models' => [],
                    'excluded-models' => [],
                ]],
            ],
        ];
    }
}
