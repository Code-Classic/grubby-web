import { useState, useEffect } from 'react';
import { useToast } from '../components/Toast';
import { getProfile, updateProfile, getGithubAuthUrl, disconnectGithub, ApiError } from '../api/brdApi';

const STORAGE_KEY = 'grubby:api-base-url';

function getStored() {
  return (
    localStorage.getItem(STORAGE_KEY) ||
    import.meta.env.VITE_API_BASE_URL ||
    'http://localhost:8080'
  );
}

export default function Settings() {
  const toast = useToast();
  const [apiUrl, setApiUrl] = useState(getStored);
  const [testResult, setTestResult] = useState(null);
  const [testing, setTesting] = useState(false);

  const [profile, setProfile] = useState(null);
  const [profileLoading, setProfileLoading] = useState(true);
  const [slackUrl, setSlackUrl] = useState('');
  const [savingProfile, setSavingProfile] = useState(false);
  const [githubLoading, setGithubLoading] = useState(false);

  useEffect(() => {
    getProfile()
      .then(p => { setProfile(p); setSlackUrl(p.slackWebhookUrl ?? ''); })
      .catch(() => {/* not logged in or network error */})
      .finally(() => setProfileLoading(false));
  }, []);

  function save() {
    const url = apiUrl.replace(/\/+$/, '');
    localStorage.setItem(STORAGE_KEY, url);
    toast('Settings saved — reload the page to apply the new API URL', 'success');
  }

  async function testConnection() {
    setTesting(true);
    setTestResult(null);
    try {
      const url = apiUrl.replace(/\/+$/, '');
      const res = await fetch(`${url}/actuator/health`, { signal: AbortSignal.timeout(5000) });
      setTestResult(res.ok ? 'ok' : 'error');
    } catch {
      setTestResult('error');
    } finally {
      setTesting(false);
    }
  }

  async function saveSlack() {
    setSavingProfile(true);
    try {
      const updated = await updateProfile({ slackWebhookUrl: slackUrl });
      setProfile(updated);
      toast('Slack webhook saved', 'success');
    } catch (e) {
      toast(e instanceof ApiError ? e.message : 'Failed to save', 'error');
    } finally {
      setSavingProfile(false);
    }
  }

  async function connectGithub() {
    setGithubLoading(true);
    try {
      const url = await getGithubAuthUrl();
      window.location.href = url;
    } catch (e) {
      toast(e instanceof ApiError ? e.message : 'Failed to get GitHub auth URL', 'error');
      setGithubLoading(false);
    }
  }

  async function handleDisconnectGithub() {
    setGithubLoading(true);
    try {
      await disconnectGithub();
      setProfile(p => ({ ...p, githubConnected: false, githubLogin: null }));
      toast('GitHub account disconnected', 'success');
    } catch (e) {
      toast(e instanceof ApiError ? e.message : 'Failed to disconnect', 'error');
    } finally {
      setGithubLoading(false);
    }
  }

  return (
    <>
      <div className="topbar">
        <div>
          <div className="page-title">Settings</div>
          <div className="page-sub">Configure your Grubby instance connection and integrations</div>
        </div>
      </div>

      <div className="content">
        <div style={{ maxWidth: 600 }}>

          {/* GitHub Connected Account */}
          <div className="panel" style={{ padding: 24, marginBottom: 20 }}>
            <div style={{ fontSize: 14, fontWeight: 700, marginBottom: 18, paddingBottom: 14, borderBottom: '1px solid var(--border)' }}>
              GitHub Account
            </div>
            {profileLoading ? (
              <span style={{ color: 'var(--dimmed)', fontSize: 13 }}>Loading…</span>
            ) : profile?.githubConnected ? (
              <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
                <div>
                  <span style={{ fontSize: 13, color: 'var(--success)', fontWeight: 600 }}>Connected</span>
                  {profile.githubLogin && (
                    <span style={{ fontSize: 12, color: 'var(--dimmed)', marginLeft: 8 }}>@{profile.githubLogin}</span>
                  )}
                  <div style={{ fontSize: 12, color: 'var(--dimmed)', marginTop: 4 }}>
                    Private repositories will be accessed using your GitHub token instead of a manual PAT.
                  </div>
                </div>
                <button className="btn btn-ghost btn-sm" onClick={handleDisconnectGithub} disabled={githubLoading}
                  style={{ color: 'var(--danger)' }}>
                  {githubLoading ? 'Disconnecting…' : 'Disconnect'}
                </button>
              </div>
            ) : (
              <div>
                <div style={{ fontSize: 13, color: 'var(--dimmed)', marginBottom: 12 }}>
                  Connect your GitHub account so Grubby can access private repositories without a manual token.
                </div>
                <button className="btn btn-primary btn-sm" onClick={connectGithub} disabled={githubLoading}>
                  {githubLoading ? <><span className="spinner" /> Redirecting…</> : 'Connect GitHub'}
                </button>
              </div>
            )}
          </div>

          {/* Slack Webhook */}
          <div className="panel" style={{ padding: 24, marginBottom: 20 }}>
            <div style={{ fontSize: 14, fontWeight: 700, marginBottom: 18, paddingBottom: 14, borderBottom: '1px solid var(--border)' }}>
              Slack Notifications
            </div>
            <div className="field" style={{ marginBottom: 14 }}>
              <label>Incoming Webhook URL</label>
              <input
                type="url"
                value={slackUrl}
                onChange={e => setSlackUrl(e.target.value)}
                placeholder="https://hooks.slack.com/services/…"
                disabled={profileLoading}
              />
              <span className="hint">
                Get this from your Slack app's Incoming Webhooks section. Leave blank to disable notifications.
              </span>
            </div>
            <button className="btn btn-primary btn-sm" onClick={saveSlack} disabled={savingProfile || profileLoading}>
              {savingProfile ? <><span className="spinner" /> Saving…</> : 'Save Webhook'}
            </button>
          </div>

          {/* API Connection */}
          <div className="panel" style={{ padding: 24, marginBottom: 20 }}>
            <div style={{ fontSize: 14, fontWeight: 700, marginBottom: 18, paddingBottom: 14, borderBottom: '1px solid var(--border)' }}>
              Backend Connection
            </div>
            <div className="field" style={{ marginBottom: 16 }}>
              <label>API Base URL</label>
              <input
                type="url"
                value={apiUrl}
                onChange={e => setApiUrl(e.target.value)}
                placeholder="http://localhost:8080"
              />
              <span className="hint">
                The URL of your running Spring Boot backend. Change this if you deploy Grubby to a server.
              </span>
            </div>
            <div style={{ display: 'flex', gap: 10, alignItems: 'center' }}>
              <button className="btn btn-primary btn-sm" onClick={save}>Save</button>
              <button className="btn btn-ghost btn-sm" onClick={testConnection} disabled={testing}>
                {testing ? <><span className="spinner" /> Testing…</> : 'Test Connection'}
              </button>
              {testResult === 'ok' && (
                <span style={{ fontSize: 12, color: 'var(--success)', fontFamily: 'var(--mono)' }}>Connected</span>
              )}
              {testResult === 'error' && (
                <span style={{ fontSize: 12, color: 'var(--danger)', fontFamily: 'var(--mono)' }}>Unreachable</span>
              )}
            </div>
          </div>

          {/* Endpoints reference */}
          <div className="panel" style={{ padding: 24, marginBottom: 20 }}>
            <div style={{ fontSize: 14, fontWeight: 700, marginBottom: 14, paddingBottom: 14, borderBottom: '1px solid var(--border)' }}>
              API Endpoints
            </div>
            {[
              { method: 'POST', path: '/api/v1/brd/generate',           desc: 'Submit a new BRD generation job' },
              { method: 'GET',  path: '/api/v1/brd/:id/status',         desc: 'Poll job progress and stage' },
              { method: 'GET',  path: '/api/v1/brd/:id/preview',        desc: 'Fetch BRD markdown content' },
              { method: 'GET',  path: '/api/v1/brd/:id/download',       desc: 'Download PDF / DOCX / MD' },
              { method: 'POST', path: '/api/v1/brd/:id/push/confluence', desc: 'Push BRD to Confluence' },
              { method: 'GET',  path: '/actuator/health',               desc: 'Backend health check' },
              { method: 'GET',  path: '/swagger-ui.html',               desc: 'Swagger UI (interactive docs)' },
            ].map(e => (
              <div key={e.path} style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 10 }}>
                <span className={`method-tag method-${e.method}`}>{e.method}</span>
                <code style={{ fontFamily: 'var(--mono)', fontSize: 11.5, color: 'var(--muted)', flex: 1 }}>{e.path}</code>
                <span style={{ fontSize: 12, color: 'var(--dimmed)' }}>{e.desc}</span>
              </div>
            ))}
          </div>

          {/* About */}
          <div className="panel" style={{ padding: 24 }}>
            <div style={{ fontSize: 14, fontWeight: 700, marginBottom: 14, paddingBottom: 14, borderBottom: '1px solid var(--border)' }}>
              About Grubby
            </div>
            {[
              { label: 'Frontend',  value: 'React 18 + Vite' },
              { label: 'Backend',   value: 'Spring Boot 3 / Java 17' },
              { label: 'AI Models', value: 'GPT-4o-mini · GPT-4o · Claude Haiku / Sonnet / Opus' },
              { label: 'Analysis',  value: 'JavaParser AST · Python · TypeScript · Go (heuristic)' },
              { label: 'Outputs',   value: 'PDF (iText7) · DOCX (Apache POI) · Markdown' },
              { label: 'Push',      value: 'JIRA · Linear · Confluence · Slack' },
            ].map(row => (
              <div key={row.label} style={{ display: 'flex', gap: 16, marginBottom: 10, fontSize: 13 }}>
                <span style={{ color: 'var(--muted)', width: 90, flexShrink: 0 }}>{row.label}</span>
                <span style={{ fontFamily: 'var(--mono)', color: 'var(--text)' }}>{row.value}</span>
              </div>
            ))}
          </div>

        </div>
      </div>
    </>
  );
}
