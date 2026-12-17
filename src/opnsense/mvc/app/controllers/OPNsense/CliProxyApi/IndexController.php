<?php

namespace OPNsense\CliProxyApi;

use OPNsense\Base\IndexController as BaseIndexController;

class IndexController extends BaseIndexController
{
    private function renderSection(string $section): void
    {
        $this->view->curSection = $section;
        $this->view->generalForm = $this->getForm('general');
        $this->view->dialogClientKey = $this->getForm('dialogClientKey');
        $this->view->pick('OPNsense/CliProxyApi/index');
    }

    public function indexAction()
    {
        $this->renderSection('overview');
    }

    public function providersAction()
    {
        $this->renderSection('providers');
    }

    public function authAction()
    {
        $this->renderSection('auth');
    }

    public function keysAction()
    {
        $this->renderSection('keys');
    }

    public function advancedAction()
    {
        $this->renderSection('advanced');
    }

    public function settingsAction()
    {
        $this->renderSection('settings');
    }

    public function diagnosticsAction()
    {
        $this->renderSection('diagnostics');
    }
}
