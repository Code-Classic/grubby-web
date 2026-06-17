import { useRef, useState } from 'react';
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

const ACCEPTED_TYPES = '.pdf,.docx,.doc,.txt,.md,.jpg,.jpeg,.png,.gif,.webp,.eml';
const MAX_FILE_SIZE  = 20 * 1024 * 1024; // 20 MB
const MAX_FILES      = 5;

function formatBytes(bytes) {
  if (bytes < 1024) return bytes + ' B';
  if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(1) + ' KB';
  return (bytes / (1024 * 1024)).toFixed(1) + ' MB';
}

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
  const fileInputRef = useRef(null);

  const [form, setForm] = useState({
    repoUrl: '',
    branch: '',
    commitSha: '',
    featureContext: '',
    contextSummary: '',
    gapAnalysis: '',
    requirementsInput: '',
    risksInput: '',
    projectType: 'Auto-detect',
    authToken: '',
    forceReanalyze: false,
    aiModel: '',
    slackWebhookUrl: '',
  });
  const [files, setFiles] = useState([]);
  const [showGuided, setShowGuided] = useState(false);
  const [errors, setErrors] = useState({});
  const [loading, setLoading] = useState(false);

  function set(key, value) {
    setForm(f => ({ ...f, [key]: value }));
    if (errors[key]) setErrors(e => ({ ...e, [key]: undefined }));
  }

  function handleFileSelect(e) {
    addFiles(Array.from(e.target.files || []));
    e.target.value = '';
  }

  function addFiles(incoming) {
    const valid = [];
    for (const f of incoming) {
      if (files.length + valid.length >= MAX_FILES) {
        toast(`Maximum ${MAX_FILES} reference files allowed`, 'error'); break;
      }
      if (f.size > MAX_FILE_SIZE) {
        toast(`"${f.name}" exceeds 20 MB limit`, 'error'); continue;
      }
      if (files.some(x => x.name === f.name && x.size === f.size)) continue; // dedupe
      valid.push(f);
    }
    if (valid.length) setFiles(prev => [...prev, ...valid]);
  }

  function removeFile(idx) {
    setFiles(prev => prev.filter((_, i) => i !== idx));
  }

  function handleDrop(e) {
    e.preventDefault();
    addFiles(Array.from(e.dataTransfer.files || []));
  }

  async function handleSubmit(e) {
    e.preventDefault();
    const errs = validate(form);
    if (Object.keys(errs).length) { setErrors(errs); return; }

    setLoading(true);
    try {
      const req = {
        repoUrl:         form.repoUrl.trim(),
        branch:          form.branch.trim()           || undefined,
        commitSha:       form.commitSha.trim()        || undefined,
        featureContext:  form.featureContext.trim()   || undefined,
        contextSummary:  form.contextSummary.trim()  || undefined,
        gapAnalysis:     form.gapAnalysis.trim()     || undefined,
        requirementsInput: form.requirementsInput.trim() || undefined,
        risksInput:      form.risksInput.trim()      || undefined,
        projectType:     form.projectType !== 'Auto-detect' ? form.projectType : undefined,
        authType:        form.authToken.trim() ? 'token' : 'none',
        authToken:       form.authToken.trim()       || undefined,
        forceReanalyze:  form.forceReanalyze,
        aiModel:         form.aiModel                || undefined,
        slackWebhookUrl: form.slackWebhookUrl.trim() || undefined,
      };
      const res = await generateBrd(req, files);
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

              {/* ── Repository ─────────────────────────────────────────────── */}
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
                    <span className="hint">Get a notification in Slack when the BRD is ready.</span>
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

              {/* ── Business Context ────────────────────────────────────────── */}
              <div className="form-section">
                <div className="form-section-title">Business Context</div>
                <div className="field">
                  <label>Feature / Change Description <span style={{ color: 'var(--dimmed)', fontWeight: 400, textTransform: 'none' }}>(optional but recommended)</span></label>
                  <textarea
                    placeholder="Describe the feature or business change you want documented. The more detail you provide, the more accurate the BRD will be.&#10;&#10;Example: Migrate payment processing from Stripe v2 to v3 API, adding 3DS authentication and multi-currency payouts."
                    value={form.featureContext}
                    onChange={e => set('featureContext', e.target.value)}
                    rows={4}
                  />
                </div>
              </div>

              {/* ── Reference Documents ─────────────────────────────────────── */}
              <div className="form-section">
                <div className="form-section-title">Reference Documents</div>
                <div style={{ fontSize: 12, color: 'var(--dimmed)', marginBottom: 12 }}>
                  Upload existing BRDs, specs, emails, wireframes, or any business material. The AI will read and incorporate them into the generated document. Supports PDF, DOCX, TXT, MD, images, and EML files (up to 20 MB each, max {MAX_FILES} files).
                </div>

                {/* Drop zone */}
                <div
                  onDrop={handleDrop}
                  onDragOver={e => e.preventDefault()}
                  onClick={() => fileInputRef.current?.click()}
                  style={{
                    border: '2px dashed var(--border)',
                    borderRadius: 8,
                    padding: '20px 16px',
                    textAlign: 'center',
                    cursor: 'pointer',
                    color: 'var(--dimmed)',
                    fontSize: 13,
                    transition: 'border-color 0.2s',
                    marginBottom: files.length ? 12 : 0,
                  }}
                  onMouseEnter={e => e.currentTarget.style.borderColor = 'var(--accent)'}
                  onMouseLeave={e => e.currentTarget.style.borderColor = 'var(--border)'}
                >
                  <div style={{ fontSize: 22, marginBottom: 6, opacity: 0.5 }}>+</div>
                  <div>Drag & drop files here, or <span style={{ color: 'var(--accent)', fontWeight: 600 }}>browse</span></div>
                  {files.length > 0 && (
                    <div style={{ fontSize: 11, marginTop: 4 }}>
                      {files.length}/{MAX_FILES} files selected
                    </div>
                  )}
                </div>
                <input
                  ref={fileInputRef}
                  type="file"
                  multiple
                  accept={ACCEPTED_TYPES}
                  style={{ display: 'none' }}
                  onChange={handleFileSelect}
                />

                {/* File chips */}
                {files.length > 0 && (
                  <div style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
                    {files.map((f, i) => (
                      <div key={i} style={{
                        display: 'flex', alignItems: 'center', gap: 10,
                        padding: '8px 12px',
                        background: 'var(--bg)',
                        border: '1px solid var(--border)',
                        borderRadius: 6,
                      }}>
                        <div style={{ fontSize: 16, opacity: 0.6, flexShrink: 0 }}>
                          {f.type.startsWith('image/') ? '' :
                           f.name.endsWith('.pdf') ? '' :
                           f.name.endsWith('.docx') || f.name.endsWith('.doc') ? '' :
                           f.name.endsWith('.eml') ? '' : ''}
                        </div>
                        <div style={{ flex: 1, minWidth: 0 }}>
                          <div style={{ fontSize: 12, fontWeight: 600, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                            {f.name}
                          </div>
                          <div style={{ fontSize: 11, color: 'var(--dimmed)' }}>{formatBytes(f.size)}</div>
                        </div>
                        <button
                          type="button"
                          onClick={() => removeFile(i)}
                          style={{
                            background: 'none', border: 'none', cursor: 'pointer',
                            color: 'var(--dimmed)', fontSize: 14, padding: '2px 6px',
                            borderRadius: 4, flexShrink: 0,
                          }}
                          title="Remove file"
                        >
                          ×
                        </button>
                      </div>
                    ))}
                  </div>
                )}
              </div>

              {/* ── Guided Context (Advanced) ────────────────────────────────── */}
              <div className="form-section">
                <div
                  style={{ display: 'flex', alignItems: 'center', gap: 8, cursor: 'pointer', userSelect: 'none' }}
                  onClick={() => setShowGuided(v => !v)}
                >
                  <div className="form-section-title" style={{ marginBottom: 0 }}>Guided Context</div>
                  <span style={{ fontSize: 11, color: 'var(--dimmed)', marginLeft: 'auto' }}>
                    {showGuided ? '▲ Hide' : '▼ Show'} advanced inputs
                  </span>
                </div>

                {!showGuided && (
                  <div style={{ fontSize: 12, color: 'var(--dimmed)', marginTop: 6 }}>
                    Optionally provide your own context summary, gap analysis, requirements, and risk inputs. If blank, the AI infers each from the code and reference documents using a multi-pass pipeline.
                  </div>
                )}

                {showGuided && (
                  <div style={{ marginTop: 14, display: 'flex', flexDirection: 'column', gap: 16 }}>
                    <div style={{ padding: 12, background: 'rgba(124,106,255,0.06)', borderRadius: 8, border: '1px solid rgba(124,106,255,0.15)', fontSize: 12, color: 'var(--dimmed)' }}>
                      All fields are optional. When you fill one in, the AI uses it as ground truth and skips its own inference pass for that step — giving you precise control over each section of the BRD.
                    </div>

                    <div className="field">
                      <label>Context Summary <span style={{ color: 'var(--dimmed)', fontWeight: 400, textTransform: 'none' }}>(AI pass 1)</span></label>
                      <textarea
                        placeholder="Describe the current state of the system — what it does today, the key components, and the technical landscape. If left blank, the AI will summarize this from the code analysis."
                        value={form.contextSummary}
                        onChange={e => set('contextSummary', e.target.value)}
                        rows={4}
                      />
                    </div>

                    <div className="field">
                      <label>Gap Analysis <span style={{ color: 'var(--dimmed)', fontWeight: 400, textTransform: 'none' }}>(AI pass 2)</span></label>
                      <textarea
                        placeholder="List the gaps between the current system and the desired outcome. What is missing, insufficient, or needs changing? If left blank, the AI will derive this from the context summary and your feature description."
                        value={form.gapAnalysis}
                        onChange={e => set('gapAnalysis', e.target.value)}
                        rows={4}
                      />
                    </div>

                    <div className="field">
                      <label>Requirements <span style={{ color: 'var(--dimmed)', fontWeight: 400, textTransform: 'none' }}>(AI pass 3)</span></label>
                      <textarea
                        placeholder="List the specific functional and non-functional requirements the solution must satisfy. If left blank, the AI generates structured requirements from the gap analysis."
                        value={form.requirementsInput}
                        onChange={e => set('requirementsInput', e.target.value)}
                        rows={5}
                      />
                    </div>

                    <div className="field">
                      <label>Risks & Assumptions <span style={{ color: 'var(--dimmed)', fontWeight: 400, textTransform: 'none' }}>(AI pass 4)</span></label>
                      <textarea
                        placeholder="List known technical risks, business risks, and assumptions the team is making. If left blank, the AI identifies these from the requirements and code analysis."
                        value={form.risksInput}
                        onChange={e => set('risksInput', e.target.value)}
                        rows={4}
                      />
                    </div>
                  </div>
                )}
              </div>

              {/* ── Options ──────────────────────────────────────────────────── */}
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

              {/* ── Submit ───────────────────────────────────────────────────── */}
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