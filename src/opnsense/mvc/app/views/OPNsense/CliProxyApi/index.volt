{# OPNsense CLIProxyAPI Admin View #}
<style>
.cp-cards { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 12px; margin-bottom: 16px; }
@media (max-width: 1180px) { .cp-cards { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
@media (max-width: 560px) { .cp-cards { grid-template-columns: 1fr; } }
.cp-card { border: 1px solid rgba(148, 163, 184, 0.24); border-radius: 8px; padding: 14px 16px; background: rgba(148, 163, 184, 0.06); min-width: 0; color: inherit; }
.cp-card-label { font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.05em; opacity: 0.72; margin-bottom: 6px; }
.cp-card-value { font-size: 20px; font-weight: 700; line-height: 1.3; font-variant-numeric: tabular-nums; word-break: break-word; }
.cp-sub { font-size: 12px; opacity: 0.78; margin-top: 4px; word-break: break-word; }
.cp-badge { display: inline-flex; align-items: center; gap: 5px; padding: 3px 9px; border-radius: 999px; font-size: 11.5px; font-weight: 600; line-height: 1.3; white-space: nowrap; }
.cp-badge-ok { background: rgba(34, 197, 94, 0.16); color: #22c55e; border: 1px solid rgba(34, 197, 94, 0.38); }
.cp-badge-warn { background: rgba(245, 158, 11, 0.16); color: #f59e0b; border: 1px solid rgba(245, 158, 11, 0.40); }
.cp-badge-err { background: rgba(239, 68, 68, 0.16); color: #ef4444; border: 1px solid rgba(239, 68, 68, 0.40); }
.cp-badge-info { background: rgba(56, 189, 248, 0.16); color: #38bdf8; border: 1px solid rgba(56, 189, 248, 0.38); }
.cp-log { background: rgba(15, 23, 42, 0.72); color: #e2e8f0; border: 1px solid rgba(148, 163, 184, 0.24); padding: 12px; border-radius: 6px; max-height: 360px; overflow: auto; font-family: ui-monospace, SFMono-Regular, Menlo, monospace; font-size: 12px; white-space: pre-wrap; word-break: break-word; }
.cp-toolbar { display: flex; flex-wrap: wrap; gap: 8px; margin-bottom: 14px; align-items: center; }
.cp-table-wrap { width: 100%; max-width: 100%; overflow-x: auto; -webkit-overflow-scrolling: touch; }
.cp-table-wrap .bootgrid-table { width: 100%; min-width: 640px; }
.cp-auth-table { width: 100%; font-size: 12.5px; }
.cp-auth-table td, .cp-auth-table th { padding: 6px 8px; vertical-align: middle; }
.cp-mono { font-family: ui-monospace, SFMono-Regular, Menlo, monospace; font-size: 12px; word-break: break-all; }
.cp-connect-card { border: 1px solid rgba(56, 189, 248, 0.34); border-radius: 10px; background: rgba(56, 189, 248, 0.05); padding: 14px 16px; margin-bottom: 16px; }
.cp-connect-title { display: flex; flex-wrap: wrap; align-items: center; gap: 8px; font-size: 14px; font-weight: 700; margin: 0 0 10px; }
.cp-connect-title i { color: #38bdf8; }
</style>

<div class="content-box">
  <div class="content-box-main">
    <div class="cp-toolbar">
      <button class="btn btn-success" id="cp-btn-apply"><i class="fa fa-check"></i> Apply &amp; Reload</button>
      <span id="cp-status-msg" class="text-muted"></span>
    </div>

    {% if curSection == 'overview' %}
    <div class="cp-cards">
      <div class="cp-card">
        <div class="cp-card-label">Service</div>
        <div class="cp-card-value" id="cp-card-service">-</div>
        <div class="cp-sub" id="cp-card-pid"></div>
      </div>
      <div class="cp-card">
        <div class="cp-card-label">Variant</div>
        <div class="cp-card-value" id="cp-card-variant">-</div>
        <div class="cp-sub" id="cp-card-versions"></div>
      </div>
      <div class="cp-card">
        <div class="cp-card-label">Endpoint</div>
        <div class="cp-card-value cp-mono" id="cp-card-endpoint">-</div>
        <div class="cp-sub" id="cp-card-config-mode"></div>
      </div>
      <div class="cp-card">
        <div class="cp-card-label">Client Keys / Auth Files</div>
        <div class="cp-card-value" id="cp-card-keys">-</div>
        <div class="cp-sub" id="cp-card-authdir"></div>
      </div>
    </div>

    <div class="cp-toolbar">
      <button class="btn btn-default" id="cp-btn-start"><i class="fa fa-play"></i> Start</button>
      <button class="btn btn-default" id="cp-btn-stop"><i class="fa fa-stop"></i> Stop</button>
      <button class="btn btn-default" id="cp-btn-restart"><i class="fa fa-refresh"></i> Restart</button>
      <button class="btn btn-info" id="cp-btn-health"><i class="fa fa-heartbeat"></i> Test Endpoint</button>
      <a class="btn btn-link" href="/ui/cliproxyapi/index/keys"><i class="fa fa-key"></i> Manage API Keys</a>
      <a class="btn btn-link" href="/ui/cliproxyapi/index/providers"><i class="fa fa-plug"></i> Providers &amp; OAuth</a>
      <a class="btn btn-link" href="/ui/cliproxyapi/index/settings"><i class="fa fa-cog"></i> Settings</a>
    </div>

    <div class="alert alert-info">
      <strong>Getting started:</strong> keep <em>Bind Host</em> on <code>127.0.0.1</code> until you are ready to expose the gateway.
      Set <em>Bind Host</em> to <code>0.0.0.0</code> (or a LAN firewall IP) and allow the listen port in <strong>Firewall → Rules → LAN</strong>.
      Add one or more client API keys under <strong>API Keys</strong>, configure upstream providers via <strong>Settings → Extra YAML</strong>
      (top-level <code>api-keys:</code>) or a custom <code>config.yaml</code>, then sign in provider accounts under <strong>Providers &amp; Auth</strong>.
    </div>

    <h4>Endpoint Health Check</h4>
    <div class="cp-log" id="cp-health-result">Not tested yet.</div>
    {% endif %}

    {% if curSection == 'keys' %}
    <div class="alert alert-info">
      These keys authenticate <strong>downstream clients</strong> (OpenAI, Claude, Gemini SDKs) against this proxy. They are rendered into
      <code>access.api-keys</code> in the managed config. Upstream provider API keys belong in <strong>Settings → Extra YAML</strong> (<code>api-keys:</code> root).
    </div>
    <h4>Client Access API Keys</h4>
    <div class="cp-table-wrap">
    <table id="grid-clientkeys" class="table table-condensed table-hover table-striped" data-editDialog="dialogClientKey" data-editAlert="cpKeyAlert">
      <thead>
        <tr>
          <th data-column-id="enabled" data-type="string" data-formatter="rowtoggle" data-width="5em">On</th>
          <th data-column-id="description" data-type="string">Description</th>
          <th data-column-id="key" data-type="string">Client API Key</th>
        </tr>
      </thead>
      <tbody></tbody>
      <tfoot>
        <tr>
          <td></td>
          <td>
            <button data-action="add" type="button" class="btn btn-xs btn-primary"><span class="fa fa-plus"></span> Add API Key</button>
          </td>
        </tr>
      </tfoot>
    </table>
    </div>
    {% endif %}

    {% if curSection == 'providers' %}
    <div class="cp-connect-card">
      <div class="cp-connect-title">
        <i class="fa fa-plug"></i>
        <span>OAuth Login Helper</span>
        <span id="cp-provider-variant" class="cp-badge cp-badge-info">-</span>
      </div>
      <div class="alert alert-warning">
        OAuth flows that use a browser callback listen on the firewall's loopback address. Open the login URL from the log and,
        if the provider redirects to <code>127.0.0.1:&lt;port&gt;</code>, forward that port over SSH first (e.g. <code>ssh -L 54545:127.0.0.1:54545 root@router</code>).
        Device-code flows need no forwarding. Auth files are saved to the configured OAuth auth directory.
      </div>
      <div class="form-inline" style="display:flex; flex-wrap:wrap; gap:8px; align-items:center;">
        <select id="cp-oauth-provider" class="form-control input-sm selectpicker" data-live-search="true" style="min-width:280px;"></select>
        <button class="btn btn-sm btn-primary" id="cp-btn-oauth-login"><i class="fa fa-sign-in"></i> Start OAuth Login</button>
        <button class="btn btn-sm btn-default" id="cp-btn-oauth-log-refresh"><i class="fa fa-refresh"></i> Refresh Login Log</button>
        <span id="cp-oauth-status" class="text-muted"></span>
      </div>
      <div class="cp-log" id="cp-oauth-output" style="margin-top:10px;">No login job started yet.</div>
    </div>

    <h4>Saved OAuth Auth Files</h4>
    <div class="cp-toolbar">
      <button class="btn btn-xs btn-default" id="cp-btn-authfiles-refresh"><i class="fa fa-refresh"></i> Refresh Auth Files</button>
      <span class="text-muted" id="cp-authfiles-dir"></span>
    </div>
    <div class="cp-table-wrap">
      <table class="table table-condensed table-hover table-striped cp-auth-table" id="cp-authfiles-table">
        <thead>
          <tr><th>File</th><th>Type</th><th>Account</th><th>Size</th><th>Modified</th><th>Status</th><th>Actions</th></tr>
        </thead>
        <tbody id="cp-authfiles-tbody">
          <tr><td colspan="7">Loading...</td></tr>
        </tbody>
      </table>
    </div>

    <div class="alert alert-info" style="margin-top:12px;">
      Need upstream provider groups (OpenAI-compatible/Codex/Claude/Gemini API keys, custom base URLs, models) or advanced
      <code>oauth.providers</code> / <code>plugins</code> settings? Use <strong>Settings → Extra YAML</strong> for top-level keys, or switch
      <em>Config Mode</em> to <strong>Custom</strong> and edit <code>/usr/local/etc/cliproxyapi/config.custom.yaml</code>.
    </div>
    {% endif %}

    {% if curSection == 'settings' %}
    <div class="alert alert-info">
      The managed config is rendered to <code>/usr/local/etc/cliproxyapi/config.yaml</code>. Sections emitted by the form
      (<code>server</code>, <code>management</code>, <code>access</code>, <code>routing</code>, <code>requests</code>, <code>oauth</code>,
      <code>observability</code>) cannot be redefined in Extra YAML — use Custom mode for full control. Common Extra YAML roots:
      <code>api-keys</code>, <code>multimedia</code>, <code>plugins</code>, <code>client</code>, <code>upstream</code>, <code>models</code>.
    </div>
    {{ partial("layout_partials/base_form", ['fields': generalForm, 'id': 'frm_general']) }}
    <div class="cp-toolbar" style="margin-top: 14px; padding-top: 12px; border-top: 1px solid rgba(148, 163, 184, 0.2);">
      <button class="btn btn-primary" id="cp-btn-save-general"><i class="fa fa-save"></i> Save Settings</button>
      <button class="btn btn-success" id="cp-btn-save-apply"><i class="fa fa-check"></i> Save &amp; Apply</button>
      <button class="btn btn-default" id="cp-btn-settings-health"><i class="fa fa-heartbeat"></i> Test Endpoint</button>
      <span id="cp-settings-msg" class="text-muted"></span>
    </div>
    {% endif %}

    {% if curSection == 'diagnostics' %}
    <div class="cp-cards">
      <div class="cp-card">
        <div class="cp-card-label">Service</div>
        <div class="cp-card-value" id="cp-diag-service">-</div>
        <div class="cp-sub" id="cp-diag-pid"></div>
      </div>
      <div class="cp-card">
        <div class="cp-card-label">Variant / Versions</div>
        <div class="cp-card-value" id="cp-diag-variant">-</div>
        <div class="cp-sub" id="cp-diag-versions"></div>
      </div>
      <div class="cp-card">
        <div class="cp-card-label">Config</div>
        <div class="cp-card-value cp-mono" id="cp-diag-config-mode">-</div>
        <div class="cp-sub cp-mono" id="cp-diag-config-path"></div>
      </div>
      <div class="cp-card">
        <div class="cp-card-label">Auth Directory</div>
        <div class="cp-card-value" id="cp-diag-authcount">-</div>
        <div class="cp-sub cp-mono" id="cp-diag-authdir"></div>
      </div>
    </div>

    <div class="cp-toolbar">
      <button class="btn btn-xs btn-default" id="cp-btn-diag-refresh"><i class="fa fa-refresh"></i> Refresh Stats</button>
      <button class="btn btn-xs btn-info" id="cp-btn-diag-health"><i class="fa fa-heartbeat"></i> Test Endpoint</button>
      <button class="btn btn-xs btn-default cp-refresh-log" data-target="service"><i class="fa fa-refresh"></i> Service Log</button>
      <button class="btn btn-xs btn-default cp-refresh-log" data-target="oauth"><i class="fa fa-refresh"></i> OAuth Login Log</button>
      <button class="btn btn-xs btn-default cp-refresh-log" data-target="file"><i class="fa fa-refresh"></i> Rotating Log File</button>
    </div>
    <h4>Endpoint Health Check</h4>
    <div class="cp-log" id="cp-diag-health-result">Not tested yet.</div>
    <hr/>
    <h4>Service Log (syslog: <code>cliproxyapi</code>)</h4>
    <div class="cp-log" id="cp-log-service">Loading...</div>
    <hr/>
    <h4>OAuth Login Log</h4>
    <div class="cp-log" id="cp-log-oauth">Loading...</div>
    <hr/>
    <h4>Rotating Log File</h4>
    <div class="cp-log" id="cp-log-file">Loading...</div>
    {% endif %}
  </div>
</div>

{{ partial("layout_partials/base_dialog", ['fields': dialogClientKey, 'id': 'dialogClientKey', 'label': 'Edit Client API Key']) }}

<script>
$(document).ready(function () {
  function setMsg(txt, cls) {
    $('#cp-status-msg').text(txt || '').removeClass('text-muted text-success text-danger text-warning').addClass(cls || 'text-muted');
  }

  function randomKey() {
    const bytes = new Uint8Array(24);
    window.crypto.getRandomValues(bytes);
    return 'cpa_' + Array.from(bytes).map(function (b) { return b.toString(16).padStart(2, '0'); }).join('');
  }

  function fmtTime(epoch) {
    if (!epoch) return '-';
    const d = new Date(epoch * 1000);
    return d.toISOString().replace('T', ' ').slice(0, 19);
  }

  function renderBadge(el, running, enabled) {
    const $el = $(el);
    if (!$el.length) return;
    if (running) {
      $el.html('<span class="cp-badge cp-badge-ok">Running</span>');
    } else if (enabled === false) {
      $el.html('<span class="cp-badge cp-badge-warn">Disabled</span>');
    } else {
      $el.html('<span class="cp-badge cp-badge-err">Stopped</span>');
    }
  }

  function renderVersions(data) {
    if (!data || !data.versions) return '';
    const main = data.versions.main || data.versions.main_tag || '?';
    const plus = data.versions.plus || data.versions.plus_tag || '?';
    return 'main ' + main + ' / plus ' + plus;
  }

  function loadStats() {
    if (!$('#cp-card-service').length && !$('#cp-diag-service').length) return;
    ajaxGet('/api/cliproxyapi/service/stats', {}, function (data) {
      if (!data || !data.ok) return;
      renderBadge('#cp-card-service', data.running, data.enabled);
      renderBadge('#cp-diag-service', data.running, data.enabled);
      const pid = data.running && data.pid ? ('pid ' + data.pid) : '';
      $('#cp-card-pid').text(pid);
      $('#cp-diag-pid').text(pid);
      $('#cp-card-variant').text(data.variant_label || '-');
      $('#cp-diag-variant').text(data.variant_label || '-');
      const vers = renderVersions(data);
      $('#cp-card-versions').text(vers);
      $('#cp-diag-versions').text(vers);
      $('#cp-card-endpoint').text(data.endpoint || '-');
      $('#cp-card-config-mode').text('Config: ' + (data.config_mode || 'managed'));
      $('#cp-card-keys').text((data.client_keys || 0) + ' / ' + (data.auth_files || 0));
      $('#cp-card-authdir').text(data.auth_dir || '');
      $('#cp-diag-config-mode').text(data.config_mode || 'managed');
      $('#cp-diag-config-path').text(data.config_path || '');
      $('#cp-diag-authcount').text((data.auth_files || 0) + ' files');
      $('#cp-diag-authdir').text(data.auth_dir || '');
    });
  }

  function runHealth(selector) {
    const $el = $(selector);
    if (!$el.length) return;
    $el.text('Testing endpoint...');
    ajaxCall('/api/cliproxyapi/service/health', {}, function (d) {
      if (!d) {
        $el.text('No response from endpoint test.');
        return;
      }
      const lines = [];
      lines.push('URL: ' + (d.url || '-'));
      lines.push('HTTP status: ' + (d.http_status != null ? d.http_status : '-'));
      lines.push('Client API key used: ' + (d.api_key_used ? 'yes' : 'no'));
      if (d.error) {
        lines.push('Error: ' + d.error);
      }
      if (d.model_count != null) {
        lines.push('Models: ' + d.model_count);
      }
      if (Array.isArray(d.models) && d.models.length) {
        lines.push('');
        lines.push(d.models.join('\n'));
      }
      if (!d.ok && d.http_status === 401) {
        lines.push('');
        lines.push('Hint: add an enabled client API key on the API Keys page, or check the endpoint auth requirement.');
      }
      $el.text(lines.join('\n'));
    });
  }

  function serviceAction(action) {
    if (!$('#cp-card-service').length) return;
    setMsg('Requesting service ' + action + '...');
    ajaxCall('/api/cliproxyapi/service/' + action, {}, function (d) {
      setMsg((d && d.ok ? ('Service ' + action + ' requested.') : ('Failed: ' + (d && d.error || 'error'))),
        d && d.ok ? 'text-success' : 'text-danger');
      setTimeout(loadStats, 800);
    });
  }

  // Toolbar / overview
  $('#cp-btn-apply').click(function () {
    setMsg('Applying configuration and reloading...');
    ajaxCall('/api/cliproxyapi/service/reconfigure', {}, function (d) {
      setMsg(d && d.ok ? 'Configuration applied.' : ('Error: ' + (d && d.error || 'unknown')),
        d && d.ok ? 'text-success' : 'text-danger');
      setTimeout(loadStats, 800);
    });
  });
  $('#cp-btn-start').click(function () { serviceAction('start'); });
  $('#cp-btn-stop').click(function () { serviceAction('stop'); });
  $('#cp-btn-restart').click(function () { serviceAction('restart'); });
  $('#cp-btn-health').click(function () { runHealth('#cp-health-result'); });
  $('#cp-btn-diag-health').click(function () { runHealth('#cp-diag-health-result'); });

  // API keys grid
  if ($('#grid-clientkeys').length) {
    $('#grid-clientkeys').UIBootgrid({
      search: '/api/cliproxyapi/client_key/search',
      get: '/api/cliproxyapi/client_key/get/',
      set: '/api/cliproxyapi/client_key/set/',
      add: '/api/cliproxyapi/client_key/add/',
      del: '/api/cliproxyapi/client_key/del/',
      toggle: '/api/cliproxyapi/client_key/toggle/'
    });
    $('#dialogClientKey').on('shown.bs.modal', function () {
      const $k = $('#key\\.key');
      if ($k.length && !$k.val()) {
        $k.val(randomKey());
      }
    });
  }

  // Providers & Auth
  let providersLoaded = false;
  function loadProviders() {
    if (!$('#cp-oauth-provider').length || providersLoaded) return;
    providersLoaded = true;
    ajaxGet('/api/cliproxyapi/general/login_providers', {}, function (d) {
      const $sel = $('#cp-oauth-provider').empty();
      const rows = (d && Array.isArray(d.providers)) ? d.providers : [];
      if (!rows.length) {
        $sel.append($('<option></option>').val('').text('No providers available'));
        return;
      }
      rows.forEach(function (p) {
        $sel.append($('<option></option>').val(p.id).text(p.label + ' (' + p.id + ')'));
      });
      if ($sel.hasClass('selectpicker')) {
        $sel.selectpicker('refresh');
      }
      $('#cp-provider-variant').text(d.variant === 'plus' ? 'CLIProxyAPIPlus' : 'CLIProxyAPI');
    });
  }

  function loadOAuthLog(selector) {
    const $el = $(selector || '#cp-oauth-output');
    if (!$el.length) return;
    ajaxGet('/api/cliproxyapi/service/logs', { target: 'oauth', lines: 120 }, function (d) {
      $el.text((d && d.logs) ? d.logs : 'No OAuth login log yet.');
    });
  }

  function loadAuthFiles() {
    if (!$('#cp-authfiles-tbody').length) return;
    ajaxGet('/api/cliproxyapi/service/auth_files', {}, function (d) {
      const $tb = $('#cp-authfiles-tbody').empty();
      if (d && d.auth_dir) {
        $('#cp-authfiles-dir').text('Directory: ' + d.auth_dir);
      }
      const files = (d && Array.isArray(d.files)) ? d.files : [];
      if (!files.length) {
        $tb.append($('<tr></tr>').append($('<td colspan="7"></td>').text(d && d.error ? d.error : 'No OAuth auth files yet.')));
        return;
      }
      files.forEach(function (f) {
        const $tr = $('<tr></tr>');
        $tr.append($('<td></td>').append($('<span class="cp-mono"></span>').text(f.filename || '')));
        $tr.append($('<td></td>').text(f.type || '-'));
        $tr.append($('<td></td>').text(f.email || '-'));
        $tr.append($('<td></td>').text((f.size != null ? f.size : 0) + ' B'));
        $tr.append($('<td></td>').text(fmtTime(f.modified)));
        $tr.append($('<td></td>').html(f.disabled
          ? '<span class="cp-badge cp-badge-warn">Disabled</span>'
          : '<span class="cp-badge cp-badge-ok">Active</span>'));
        const $del = $('<button type="button" class="btn btn-xs btn-danger cp-del-auth"><i class="fa fa-trash-o"></i></button>')
          .attr('data-filename', f.filename || '');
        $tr.append($('<td></td>').append($del));
        $tb.append($tr);
      });
      $('.cp-del-auth').off('click').on('click', function () {
        const filename = $(this).data('filename');
        if (!filename) return;
        if (!window.confirm('Delete auth file ' + filename + '?')) return;
        ajaxCall('/api/cliproxyapi/service/delete_auth_file', { filename: filename }, function (r) {
          if (r && r.ok) {
            setMsg('Deleted ' + filename + '.', 'text-success');
            loadAuthFiles();
            loadStats();
          } else {
            setMsg('Delete failed: ' + (r && r.error || 'error'), 'text-danger');
          }
        });
      });
    });
  }

  if ($('#cp-oauth-output').length) {
    loadProviders();
    loadOAuthLog();
    loadAuthFiles();
    $('#cp-btn-oauth-log-refresh').click(function () { loadOAuthLog(); });
    $('#cp-btn-authfiles-refresh').click(function () { loadAuthFiles(); });
    $('#cp-btn-oauth-login').click(function () {
      const provider = $('#cp-oauth-provider').val();
      if (!provider) {
        $('#cp-oauth-status').text('Select a provider first.').addClass('text-danger');
        return;
      }
      const $st = $('#cp-oauth-status');
      $st.text('Starting OAuth login for ' + provider + '...').removeClass('text-danger text-success');
      ajaxCall('/api/cliproxyapi/service/oauth_login', { provider: provider }, function (d) {
        if (d && d.ok) {
          $st.text('OAuth login started.').addClass('text-success');
          $('#cp-oauth-output').text(d.output || 'Login started.');
          setTimeout(function () { loadOAuthLog(); loadAuthFiles(); loadStats(); }, 1500);
        } else {
          $st.text('Failed: ' + (d && d.error || 'error')).addClass('text-danger');
        }
      });
    });
  }

  // Settings
  if ($('#frm_general').length) {
    mapDataToFormUI({ 'frm_general': '/api/cliproxyapi/general/get' }).done(function () {
      formatTokenizersUI();
      $('.selectpicker').selectpicker('refresh');
    });

    function saveSettings(apply) {
      const $sm = $('#cp-settings-msg');
      $sm.text('Saving...').removeClass('text-danger text-success');
      saveFormToEndpoint('/api/cliproxyapi/general/set', 'frm_general', function () {
        if (!apply) {
          $sm.text('Settings saved.').addClass('text-success');
          return;
        }
        $sm.text('Applying configuration...');
        ajaxCall('/api/cliproxyapi/service/reconfigure', {}, function (d) {
          if (d && d.ok) {
            $sm.text('Settings saved and applied.').addClass('text-success');
          } else {
            $sm.text('Saved, but apply failed: ' + (d && d.error || 'error')).addClass('text-danger');
          }
          setTimeout(loadStats, 800);
        });
      });
    }
    $('#cp-btn-save-general').click(function () { saveSettings(false); });
    $('#cp-btn-save-apply').click(function () { saveSettings(true); });
    $('#cp-btn-settings-health').click(function () {
      const $sm = $('#cp-settings-msg');
      $sm.text('Testing endpoint...').removeClass('text-danger text-success');
      ajaxCall('/api/cliproxyapi/service/health', {}, function (d) {
        if (d && d.ok) {
          $sm.text('Endpoint OK (HTTP ' + d.http_status + ', models: ' + (d.model_count || 0) + ')').addClass('text-success');
        } else {
          const hint = d && d.http_status ? ('HTTP ' + d.http_status) : (d && d.error ? d.error : 'unreachable');
          $sm.text('Endpoint check failed: ' + hint).addClass('text-danger');
        }
      });
    });
  }

  // Diagnostics
  if ($('#cp-log-service').length) {
    function loadLog(target) {
      const $el = $('#cp-log-' + target);
      if (!$el.length) return;
      ajaxGet('/api/cliproxyapi/service/logs', { target: target, lines: 200 }, function (d) {
        $el.text((d && d.logs) ? d.logs : 'No log output.');
      });
    }
    $('.cp-refresh-log').click(function () {
      loadLog($(this).data('target'));
    });
    $('#cp-btn-diag-refresh').click(function () {
      loadStats();
      ['service', 'oauth', 'file'].forEach(loadLog);
    });
    ['service', 'oauth', 'file'].forEach(loadLog);
  }

  loadStats();
});
</script>
