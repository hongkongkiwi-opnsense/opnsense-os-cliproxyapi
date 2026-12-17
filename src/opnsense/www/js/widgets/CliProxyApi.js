/*
 * OPNsense Dashboard Widget for os-cliproxyapi
 */

const esc = (v) => $('<div>').text(v == null ? '' : String(v)).html();

const injectStyles = () => {
    if (document.getElementById('cpa-widget-styles')) return;
    const style = document.createElement('style');
    style.id = 'cpa-widget-styles';
    style.textContent = `
        .cpa-w-root { container-type: inline-size; min-width: 0; overflow: hidden; padding: 10px 12px 12px; display: flex; flex-direction: column; gap: 10px; font-variant-numeric: tabular-nums; }
        .cpa-w-top { display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 8px; }
        .cpa-w-pill { display: inline-flex; align-items: center; gap: 5px; padding: 3px 9px; border-radius: 999px; font-size: 11.5px; font-weight: 600; line-height: 1.3; white-space: nowrap; }
        .cpa-w-pill.ok { background: rgba(34, 197, 94, 0.16); color: #22c55e; border: 1px solid rgba(34, 197, 94, 0.38); }
        .cpa-w-pill.warn { background: rgba(245, 158, 11, 0.16); color: #f59e0b; border: 1px solid rgba(245, 158, 11, 0.40); }
        .cpa-w-pill.err { background: rgba(239, 68, 68, 0.16); color: #ef4444; border: 1px solid rgba(239, 68, 68, 0.40); }
        .cpa-w-pill.info { background: rgba(56, 189, 248, 0.16); color: #38bdf8; border: 1px solid rgba(56, 189, 248, 0.38); }
        .cpa-w-pill.muted { background: rgba(148, 163, 184, 0.12); color: #9ca3af; border: 1px solid rgba(148, 163, 184, 0.28); }
        .cpa-w-dot { width: 7px; height: 7px; border-radius: 50%; flex-shrink: 0; background: currentColor; }
        .cpa-w-dot.glow { box-shadow: 0 0 0 3px rgba(34, 197, 94, 0.22); }
        .cpa-w-dot.err.glow { box-shadow: 0 0 0 3px rgba(239, 68, 68, 0.24); }
        .cpa-w-kpis { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 8px; padding-top: 8px; border-top: 1px solid rgba(148, 163, 184, 0.18); }
        @container (max-width: 340px) { .cpa-w-kpis { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
        @container (max-width: 220px) { .cpa-w-kpis { grid-template-columns: 1fr; } }
        .cpa-w-kpi { display: flex; flex-direction: column; gap: 4px; min-width: 0; }
        .cpa-w-kpi-label { font-size: 10.5px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.05em; opacity: 0.65; }
        .cpa-w-mono { font-family: ui-monospace, SFMono-Regular, Menlo, monospace; font-size: 11.5px; word-break: break-all; }
        .cpa-w-empty { text-align: center; padding: 14px 10px; opacity: 0.75; font-size: 12.5px; }
    `;
    document.head.appendChild(style);
};

export default class CliProxyApi extends BaseTableWidget {
    constructor() {
        super();
        this.tickTimeout = 15;
        this._lastData = null;
        this._retryCount = 0;
    }

    getGridOptions() {
        return {
            minW: 4,
            sizeToContent: 290
        };
    }

    getMarkup() {
        injectStyles();
        const $container = $('<div class="cpa-w-root" id="cliproxyapi-widget-body"></div>');
        $container.html('<div class="cpa-w-empty">Loading...</div>');
        return $container;
    }

    async onWidgetTick() {
        const $root = $('#cliproxyapi-widget-body');
        let data = null;
        try {
            data = await this.ajaxCall('/api/cliproxyapi/service/stats');
        } catch (_e) {
            data = null;
        }
        if (!data || !data.ok) {
            if (this._lastData) {
                return;
            }
            if (!this._retryCount) {
                this._retryCount = 1;
                setTimeout(() => { this.onWidgetTick(); }, 800);
                return;
            }
            if (this._retryCount === 1) {
                this._retryCount = 2;
                setTimeout(() => { this.onWidgetTick(); }, 2000);
                return;
            }
            $root.html(`<div class="cpa-w-empty"><span class="cpa-w-pill muted"><span class="cpa-w-dot"></span>${esc(this.translations.unavailable || 'Unavailable')}</span></div>`);
            return;
        }
        this._retryCount = 0;
        this._lastData = data;

        const runningPill = data.running
            ? `<span class="cpa-w-pill ok"><span class="cpa-w-dot glow"></span>${esc(this.translations.running || 'Running')}</span>`
            : (data.enabled === false
                ? `<span class="cpa-w-pill muted"><span class="cpa-w-dot"></span>${esc(this.translations.disabled || 'Disabled')}</span>`
                : `<span class="cpa-w-pill err"><span class="cpa-w-dot err glow"></span>${esc(this.translations.stopped || 'Stopped')}</span>`);
        const variantPill = `<span class="cpa-w-pill info">${esc(data.variant_label || data.variant || '-')}</span>`;

        $root.html(`
            <div class="cpa-w-top">
                ${runningPill}
                ${variantPill}
            </div>
            <div class="cpa-w-kpis">
                <div class="cpa-w-kpi">
                    <span class="cpa-w-kpi-label">${esc(this.translations.endpoint || 'Endpoint')}</span>
                    <span class="cpa-w-mono">${esc(data.endpoint || '-')}</span>
                </div>
                <div class="cpa-w-kpi">
                    <span class="cpa-w-kpi-label">${esc(this.translations.keys || 'Client Keys')}</span>
                    <span class="cpa-w-pill ${Number(data.client_keys || 0) > 0 ? 'ok' : 'warn'}">${Number(data.client_keys || 0)}</span>
                </div>
                <div class="cpa-w-kpi">
                    <span class="cpa-w-kpi-label">${esc(this.translations.authfiles || 'Auth Files')}</span>
                    <span class="cpa-w-pill ${Number(data.auth_files || 0) > 0 ? 'ok' : 'muted'}">${Number(data.auth_files || 0)}</span>
                </div>
            </div>
        `);
    }
}
