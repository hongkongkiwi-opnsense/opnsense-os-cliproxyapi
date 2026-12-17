{# OPNsense CLIProxyAPI Admin View #}
<style>
.cp-cards { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 12px; margin-bottom: 16px; }
@media (max-width: 1180px) { .cp-cards { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
@media (max-width: 560px) { .cp-cards { grid-template-columns: 1fr; } }
.cp-cards-3 { grid-template-columns: repeat(3, minmax(0, 1fr)); }
@media (max-width: 1180px) { .cp-cards-3 { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
@media (max-width: 560px) { .cp-cards-3 { grid-template-columns: 1fr; } }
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
.cp-table { width: 100%; font-size: 12.5px; }
.cp-table td, .cp-table th { padding: 6px 8px; vertical-align: middle; }
.cp-mono { font-family: ui-monospace, SFMono-Regular, Menlo, monospace; font-size: 12px; word-break: break-all; }
.cp-connect-card { border: 1px solid rgba(56, 189, 248, 0.34); border-radius: 10px; background: rgba(56, 189, 248, 0.05); padding: 14px 16px; margin-bottom: 16px; }
.cp-connect-title { display: flex; flex-wrap: wrap; align-items: center; gap: 8px; font-size: 14px; font-weight: 700; margin: 0 0 10px; }
.cp-connect-title i { color: #38bdf8; }
.cp-textarea { width: 100%; font-family: ui-monospace, SFMono-Regular, Menlo, monospace; font-size: 12px; line-height: 1.45; min-height: 220px; }
.cp-inline-actions { display: flex; flex-wrap: wrap; gap: 6px; align-items: center; margin: 8px 0; }
.cp-group-list { display: flex; flex-wrap: wrap; gap: 8px; margin: 8px 0; }
.cp-group-chip { display: inline-flex; align-items: center; gap: 6px; padding: 4px 10px; border: 1px solid rgba(148, 163, 184, 0.3); border-radius: 999px; font-size: 12px; background: rgba(148, 163, 184, 0.08); }
.cp-snippet-tabs { display: inline-flex; flex-wrap: wrap; gap: 6px; margin-bottom: 8px; }
.cp-snippet-tab { cursor: pointer; border-radius: 999px; font-size: 12px; font-weight: 600; padding: 5px 12px; border: 1px solid rgba(148, 163, 184, 0.30); background: rgba(148, 163, 184, 0.08); color: inherit; }
.cp-snippet-tab.active { background: rgba(56, 189, 248, 0.18); border-color: rgba(56, 189, 248, 0.55); color: #38bdf8; }
.cp-snippet-pre { background: rgba(15, 23, 42, 0.72); color: #e2e8f0; border: 1px solid rgba(148, 163, 184, 0.24); padding: 12px; border-radius: 6px; font-family: ui-monospace, SFMono-Regular, Menlo, monospace; font-size: 12px; white-space: pre-wrap; word-break: break-word; margin: 0; }
.cp-endpoint-row { display: flex; flex-wrap: wrap; gap: 8px; align-items: center; margin: 6px 0; }
.cp-endpoint-label { font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.04em; opacity: 0.72; min-width: 120px; }
.cp-endpoint-value { font-family: ui-monospace, SFMono-Regular, Menlo, monospace; font-size: 12px; padding: 3px 8px; border-radius: 4px; background: rgba(15, 23, 42, 0.35); border: 1px solid rgba(148, 163, 184, 0.22); }
.cp-details { border: 1px solid rgba(148, 163, 184, 0.22); border-radius: 8px; padding: 10px 12px; margin-bottom: 12px; background: rgba(148, 163, 184, 0.04); }
.cp-details summary { cursor: pointer; font-weight: 700; }
.cp-row-actions { display: inline-flex; flex-wrap: wrap; gap: 4px; }
.cp-row-actions .btn { padding: 2px 6px; }
.cp-hidden { display: none !important; }
.cp-modal-textarea { width: 100%; min-height: 300px; font-family: ui-monospace, SFMono-Regular, Menlo, monospace; font-size: 12px; }
.cp-creds-table td { white-space: nowrap; }
.cp-creds-table td.cp-wrap { white-space: normal; word-break: break-word; }
.cp-oauth-result { min-height: 40px; margin-top: 10px; }
.cp-link-btn { word-break: break-all; }
</style>

<div class="content-box">
  <div class="content-box-main">
    <div id="cp-mgmt-banner" class="alert alert-warning" style="display:none;"></div>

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

    <div class="cp-cards cp-cards-3">
      <div class="cp-card">
        <div class="cp-card-label">Management API</div>
        <div class="cp-card-value" id="cp-card-mgmt">-</div>
        <div class="cp-sub cp-mono" id="cp-card-mgmt-url"></div>
      </div>
      <div class="cp-card">
        <div class="cp-card-label">Credentials (Ready / Total)</div>
        <div class="cp-card-value" id="cp-card-creds">-</div>
        <div class="cp-sub" id="cp-card-creds-sub"></div>
      </div>
      <div class="cp-card">
        <div class="cp-card-label">Upstream Provider Groups</div>
        <div class="cp-card-value" id="cp-card-groups">-</div>
        <div class="cp-sub" id="cp-card-latest"></div>
      </div>
    </div>

    <div id="cp-variant-limitations" class="alert alert-warning" style="display:none;"></div>

    <div class="cp-toolbar">
      <button class="btn btn-default" id="cp-btn-start"><i class="fa fa-play"></i> Start</button>
      <button class="btn btn-default" id="cp-btn-stop"><i class="fa fa-stop"></i> Stop</button>
      <button class="btn btn-default" id="cp-btn-restart"><i class="fa fa-refresh"></i> Restart</button>
      <button class="btn btn-info" id="cp-btn-health"><i class="fa fa-heartbeat"></i> Test Endpoint</button>
      <button class="btn btn-default" id="cp-btn-latest-version"><i class="fa fa-cloud-download"></i> Check Latest Upstream Version</button>
      <a class="btn btn-link" href="/ui/cliproxyapi/index/providers"><i class="fa fa-cubes"></i> Providers</a>
      <a class="btn btn-link" href="/ui/cliproxyapi/index/auth"><i class="fa fa-key"></i> OAuth &amp; Credentials</a>
      <a class="btn btn-link" href="/ui/cliproxyapi/index/settings"><i class="fa fa-cog"></i> Settings</a>
    </div>

    <div class="cp-connect-card">
      <div class="cp-connect-title">
        <i class="fa fa-plug"></i>
        <span>Client Connection</span>
        <span id="cp-client-key-hint" class="cp-badge cp-badge-info">Use client key from API Keys page</span>
      </div>
      <div class="cp-endpoint-row">
        <span class="cp-endpoint-label">OpenAI base URL</span>
        <code class="cp-endpoint-value" id="cp-endpoint-openai">-</code>
        <button class="btn btn-xs btn-default cp-copy-btn" data-target="#cp-endpoint-openai"><i class="fa fa-copy"></i> Copy</button>
      </div>
      <div class="cp-endpoint-row">
        <span class="cp-endpoint-label">Claude / Anthropic</span>
        <code class="cp-endpoint-value" id="cp-endpoint-claude">-</code>
        <button class="btn btn-xs btn-default cp-copy-btn" data-target="#cp-endpoint-claude"><i class="fa fa-copy"></i> Copy</button>
      </div>
      <div class="cp-endpoint-row">
        <span class="cp-endpoint-label">Gemini</span>
        <code class="cp-endpoint-value" id="cp-endpoint-gemini">-</code>
        <button class="btn btn-xs btn-default cp-copy-btn" data-target="#cp-endpoint-gemini"><i class="fa fa-copy"></i> Copy</button>
      </div>
      <div class="cp-endpoint-row" id="cp-panel-row">
        <span class="cp-endpoint-label">Built-in dashboard</span>
        <a class="cp-endpoint-value cp-link-btn" id="cp-panel-link" href="#" target="_blank" rel="noopener">-</a>
        <span class="cp-badge cp-badge-info" id="cp-panel-badge"></span>
      </div>
      <div class="cp-inline-actions">
        <span class="cp-snippet-tabs" id="cp-snippet-tabs">
          <button type="button" class="cp-snippet-tab active" data-snippet="claude-code">Claude Code</button>
          <button type="button" class="cp-snippet-tab" data-snippet="codex">Codex CLI</button>
          <button type="button" class="cp-snippet-tab" data-snippet="openai-sdk">OpenAI SDK</button>
          <button type="button" class="cp-snippet-tab" data-snippet="opencode">OpenCode</button>
        </span>
        <button class="btn btn-xs btn-default" id="cp-btn-copy-snippet"><i class="fa fa-copy"></i> Copy Snippet</button>
      </div>
      <pre class="cp-snippet-pre" id="cp-snippet-pre">Select a client snippet.</pre>
      <div class="cp-sub">Replace <code>&lt;CLIENT_API_KEY&gt;</code> with an enabled key from the API Keys page and <code>&lt;model-alias&gt;</code> with a model served by your providers.</div>
    </div>

    <div id="cp-latest-version-result" class="alert alert-info" style="display:none;"></div>
    <h4>Endpoint Health Check</h4>
    <div class="cp-log" id="cp-health-result">Not tested yet.</div>
    {% endif %}

    {% if curSection == 'providers' %}
    <div id="cp-providers-caps" class="alert alert-info"></div>

    <div class="cp-connect-card">
      <div class="cp-connect-title">
        <i class="fa fa-cubes"></i>
        <span>Upstream Provider API Key Groups</span>
      </div>
      <div class="cp-inline-actions">
        <select id="cp-provider-type" class="form-control input-sm selectpicker" data-live-search="true" style="min-width:260px;"></select>
        <button class="btn btn-sm btn-default" id="cp-btn-provider-reload"><i class="fa fa-refresh"></i> Reload From Server</button>
        <button class="btn btn-sm btn-default" id="cp-btn-provider-add-example"><i class="fa fa-plus"></i> Append Example Group</button>
        <button class="btn btn-sm btn-primary" id="cp-btn-provider-save"><i class="fa fa-save"></i> Save Provider Groups</button>
        <button class="btn btn-sm btn-danger" id="cp-btn-provider-delete"><i class="fa fa-trash-o"></i> Delete Provider From Config</button>
        <span id="cp-provider-msg" class="text-muted"></span>
      </div>
      <div id="cp-provider-groups-summary" class="cp-group-list"></div>
      <textarea id="cp-provider-json" class="form-control cp-textarea" spellcheck="false" placeholder="Provider group JSON array"></textarea>
      <div class="cp-sub">Groups are written to <code>api-keys.&lt;provider&gt;</code> via the v8 Management API (PUT replaces the entire provider list). Edit full group JSON to control keys, models, aliases, headers, proxies, prefixes, priorities and exclusions.</div>
    </div>

    <div class="cp-connect-card">
      <div class="cp-connect-title">
        <i class="fa fa-tags"></i>
        <span>OAuth Model Aliases</span>
      </div>
      <div class="cp-inline-actions">
        <button class="btn btn-sm btn-primary" id="cp-btn-aliases-save"><i class="fa fa-save"></i> Save Model Aliases</button>
        <button class="btn btn-sm btn-default" id="cp-btn-aliases-reload"><i class="fa fa-refresh"></i> Reload</button>
        <span id="cp-aliases-msg" class="text-muted"></span>
      </div>
      <textarea id="cp-model-aliases-json" class="form-control cp-textarea" spellcheck="false" placeholder='{"codex":[{"name":"gpt-5","alias":"gpt5"}]}'></textarea>
      <div class="cp-sub">Written to <code>oauth/model-alias</code>. Shape: <code>{"&lt;channel&gt;": [{"name":"upstream","alias":"client-name","fork":false,"display-name":"Client Name","force-mapping":true}]}</code>.</div>
    </div>

    <div class="cp-connect-card">
      <div class="cp-connect-title">
        <i class="fa fa-list"></i>
        <span>Live Models &amp; Channel Definitions</span>
      </div>
      <div class="cp-inline-actions">
        <button class="btn btn-sm btn-default" id="cp-btn-live-models"><i class="fa fa-refresh"></i> List Live Models (/v1/models)</button>
        <input id="cp-model-channel" class="form-control input-sm" style="max-width:220px;" placeholder="channel, e.g. codex" />
        <button class="btn btn-sm btn-default" id="cp-btn-model-definitions"><i class="fa fa-book"></i> Get Model Definitions</button>
        <span id="cp-models-msg" class="text-muted"></span>
      </div>
      <div class="cp-log" id="cp-models-result">No model request yet.</div>
    </div>
    {% endif %}

    {% if curSection == 'auth' %}
    <div class="cp-connect-card">
      <div class="cp-connect-title">
        <i class="fa fa-sign-in"></i>
        <span>OAuth Account Sign-In</span>
        <span id="cp-oauth-variant-badge" class="cp-badge cp-badge-info">-</span>
      </div>
      <div class="cp-inline-actions">
        <select id="cp-oauth-provider" class="form-control input-sm selectpicker" data-live-search="true" style="min-width:280px;"></select>
        <button class="btn btn-sm btn-primary" id="cp-btn-oauth-start"><i class="fa fa-sign-in"></i> Start OAuth Login</button>
        <button class="btn btn-sm btn-default" id="cp-btn-oauth-cancel" style="display:none;"><i class="fa fa-times"></i> Cancel Login</button>
        <span id="cp-oauth-status" class="text-muted"></span>
      </div>
      <div class="cp-log cp-oauth-result" id="cp-oauth-result">No login started yet.</div>
      <div class="cp-inline-actions" style="margin-top:10px;">
        <span class="cp-endpoint-label">Manual callback</span>
        <input id="cp-oauth-callback-url" class="form-control input-sm" style="flex:1 1 420px; min-width:220px;" placeholder="Paste the full callback URL from the browser address bar (state, code, error)" />
        <button class="btn btn-sm btn-default" id="cp-btn-oauth-callback"><i class="fa fa-check"></i> Submit Callback</button>
      </div>
      <div class="cp-sub">Headless callback support: open the login URL, approve, then paste the resulting <code>http://127.0.0.1:&lt;port&gt;/...?...</code> URL here even if the page failed to load on your machine. SIWC bind URLs use the same callback box.</div>
      <details class="cp-details" style="margin-top:10px;">
        <summary>CLI login helper (fallback / Plus-only providers / codex-device)</summary>
        <div class="cp-inline-actions">
          <button class="btn btn-sm btn-default" id="cp-btn-cli-login"><i class="fa fa-terminal"></i> Run CLI Login Helper</button>
          <button class="btn btn-sm btn-default" id="cp-btn-cli-login-refresh"><i class="fa fa-refresh"></i> Refresh CLI Login Log</button>
          <span id="cp-cli-login-status" class="text-muted"></span>
        </div>
        <div class="cp-log" id="cp-cli-login-output">No CLI login job started yet.</div>
      </details>
    </div>

    <h4>OAuth Credentials</h4>
    <div class="cp-toolbar">
      <button class="btn btn-sm btn-default" id="cp-btn-creds-refresh"><i class="fa fa-refresh"></i> Refresh Credentials</button>
      <button class="btn btn-sm btn-default" id="cp-btn-creds-refresh-all"><i class="fa fa-refresh"></i> Refresh All (OAuth)</button>
      <button class="btn btn-sm btn-danger" id="cp-btn-creds-delete-all"><i class="fa fa-trash-o"></i> Delete All Files</button>
      <span id="cp-creds-msg" class="text-muted"></span>
    </div>
    <div class="cp-table-wrap">
      <table class="table table-condensed table-hover table-striped cp-table cp-creds-table" id="cp-creds-table">
        <thead>
          <tr>
            <th>Name / Account</th>
            <th>Provider</th>
            <th>Status</th>
            <th>Success / Failed</th>
            <th>Refresh / Expiry</th>
            <th>Source</th>
            <th>Actions</th>
          </tr>
        </thead>
        <tbody id="cp-creds-tbody">
          <tr><td colspan="7">Loading credentials...</td></tr>
        </tbody>
      </table>
    </div>

    <details class="cp-details">
      <summary>Import OAuth credential JSON file</summary>
      <div class="cp-inline-actions">
        <input id="cp-cred-upload-name" class="form-control input-sm" style="max-width:300px;" placeholder="filename.json" />
        <button class="btn btn-sm btn-primary" id="cp-btn-cred-upload"><i class="fa fa-upload"></i> Upload Credential JSON</button>
        <span id="cp-cred-upload-msg" class="text-muted"></span>
      </div>
      <textarea id="cp-cred-upload-content" class="form-control cp-textarea" spellcheck="false" placeholder='{"type":"...", ...}'></textarea>
    </details>

    <details class="cp-details">
      <summary>Import Vertex service account (multipart)</summary>
      <div class="cp-inline-actions">
        <input id="cp-vertex-filename" class="form-control input-sm" style="max-width:300px;" placeholder="service-account.json" />
        <input id="cp-vertex-location" class="form-control input-sm" style="max-width:200px;" placeholder="us-central1" />
        <button class="btn btn-sm btn-primary" id="cp-btn-vertex-import"><i class="fa fa-cloud-upload"></i> Import Vertex Service Account</button>
        <span id="cp-vertex-msg" class="text-muted"></span>
      </div>
      <textarea id="cp-vertex-content" class="form-control cp-textarea" spellcheck="false" placeholder='{"type":"service_account","project_id":"...","private_key":"..."}'></textarea>
    </details>
    {% endif %}

    {% if curSection == 'keys' %}
    <div class="alert alert-info">
      These keys authenticate <strong>downstream clients</strong> (OpenAI, Claude, Gemini SDKs) against this proxy. They are rendered into
      <code>access.api-keys</code> in the managed config. Upstream provider API keys are managed on the <strong>Providers</strong> page.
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

    {% if curSection == 'advanced' %}
    <div id="cp-advanced-warning" class="alert alert-warning"></div>

    <div class="cp-connect-card">
      <div class="cp-connect-title">
        <i class="fa fa-file-code-o"></i>
        <span>Raw Config YAML (v8 Management API)</span>
      </div>
      <div class="cp-inline-actions">
        <button class="btn btn-sm btn-default" id="cp-btn-yaml-load"><i class="fa fa-refresh"></i> Load Config YAML</button>
        <button class="btn btn-sm btn-primary" id="cp-btn-yaml-save"><i class="fa fa-save"></i> Save Config YAML</button>
        <button class="btn btn-sm btn-default" id="cp-btn-yaml-download"><i class="fa fa-download"></i> Download</button>
        <span id="cp-yaml-msg" class="text-muted"></span>
      </div>
      <textarea id="cp-config-yaml" class="form-control cp-textarea" style="min-height:360px;" spellcheck="false" placeholder="Load the running config.yaml from the Management API"></textarea>
      <div class="cp-sub">Uses <code>GET/PUT /v8/management/config.yaml</code>. In <strong>Managed</strong> config mode the OPNsense template regenerates <code>config.yaml</code> on Apply; use <strong>Custom</strong> mode or mirror changes in Extra YAML.</div>
    </div>

    <div class="cp-connect-card">
      <div class="cp-connect-title">
        <i class="fa fa-code"></i>
        <span>Config Path Console (generic v8 config API)</span>
      </div>
      <div class="cp-inline-actions">
        <input id="cp-config-path" class="form-control input-sm" style="flex:1 1 320px; min-width:220px;" placeholder="e.g. routing/strategy or api-keys/codex" />
        <select id="cp-config-method" class="form-control input-sm" style="width:120px;">
          <option value="GET">GET</option>
          <option value="PUT">PUT</option>
          <option value="PATCH">PATCH</option>
          <option value="DELETE">DELETE</option>
        </select>
        <button class="btn btn-sm btn-primary" id="cp-btn-config-send"><i class="fa fa-paper-plane"></i> Send</button>
        <span id="cp-config-msg" class="text-muted"></span>
      </div>
      <textarea id="cp-config-body" class="form-control cp-textarea" style="min-height:120px;" spellcheck="false" placeholder='Raw JSON body for PUT/PATCH (v8 value; strings quoted, e.g. "direct" or ["a","b"])'></textarea>
      <div class="cp-log" id="cp-config-result" style="margin-top:8px;">No config request yet.</div>
      <div class="cp-sub">Paths are YAML mapping keys, not list indexes. PUT replaces a node, PATCH deep-merges objects, DELETE removes a field. This exposes every v8 config path, including plugin configs and nested provider settings.</div>
    </div>

    <div class="cp-connect-card">
      <div class="cp-connect-title">
        <i class="fa fa-puzzle-piece"></i>
        <span>Plugins &amp; Plugin Store</span>
      </div>
      <div class="cp-inline-actions">
        <button class="btn btn-sm btn-default" id="cp-btn-plugins-refresh"><i class="fa fa-refresh"></i> Refresh Plugins</button>
        <button class="btn btn-sm btn-default" id="cp-btn-store-refresh"><i class="fa fa-shopping-cart"></i> Load Plugin Store</button>
        <span id="cp-plugins-msg" class="text-muted"></span>
      </div>
      <div class="cp-table-wrap">
        <table class="table table-condensed table-striped cp-table">
          <thead><tr><th>Plugin</th><th>Enabled</th><th>Registered</th><th>Version</th><th>Path</th><th>Actions</th></tr></thead>
          <tbody id="cp-plugins-tbody"><tr><td colspan="6">Refresh to list plugins.</td></tr></tbody>
        </table>
      </div>
      <div class="cp-table-wrap">
        <table class="table table-condensed table-striped cp-table">
          <thead><tr><th>Store Plugin</th><th>Version</th><th>Source</th><th>Installed</th><th>Actions</th></tr></thead>
          <tbody id="cp-store-tbody"><tr><td colspan="5">Load the plugin store to see available plugins.</td></tr></tbody>
        </table>
      </div>
      <div class="cp-sub">Uses <code>/plugins</code> and <code>/plugins/store</code>. Plugin store installs execute downloadable code; trust store sources first. cliproxy-rs plugin support is partial.</div>
    </div>
    {% endif %}

    {% if curSection == 'settings' %}
    <div id="cp-settings-caps" class="alert alert-warning" style="display:none;"></div>
    <div class="alert alert-info">
      The managed config is rendered to <code>/usr/local/etc/cliproxyapi/config.yaml</code>. Sections emitted by the form
      (<code>server</code>, <code>management</code>, <code>access</code>, <code>routing</code>, <code>requests</code>, <code>oauth</code>,
      <code>observability</code>) cannot be redefined in Extra YAML — use Custom mode for full control. A <strong>Management Secret Key</strong>
      is required for the in-GUI OAuth, credentials, providers, config and plugin console (the plugin calls localhost).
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
      <button class="btn btn-xs btn-default" id="cp-btn-diag-latest"><i class="fa fa-cloud-download"></i> Latest Upstream Version</button>
      <button class="btn btn-xs btn-default cp-refresh-log" data-target="service"><i class="fa fa-refresh"></i> Syslog</button>
      <button class="btn btn-xs btn-default cp-refresh-log" data-target="oauth"><i class="fa fa-refresh"></i> OAuth Helper Log</button>
      <button class="btn btn-xs btn-default cp-refresh-log" data-target="file"><i class="fa fa-refresh"></i> Rotating Log File</button>
      <button class="btn btn-xs btn-default" id="cp-btn-applogs"><i class="fa fa-file-text-o"></i> App Logs (API)</button>
      <button class="btn btn-xs btn-danger" id="cp-btn-applogs-clear"><i class="fa fa-trash-o"></i> Clear App Logs</button>
      <button class="btn btn-xs btn-default" id="cp-btn-usage"><i class="fa fa-bar-chart"></i> Usage By API Key</button>
      <button class="btn btn-xs btn-default" id="cp-btn-errorlogs"><i class="fa fa-exclamation-triangle"></i> Error Log Files</button>
    </div>
    <div id="cp-diag-latest-result" class="alert alert-info" style="display:none;"></div>
    <h4>Endpoint Health Check</h4>
    <div class="cp-log" id="cp-diag-health-result">Not tested yet.</div>
    <h4>App Logs (Management API)</h4>
    <div class="cp-log" id="cp-applogs-result">Click App Logs (API). Requires <code>logging-to-file</code> enabled.</div>
    <h4>Usage By API Key</h4>
    <div class="cp-log" id="cp-usage-result">Click Usage By API Key.</div>
    <h4>Error Log Files</h4>
    <div class="cp-log" id="cp-errorlogs-result">Click Error Log Files.</div>
    <hr/>
    <h4>Service Log (syslog: <code>cliproxyapi</code>)</h4>
    <div class="cp-log" id="cp-log-service">Loading...</div>
    <hr/>
    <h4>OAuth Login Log (CLI helper)</h4>
    <div class="cp-log" id="cp-log-oauth">Loading...</div>
    <hr/>
    <h4>Rotating Log File</h4>
    <div class="cp-log" id="cp-log-file">Loading...</div>
    {% endif %}
  </div>
</div>

{{ partial("layout_partials/base_dialog", ['fields': dialogClientKey, 'id': 'dialogClientKey', 'label': 'Edit Client API Key']) }}

<div class="modal fade" id="cpModal" tabindex="-1" role="dialog">
  <div class="modal-dialog modal-lg" role="document">
    <div class="modal-content">
      <div class="modal-header">
        <button type="button" class="close" data-dismiss="modal" aria-label="Close"><span aria-hidden="true">&times;</span></button>
        <h4 class="modal-title" id="cpModalTitle">Detail</h4>
      </div>
      <div class="modal-body">
        <textarea id="cpModalText" class="form-control cp-modal-textarea" spellcheck="false"></textarea>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-default" data-dismiss="modal">Close</button>
        <button type="button" class="btn btn-primary" id="cpModalSave" style="display:none;">Save</button>
      </div>
    </div>
  </div>
</div>

<script>
$(document).ready(function () {
  const state = {
    stats: null,
    caps: null,
    mgmt: { configured: false, connected: false },
    providers: { api_keys: {}, model_alias: {} },
    providerTypes: [],
    activeProvider: '',
    credentials: [],
    oauth: { state: '', timer: null, interval: null },
    activeSnippet: 'claude-code',
    modalSave: null
  };

  function setMsg(txt, cls) {
    $('#cp-status-msg').text(txt || '').removeClass('text-muted text-success text-danger text-warning').addClass(cls || 'text-muted');
  }
  function setBoxMsg(selector, txt, cls) {
    $(selector).text(txt || '').removeClass('text-muted text-success text-danger text-warning').addClass(cls || 'text-muted');
  }
  function randomKey(prefix) {
    const bytes = new Uint8Array(24);
    window.crypto.getRandomValues(bytes);
    return prefix + Array.from(bytes).map(function (b) { return b.toString(16).padStart(2, '0'); }).join('');
  }
  function fmtTime(epoch) {
    if (!epoch) return '-';
    const d = new Date(epoch * 1000);
    return isNaN(d.getTime()) ? String(epoch) : d.toISOString().replace('T', ' ').slice(0, 19);
  }
  function pretty(v) {
    try { return JSON.stringify(v, null, 2); } catch (e) { return String(v); }
  }
  function parseJson(text) {
    try { return { ok: true, value: JSON.parse(text) }; } catch (e) { return { ok: false, error: e.message }; }
  }
  function mgmtCall(method, path, params, cb) {
    const url = '/api/cliproxyapi/management/' + path;
    const handler = function (d) {
      if (d && d.configured === false) {
        updateMgmtBanner(false, false, d.error || 'Management API secret key is not configured.');
      } else if (d && d.ok) {
        if (state.mgmt.configured === false) {
          state.mgmt = { configured: true, connected: true };
          updateMgmtBanner(true, true, '');
        }
      }
      if (typeof cb === 'function') cb(d || { ok: false, error: 'No response' });
    };
    if (method === 'POST') {
      ajaxCall(url, params || {}, handler);
    } else {
      ajaxGet(url, params || {}, handler);
    }
  }
  function mgmtErr(d) {
    if (!d) return 'No response';
    if (d.error) return d.error;
    if (d.http_status) return 'Management API HTTP ' + d.http_status;
    return 'Request failed';
  }
  function updateMgmtBanner(configured, connected, errorMsg) {
    state.mgmt = { configured: !!configured, connected: !!connected };
    const $b = $('#cp-mgmt-banner');
    if (!$b.length) return;
    if (!configured) {
      $b.show().removeClass('alert-danger').addClass('alert-warning').html(
        '<strong>Management API console disabled.</strong> Set a <em>Management Secret Key</em> in ' +
        '<a href="/ui/cliproxyapi/index/settings">Settings</a> (the plugin calls the proxy on localhost; remote management is not required). ' +
        'Until then OAuth sign-in, credentials, providers, config console, plugins and logs API are unavailable.'
      );
    } else if (!connected) {
      $b.show().removeClass('alert-warning').addClass('alert-danger').html(
        '<strong>Management API unreachable.</strong> ' + escHtml(errorMsg || 'Check that the service is running, the listen host/port is correct, and a Management Secret Key is set.') +
        ' <a href="/ui/cliproxyapi/index/settings">Open Settings</a>'
      );
    } else {
      $b.hide().text('');
    }
  }
  function escHtml(s) {
    return $('<div>').text(s == null ? '' : String(s)).html();
  }
  function openModal(title, text, opts) {
    opts = opts || {};
    $('#cpModalTitle').text(title || 'Detail');
    $('#cpModalText').val(text == null ? '' : String(text)).prop('readonly', !!opts.readonly);
    if (opts.readonly) {
      $('#cpModalSave').hide();
    } else {
      $('#cpModalSave').show();
    }
    state.modalSave = opts.onSave || null;
    $('#cpModal').modal('show');
  }
  $('#cpModalSave').click(function () {
    if (typeof state.modalSave === 'function') {
      const val = $('#cpModalText').val();
      const keep = state.modalSave(val);
      if (keep !== false) {
        $('#cpModal').modal('hide');
      }
    } else {
      $('#cpModal').modal('hide');
    }
  });
  function copyNode(selector) {
    const text = $(selector).text() || '';
    if (!text || text === '-') return;
    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(text).then(function () { setMsg('Copied.', 'text-success'); });
    } else {
      const $tmp = $('<textarea></textarea>').val(text).appendTo('body').select();
      document.execCommand('copy');
      $tmp.remove();
      setMsg('Copied.', 'text-success');
    }
  }
  function externalBase(stats) {
    const scheme = stats.tls ? 'https' : 'http';
    let host = (stats.bind_host || '').trim();
    if (!host || host === '0.0.0.0' || host === '::' || host === '*' || host === '[::]') {
      host = window.location.hostname || '127.0.0.1';
    } else {
      host = host.split(',')[0].trim();
    }
    if (host.indexOf(':') >= 0 && host.charAt(0) !== '[') host = '[' + host + ']';
    return scheme + '://' + host + ':' + (stats.port || 8317);
  }
  function renderClientSnippets() {
    if (!state.stats) return;
    const stats = state.stats;
    const base = externalBase(stats);
    const openai = base + '/v1';
    const claude = base;
    const gemini = base + '/v1beta';
    $('#cp-endpoint-openai').text(openai);
    $('#cp-endpoint-claude').text(claude);
    $('#cp-endpoint-gemini').text(gemini);
    if (stats.panel_available) {
      $('#cp-panel-row').show();
      $('#cp-panel-link').attr('href', base + (stats.panel_path || '/management.html')).text(base + (stats.panel_path || '/management.html'));
      const isRs = stats.variant === 'rs';
      let panelBadge = isRs ? 'Embedded in cliproxy-rs' : 'CLIProxyAPI control panel';
      const rawBind = (stats.bind_host || '').trim();
      if (!rawBind || rawBind === '127.0.0.1' || rawBind === 'localhost' || rawBind === '::1' || rawBind === '[::1]') {
        panelBadge += ' · loopback bind: use SSH tunnel or change Bind Host';
      } else if (!stats.management_allow_remote) {
        panelBadge += ' · set Management Allow Remote for non-local browsers';
      }
      $('#cp-panel-badge').text(panelBadge);
    } else {
      $('#cp-panel-row').hide();
    }
    const rawBindHint = (stats.bind_host || '').trim();
    if (!rawBindHint || rawBindHint === '127.0.0.1' || rawBindHint === 'localhost' || rawBindHint === '::1' || rawBindHint === '[::1]') {
      $('#cp-client-key-hint').text('Bound to loopback — set Bind Host to a LAN IP/0.0.0.0 for LAN clients');
    } else {
      $('#cp-client-key-hint').text('Use client key from API Keys page');
    }
    const snippets = {
      'claude-code': [
        '# Claude Code environment',
        'export ANTHROPIC_BASE_URL="' + base + '"',
        'export ANTHROPIC_AUTH_TOKEN="<CLIENT_API_KEY>"',
        'export ANTHROPIC_MODEL="<model-alias>"',
        'export ANTHROPIC_DEFAULT_HAIKU_MODEL="$ANTHROPIC_MODEL"',
        'claude'
      ].join('\n'),
      'codex': [
        '# ~/.codex/config.toml',
        'model = "<model-alias>"',
        'model_provider = "cliproxy"',
        '',
        '[model_providers.cliproxy]',
        'name = "cliproxy"',
        'base_url = "' + openai + '"',
        'env_key = "CLIPROXY_CLIENT_KEY"',
        'wire_api = "responses"',
        '',
        '# shell',
        'export CLIPROXY_CLIENT_KEY="<CLIENT_API_KEY>"',
        'codex'
      ].join('\n'),
      'openai-sdk': [
        'from openai import OpenAI',
        '',
        'client = OpenAI(',
        '    base_url="' + openai + '",',
        '    api_key="<CLIENT_API_KEY>",',
        ')',
        '',
        'resp = client.chat.completions.create(',
        '    model="<model-alias>",',
        '    messages=[{"role": "user", "content": "hello"}],',
        ')'
      ].join('\n'),
      'opencode': [
        '{',
        '  "provider": {',
        '    "cliproxy": {',
        '      "npm": "@ai-sdk/openai-compatible",',
        '      "options": {',
        '        "baseURL": "' + openai + '",',
        '        "apiKey": "<CLIENT_API_KEY>"',
        '      },',
        '      "models": { "<model-alias>": {} }',
        '    }',
        '  }',
        '}'
      ].join('\n')
    };
    $('#cp-snippet-pre').text(snippets[state.activeSnippet] || '');
  }
  function renderVariantLimitations() {
    const caps = state.caps;
    const $el = $('#cp-variant-limitations');
    if (!caps || !caps.limitations || !caps.limitations.length) {
      $el.hide().empty();
      return;
    }
    const html = '<strong>' + escHtml(caps.variant_label) + ' limitations:</strong><ul style="margin:6px 0 0 18px;">' +
      caps.limitations.map(function (l) { return '<li>' + escHtml(l) + '</li>'; }).join('') + '</ul>';
    $el.show().html(html);
  }
  function applySettingsCaps(caps) {
    if (!caps) return;
    const features = caps.features || {};
    if (features.pprof === false) {
      $('#general\\.pprof_enable').closest('tr').addClass('cp-hidden');
      $('#general\\.pprof_addr').closest('tr').addClass('cp-hidden');
    } else {
      $('#general\\.pprof_enable').closest('tr').removeClass('cp-hidden');
      $('#general\\.pprof_addr').closest('tr').removeClass('cp-hidden');
    }
    const allowedStrategies = caps.routing_strategies || ['round-robin', 'weighted-round-robin', 'fill-first'];
    const $sel = $('#general\\.routing_strategy');
    if ($sel.length) {
      if (allowedStrategies.indexOf($sel.val()) < 0) {
        $sel.val('round-robin');
      }
      if ($sel.hasClass('selectpicker')) $sel.selectpicker('refresh');
    }
    const $caps = $('#cp-settings-caps');
    if ($caps.length) {
      if (caps.limitations && caps.limitations.length) {
        $caps.show().html(
          '<strong>' + escHtml(caps.variant_label) + ' capability notes:</strong> ' +
          caps.limitations.map(escHtml).join(' ') +
          (caps.ignored_settings && caps.ignored_settings.length
            ? ' <span class="cp-sub">Preserved but ignored by this variant: <code>' + escHtml(caps.ignored_settings.join('</code>, <code>')) + '</code>.</span>'
            : '')
        );
      } else {
        $caps.hide().empty();
      }
    }
  }
  function renderStats(data) {
    if (!data || !data.ok) return;
    state.stats = data;
    state.caps = data.capabilities || null;
    function badge(sel, running, enabled) {
      const $el = $(sel);
      if (!$el.length) return;
      if (running) $el.html('<span class="cp-badge cp-badge-ok">Running</span>');
      else if (enabled === false) $el.html('<span class="cp-badge cp-badge-warn">Disabled</span>');
      else $el.html('<span class="cp-badge cp-badge-err">Stopped</span>');
    }
    badge('#cp-card-service', data.running, data.enabled);
    badge('#cp-diag-service', data.running, data.enabled);
    const pid = data.running && data.pid ? ('pid ' + data.pid) : '';
    $('#cp-card-pid').text(pid);
    $('#cp-diag-pid').text(pid);
    $('#cp-card-variant').text(data.variant_label || '-');
    $('#cp-diag-variant').text(data.variant_label || '-');
    const versions = data.versions || {};
    const vtext = 'main ' + (versions.main || versions.main_tag || '?') +
      ' / plus ' + (versions.plus || versions.plus_tag || '?') +
      ' / rs ' + (versions.rs || versions.rs_tag || '?');
    $('#cp-card-versions').text(vtext);
    $('#cp-diag-versions').text(vtext);
    $('#cp-card-endpoint').text(data.endpoint || '-');
    $('#cp-card-config-mode').text('Config: ' + (data.config_mode || 'managed'));
    $('#cp-card-keys').text((data.client_keys || 0) + ' / ' + (data.auth_files || 0));
    $('#cp-card-authdir').text(data.auth_dir || '');
    $('#cp-diag-config-mode').text(data.config_mode || 'managed');
    $('#cp-diag-config-path').text(data.config_path || '');
    $('#cp-diag-authcount').text((data.auth_files || 0) + ' files');
    $('#cp-diag-authdir').text(data.auth_dir || '');
    $('#cp-oauth-variant-badge').text(data.variant_label || '-');
    if (data.capabilities) {
      const prov = (data.capabilities.oauth_providers || []);
      const $sel = $('#cp-oauth-provider');
      if ($sel.length) {
        const current = $sel.val();
        $sel.empty();
        prov.forEach(function (p) {
          $sel.append($('<option></option>').val(p.id).text(p.label + ' (' + p.id + ')'));
        });
        if (current && prov.some(function (p) { return p.id === current; })) $sel.val(current);
        if ($sel.hasClass('selectpicker')) $sel.selectpicker('refresh');
      }
    }
    const panelAvailable = data.panel_available !== false;
    if ($('#cp-panel-row').length) {
      if (!panelAvailable) $('#cp-panel-row').hide();
    }
    renderVariantLimitations();
    renderClientSnippets();
    applySettingsCaps(state.caps);
    updateMgmtCard();
    if (state.mgmt.configured) {
      loadManagementSummary();
    }
  }
  function updateMgmtCard() {
    if (!state.stats) return;
    const cfg = state.stats.management_configured;
    const $el = $('#cp-card-mgmt');
    if (!$el.length) return;
    if (!cfg) {
      $el.html('<span class="cp-badge cp-badge-warn">Key not set</span>');
    } else if (state.mgmt.connected) {
      $el.html('<span class="cp-badge cp-badge-ok">Connected</span>');
    } else if (state.mgmt.configured) {
      $el.html('<span class="cp-badge cp-badge-err">Unreachable</span>');
    } else {
      $el.html('<span class="cp-badge cp-badge-info">Not checked</span>');
    }
    const scheme = state.stats.tls ? 'https' : 'http';
    $('#cp-card-mgmt-url').text('localhost:' + (state.stats.port || 8317) + '/v8/management');
  }
  function loadStats() {
    ajaxGet('/api/cliproxyapi/service/stats', {}, function (data) {
      renderStats(data);
      if ($('#cp-card-service').length || $('#cp-diag-service').length) {
        // stats render only
      }
    });
  }
  function loadManagementStatus() {
    mgmtCall('GET', 'status', {}, function (d) {
      if (!d) return;
      if (d.configured === false) {
        updateMgmtBanner(false, false, d.error || '');
        updateMgmtCard();
      } else {
        updateMgmtBanner(true, !!d.connected, d.error || '');
        state.mgmt = { configured: true, connected: !!d.connected };
        updateMgmtCard();
        if (d.connected) {
          loadManagementSummary();
        }
      }
    });
  }
  function loadManagementSummary() {
    if (!$('#cp-card-creds').length) return;
    mgmtCall('GET', 'summary', {}, function (d) {
      if (!d) return;
      if (!d.configured) {
        $('#cp-card-creds').text('-');
        $('#cp-card-groups').text('-');
        return;
      }
      if (!d.ok) {
        $('#cp-card-creds').html('<span class="cp-badge cp-badge-err">Error</span>');
        $('#cp-card-groups').html('<span class="cp-badge cp-badge-err">Error</span>');
        $('#cp-card-creds-sub').text(d.error || '');
        return;
      }
      const c = d.credentials || {};
      $('#cp-card-creds').text((c.ready || 0) + ' / ' + (c.total || 0));
      $('#cp-card-creds-sub').text((c.disabled || 0) + ' disabled, ' + (c.unavailable || 0) + ' unavailable');
      $('#cp-card-groups').text(d.provider_groups != null ? d.provider_groups : '-');
      if (d.error) $('#cp-card-latest').text(d.error);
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
      if (d.error) lines.push('Error: ' + d.error);
      if (d.model_count != null) lines.push('Models: ' + d.model_count);
      if (Array.isArray(d.models) && d.models.length) {
        lines.push('');
        lines.push(d.models.join('\n'));
      }
      if (!d.ok && d.http_status === 401) {
        lines.push('');
        lines.push('Hint: add an enabled client API key on the API Keys page, or check endpoint auth.');
      }
      $el.text(lines.join('\n'));
    });
  }
  function serviceAction(action) {
    if (!$('#cp-card-service').length) return;
    setMsg('Requesting service ' + action + '...');
    ajaxCall('/api/cliproxyapi/service/' + action, {}, function (d) {
      setMsg(d && d.ok ? ('Service ' + action + ' requested.') : ('Failed: ' + (d && d.error || 'error')),
        d && d.ok ? 'text-success' : 'text-danger');
      setTimeout(function () { loadStats(); loadManagementStatus(); }, 900);
    });
  }
  function checkLatestVersion(selector) {
    const $out = $(selector);
    $out.show().removeClass('alert-success alert-danger').addClass('alert-info').text('Checking latest upstream release...');
    mgmtCall('GET', 'latest_version', {}, function (d) {
      if (!d || !d.ok) {
        $out.removeClass('alert-info').addClass('alert-danger').text('Latest version check failed: ' + mgmtErr(d));
        return;
      }
      const r = d.result || {};
      const latest = r['latest-version'] || r.latest_version || r.tag_name || (typeof r === 'string' ? r : '?');
      const versions = (state.stats && state.stats.versions) || {};
      const cur = state.stats && state.stats.variant === 'rs' ? (versions.rs || versions.rs_tag) :
        (state.stats && state.stats.variant === 'plus' ? (versions.plus || versions.plus_tag) : (versions.main || versions.main_tag));
      const src = r.repository ? (' (' + r.repository + ')') : (r.source ? (' via ' + r.source) : '');
      $out.removeClass('alert-info').addClass('alert-success').text(
        'Latest upstream release' + src + ': ' + latest + ' — bundled for active variant (' + (state.stats ? state.stats.variant_label : '?') + '): ' + (cur || 'unknown')
      );
    });
  }

  // Toolbar
  $('#cp-btn-apply').click(function () {
    setMsg('Applying configuration and reloading...');
    ajaxCall('/api/cliproxyapi/service/reconfigure', {}, function (d) {
      setMsg(d && d.ok ? 'Configuration applied.' : ('Error: ' + (d && d.error || 'unknown')),
        d && d.ok ? 'text-success' : 'text-danger');
      setTimeout(function () { loadStats(); loadManagementStatus(); }, 900);
    });
  });
  $('#cp-btn-start').click(function () { serviceAction('start'); });
  $('#cp-btn-stop').click(function () { serviceAction('stop'); });
  $('#cp-btn-restart').click(function () { serviceAction('restart'); });
  $('#cp-btn-health').click(function () { runHealth('#cp-health-result'); });
  $('#cp-btn-diag-health').click(function () { runHealth('#cp-diag-health-result'); });
  $('#cp-btn-latest-version').click(function () { checkLatestVersion('#cp-latest-version-result'); });
  $('#cp-btn-diag-latest').click(function () { checkLatestVersion('#cp-diag-latest-result'); });

  $('.cp-copy-btn').click(function () { copyNode($(this).data('target')); });
  $('#cp-snippet-tabs').on('click', '.cp-snippet-tab', function () {
    $('.cp-snippet-tab').removeClass('active');
    $(this).addClass('active');
    state.activeSnippet = $(this).data('snippet');
    renderClientSnippets();
  });
  $('#cp-btn-copy-snippet').click(function () {
    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText($('#cp-snippet-pre').text() || '').then(function () { setMsg('Snippet copied.', 'text-success'); });
    } else {
      setMsg('Copy failed; select the snippet text manually.', 'text-warning');
    }
  });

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
        $k.val(randomKey('cpa_'));
      }
    });
  }

  // Providers page
  function loadProviderTypes(cb) {
    mgmtCall('GET', 'provider_types', {}, function (d) {
      if (!d || !d.ok) return;
      state.providerTypes = d.result || [];
      const $sel = $('#cp-provider-type');
      if ($sel.length) {
        const cur = $sel.val();
        $sel.empty();
        state.providerTypes.forEach(function (t) {
          $sel.append($('<option></option>').val(t.id).text(t.label + ' (' + t.id + ')'));
        });
        if (cur && state.providerTypes.some(function (t) { return t.id === cur; })) $sel.val(cur);
        else if (state.providerTypes.length) $sel.val(state.providerTypes[0].id);
        state.activeProvider = $sel.val() || '';
        if ($sel.hasClass('selectpicker')) $sel.selectpicker('refresh');
      }
      if (typeof cb === 'function') cb();
    });
  }
  function providerType(id) {
    return state.providerTypes.find(function (t) { return t.id === id; }) || { id: id, label: id, example: [] };
  }
  function renderProviderEditor() {
    const id = $('#cp-provider-type').val() || '';
    state.activeProvider = id;
    if (!id) return;
    const groups = (state.providers.api_keys && state.providers.api_keys[id]) ? state.providers.api_keys[id] : [];
    $('#cp-provider-json').val(pretty(Array.isArray(groups) ? groups : []));
    const $sum = $('#cp-provider-groups-summary').empty();
    if (!Array.isArray(groups) || !groups.length) {
      $sum.append('<span class="cp-sub">No groups configured for this provider yet.</span>');
    } else {
      groups.forEach(function (g, idx) {
        const name = g && g.name ? g.name : ('group-' + idx);
        const base = g && (g['base-url'] || g.baseUrl) ? (g['base-url'] || g.baseUrl) : '';
        const keys = g && Array.isArray(g.keys) ? g.keys.length : 0;
        const models = g && Array.isArray(g.models) ? g.models.length : 0;
        $sum.append($('<span class="cp-group-chip"></span>').text(
          name + (base ? ' · ' + base : '') + ' · keys:' + keys + ' · models:' + models
        ));
      });
    }
    const caps = state.caps || {};
    const supported = (caps.provider_groups || []).indexOf(id) >= 0;
    $('#cp-providers-caps').text(
      (caps.variant_label || state.stats && state.stats.variant_label || 'Variant') + ': provider groups use v8 Management API paths under api-keys.' +
      (supported ? '' : ' This provider type is not marked as a first-class variant feature; upstream validation still applies.')
    );
  }
  function loadProviders(cb) {
    mgmtCall('GET', 'providers', {}, function (d) {
      if (!d) return;
      if (!d.configured) {
        updateMgmtBanner(false, false, d.error || '');
        return;
      }
      if (!d.ok) {
        setBoxMsg('#cp-provider-msg', 'Load failed: ' + mgmtErr(d), 'text-danger');
        return;
      }
      state.providers = d.result || { api_keys: {}, model_alias: {} };
      renderProviderEditor();
      const $ma = $('#cp-model-aliases-json');
      if ($ma.length) $ma.val(pretty(state.providers.model_alias || {}));
      setBoxMsg('#cp-provider-msg', 'Loaded provider groups.', 'text-success');
      if (typeof cb === 'function') cb();
    });
  }
  if ($('#cp-provider-type').length || $('#cp-model-aliases-json').length) {
    loadProviderTypes(function () {
      loadProviders();
    });
    $('#cp-provider-type').on('change', function () { renderProviderEditor(); });
    $('#cp-btn-provider-reload').click(function () { loadProviders(); });
    $('#cp-btn-provider-add-example').click(function () {
      const id = $('#cp-provider-type').val();
      const t = providerType(id);
      const parsed = parseJson($('#cp-provider-json').val() || '[]');
      if (!parsed.ok || !Array.isArray(parsed.value)) {
        setBoxMsg('#cp-provider-msg', 'Current editor content is not a JSON array.', 'text-danger');
        return;
      }
      const examples = Array.isArray(t.example) ? t.example : [];
      if (!examples.length) {
        setBoxMsg('#cp-provider-msg', 'No example template for this provider.', 'text-warning');
        return;
      }
      parsed.value.push(examples[0]);
      $('#cp-provider-json').val(pretty(parsed.value));
      setBoxMsg('#cp-provider-msg', 'Example group appended — replace placeholders, then Save.', 'text-success');
    });
    $('#cp-btn-provider-save').click(function () {
      const id = $('#cp-provider-type').val();
      const parsed = parseJson($('#cp-provider-json').val() || '');
      if (!parsed.ok || !Array.isArray(parsed.value)) {
        setBoxMsg('#cp-provider-msg', 'Provider groups must be a JSON array.', 'text-danger');
        return;
      }
      setBoxMsg('#cp-provider-msg', 'Saving...', 'text-muted');
      mgmtCall('POST', 'provider_save', { provider: id, groups_json: JSON.stringify(parsed.value) }, function (d) {
        if (d && d.ok) {
          setBoxMsg('#cp-provider-msg', 'Saved ' + id + ' provider groups.', 'text-success');
          loadProviders();
        } else {
          setBoxMsg('#cp-provider-msg', 'Save failed: ' + mgmtErr(d), 'text-danger');
        }
      });
    });
    $('#cp-btn-provider-delete').click(function () {
      const id = $('#cp-provider-type').val();
      if (!window.confirm('Delete all api-keys groups for provider "' + id + '" from config?')) return;
      mgmtCall('POST', 'provider_delete', { provider: id }, function (d) {
        if (d && d.ok) {
          setBoxMsg('#cp-provider-msg', 'Deleted provider ' + id + '.', 'text-success');
          loadProviders();
        } else {
          setBoxMsg('#cp-provider-msg', 'Delete failed: ' + mgmtErr(d), 'text-danger');
        }
      });
    });
    $('#cp-btn-aliases-reload').click(function () { loadProviders(); });
    $('#cp-btn-aliases-save').click(function () {
      const parsed = parseJson($('#cp-model-aliases-json').val() || '');
      if (!parsed.ok || typeof parsed.value !== 'object' || Array.isArray(parsed.value) || parsed.value === null) {
        setBoxMsg('#cp-aliases-msg', 'Model aliases must be a JSON object.', 'text-danger');
        return;
      }
      setBoxMsg('#cp-aliases-msg', 'Saving...', 'text-muted');
      mgmtCall('POST', 'model_aliases_save', { aliases_json: JSON.stringify(parsed.value) }, function (d) {
        if (d && d.ok) {
          setBoxMsg('#cp-aliases-msg', 'Model aliases saved.', 'text-success');
          loadProviders();
        } else {
          setBoxMsg('#cp-aliases-msg', 'Save failed: ' + mgmtErr(d), 'text-danger');
        }
      });
    });
    $('#cp-btn-live-models').click(function () {
      setBoxMsg('#cp-models-msg', 'Fetching live models...', 'text-muted');
      ajaxCall('/api/cliproxyapi/service/health', {}, function (d) {
        const $r = $('#cp-models-result');
        if (!d || !d.ok) {
          setBoxMsg('#cp-models-msg', 'Request failed' + (d && d.error ? ': ' + d.error : ''), 'text-danger');
          $r.text(pretty(d || {}));
          return;
        }
        setBoxMsg('#cp-models-msg', 'HTTP ' + d.http_status + ', ' + (d.model_count || 0) + ' models', 'text-success');
        $r.text((d.models || []).join('\n') || 'No models returned.');
      });
    });
    $('#cp-btn-model-definitions').click(function () {
      const channel = ($('#cp-model-channel').val() || '').trim();
      if (!channel) {
        setBoxMsg('#cp-models-msg', 'Enter a channel first.', 'text-danger');
        return;
      }
      setBoxMsg('#cp-models-msg', 'Fetching definitions...', 'text-muted');
      mgmtCall('GET', 'model_definitions', { channel: channel }, function (d) {
        if (d && d.ok) {
          setBoxMsg('#cp-models-msg', 'Loaded model definitions for ' + channel + '.', 'text-success');
          $('#cp-models-result').text(pretty(d.result));
        } else {
          setBoxMsg('#cp-models-msg', 'Failed: ' + mgmtErr(d), 'text-danger');
          $('#cp-models-result').text(pretty(d || {}));
        }
      });
    });
  }

  // OAuth & Credentials page
  function stopOauthPolling() {
    if (state.oauth.interval) {
      clearInterval(state.oauth.interval);
      state.oauth.interval = null;
    }
  }
  function renderOauthResult(data) {
    const $r = $('#cp-oauth-result').empty();
    if (!data) {
      $r.text('No login started yet.');
      return;
    }
    if (data.url) {
      $r.append($('<div></div>').append($('<strong></strong>').text('Open login URL: ')).append(
        $('<a target="_blank" rel="noopener" class="cp-link-btn"></a>').attr('href', data.url).text(data.url)
      ));
      $r.append($('<div style="margin-top:6px;"></div>').append(
        $('<button type="button" class="btn btn-xs btn-default cp-copy-login-url"></button>').text('Copy URL')
      ));
    }
    if (data.user_code) {
      $r.append($('<div style="margin-top:6px;"></div>').append($('<strong></strong>').text('Device code: ')).append($('<span class="cp-mono"></span>').text(data.user_code)));
    }
    if (data.flow) $r.append($('<div></div>').text('Flow: ' + data.flow));
    if (data.state) $r.append($('<div></div>').append($('<strong></strong>').text('State: ')).append($('<span class="cp-mono"></span>').text(data.state)));
    if (data.expires_in != null) $r.append($('<div></div>').text('Expires in: ' + data.expires_in + 's'));
    if (data.status) $r.append($('<div></div>').text('Status: ' + data.status));
    if (data.error) $r.append($('<div class="text-danger"></div>').text('Error: ' + data.error));
    $('.cp-copy-login-url').off('click').on('click', function () {
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(data.url).then(function () { setBoxMsg('#cp-oauth-status', 'URL copied.', 'text-success'); });
      }
    });
  }
  function pollOauthStatus() {
    if (!state.oauth.state) return;
    mgmtCall('GET', 'oauth_status', { state: state.oauth.state }, function (d) {
      if (!d || !d.ok) {
        stopOauthPolling();
        $('#cp-btn-oauth-cancel').hide();
        setBoxMsg('#cp-oauth-status', 'Status check failed: ' + mgmtErr(d), 'text-danger');
        return;
      }
      const r = d.result || {};
      const status = r.status || '';
      if (status === 'wait') {
        setBoxMsg('#cp-oauth-status', 'Waiting for browser authorization...', 'text-muted');
        return;
      }
      stopOauthPolling();
      $('#cp-btn-oauth-cancel').hide();
      if (status === 'ok') {
        setBoxMsg('#cp-oauth-status', 'OAuth login completed.', 'text-success');
        loadCredentials();
      } else {
        setBoxMsg('#cp-oauth-status', 'OAuth login failed' + (r.error ? ': ' + r.error : ''), 'text-danger');
      }
    });
  }
  function startOauthPolling() {
    stopOauthPolling();
    state.oauth.interval = setInterval(pollOauthStatus, 2000);
    setTimeout(pollOauthStatus, 500);
  }
  function loadCredentials() {
    if (!$('#cp-creds-tbody').length) return;
    mgmtCall('GET', 'credentials', {}, function (d) {
      if (!d) return;
      if (!d.configured) {
        updateMgmtBanner(false, false, d.error || '');
        $('#cp-creds-tbody').html($('<tr></tr>').append($('<td colspan="7"></td>').text('Management API secret key is not configured. Set it in Settings to manage credentials.')));
        return;
      }
      if (!d.ok) {
        $('#cp-creds-tbody').html($('<tr></tr>').append($('<td colspan="7" class="text-danger"></td>').text('Load failed: ' + mgmtErr(d))));
        return;
      }
      const files = (d.result && Array.isArray(d.result.files)) ? d.result.files : [];
      state.credentials = files;
      renderCredentials();
    });
  }
  function statusBadge(f) {
    if (f.disabled) return '<span class="cp-badge cp-badge-warn">Disabled</span>';
    if (f.unavailable) return '<span class="cp-badge cp-badge-err">Unavailable</span>';
    if (f.requires_sign_in) return '<span class="cp-badge cp-badge-err">Sign-in required</span>';
    if ((f.status || '') === 'ready') return '<span class="cp-badge cp-badge-ok">Ready</span>';
    if (f.status) return '<span class="cp-badge cp-badge-info">' + escHtml(f.status) + '</span>';
    return '<span class="cp-badge cp-badge-info">?</span>';
  }
  function renderCredentials() {
    const $tb = $('#cp-creds-tbody').empty();
    const files = state.credentials || [];
    if (!files.length) {
      $tb.append($('<tr></tr>').append($('<td colspan="7"></td>').text('No OAuth credential files yet. Use OAuth Account Sign-In or import a credential.')));
      return;
    }
    files.forEach(function (f) {
      const name = f.name || f.id || '';
      const account = f.email || f.account || f.label || f.id || '';
      const $tr = $('<tr></tr>');
      $tr.append($('<td class="cp-wrap"></td>').append($('<div class="cp-mono"></div>').text(name)).append($('<div class="cp-sub"></div>').text(account)));
      $tr.append($('<td></td>').text(f.provider || f.type || '-'));
      $tr.append($('<td></td>').html(statusBadge(f) + (f.status_message ? '<div class="cp-sub">' + escHtml(f.status_message) + '</div>' : '')));
      $tr.append($('<td></td>').text((f.success != null ? f.success : 0) + ' / ' + (f.failed != null ? f.failed : 0)));
      let refreshText = '';
      if (f.last_refresh) refreshText += 'refresh ' + f.last_refresh;
      if (f.access_token_expires_at) refreshText += (refreshText ? ' · ' : '') + 'exp ' + f.access_token_expires_at;
      if (f.siwc_status && f.siwc_status !== 'off') {
        refreshText += (refreshText ? ' · ' : '') + 'siwc ' + f.siwc_status + (f.siwc_bound ? ' (bound)' : '');
      }
      $tr.append($('<td class="cp-wrap"></td>').text(refreshText || '-'));
      $tr.append($('<td></td>').text((f.source || 'file') + (f.runtime_only ? ' (runtime)' : '')));
      const $act = $('<td></td>');
      const $wrap = $('<span class="cp-row-actions"></span>');
      if (!f.runtime_only) {
        $wrap.append($('<button type="button" class="btn btn-xs btn-default cp-cred-toggle"></button>')
          .text(f.disabled ? 'Enable' : 'Disable').attr('data-name', name).attr('data-disabled', f.disabled ? '1' : '0'));
        $wrap.append($('<button type="button" class="btn btn-xs btn-default cp-cred-refresh" title="Refresh token"><i class="fa fa-refresh"></i></button>').attr('data-name', name));
        if (f.auth_index) {
          $wrap.append($('<button type="button" class="btn btn-xs btn-default cp-cred-cooldown" title="Reset cooldown"><i class="fa fa-clock-o"></i></button>').attr('data-auth-index', f.auth_index));
        }
        $wrap.append($('<button type="button" class="btn btn-xs btn-default cp-cred-models" title="Models"><i class="fa fa-list"></i></button>').attr('data-name', name));
        $wrap.append($('<button type="button" class="btn btn-xs btn-default cp-cred-fields" title="Edit fields"><i class="fa fa-pencil"></i></button>').attr('data-name', name));
        $wrap.append($('<button type="button" class="btn btn-xs btn-default cp-cred-download" title="Download JSON"><i class="fa fa-download"></i></button>').attr('data-name', name));
        if (f.siwc_bind_supported) {
          $wrap.append($('<button type="button" class="btn btn-xs btn-default cp-cred-siwc" title="Bind Sign in with ChatGPT"><i class="fa fa-link"></i></button>').attr('data-name', name));
        }
        $wrap.append($('<button type="button" class="btn btn-xs btn-danger cp-cred-delete" title="Delete"><i class="fa fa-trash-o"></i></button>').attr('data-name', name));
      }
      const verifyEnabled = !state.caps || !state.caps.features || state.caps.features.credential_verify !== false;
      if (verifyEnabled) {
        $wrap.append($('<button type="button" class="btn btn-xs btn-default cp-cred-verify" title="Verify inference"><i class="fa fa-check"></i></button>').attr('data-name', name));
      }
      $act.append($wrap);
      $tr.append($act);
      $tb.append($tr);
    });
    bindCredentialActions();
  }
  function bindCredentialActions() {
    $('.cp-cred-toggle').off('click').on('click', function () {
      const name = $(this).data('name');
      const disabled = $(this).attr('data-disabled') === '1';
      mgmtCall('POST', 'credential_status', { name: name, disabled: disabled ? '0' : '1' }, function (d) {
        if (d && d.ok) { setBoxMsg('#cp-creds-msg', (disabled ? 'Enabled' : 'Disabled') + ' ' + name + '.', 'text-success'); loadCredentials(); }
        else setBoxMsg('#cp-creds-msg', 'Failed: ' + mgmtErr(d), 'text-danger');
      });
    });
    $('.cp-cred-refresh').off('click').on('click', function () {
      const name = $(this).data('name');
      setBoxMsg('#cp-creds-msg', 'Refreshing ' + name + '...', 'text-muted');
      mgmtCall('POST', 'credential_refresh', { name: name }, function (d) {
        if (d && d.ok) { setBoxMsg('#cp-creds-msg', 'Refresh requested for ' + name + '.', 'text-success'); loadCredentials(); }
        else setBoxMsg('#cp-creds-msg', 'Refresh failed: ' + mgmtErr(d), 'text-danger');
      });
    });
    $('.cp-cred-cooldown').off('click').on('click', function () {
      const idx = $(this).data('auth-index');
      mgmtCall('POST', 'reset_cooldown', { auth_index: idx }, function (d) {
        if (d && d.ok) { setBoxMsg('#cp-creds-msg', 'Cooldown reset.', 'text-success'); loadCredentials(); }
        else setBoxMsg('#cp-creds-msg', 'Reset failed: ' + mgmtErr(d), 'text-danger');
      });
    });
    $('.cp-cred-models').off('click').on('click', function () {
      const name = $(this).data('name');
      mgmtCall('GET', 'credential_models', { name: name }, function (d) {
        if (d && d.ok) openModal('Models for ' + name, pretty(d.result), { readonly: true });
        else setBoxMsg('#cp-creds-msg', 'Models failed: ' + mgmtErr(d), 'text-danger');
      });
    });
    $('.cp-cred-fields').off('click').on('click', function () {
      const name = $(this).data('name');
      const f = state.credentials.find(function (x) { return (x.name || x.id) === name; }) || {};
      const suggested = { name: name };
      openModal('Edit credential fields for ' + name, pretty(suggested), {
        onSave: function (val) {
          const parsed = parseJson(val);
          if (!parsed.ok || typeof parsed.value !== 'object' || Array.isArray(parsed.value) || parsed.value === null) {
            setBoxMsg('#cp-creds-msg', 'Fields must be a JSON object.', 'text-danger');
            return false;
          }
          mgmtCall('POST', 'credential_fields', { name: name, fields_json: JSON.stringify(parsed.value) }, function (d) {
            if (d && d.ok) { setBoxMsg('#cp-creds-msg', 'Fields updated for ' + name + '.', 'text-success'); loadCredentials(); }
            else setBoxMsg('#cp-creds-msg', 'Fields update failed: ' + mgmtErr(d), 'text-danger');
          });
          return true;
        }
      });
    });
    $('.cp-cred-download').off('click').on('click', function () {
      const name = $(this).data('name');
      mgmtCall('GET', 'credential_download', { name: name }, function (d) {
        if (d && d.ok) openModal('Credential JSON: ' + name, d.result, { readonly: true });
        else setBoxMsg('#cp-creds-msg', 'Download failed: ' + mgmtErr(d), 'text-danger');
      });
    });
    $('.cp-cred-delete').off('click').on('click', function () {
      const name = $(this).data('name');
      if (!window.confirm('Delete credential file ' + name + '?')) return;
      mgmtCall('POST', 'credential_delete', { name: name }, function (d) {
        if (d && d.ok) { setBoxMsg('#cp-creds-msg', 'Deleted ' + name + '.', 'text-success'); loadCredentials(); loadStats(); }
        else setBoxMsg('#cp-creds-msg', 'Delete failed: ' + mgmtErr(d), 'text-danger');
      });
    });
    $('.cp-cred-verify').off('click').on('click', function () {
      const name = $(this).data('name');
      setBoxMsg('#cp-creds-msg', 'Verifying ' + name + '...', 'text-muted');
      mgmtCall('POST', 'credential_verify', { name: name }, function (d) {
        if (d && d.ok) setBoxMsg('#cp-creds-msg', 'Verification result: ' + pretty(d.result), 'text-success');
        else setBoxMsg('#cp-creds-msg', 'Verify failed: ' + mgmtErr(d), 'text-danger');
      });
    });
    $('.cp-cred-siwc').off('click').on('click', function () {
      const name = $(this).data('name');
      setBoxMsg('#cp-creds-msg', 'Starting SIWC bind for ' + name + '...', 'text-muted');
      mgmtCall('POST', 'siwc_bind', { name: name }, function (d) {
        if (d && d.ok) {
          const r = d.result || {};
          state.oauth.state = r.state || '';
          renderOauthResult(r);
          $('.cp-cred-siwc').blur();
          $('html, body').animate({ scrollTop: 0 }, 200);
          setBoxMsg('#cp-creds-msg', 'SIWC bind started; open the URL and paste callback URL above.', 'text-success');
        } else {
          setBoxMsg('#cp-creds-msg', 'SIWC bind failed: ' + mgmtErr(d), 'text-danger');
        }
      });
    });
  }
  if ($('#cp-oauth-provider').length) {
    loadCredentials();
    $('#cp-btn-oauth-start').click(function () {
      const provider = $('#cp-oauth-provider').val();
      if (!provider) return;
      setBoxMsg('#cp-oauth-status', 'Starting OAuth login for ' + provider + '...', 'text-muted');
      mgmtCall('POST', 'oauth_start', { provider: provider }, function (d) {
        if (d && d.ok) {
          const r = d.result || {};
          state.oauth.state = r.state || '';
          renderOauthResult(r);
          if (r.state) {
            $('#cp-btn-oauth-cancel').show();
            startOauthPolling();
            setBoxMsg('#cp-oauth-status', 'Waiting for authorization...', 'text-muted');
          } else {
            setBoxMsg('#cp-oauth-status', 'Login started.', 'text-success');
          }
        } else {
          const err = mgmtErr(d);
          setBoxMsg('#cp-oauth-status', 'Management OAuth start failed: ' + err + ' — try CLI login helper below.', 'text-danger');
          renderOauthResult({ error: err });
        }
      });
    });
    $('#cp-btn-oauth-cancel').click(function () {
      if (!state.oauth.state) return;
      mgmtCall('POST', 'oauth_cancel', { state: state.oauth.state }, function (d) {
        stopOauthPolling();
        $('#cp-btn-oauth-cancel').hide();
        setBoxMsg('#cp-oauth-status', d && d.ok ? 'OAuth session cancelled.' : ('Cancel failed: ' + mgmtErr(d)),
          d && d.ok ? 'text-success' : 'text-danger');
      });
    });
    $('#cp-btn-oauth-callback').click(function () {
      const url = ($('#cp-oauth-callback-url').val() || '').trim();
      if (!url) {
        setBoxMsg('#cp-oauth-status', 'Paste the callback URL first.', 'text-danger');
        return;
      }
      setBoxMsg('#cp-oauth-status', 'Submitting callback...', 'text-muted');
      mgmtCall('POST', 'oauth_callback', { redirect_url: url }, function (d) {
        if (d && d.ok) {
          setBoxMsg('#cp-oauth-status', 'Callback accepted.', 'text-success');
          if (state.oauth.state) startOauthPolling();
          setTimeout(loadCredentials, 1500);
        } else {
          setBoxMsg('#cp-oauth-status', 'Callback failed: ' + mgmtErr(d), 'text-danger');
        }
      });
    });
    $('#cp-btn-cli-login').click(function () {
      const provider = $('#cp-oauth-provider').val();
      if (!provider) return;
      setBoxMsg('#cp-cli-login-status', 'Running CLI login helper...', 'text-muted');
      ajaxCall('/api/cliproxyapi/service/oauth_login', { provider: provider }, function (d) {
        if (d && d.ok) {
          $('#cp-cli-login-output').text(d.output || 'CLI login started.');
          setBoxMsg('#cp-cli-login-status', 'CLI login helper started.', 'text-success');
          setTimeout(function () { loadCliLoginLog(); loadCredentials(); }, 1500);
        } else {
          setBoxMsg('#cp-cli-login-status', 'CLI helper failed: ' + (d && d.error || 'error'), 'text-danger');
        }
      });
    });
    $('#cp-btn-cli-login-refresh').click(function () { loadCliLoginLog(); });
    $('#cp-btn-creds-refresh').click(function () { loadCredentials(); });
    $('#cp-btn-creds-refresh-all').click(function () {
      setBoxMsg('#cp-creds-msg', 'Refreshing all OAuth credentials...', 'text-muted');
      mgmtCall('POST', 'credential_refresh', {}, function (d) {
        if (d && d.ok) { setBoxMsg('#cp-creds-msg', 'Refresh-all requested.', 'text-success'); setTimeout(loadCredentials, 1500); }
        else setBoxMsg('#cp-creds-msg', 'Refresh all failed: ' + mgmtErr(d), 'text-danger');
      });
    });
    $('#cp-btn-creds-delete-all').click(function () {
      if (!window.confirm('Delete ALL on-disk credential JSON files? Runtime-only entries are untouched.')) return;
      mgmtCall('POST', 'credential_delete_all', {}, function (d) {
        if (d && d.ok) { setBoxMsg('#cp-creds-msg', 'Deleted all credential files.', 'text-success'); loadCredentials(); loadStats(); }
        else setBoxMsg('#cp-creds-msg', 'Delete all failed: ' + mgmtErr(d), 'text-danger');
      });
    });
    $('#cp-btn-cred-upload').click(function () {
      const name = ($('#cp-cred-upload-name').val() || '').trim();
      const content = $('#cp-cred-upload-content').val() || '';
      if (!name || !/^[^\/\\\r\n]+\.json$/.test(name)) {
        setBoxMsg('#cp-cred-upload-msg', 'Enter a single .json filename.', 'text-danger');
        return;
      }
      const parsed = parseJson(content);
      if (!parsed.ok) {
        setBoxMsg('#cp-cred-upload-msg', 'Content is not valid JSON.', 'text-danger');
        return;
      }
      setBoxMsg('#cp-cred-upload-msg', 'Uploading...', 'text-muted');
      mgmtCall('POST', 'credential_upload', { name: name, content: content }, function (d) {
        if (d && d.ok) {
          setBoxMsg('#cp-cred-upload-msg', 'Uploaded ' + name + '.', 'text-success');
          $('#cp-cred-upload-content').val('');
          loadCredentials();
        } else {
          setBoxMsg('#cp-cred-upload-msg', 'Upload failed: ' + mgmtErr(d), 'text-danger');
        }
      });
    });
    $('#cp-btn-vertex-import').click(function () {
      const content = $('#cp-vertex-content').val() || '';
      const filename = ($('#cp-vertex-filename').val() || 'service-account.json').trim();
      const location = ($('#cp-vertex-location').val() || '').trim();
      if (!parseJson(content).ok) {
        setBoxMsg('#cp-vertex-msg', 'Service account content is not valid JSON.', 'text-danger');
        return;
      }
      setBoxMsg('#cp-vertex-msg', 'Importing...', 'text-muted');
      mgmtCall('POST', 'oauth_import_vertex', { content: content, filename: filename, location: location }, function (d) {
        if (d && d.ok) {
          setBoxMsg('#cp-vertex-msg', 'Vertex service account imported.', 'text-success');
          $('#cp-vertex-content').val('');
          loadCredentials();
        } else {
          setBoxMsg('#cp-vertex-msg', 'Import failed: ' + mgmtErr(d), 'text-danger');
        }
      });
    });
  }
  function loadCliLoginLog() {
    if (!$('#cp-cli-login-output').length) return;
    ajaxGet('/api/cliproxyapi/service/logs', { target: 'oauth', lines: 120 }, function (d) {
      $('#cp-cli-login-output').text((d && d.logs) ? d.logs : 'No CLI OAuth login log yet.');
    });
  }

  // Advanced config page
  if ($('#cp-config-yaml').length || $('#cp-config-path').length) {
    $('#cp-advanced-warning').html(
      '<strong>Advanced v8 Management API console.</strong> Changes are written to the running config file and hot-reloaded by the proxy. ' +
      '<span id="cp-adv-mode-hint"></span>'
    );
    function loadYaml() {
      setBoxMsg('#cp-yaml-msg', 'Loading config.yaml...', 'text-muted');
      mgmtCall('GET', 'config_yaml', {}, function (d) {
        if (d && d.ok) {
          $('#cp-config-yaml').val(d.result || '');
          setBoxMsg('#cp-yaml-msg', 'Loaded running config.yaml.', 'text-success');
        } else {
          setBoxMsg('#cp-yaml-msg', 'Load failed: ' + mgmtErr(d), 'text-danger');
        }
      });
    }
    $('#cp-btn-yaml-load').click(loadYaml);
    $('#cp-btn-yaml-save').click(function () {
      const yaml = $('#cp-config-yaml').val() || '';
      if (!yaml.trim()) {
        setBoxMsg('#cp-yaml-msg', 'YAML body is empty.', 'text-danger');
        return;
      }
      if (!window.confirm('Replace the running config.yaml with the editor content?')) return;
      setBoxMsg('#cp-yaml-msg', 'Saving YAML...', 'text-muted');
      mgmtCall('POST', 'config_yaml_save', { yaml: yaml }, function (d) {
        if (d && d.ok) {
          setBoxMsg('#cp-yaml-msg', 'Config YAML saved and hot-reloaded.', 'text-success');
          loadManagementStatus();
        } else {
          setBoxMsg('#cp-yaml-msg', 'Save failed: ' + mgmtErr(d), 'text-danger');
        }
      });
    });
    $('#cp-btn-yaml-download').click(function () {
      const text = $('#cp-config-yaml').val() || '';
      if (!text) return;
      const blob = new Blob([text], { type: 'application/yaml' });
      const a = document.createElement('a');
      a.href = URL.createObjectURL(blob);
      a.download = 'config.yaml';
      document.body.appendChild(a);
      a.click();
      document.body.removeChild(a);
    });
    $('#cp-btn-config-send').click(function () {
      const path = ($('#cp-config-path').val() || '').trim();
      const method = $('#cp-config-method').val() || 'GET';
      const body = $('#cp-config-body').val() || '';
      if (!path) {
        setBoxMsg('#cp-config-msg', 'Enter a config path.', 'text-danger');
        return;
      }
      if (method === 'GET') {
        mgmtCall('GET', 'config_get', { path: path }, function (d) {
          if (d && d.ok) {
            setBoxMsg('#cp-config-msg', 'GET ok.', 'text-success');
            $('#cp-config-result').text(pretty(d.result));
          } else {
            setBoxMsg('#cp-config-msg', 'GET failed: ' + mgmtErr(d), 'text-danger');
            $('#cp-config-result').text(pretty(d || {}));
          }
        });
      } else {
        if (method !== 'DELETE' && !parseJson(body).ok) {
          setBoxMsg('#cp-config-msg', 'Body must be valid JSON (v8 raw value).', 'text-danger');
          return;
        }
        mgmtCall('POST', 'config_set', { path: path, method: method, body: body }, function (d) {
          if (d && d.ok) {
            setBoxMsg('#cp-config-msg', method + ' ok.', 'text-success');
            $('#cp-config-result').text(pretty(d.result));
          } else {
            setBoxMsg('#cp-config-msg', method + ' failed: ' + mgmtErr(d), 'text-danger');
            $('#cp-config-result').text(pretty(d || {}));
          }
        });
      }
    });
    function loadPlugins() {
      setBoxMsg('#cp-plugins-msg', 'Loading plugins...', 'text-muted');
      mgmtCall('GET', 'plugins', {}, function (d) {
        const $tb = $('#cp-plugins-tbody').empty();
        if (!d || !d.ok) {
          $tb.append($('<tr></tr>').append($('<td colspan="6" class="text-danger"></td>').text('Load failed: ' + mgmtErr(d))));
          return;
        }
        const r = d.result || {};
        const list = Array.isArray(r.plugins) ? r.plugins : [];
        setBoxMsg('#cp-plugins-msg', 'Loaded ' + list.length + ' plugin(s). plugins_enabled=' + (r.plugins_enabled ? 'true' : 'false') + ', dir=' + (r.plugins_dir || '-'), 'text-success');
        if (!list.length) {
          $tb.append($('<tr></tr>').append($('<td colspan="6"></td>').text('No plugins discovered.')));
          return;
        }
        list.forEach(function (p) {
          const meta = p.metadata || {};
          const $tr = $('<tr></tr>');
          $tr.append($('<td></td>').text(p.id || meta.name || '?'));
          $tr.append($('<td></td>').text(p.effective_enabled ? 'yes' : 'no'));
          $tr.append($('<td></td>').text(p.registered ? 'yes' : 'no'));
          $tr.append($('<td></td>').text(meta.version || p.version || '-'));
          $tr.append($('<td class="cp-wrap"></td>').text(p.path || '-'));
          $tr.append($('<td></td>').append(
            $('<button type="button" class="btn btn-xs btn-danger cp-plugin-delete"></button>').text('Delete').attr('data-id', p.id || '')
          ));
          $tb.append($tr);
        });
        $('.cp-plugin-delete').off('click').on('click', function () {
          const id = $(this).data('id');
          if (!id || !window.confirm('Delete plugin ' + id + ' and its saved config?')) return;
          mgmtCall('POST', 'plugin_delete', { id: id }, function (r2) {
            if (r2 && r2.ok) { setBoxMsg('#cp-plugins-msg', 'Deleted plugin ' + id + '.', 'text-success'); loadPlugins(); }
            else setBoxMsg('#cp-plugins-msg', 'Delete failed: ' + mgmtErr(r2), 'text-danger');
          });
        });
      });
    }
    function loadPluginStore() {
      setBoxMsg('#cp-plugins-msg', 'Loading plugin store...', 'text-muted');
      mgmtCall('GET', 'plugin_store', {}, function (d) {
        const $tb = $('#cp-store-tbody').empty();
        if (!d || !d.ok) {
          $tb.append($('<tr></tr>').append($('<td colspan="5" class="text-danger"></td>').text('Store load failed: ' + mgmtErr(d))));
          return;
        }
        const r = d.result || {};
        const list = Array.isArray(r.plugins) ? r.plugins : [];
        setBoxMsg('#cp-plugins-msg', 'Store listed ' + list.length + ' plugin(s).', 'text-success');
        if (!list.length) {
          $tb.append($('<tr></tr>').append($('<td colspan="5"></td>').text('No store plugins.')));
          return;
        }
        list.forEach(function (p) {
          const $tr = $('<tr></tr>');
          $tr.append($('<td></td>').text((p.name || p.id || '?') + ' (' + (p.id || '') + ')'));
          $tr.append($('<td></td>').text(p.version || '-'));
          $tr.append($('<td></td>').text((p.source_name || p.source_id || '-') + (p.auth_required ? ' · auth' : '')));
          $tr.append($('<td></td>').text(p.installed ? 'yes' + (p.installed_version ? ' (' + p.installed_version + ')' : '') : 'no'));
          $tr.append($('<td></td>').append(
            $('<button type="button" class="btn btn-xs btn-primary cp-plugin-install"></button>')
              .text(p.update_available ? 'Update' : 'Install')
              .attr('data-id', p.id || '').attr('data-source', p.source_id || '')
          ));
          $tb.append($tr);
        });
        $('.cp-plugin-install').off('click').on('click', function () {
          const id = $(this).data('id');
          const source = $(this).data('source');
          if (!id || !window.confirm('Install/update plugin ' + id + '? Store plugins execute code in the proxy process.')) return;
          setBoxMsg('#cp-plugins-msg', 'Installing ' + id + '...', 'text-muted');
          mgmtCall('POST', 'plugin_install', { id: id, source: source }, function (r2) {
            if (r2 && r2.ok) { setBoxMsg('#cp-plugins-msg', 'Installed ' + id + '.', 'text-success'); loadPlugins(); }
            else setBoxMsg('#cp-plugins-msg', 'Install failed: ' + mgmtErr(r2), 'text-danger');
          });
        });
      });
    }
    $('#cp-btn-plugins-refresh').click(loadPlugins);
    $('#cp-btn-store-refresh').click(loadPluginStore);
    loadManagementStatus();
  }

  // Settings page
  if ($('#frm_general').length) {
    mapDataToFormUI({ 'frm_general': '/api/cliproxyapi/general/get' }).done(function () {
      formatTokenizersUI();
      $('.selectpicker').selectpicker('refresh');
      applySettingsCaps(state.caps);
      const $key = $('#general\\.management_secret_key');
      if ($key.length && !$('#cp-gen-mgmt-key').length) {
        const $btn = $('<button type="button" class="btn btn-xs btn-default" id="cp-gen-mgmt-key" style="margin-top:4px;"></button>')
          .html('<i class="fa fa-key"></i> Generate Management Key');
        $key.closest('td').append($btn);
        $btn.click(function () {
          $key.val(randomKey('cpa_mgmt_'));
          setBoxMsg('#cp-settings-msg', 'Management key generated — click Save & Apply.', 'text-success');
        });
      }
    });
    function saveSettings(apply) {
      const $sm = $('#cp-settings-msg');
      $sm.text('Saving...').removeClass('text-danger text-success text-warning').addClass('text-muted');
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
          setTimeout(function () { loadStats(); loadManagementStatus(); }, 900);
        });
      });
    }
    $('#cp-btn-save-general').click(function () { saveSettings(false); });
    $('#cp-btn-save-apply').click(function () { saveSettings(true); });
    $('#cp-btn-settings-health').click(function () {
      const $sm = $('#cp-settings-msg');
      $sm.text('Testing endpoint...').removeClass('text-danger text-success').addClass('text-muted');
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

  // Diagnostics page
  if ($('#cp-log-service').length) {
    function loadLog(target) {
      const $el = $('#cp-log-' + target);
      if (!$el.length) return;
      ajaxGet('/api/cliproxyapi/service/logs', { target: target, lines: 200 }, function (d) {
        $el.text((d && d.logs) ? d.logs : 'No log output.');
      });
    }
    $('.cp-refresh-log').click(function () { loadLog($(this).data('target')); });
    $('#cp-btn-diag-refresh').click(function () {
      loadStats();
      loadManagementStatus();
      ['service', 'oauth', 'file'].forEach(loadLog);
    });
    $('#cp-btn-applogs').click(function () {
      setBoxMsg('#cp-status-msg', 'Fetching app logs...', 'text-muted');
      mgmtCall('GET', 'app_logs', { limit: 200 }, function (d) {
        if (d && d.ok) {
          const r = d.result || {};
          const lines = Array.isArray(r.lines) ? r.lines : [];
          const meta = 'line-count=' + (r['line-count'] != null ? r['line-count'] : lines.length) +
            (r['latest-timestamp'] ? ' latest=' + r['latest-timestamp'] : '');
          $('#cp-applogs-result').text((lines.length ? lines.join('\n') : 'No log lines returned.') + '\n\n[' + meta + ']');
        } else {
          $('#cp-applogs-result').text('App logs unavailable: ' + mgmtErr(d));
        }
      });
    });
    $('#cp-btn-applogs-clear').click(function () {
      if (!window.confirm('Clear rotated/application log files?')) return;
      mgmtCall('POST', 'app_logs_clear', {}, function (d) {
        setBoxMsg('#cp-status-msg', d && d.ok ? 'App logs cleared.' : ('Clear failed: ' + mgmtErr(d)),
          d && d.ok ? 'text-success' : 'text-danger');
      });
    });
    $('#cp-btn-usage').click(function () {
      mgmtCall('GET', 'usage_api_keys', {}, function (d) {
        if (d && d.ok) {
          $('#cp-usage-result').text(pretty(d.result));
        } else {
          $('#cp-usage-result').text('Usage unavailable: ' + mgmtErr(d));
        }
      });
    });
    $('#cp-btn-errorlogs').click(function () {
      mgmtCall('GET', 'error_logs', {}, function (d) {
        if (d && d.ok) {
          $('#cp-errorlogs-result').text(pretty(d.result));
        } else {
          $('#cp-errorlogs-result').text('Error log list unavailable: ' + mgmtErr(d));
        }
      });
    });
    ['service', 'oauth', 'file'].forEach(loadLog);
  }

  // Global init
  loadStats();
  loadManagementStatus();
});
</script>
