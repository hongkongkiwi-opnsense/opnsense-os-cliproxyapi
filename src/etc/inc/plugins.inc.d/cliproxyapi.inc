<?php

function cliproxyapi_enabled()
{
    $model = new \OPNsense\CliProxyApi\General();
    return (string)$model->enabled === '1';
}

function cliproxyapi_syslog()
{
    return [
        'cliproxyapi' => [
            'facility' => ['cliproxyapi'],
        ],
    ];
}

function cliproxyapi_services()
{
    $services = [];
    if (cliproxyapi_enabled()) {
        $services[] = [
            'description' => gettext('CLIProxyAPI AI Gateway'),
            'configd' => [
                'restart' => ['cliproxyapi restart'],
                'start' => ['cliproxyapi start'],
                'stop' => ['cliproxyapi stop'],
            ],
            'name' => 'cliproxyapi',
            'pidfile' => '/var/run/cliproxyapi.pid',
        ];
    }
    return $services;
}
