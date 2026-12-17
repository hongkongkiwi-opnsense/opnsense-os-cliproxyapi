<?php

namespace OPNsense\CliProxyApi\Api;

use OPNsense\Base\ApiMutableModelControllerBase;

class ClientKeyController extends ApiMutableModelControllerBase
{
    protected static $internalModelName = 'key';
    protected static $internalModelClass = 'OPNsense\CliProxyApi\ClientKey';

    public function searchAction()
    {
        return $this->searchBase('keys.key', ['enabled', 'description', 'key'], 'description');
    }

    public function getAction($uuid = null)
    {
        return $this->getBase('key', 'keys.key', $uuid);
    }

    public function addAction()
    {
        return $this->addBase('key', 'keys.key');
    }

    public function setAction($uuid = null)
    {
        return $this->setBase('key', 'keys.key', $uuid);
    }

    public function delAction($uuid)
    {
        return $this->delBase('keys.key', $uuid);
    }

    public function toggleAction($uuid, $enabled = null)
    {
        return $this->toggleBase('keys.key', $uuid, $enabled);
    }

    public function generateAction()
    {
        return ['key' => 'cpa_' . bin2hex(random_bytes(24))];
    }
}
