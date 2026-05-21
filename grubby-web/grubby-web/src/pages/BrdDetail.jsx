import { useState, useEffect, useCallback } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import ReactMarkdown from 'react-markdown';
import { useBrdStatus } from '../hooks/useBrdStatus';
import { useBrdHistory } from '../hooks/useBrdHistory';
import {
  getBrdPreview, getBrdAnalysis,
  getDownloadUrl, pushToJira, pushToLinear, pushToConfluence,
  saveContent, refineWithAi,
  listVersions, getVersionContent,
  ApiError,
} from '../api/brdApi';
import { useToast } from '../components/Toast';
import Pipeline from '../components/Pipeline';

// ── Constants ────────────────────────────────────────────────────────────────

const STAGE_LABELS = {
  QUEUED:              'Waiting to start…',
  CLONING_REPO:        'Cloning repository…',
  ANALYZING_CODE:      'Analyzing codebase…',
  GENERATING_AI_TEXT:  'Generating BRD with AI…',
  FORMATTING_DOCUMENT: 'Formatting document…',
  STORING_OUTPUT:      'Saving output files…',
  COMPLETED:           'Generation complete',
  FAILED:              'Generation failed',
};

const CHANGE_TYPE_LABELS = {
  GENERATED:   'Generated',
  MANUAL_EDIT: 'Manual Edit',
  AI_REFINED:  'AI Refined',
};

const CHANGE_TYPE_COLORS = {
  GENERATED:   { bg: 'rgba(61,214,140,0.12)',  color: 'var(--success)' },
  MANUAL_EDIT: { bg: 'rgba(124,106,255,0.12)', color: 'var(--accent)'  },
  AI_REFINED:  { bg: 'rgba(79,196,207,0.12)',  color: 'var(--accent2)' },
};

const METHOD_COLOR = {
  GET:    { bg: 'rgba(61,214,140,0.12)',  color: 'var(--success)' },
  POST:   { bg: 'rgba(124,106,255,0.12)', color: 'var(--accent)'  },
  PUT:    { bg: 'rgba(245,166,35,0.12)',  color: 'var(--warn)'    },
  PATCH:  { bg: 'rgba(79,196,207,0.12)',  color: 'var(--accent2)' },
  DELETE: { bg: 'rgba(255,95,87,0.12)',   color: 'var(--danger)'  },
};

const PUSH_STORAGE_KEY = (id) => `grubby:push-history:${id}`;
const EDIT_STORAGE_KEY = (id) => `grubby:edit:${id}`;

function repoShortName(url = '') {
  try { return new URL(url).pathname.replace(/^\//, ''); } catch { return url; }
}

// ── Sub-components ───────────────────────────────────────────────────────────

function TabBar({ tabs, active, onChange }) {
  return (
    <div className="tab-bar">
      {tabs.map(t => (
        <button
          key={t.id}
          className={`tab-btn${active === t.id ? ' active' : ''}`}
          onClick={() => onChange(t.id)}
        >
          {t.icon} {t.label}
          {t.badge != null && <span className="tab-badge">{t.badge}</span>}
        </button>
      ))}
    </div>
  );
}

function Modal({ title, onClose, children }) {
  return (
    <div className="modal-backdrop" onClick={e => e.target === e.currentTarget && onClose()}>
      <div className="modal">
        <div className="modal-header">
          <span className="modal-title">{title}</span>
          <button className="modal-close" onClick={onClose}>✕</button>
        </div>
        <div className="modal-body">{children}</div>
      </div>
    </div>
  );
}

function FieldRow({ label, value, mono = true }) {
  return (
    <div style={{ display: 'flex', gap: 16, marginBottom: 8, fontSize: 13 }}>
      <span style={{ color: 'var(--muted)', width: 110, flexShrink: 0 }}>{label}</span>
      <span style={{ fontFamily: mono ? 'var(--mono)' : 'var(--font)', color: 'var(--text)', wordBreak: 'break-all' }}>{value}</span>
    </div>
  );
}

// ── Main component ───────────────────────────────────────────────────────────

export default function BrdDetail() {
  const { id } = useParams();
  const navigate = useNavigate();
  const toast = useToast();
  const { history, updateEntry } = useBrdHistory();

  const meta = history.find(h => h.id === id) ?? null;
  const { status, error: pollError } = useBrdStatus(id, 3000);

  // ── State ─────────────────────────────────────────────────────────────────
  const [activeTab, setActiveTab]       = useState('preview');
  const [previewContent, setPreview]    = useState(null);
  const [previewLoading, setPreviewLoading] = useState(false);
  const [renderMode, setRenderMode]     = useState('rendered');

  const [analysis, setAnalysis]         = useState(null);
  const [analysisLoading, setAnalysisLoading] = useState(false);
  const [analysisError, setAnalysisError] = useState(null);

  const [editContent, setEditContent]   = useState(null);
  const [editDirty, setEditDirty]       = useState(false);
  const [isSaving, setIsSaving]         = useState(false);

  // AI refine — modal (Edit tab) and inline (Preview tab)
  const [refineModal, setRefineModal]   = useState(false);
  const [refinePrompt, setRefinePrompt] = useState('');
  const [previewPrompt, setPreviewPrompt] = useState('');
  const [isRefining, setIsRefining]     = useState(false);

  // Versions
  const [versions, setVersions]                   = useState([]);
  const [versionsLoading, setVersionsLoading]     = useState(false);
  const [versionsError, setVersionsError]         = useState(null);
  const [selectedVersion, setSelectedVersion]     = useState(null);
  const [selectedVersionContent, setSelectedVersionContent] = useState(null);
  const [selectedVersionLoading, setSelectedVersionLoading] = useState(false);

  const [pushHistory, setPushHistory]   = useState(() => {
    try { return JSON.parse(localStorage.getItem(PUSH_STORAGE_KEY(id)) ?? '[]'); }
    catch { return []; }
  });

  const [jiraModal, setJiraModal]           = useState(false);
  const [linearModal, setLinearModal]       = useState(false);
  const [confluenceModal, setConfluenceModal] = useState(false);
  const [pushing, setPushing]               = useState(false);

  const [jiraForm, setJiraForm] = useState({
    jiraUrl: '', jiraEmail: '', jiraApiToken: '', jiraProjectKey: '', epicKey: '',
  });
  const [linearForm, setLinearForm] = useState({
    linearApiKey: '', linearTeamId: '', linearProjectId: '',
  });
  const [confluenceForm, setConfluenceForm] = useState({
    confluenceUrl: '', email: '', apiToken: '', spaceKey: '', parentPageId: '', pageTitle: '',
  });

  // Derived
  const current   = status ?? (meta ? {
    status: meta.status, stage: meta.stage,
    progressPct: meta.progressPct, errorMessage: meta.errorMessage,
  } : null);
  const isRunning  = current && !['COMPLETED', 'FAILED'].includes(current.status);
  const isComplete = current?.status === 'COMPLETED';
  const isFailed   = current?.status === 'FAILED';

  // ── Effects ───────────────────────────────────────────────────────────────

  useEffect(() => {
    if (status) updateEntry(id, status);
  }, [status, id, updateEntry]);

  useEffect(() => {
    if (isComplete && !previewContent) loadPreview();
  }, [isComplete]);

  useEffect(() => {
    const saved = localStorage.getItem(EDIT_STORAGE_KEY(id));
    if (saved) setEditContent(saved);
  }, [id]);

  useEffect(() => {
    if (activeTab === 'analysis' && isComplete) loadAnalysis();
  }, [activeTab, isComplete]);

  useEffect(() => {
    if (activeTab === 'versions' && isComplete && versions.length === 0 && !versionsLoading) {
      loadVersionsList();
    }
  }, [activeTab, isComplete]);

  // ── Actions ───────────────────────────────────────────────────────────────

  async function loadPreview() {
    setPreviewLoading(true);
    try {
      const p = await getBrdPreview(id, 'markdown');
      setPreview(p.content);
      if (!localStorage.getItem(EDIT_STORAGE_KEY(id))) {
        setEditContent(p.content);
      }
    } catch (e) {
      toast(e instanceof ApiError ? e.message : 'Failed to load preview', 'error');
    } finally {
      setPreviewLoading(false);
    }
  }

  const loadAnalysis = useCallback(async () => {
    if (analysis || analysisLoading) return;
    setAnalysisLoading(true);
    setAnalysisError(null);
    try {
      const data = await getBrdAnalysis(id);
      setAnalysis(data);
    } catch (e) {
      setAnalysisError(e instanceof ApiError ? e.message : 'Failed to load analysis');
    } finally {
      setAnalysisLoading(false);
    }
  }, [id, analysis, analysisLoading]);

  async function loadVersionsList() {
    setVersionsLoading(true);
    setVersionsError(null);
    try {
      const data = await listVersions(id);
      setVersions(data);
    } catch (e) {
      setVersionsError(e instanceof ApiError ? e.message : 'Failed to load versions');
    } finally {
      setVersionsLoading(false);
    }
  }

  async function selectVersion(v) {
    setSelectedVersion(v);
    setSelectedVersionContent(null);
    setSelectedVersionLoading(true);
    try {
      const data = await getVersionContent(id, v.versionNumber);
      setSelectedVersionContent(data.content);
    } catch (e) {
      toast(e instanceof ApiError ? e.message : 'Failed to load version content', 'error');
    } finally {
      setSelectedVersionLoading(false);
    }
  }

  function handleDownload(format) {
    window.open(getDownloadUrl(id, format), '_blank');
    toast(`Downloading ${format.toUpperCase()}…`, 'success');
  }

  async function saveEdit() {
    if (!editContent) return;
    setIsSaving(true);
    try {
      const v = await saveContent(id, editContent);
      localStorage.removeItem(EDIT_STORAGE_KEY(id));
      setEditDirty(false);
      setPreview(editContent);
      // Refresh versions list if already loaded
      if (versions.length > 0) setVersions(await listVersions(id));
      toast(`Version ${v.versionNumber} saved`, 'success');
    } catch (e) {
      toast(e instanceof ApiError ? e.message : 'Save failed', 'error');
    } finally {
      setIsSaving(false);
    }
  }

  function discardEdit() {
    if (previewContent) {
      setEditContent(previewContent);
      localStorage.removeItem(EDIT_STORAGE_KEY(id));
    }
    setEditDirty(false);
    toast('Changes discarded', 'success');
  }

  async function handleRefine() {
    if (!refinePrompt.trim()) return;
    setIsRefining(true);
    try {
      const result = await refineWithAi(id, refinePrompt);
      setPreview(result.content);
      setEditContent(result.content);
      localStorage.removeItem(EDIT_STORAGE_KEY(id));
      setEditDirty(false);
      setRefineModal(false);
      setRefinePrompt('');
      // Refresh versions list
      setVersions(await listVersions(id));
      toast(`AI refined — version ${result.versionNumber} saved`, 'success');
    } catch (e) {
      toast(e instanceof ApiError ? e.message : 'AI refinement failed', 'error');
    } finally {
      setIsRefining(false);
    }
  }

  async function handlePreviewRefine() {
    if (!previewPrompt.trim() || isRefining) return;
    setIsRefining(true);
    try {
      const result = await refineWithAi(id, previewPrompt);
      setPreview(result.content);
      setEditContent(result.content);
      localStorage.removeItem(EDIT_STORAGE_KEY(id));
      setEditDirty(false);
      setPreviewPrompt('');
      setVersions(await listVersions(id));
      toast(`Version ${result.versionNumber} saved`, 'success');
    } catch (e) {
      toast(e instanceof ApiError ? e.message : 'Refinement failed', 'error');
    } finally {
      setIsRefining(false);
    }
  }

  function loadVersionIntoEditor(content) {
    setEditContent(content);
    setEditDirty(true);
    localStorage.setItem(EDIT_STORAGE_KEY(id), content);
    setActiveTab('edit');
    toast('Version loaded into editor — save to create a new version', 'success');
  }

  function recordPush(entry) {
    const next = [entry, ...pushHistory];
    setPushHistory(next);
    localStorage.setItem(PUSH_STORAGE_KEY(id), JSON.stringify(next));
  }

  async function handlePushJira() {
    setPushing(true);
    try {
      const res = await pushToJira(id, jiraForm);
      recordPush({ platform: 'jira', issueId: res.issueId, issueUrl: res.issueUrl, pushedAt: new Date().toISOString() });
      toast(`Pushed to JIRA: ${res.issueId}`, 'success');
      setJiraModal(false);
    } catch (e) {
      toast(e instanceof ApiError ? e.message : 'JIRA push failed', 'error');
    } finally {
      setPushing(false);
    }
  }

  async function handlePushLinear() {
    setPushing(true);
    try {
      const res = await pushToLinear(id, linearForm);
      recordPush({ platform: 'linear', issueId: res.issueId, issueUrl: res.issueUrl, pushedAt: new Date().toISOString() });
      toast(`Pushed to Linear: ${res.issueId}`, 'success');
      setLinearModal(false);
    } catch (e) {
      toast(e instanceof ApiError ? e.message : 'Linear push failed', 'error');
    } finally {
      setPushing(false);
    }
  }

  async function handlePushConfluence() {
    setPushing(true);
    try {
      const res = await pushToConfluence(id, confluenceForm);
      recordPush({ platform: 'confluence', issueId: res.issueId, issueUrl: res.issueUrl, pushedAt: new Date().toISOString() });
      toast(`Pushed to Confluence: ${res.message}`, 'success');
      setConfluenceModal(false);
    } catch (e) {
      toast(e instanceof ApiError ? e.message : 'Confluence push failed', 'error');
    } finally {
      setPushing(false);
    }
  }

  // ── Tabs config ───────────────────────────────────────────────────────────

  const tabs = [
    { id: 'preview',  icon: '⎙', label: 'BRD Preview' },
    { id: 'edit',     icon: '✎', label: 'Edit BRD',     badge: editDirty ? '●' : null },
    { id: 'versions', icon: '⎗', label: 'Versions',     badge: versions.length > 0 ? versions.length : null },
    { id: 'analysis', icon: '⬡', label: 'Endpoints',    badge: analysis?.endpoints?.length ?? null },
    { id: 'pushes',   icon: '⬆', label: 'Push History', badge: pushHistory.length > 0 ? pushHistory.length : null },
  ];

  // ── Render ────────────────────────────────────────────────────────────────

  return (
    <>
      {/* ── Topbar ── */}
      <div className="topbar">
        <div>
          <button className="btn btn-ghost btn-sm" onClick={() => navigate('/brds')}
            style={{ marginBottom: 10 }}>← Back</button>
          <div className="page-title" style={{ maxWidth: 560, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
            {meta?.featureContext?.slice(0, 60) || repoShortName(meta?.repoUrl) || `BRD #${id}`}
          </div>
          <div className="page-sub">Job #{id}{meta?.repoUrl ? ` · ${repoShortName(meta.repoUrl)}` : ''}</div>
        </div>
        {isComplete && (
          <div className="topbar-actions" style={{ flexWrap: 'wrap', gap: 8 }}>
            <button className="btn btn-ghost btn-sm" onClick={() => handleDownload('md')}>⬇ MD</button>
            <button className="btn btn-ghost btn-sm" onClick={() => handleDownload('docx')}>⬇ DOCX</button>
            <button className="btn btn-ghost btn-sm" onClick={() => handleDownload('pdf')}>⬇ PDF</button>
            <button className="btn btn-ghost btn-sm push-btn-jira" onClick={() => setJiraModal(true)}>
              <span style={{ fontWeight: 800, marginRight: 4 }}>J</span> Push to JIRA
            </button>
            <button className="btn btn-ghost btn-sm push-btn-linear" onClick={() => setLinearModal(true)}>
              <span style={{ fontWeight: 800, marginRight: 4 }}>L</span> Push to Linear
            </button>
            <button className="btn btn-ghost btn-sm" onClick={() => setConfluenceModal(true)}
              style={{ background: 'rgba(0,82,204,0.08)', color: '#0052cc' }}>
              <span style={{ fontWeight: 800, marginRight: 4 }}>C</span> Push to Confluence
            </button>
          </div>
        )}
      </div>

      <div className="content">

        {/* ── Status card ── */}
        <div className="panel" style={{ marginBottom: 20 }}>
          <div style={{ padding: '20px 24px' }}>
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: 8 }}>
              <span style={{ fontSize: 13, fontWeight: 600, color: isFailed ? 'var(--danger)' : isComplete ? 'var(--success)' : 'var(--accent2)' }}>
                {STAGE_LABELS[current?.stage] ?? STAGE_LABELS[current?.status] ?? 'Loading…'}
              </span>
              <span style={{ fontSize: 12, fontFamily: 'var(--mono)', color: 'var(--muted)' }}>
                {current?.progressPct ?? 0}%
              </span>
            </div>
            <div className="progress-bar" style={{ marginBottom: 20 }}>
              <div className="progress-fill"
                style={{ width: `${current?.progressPct ?? 0}%`,
                  background: isFailed ? 'var(--danger)' : isComplete ? 'var(--success)' : undefined }} />
            </div>
            <Pipeline stage={current?.stage ?? 'QUEUED'} status={current?.status ?? 'QUEUED'} />
            {isFailed && current.errorMessage && (
              <div style={{ marginTop: 16, background: 'rgba(255,95,87,0.08)', border: '1px solid rgba(255,95,87,0.2)', borderRadius: 8, padding: '12px 16px', fontSize: 13, color: 'var(--danger)', fontFamily: 'var(--mono)' }}>
                ✕ {current.errorMessage}
              </div>
            )}
            {pollError && !isFailed && (
              <div style={{ marginTop: 12, fontSize: 12, color: 'var(--muted)' }}>⚠ Polling error: {pollError}</div>
            )}
          </div>
        </div>

        {/* ── Metadata row ── */}
        {meta && (
          <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', marginBottom: 20 }}>
            {[
              { label: 'Repository', value: repoShortName(meta.repoUrl) },
              meta.branch && { label: 'Branch', value: meta.branch },
              { label: 'Submitted', value: new Date(meta.createdAt).toLocaleString() },
            ].filter(Boolean).map(item => (
              <div key={item.label} style={{ fontSize: 12 }}>
                <span style={{ color: 'var(--muted)', marginRight: 6 }}>{item.label}</span>
                <span style={{ fontFamily: 'var(--mono)', color: 'var(--text)' }}>{item.value}</span>
              </div>
            ))}
          </div>
        )}

        {/* ── Running state ── */}
        {isRunning && (
          <div className="panel">
            <div style={{ padding: 40, textAlign: 'center' }}>
              <div style={{ marginBottom: 16 }}><span className="spinner spinner-lg" /></div>
              <div style={{ fontSize: 14, fontWeight: 600, marginBottom: 6 }}>Generation in progress</div>
              <div style={{ fontSize: 13, color: 'var(--muted)' }}>This page updates automatically every 3 seconds</div>
            </div>
          </div>
        )}

        {/* ── Failed state ── */}
        {isFailed && (
          <div style={{ display: 'flex', gap: 12, marginTop: 8 }}>
            <button className="btn btn-primary" onClick={() => navigate('/generate')}>✦ Try Again</button>
            <button className="btn btn-ghost" onClick={() => navigate('/')}>← Dashboard</button>
          </div>
        )}

        {/* ── Tabbed content (only when complete) ── */}
        {isComplete && (
          <div className="panel">
            <TabBar tabs={tabs} active={activeTab} onChange={setActiveTab} />

            {/* ── Tab: BRD Preview ── */}
            {activeTab === 'preview' && (
              <div>
                <div style={{ display: 'flex', gap: 8, padding: '12px 20px', borderBottom: '1px solid var(--border)', alignItems: 'center' }}>
                  {['rendered', 'raw'].map(m => (
                    <button key={m} className={`btn btn-sm ${renderMode === m ? 'btn-primary' : 'btn-ghost'}`}
                      onClick={() => setRenderMode(m)}>
                      {m === 'rendered' ? '⎙ Rendered' : '≡ Raw MD'}
                    </button>
                  ))}
                  {!previewContent && (
                    <button className="btn btn-ghost btn-sm" onClick={loadPreview} disabled={previewLoading}>
                      {previewLoading ? <span className="spinner" /> : '↺ Load Preview'}
                    </button>
                  )}
                </div>
                <div style={{ padding: 24, maxHeight: 640, overflowY: 'auto' }}>
                  {previewLoading && (
                    <div style={{ display: 'flex', justifyContent: 'center', padding: 40 }}>
                      <span className="spinner spinner-lg" />
                    </div>
                  )}
                  {!previewLoading && !previewContent && (
                    <div className="empty-state">
                      <div className="empty-icon">📄</div>
                      <div className="empty-title">Preview not loaded</div>
                      <div className="empty-sub">Click "Load Preview" above to fetch the BRD content</div>
                    </div>
                  )}
                  {previewContent && renderMode === 'rendered' && (
                    <div className="markdown-body"><ReactMarkdown>{editContent ?? previewContent}</ReactMarkdown></div>
                  )}
                  {previewContent && renderMode === 'raw' && (
                    <pre style={{ fontFamily: 'var(--mono)', fontSize: 12, color: 'var(--muted)', whiteSpace: 'pre-wrap', wordBreak: 'break-word', lineHeight: 1.7 }}>
                      {editContent ?? previewContent}
                    </pre>
                  )}
                </div>

                {/* ── Inline refine prompt ── */}
                {previewContent && (
                  <div style={{ borderTop: '1px solid var(--border)', padding: '16px 20px' }}>
                    <div style={{ fontSize: 11, fontWeight: 700, color: 'var(--muted)', textTransform: 'uppercase', letterSpacing: '0.5px', marginBottom: 10 }}>
                      ✦ Continue refining
                    </div>
                    <div style={{ display: 'flex', gap: 10, alignItems: 'flex-end' }}>
                      <textarea
                        rows={2}
                        style={{
                          flex: 1, resize: 'none', fontFamily: 'var(--font)', fontSize: 13,
                          padding: '9px 12px', background: 'var(--surface)', color: 'var(--text)',
                          border: '1px solid var(--border)', borderRadius: 6, outline: 'none',
                          lineHeight: 1.5, boxSizing: 'border-box',
                        }}
                        value={previewPrompt}
                        onChange={e => setPreviewPrompt(e.target.value)}
                        onKeyDown={e => {
                          if (e.key === 'Enter' && (e.metaKey || e.ctrlKey)) handlePreviewRefine();
                        }}
                        placeholder="Describe what you'd like to change — e.g. &quot;Add a rollback plan to the risks section&quot;"
                        disabled={isRefining}
                      />
                      <button
                        className="btn btn-primary btn-sm"
                        onClick={handlePreviewRefine}
                        disabled={isRefining || !previewPrompt.trim()}
                        style={{ whiteSpace: 'nowrap', alignSelf: 'stretch' }}
                      >
                        {isRefining ? <><span className="spinner" /> Refining…</> : 'Refine ↵'}
                      </button>
                    </div>
                    <div style={{ marginTop: 6, fontSize: 11, color: 'var(--dimmed)' }}>
                      Cmd/Ctrl + Enter to submit · Changes are saved as a new version
                    </div>
                  </div>
                )}
              </div>
            )}

            {/* ── Tab: Edit BRD ── */}
            {activeTab === 'edit' && (
              <div>
                <div style={{ display: 'flex', gap: 8, padding: '12px 20px', borderBottom: '1px solid var(--border)', alignItems: 'center', justifyContent: 'space-between' }}>
                  <span style={{ fontSize: 12, color: 'var(--muted)' }}>
                    {editDirty ? '● Unsaved changes' : 'Edit BRD content — save to create a new version'}
                  </span>
                  <div style={{ display: 'flex', gap: 8 }}>
                    <button className="btn btn-ghost btn-sm" onClick={() => setRefineModal(true)} disabled={isRefining}>
                      ✦ Refine with AI
                    </button>
                    {editDirty && (
                      <button className="btn btn-ghost btn-sm" onClick={discardEdit} disabled={isSaving}>✕ Discard</button>
                    )}
                    <button className="btn btn-primary btn-sm" onClick={saveEdit} disabled={!editDirty || isSaving}>
                      {isSaving ? <><span className="spinner" /> Saving…</> : '✓ Save Version'}
                    </button>
                  </div>
                </div>
                <div style={{ padding: 20 }}>
                  {!previewContent ? (
                    <div className="empty-state">
                      <div className="empty-icon">✎</div>
                      <div className="empty-title">Preview not loaded yet</div>
                      <div className="empty-sub">Switch to the BRD Preview tab first to load the content, then come back to edit.</div>
                      <button className="btn btn-ghost btn-sm" onClick={() => setActiveTab('preview')}>⎙ Load Preview</button>
                    </div>
                  ) : (
                    <textarea
                      className="brd-editor"
                      value={editContent ?? ''}
                      onChange={e => {
                        setEditContent(e.target.value);
                        setEditDirty(true);
                        localStorage.setItem(EDIT_STORAGE_KEY(id), e.target.value);
                      }}
                      placeholder="BRD content…"
                      spellCheck={false}
                    />
                  )}
                </div>
              </div>
            )}

            {/* ── Tab: Versions ── */}
            {activeTab === 'versions' && (
              <div>
                {versionsLoading && (
                  <div style={{ display: 'flex', justifyContent: 'center', padding: 48 }}>
                    <span className="spinner spinner-lg" />
                  </div>
                )}
                {versionsError && (
                  <div style={{ padding: 24 }}>
                    <div style={{ background: 'rgba(255,95,87,0.08)', border: '1px solid rgba(255,95,87,0.2)', borderRadius: 8, padding: '12px 16px', fontSize: 13, color: 'var(--danger)', display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
                      <span>✕ {versionsError}</span>
                      <button className="btn btn-ghost btn-sm" onClick={() => { setVersionsError(null); loadVersionsList(); }}>↺ Retry</button>
                    </div>
                  </div>
                )}
                {!versionsLoading && !versionsError && (
                  versions.length === 0 ? (
                    <div className="empty-state" style={{ padding: '40px 20px' }}>
                      <div className="empty-icon">⎗</div>
                      <div className="empty-title">No versions yet</div>
                      <div className="empty-sub">Versions are created when you save edits or refine with AI</div>
                    </div>
                  ) : (
                    <div>
                      <div style={{ padding: '8px 0' }}>
                        {versions.map((v, i) => {
                          const typeStyle = CHANGE_TYPE_COLORS[v.changeType] ?? CHANGE_TYPE_COLORS.GENERATED;
                          const isCurrent = i === 0;
                          const isSelected = selectedVersion?.versionNumber === v.versionNumber;
                          return (
                            <div
                              key={v.id}
                              className="endpoint-row"
                              style={{
                                cursor: 'pointer',
                                background: isSelected ? 'rgba(124,106,255,0.06)' : undefined,
                                borderLeft: isSelected ? '2px solid var(--accent)' : '2px solid transparent',
                              }}
                              onClick={() => selectVersion(v)}
                            >
                              <span style={{ fontFamily: 'var(--mono)', fontSize: 13, fontWeight: 700, color: 'var(--text)', minWidth: 28 }}>
                                v{v.versionNumber}
                              </span>
                              <span style={{ fontSize: 11, fontWeight: 600, padding: '2px 8px', borderRadius: 4, background: typeStyle.bg, color: typeStyle.color }}>
                                {CHANGE_TYPE_LABELS[v.changeType]}
                              </span>
                              {isCurrent && (
                                <span style={{ fontSize: 10, fontWeight: 700, padding: '2px 6px', borderRadius: 4, background: 'rgba(61,214,140,0.15)', color: 'var(--success)' }}>
                                  CURRENT
                                </span>
                              )}
                              {v.changePrompt && (
                                <span style={{ fontSize: 12, color: 'var(--muted)', flex: 1, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap', fontStyle: 'italic' }}>
                                  "{v.changePrompt.length > 80 ? v.changePrompt.slice(0, 80) + '…' : v.changePrompt}"
                                </span>
                              )}
                              <span style={{ fontSize: 11, color: 'var(--dimmed)', marginLeft: 'auto', whiteSpace: 'nowrap', fontFamily: 'var(--mono)' }}>
                                {new Date(v.createdAt).toLocaleString()}
                              </span>
                            </div>
                          );
                        })}
                      </div>

                      {/* ── Version preview panel ── */}
                      {selectedVersion && (
                        <div style={{ borderTop: '1px solid var(--border)', padding: 20 }}>
                          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: 16 }}>
                            <span style={{ fontSize: 13, fontWeight: 600, color: 'var(--text)' }}>
                              Version {selectedVersion.versionNumber} — {CHANGE_TYPE_LABELS[selectedVersion.changeType]}
                            </span>
                            <div style={{ display: 'flex', gap: 8 }}>
                              {selectedVersion.versionNumber !== versions[0]?.versionNumber && selectedVersionContent && (
                                <button
                                  className="btn btn-ghost btn-sm"
                                  onClick={() => loadVersionIntoEditor(selectedVersionContent)}
                                >
                                  ✎ Load in Editor
                                </button>
                              )}
                            </div>
                          </div>
                          {selectedVersion.changePrompt && (
                            <div style={{ marginBottom: 12, padding: '8px 12px', background: 'rgba(79,196,207,0.06)', border: '1px solid rgba(79,196,207,0.2)', borderRadius: 6, fontSize: 12, color: 'var(--accent2)', fontStyle: 'italic' }}>
                              Prompt: "{selectedVersion.changePrompt}"
                            </div>
                          )}
                          {selectedVersionLoading && (
                            <div style={{ display: 'flex', justifyContent: 'center', padding: 40 }}>
                              <span className="spinner spinner-lg" />
                            </div>
                          )}
                          {!selectedVersionLoading && selectedVersionContent && (
                            <div className="markdown-body" style={{ maxHeight: 480, overflowY: 'auto', padding: '0 4px' }}>
                              <ReactMarkdown>{selectedVersionContent}</ReactMarkdown>
                            </div>
                          )}
                        </div>
                      )}
                    </div>
                  )
                )}
              </div>
            )}

            {/* ── Tab: Endpoints Analyzed ── */}
            {activeTab === 'analysis' && (
              <div>
                {analysisLoading && (
                  <div style={{ display: 'flex', justifyContent: 'center', padding: 48 }}>
                    <span className="spinner spinner-lg" />
                  </div>
                )}
                {analysisError && (
                  <div style={{ padding: 24 }}>
                    <div style={{ background: 'rgba(255,95,87,0.08)', border: '1px solid rgba(255,95,87,0.2)', borderRadius: 8, padding: '12px 16px', fontSize: 13, color: 'var(--danger)', display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
                      <span>✕ {analysisError}</span>
                      <button className="btn btn-ghost btn-sm" onClick={() => { setAnalysis(null); setAnalysisError(null); loadAnalysis(); }}>↺ Retry</button>
                    </div>
                  </div>
                )}
                {!analysisLoading && !analysisError && analysis && (
                  <div style={{ padding: '8px 0' }}>
                    <div style={{ padding: '12px 20px 8px', fontSize: 11, fontWeight: 700, color: 'var(--muted)', letterSpacing: '0.5px', textTransform: 'uppercase' }}>
                      HTTP Endpoints — {analysis.endpoints.length} detected
                    </div>
                    {analysis.endpoints.length === 0 ? (
                      <div style={{ padding: '8px 20px 16px', fontSize: 13, color: 'var(--dimmed)' }}>
                        No endpoints were detected. The project may not be Spring MVC, or annotation scanning may have failed.
                      </div>
                    ) : (
                      analysis.endpoints.map((ep, i) => {
                        const style = METHOD_COLOR[ep.httpMethod] ?? METHOD_COLOR.GET;
                        return (
                          <div key={i} className="endpoint-row">
                            <span className="endpoint-method" style={{ background: style.bg, color: style.color }}>
                              {ep.httpMethod}
                            </span>
                            <span className="endpoint-path">{ep.path}</span>
                            <span className="endpoint-ctrl">{ep.controller}</span>
                            {ep.summary && <span className="endpoint-summary">{ep.summary}</span>}
                          </div>
                        );
                      })
                    )}

                    {analysis.relevantFiles.length > 0 && (
                      <>
                        <div style={{ padding: '16px 20px 8px', fontSize: 11, fontWeight: 700, color: 'var(--muted)', letterSpacing: '0.5px', textTransform: 'uppercase', borderTop: '1px solid var(--border)' }}>
                          Relevant Files — {analysis.relevantFiles.length} scored
                        </div>
                        {analysis.relevantFiles.map((f, i) => (
                          <div key={i} className="endpoint-row">
                            <span style={{ fontFamily: 'var(--mono)', fontSize: 12, color: 'var(--accent2)', flex: 1 }}>{f.path}</span>
                            <span style={{ fontFamily: 'var(--mono)', fontSize: 11, color: 'var(--muted)', marginLeft: 12 }}>score {f.score}</span>
                          </div>
                        ))}
                      </>
                    )}

                    {analysis.notes.length > 0 && (
                      <div style={{ margin: '16px 20px 8px', padding: '10px 14px', background: 'rgba(124,106,255,0.06)', border: '1px solid rgba(124,106,255,0.15)', borderRadius: 8, fontSize: 12, color: 'var(--muted)' }}>
                        {analysis.notes.map((n, i) => <div key={i}>ℹ {n}</div>)}
                      </div>
                    )}
                  </div>
                )}
              </div>
            )}

            {/* ── Tab: Push History ── */}
            {activeTab === 'pushes' && (
              <div style={{ padding: 20 }}>
                <div style={{ display: 'flex', gap: 10, marginBottom: 20 }}>
                  <button className="btn btn-ghost btn-sm push-btn-jira" onClick={() => setJiraModal(true)}>
                    <span style={{ fontWeight: 800, marginRight: 4 }}>J</span> Push to JIRA
                  </button>
                  <button className="btn btn-ghost btn-sm push-btn-linear" onClick={() => setLinearModal(true)}>
                    <span style={{ fontWeight: 800, marginRight: 4 }}>L</span> Push to Linear
                  </button>
                </div>

                {pushHistory.length === 0 ? (
                  <div className="empty-state" style={{ padding: '40px 20px' }}>
                    <div className="empty-icon">⬆</div>
                    <div className="empty-title">No pushes yet</div>
                    <div className="empty-sub">Push this BRD to JIRA or Linear to create a tracked issue</div>
                  </div>
                ) : (
                  <div className="panel">
                    {pushHistory.map((p, i) => (
                      <div key={i} className="push-history-item">
                        <div className={`push-platform-badge push-${p.platform}`}>
                          {p.platform === 'jira' ? 'J' : 'L'}
                        </div>
                        <div style={{ flex: 1 }}>
                          <div style={{ fontSize: 13, fontWeight: 600 }}>
                            {p.platform === 'jira' ? 'JIRA' : 'Linear'} — {p.issueId}
                          </div>
                          <div style={{ fontSize: 11, color: 'var(--muted)', fontFamily: 'var(--mono)', marginTop: 2 }}>
                            {new Date(p.pushedAt).toLocaleString()}
                          </div>
                        </div>
                        <a href={p.issueUrl} target="_blank" rel="noopener noreferrer"
                          className="btn btn-ghost btn-sm" onClick={e => e.stopPropagation()}>
                          Open ↗
                        </a>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            )}
          </div>
        )}
      </div>

      {/* ── AI Refine Modal ── */}
      {refineModal && (
        <Modal title="Refine BRD with AI" onClose={() => !isRefining && setRefineModal(false)}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 14 }}>
            <div className="field">
              <label>What would you like to change?</label>
              <textarea
                style={{
                  width: '100%', minHeight: 100, resize: 'vertical',
                  fontFamily: 'var(--font)', fontSize: 13, padding: '10px 12px',
                  background: 'var(--surface)', color: 'var(--text)',
                  border: '1px solid var(--border)', borderRadius: 6, outline: 'none',
                  boxSizing: 'border-box',
                }}
                value={refinePrompt}
                onChange={e => setRefinePrompt(e.target.value)}
                placeholder="e.g. Make the risks section more detailed, add a data migration plan, adjust the tone to be more formal…"
                disabled={isRefining}
                autoFocus
              />
            </div>
            <div style={{ fontSize: 12, color: 'var(--muted)' }}>
              The AI will apply your instruction to the current version and save the result as a new version.
            </div>
            <div style={{ display: 'flex', gap: 10, justifyContent: 'flex-end', paddingTop: 4 }}>
              <button className="btn btn-ghost btn-sm" onClick={() => setRefineModal(false)} disabled={isRefining}>
                Cancel
              </button>
              <button
                className="btn btn-primary btn-sm"
                onClick={handleRefine}
                disabled={isRefining || !refinePrompt.trim()}
              >
                {isRefining ? <><span className="spinner" /> Refining…</> : '✦ Refine with AI'}
              </button>
            </div>
          </div>
        </Modal>
      )}

      {/* ── JIRA Modal ── */}
      {jiraModal && (
        <Modal title="Push to JIRA" onClose={() => setJiraModal(false)}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 14 }}>
            {[
              { key: 'jiraUrl',        label: 'JIRA URL',       placeholder: 'https://yourorg.atlassian.net', type: 'url'  },
              { key: 'jiraEmail',      label: 'Email',          placeholder: 'you@company.com',               type: 'email'},
              { key: 'jiraApiToken',   label: 'API Token',      placeholder: 'Atlassian API token',           type: 'password'},
              { key: 'jiraProjectKey', label: 'Project Key',    placeholder: 'PROJ',                          type: 'text' },
              { key: 'epicKey',        label: 'Parent Epic',    placeholder: 'PROJ-1 (optional)',             type: 'text' },
            ].map(f => (
              <div className="field" key={f.key}>
                <label>{f.label}</label>
                <input
                  type={f.type}
                  value={jiraForm[f.key]}
                  onChange={e => setJiraForm(v => ({ ...v, [f.key]: e.target.value }))}
                  placeholder={f.placeholder}
                  autoComplete="off"
                />
              </div>
            ))}
            <div style={{ display: 'flex', gap: 10, justifyContent: 'flex-end', paddingTop: 8 }}>
              <button className="btn btn-ghost btn-sm" onClick={() => setJiraModal(false)}>Cancel</button>
              <button className="btn btn-primary btn-sm" onClick={handlePushJira} disabled={pushing}>
                {pushing ? <><span className="spinner" /> Pushing…</> : '⬆ Push to JIRA'}
              </button>
            </div>
          </div>
        </Modal>
      )}

      {/* ── Linear Modal ── */}
      {linearModal && (
        <Modal title="Push to Linear" onClose={() => setLinearModal(false)}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 14 }}>
            {[
              { key: 'linearApiKey',    label: 'API Key',    placeholder: 'lin_api_…',  type: 'password' },
              { key: 'linearTeamId',    label: 'Team ID',    placeholder: 'Team UUID',  type: 'text'     },
              { key: 'linearProjectId', label: 'Project ID', placeholder: 'Optional',   type: 'text'     },
            ].map(f => (
              <div className="field" key={f.key}>
                <label>{f.label}</label>
                <input
                  type={f.type}
                  value={linearForm[f.key]}
                  onChange={e => setLinearForm(v => ({ ...v, [f.key]: e.target.value }))}
                  placeholder={f.placeholder}
                  autoComplete="off"
                />
              </div>
            ))}
            <div style={{ display: 'flex', gap: 10, justifyContent: 'flex-end', paddingTop: 8 }}>
              <button className="btn btn-ghost btn-sm" onClick={() => setLinearModal(false)}>Cancel</button>
              <button className="btn btn-primary btn-sm" onClick={handlePushLinear} disabled={pushing}>
                {pushing ? <><span className="spinner" /> Pushing…</> : '⬆ Push to Linear'}
              </button>
            </div>
          </div>
        </Modal>
      )}

      {/* ── Confluence Modal ── */}
      {confluenceModal && (
        <Modal title="Push to Confluence" onClose={() => setConfluenceModal(false)}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 14 }}>
            {[
              { key: 'confluenceUrl', label: 'Confluence URL',   placeholder: 'https://myorg.atlassian.net/wiki', type: 'url'      },
              { key: 'email',         label: 'Atlassian Email',  placeholder: 'you@company.com',                  type: 'email'    },
              { key: 'apiToken',      label: 'API Token',        placeholder: 'From id.atlassian.com/manage-profile/security', type: 'password' },
              { key: 'spaceKey',      label: 'Space Key',        placeholder: 'PROJ',                             type: 'text'     },
              { key: 'parentPageId',  label: 'Parent Page ID',   placeholder: 'Optional',                         type: 'text'     },
              { key: 'pageTitle',     label: 'Page Title',       placeholder: 'Optional — defaults to BRD title', type: 'text'     },
            ].map(f => (
              <div className="field" key={f.key}>
                <label>{f.label}</label>
                <input
                  type={f.type}
                  value={confluenceForm[f.key]}
                  onChange={e => setConfluenceForm(v => ({ ...v, [f.key]: e.target.value }))}
                  placeholder={f.placeholder}
                  autoComplete="off"
                />
              </div>
            ))}
            <div style={{ display: 'flex', gap: 10, justifyContent: 'flex-end', paddingTop: 8 }}>
              <button className="btn btn-ghost btn-sm" onClick={() => setConfluenceModal(false)}>Cancel</button>
              <button className="btn btn-primary btn-sm" onClick={handlePushConfluence} disabled={pushing}>
                {pushing ? <><span className="spinner" /> Pushing…</> : '⬆ Push to Confluence'}
              </button>
            </div>
          </div>
        </Modal>
      )}
    </>
  );
}
