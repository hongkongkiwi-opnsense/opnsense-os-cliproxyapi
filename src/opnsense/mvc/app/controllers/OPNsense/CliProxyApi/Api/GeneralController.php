<?php

namespace OPNsense\CliProxyApi\Api;

use OPNsense\Base\ApiMutableModelControllerBase;
use OPNsense\CliProxyApi\General;
use OPNsense\CliProxyApi\OAuthProviders;

class GeneralController extends ApiMutableModelControllerBase
{
    protected static $internalModelName = 'general';
    protected static $internalModelClass = 'OPNsense\CliProxyApi\General';

    public function loginProvidersAction()
    {
        $g = new General();
        $variant = (string)$g->variant === 'plus' ? 'plus' : 'main';
        return [
            'ok' => true,
            'variant' => $variant,
            'providers' => OAuthProviders::forVariant($variant),
        ];
    }
}
