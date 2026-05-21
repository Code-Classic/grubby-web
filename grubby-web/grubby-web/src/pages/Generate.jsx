import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { generateBrd, ApiError } from '../api/brdApi';
import { useBrdHistory } from '../hooks/useBrdHistory';
import { useToast } from '../components/Toast';

const PROJECT_TYPES = [
  'Auto-detect',
  'Spring Boot / Java',
  'Node.js / Express',
  'Node.js / NestJS',
  'Python / FastAPI',
  'Python / Django',
  'Go',
  'Ruby on Rails',
];

const AI_MODELS = [
  { value: '', label: 'Server default' },
  { value: 'gpt-4o-mini', label: 'GPT-4o Mini (OpenAI)' },
  { value: 'gpt-4o', label: 'GPT-4o (OpenAI)' },
  { value: 'claude-haiku-4-5', label: 'Claude Haiku 4.5 (Anthropic)' },
  { value: 'claude-sonnet-4-6', label: 'Claude Sonnet 4.6 (Anthropic)' },
  { value: 'claude-opus-4-7', label: 'Claude Opus 4.7 (Anthropic)' },
];

function validate(form) {
  const errors = {};
  if (!form.repoUrl.trim()) {
    errors.repoUrl = 'Repository URL is required';
  } else {
    try {
      const u = new URL(form.repoUrl.trim());
      if (!['http:', 'https:', 'git:'].includes(u.protocol)) {
        errors.repoUrl = 'Enter a valid URL (https:// or git://)';
      }
    } catch {
      errors.repoUrl = 'Enter a valid URL (https:// or git://)';
    }
  }
  return errors;
}

export default function Generate() {
  const navigate = useNavigate();
  const { addEntry } = useBrdHistory();
  const toast = useToast();

  const [form, setForm] = useState({
    repoUrl: '',
    branch: '',
    commitSha: '',
    featureContext: '',
    projectType: 'Auto-detect',
    authToken: '',
    forceReanalyze: false,
    aiModel: '',
    slackWebhookUrl: '',
  });
  const [errors, setErrors] = useState({});
  const [loading, setLoading] = useState(false);

  function set(key, value) {
    setForm(f => ({ ...f, [key]: value }));
    if (errors[key]) setErrors(e => ({ ...e, [key]: undefined }));
  }

  async function handleSubmit(e) {
    e.preventDefault();
    const errs = validate(form);
    if (Object.keys(errs).length) { setErrors(errs); return; }

    setLoading(true);
    try {
      const req = {
        repoUrl: form.repoUrl.trim(),
        branch:         form.branch.trim()      || undefined,
        commitSha:      form.commitSha.trim()   || undefined,
        featureContext: form.featureContext.trim() || undefined,
        projectType:    form.projectType !== 'Auto-detect' ? form.projectType : undefined,
        authType:       form.authToken.trim() ? 'token' : 'none',
        authToken:      form.authToken.trim() || undefined,
        forceReanalyze: form.forceReanalyze,
        aiModel:        form.aiModel || undefined,
        slackWebhookUrl: form.slackWebhookUrl.trim() || undefined,
      };
      const res = await generateBrd(req);
      addEntry(res.requestId, form.repoUrl, form.branch || undefined, form.featureContext || undefined);
      toast('BRD job queued successfully!', 'success');
      navigate(`/brds/${res.requestId}`);
    } catch (err) {
      const msg = err instanceof ApiError ? err.message : 'Failed to submit. Is the backend running?';
      toast(msg, 'error');
    } finally {
      setLoading(false);
    }
  }

  return (
    <>
      <div className="topbar">
        <div>
          <div className="page-title">Generate BRD</div>
          <div className="page-sub">AI-powered Business Requirements Document from your codebase</div>
        </div>
      </div>

      <div className="content">
        <div style={{ maxWidth: 720 }}>
          <form onSubmit={handleSubmit}>
            <div className="panel" style={{ padding: 28 }}>

              {/* Repository */}
              <div className="form-section">
                <div className="form-section-title">Repository</div>
                <div className="form-grid full" style={{ marginBottom: 16 }}>
                  <div className="field">
                    <label>Repository URL *</label>
                    <input
                      type="url"
                      placeholder="https://github.com/org/repo"
                      value={form.repoUrl}
                      onChange={e => set('repoUrl', e.target.value)}
                      className={errors.repoUrl ? 'error-input' : ''}
                    />
                    {errors.repoUrl && <span className="error-text">{errors.repoUrl}</span>}
                  </div>
                </div>
                <div className="form-grid">
                  <div className="field">
                    <label>Branch <span style={{ color: 'var(--dimmed)', fontWeight: 400, textTransform: 'none' }}>(optional)</span></label>
                    <input
                      type="text"
                      placeholder="main"
                      value={form.branch}
                      onChange={e => set('branch', e.target.value)}
                    />
                  </div>
                  <div className="field">
                    <label>Commit SHA <span style={{ color: 'var(--dimmed)', fontWeight: 400, textTransform: 'none' }}>(optional)</span></label>
                    <input
                      type="text"
                      placeholder="abc1234…"
                      value={form.commitSha}
                      onChange={e => set('commitSha', e.target.value)}
                      style={{ fontFamily: 'var(--mono)', fontSize: 12 }}
                    />
                  </div>
                  <div className="field">
                    <label>Project Type</label>
                    <select value={form.projectType} onChange={e => set('projectType', e.target.value)}>
                      {PROJECT_TYPES.map(t => <option key={t}>{t}</option>)}
                    </select>
                  </div>
                  <div className="field">
                    <label>AI Model</label>
                    <select value={form.aiModel} onChange={e => set('aiModel', e.target.value)}>
                      {AI_MODELS.map(m => <option key={m.value} value={m.value}>{m.label}</option>)}
                    </select>
                    <span className="hint">Claude models require a Claude API key on the server</span>
                  </div>
                  <div className="field">
                    <label>Slack Webhook <span style={{ color: 'var(--dimmed)', fontWeight: 400, textTransform: 'none' }}>(optional)</span></label>
                    <input
                      type="url"
                      placeholder="https://hooks.slack.com/services/…"
                      value={form.slackWebhookUrl}
                      onChange={e => set('slackWebhookUrl', e.target.value)}
                      autoComplete="off"
                    />
                    <span className="hint">Get a notification in Slack when the BRD is ready. Configure a default in Settings.</span>
                  </div>
                  <div className="field">
                    <label>Auth Token <span style={{ color: 'var(--dimmed)', fontWeight: 400, textTransform: 'none' }}>(private repos)</span></label>
                    <input
                      type="password"
                      placeholder="ghp_…"
                      value={form.authToken}
                      onChange={e => set('authToken', e.target.value)}
                      autoComplete="off"
                    />
                    <span className="hint">Never stored permanently</span>
                  </div>
                </div>
              </div>

              {/* Context */}
              <div className="form-section">
                <div className="form-section-title">Business Context</div>
                <div className="field">
                  <label>Feature / Change Description <span style={{ color: 'var(--dimmed)', fontWeight: 400, textTransform: 'none' }}>(optional but recommended)</span></label>
                  <textarea
                    placeholder="Describe the feature or business change you want documented. The more detail you provide, the more accurate the BRD will be.&#10;&#10;Example: Migrate payment processing from Stripe v2 to v3 API, adding 3DS authentication and multi-currency payouts."
                    value={form.featureContext}
                    onChange={e => set('featureContext', e.target.value)}
                    rows={5}
                  />
                </div>
              </div>

              {/* Options */}
              <div className="form-section">
                <div className="form-section-title">Options</div>
                <div className="toggle-row">
                  <input
                    type="checkbox"
                    id="forceReanalyze"
                    checked={form.forceReanalyze}
                    onChange={e => set('forceReanalyze', e.target.checked)}
                    style={{ accentColor: 'var(--accent)', width: 16, height: 16, cursor: 'pointer' }}
                  />
                  <label htmlFor="forceReanalyze" style={{ cursor: 'pointer' }}>
                    <div className="toggle-label">Force re-analyze</div>
                    <div className="toggle-sub">Bypass cache and re-clone the repository</div>
                  </label>
                </div>
              </div>

              {/* Submit */}
              <div style={{ display: 'flex', gap: 12, paddingTop: 8, borderTop: '1px solid var(--border)' }}>
                <button type="submit" className="btn btn-primary" style={{ flex: 1 }} disabled={loading}>
                  {loading ? <><span className="spinner" /> Submitting…</> : '✦ Generate BRD'}
                </button>
                <button type="button" className="btn btn-ghost" onClick={() => navigate('/')}>
                  Cancel
                </button>
              </div>
            </div>
          </form>
        </div>
      </div>
    </>
  );
}
