import { useState, useEffect } from 'react';
import ReactMarkdown from 'react-markdown';
import {
  generateChangelog, getChangelogPreview,
  getChangelogDownloadUrl, listChangelogs, ApiError,
} from '../api/brdApi';
import { useChangelogStatus } from '../hooks/useChangelogStatus';
import { useToast } from '../components/Toast';

const STAGE_LABELS = {
  QUEUED:               'Waiting in queue…',
  CLONING_REPO:         'Cloning repository…',
  EXTRACTING_COMMITS:   'Extracting commits between refs…',
  GENERATING_DOCUMENT:  'Generating changelog with AI…',
  COMPLETED:            'Changelog ready',
  FAILED:               'Generation failed',
};

const STAGE_PCT = {
  QUEUED: 0, CLONING_REPO: 15, EXTRACTING_COMMITS: 40, GENERATING_DOCUMENT: 70,
  COMPLETED: 100, FAILED: 0,
};

function repoShortName(url = '') {
  try { return new URL(url).pathname.replace(/^\//, '').replace(/\.git$/, ''); }
  catch { return url; }
}

function fmtDate(iso) {
  return iso ? new Date(iso).toLocaleDateString(undefined, { year: 'numeric', month: 'short', day: 'numeric' }) : '';
}

function ProgressRing({ pct }) {
  const r = 26, circ = 2 * Math.PI * r;
  return (
    <svg width={64} height={64} style={{ transform: 'rotate(-90deg)' }}>
      <circle cx={32} cy={32} r={r} fill="none" stroke="var(--border)" strokeWidth={5} />
      <circle cx={32} cy={32} r={r} fill="none" stroke="var(--accent)" strokeWidth={5}
        strokeDasharray={circ} strokeDashoffset={circ - (pct / 100) * circ}
        style={{ transition: 'stroke-dashoffset .5s ease' }} />
      <text x={32} y={32} textAnchor="middle" dominantBaseline="central"
        style={{ fill: 'var(--text)', fontSize: 12, fontWeight: 700, transform: 'rotate(90deg)', transformOrigin: '32px 32px' }}>
        {pct}%
      </text>
    </svg>
  );
}

export default function Changelog() {
  const toast = useToast();

  const [repoUrl, setRepoUrl]     = useState('');
  const [branch, setBranch]       = useState('');
  const [authToken, setAuthToken] = useState('');
  const [fromRef, setFromRef]     = useState('');
  const [toRef, setToRef]         = useState('');
  const [urlError, setUrlError]   = useState('');
  const [fromError, setFromError] = useState('');
  const [submitting, setSubmitting] = useState(false);

  const [activeId, setActiveId]     = useState(null);
  const [preview, setPreview]       = useState(null);
  const [previewLoading, setPreviewLoading] = useState(false);
  const [renderMode, setRenderMode] = useState('rendered');

  const [history, setHistory]           = useState([]);
  const [historyLoading, setHistoryLoading] = useState(true);

  const { status } = useChangelogStatus(activeId, 3000);

  useEffect(() => {
    listChangelogs(0, 10)
      .then(r => setHistory(r.content))
      .catch(() => {})
      .finally(() => setHistoryLoading(false));
  }, []);

  useEffect(() => {
    if (status?.status === 'COMPLETED' && activeId && !preview) {
      loadPreview(activeId);
    }
  }, [status?.status]);

  async function loadPreview(id) {
    setPreviewLoading(true);
    try {
      setPreview(await getChangelogPreview(id));
    } catch (e) {
      toast(e instanceof ApiError ? e.message : 'Failed to load changelog', 'error');
    } finally {
      setPreviewLoading(false);
    }
  }

  function validate() {
    let ok = true;
    if (!repoUrl.trim()) { setUrlError('Repository URL is required'); ok = false; }
    else {
      try {
        const u = new URL(repoUrl.trim());
        if (!['http:', 'https:', 'git:'].includes(u.protocol)) {
          setUrlError('Enter a valid URL (https:// or git://)'); ok = false;
        } else setUrlError('');
      } catch { setUrlError('Enter a valid URL (https:// or git://)'); ok = false; }
    }
    if (!fromRef.trim()) { setFromError('From ref is required (tag, branch, or commit SHA)'); ok = false; }
    else setFromError('');
    return ok;
  }

  async function handleSubmit(e) {
    e.preventDefault();
    if (!validate()) return;
    setSubmitting(true);
    setPreview(null);
    setActiveId(null);
    try {
      const res = await generateChangelog({
        repoUrl:   repoUrl.trim(),
        branch:    branch.trim()    || undefined,
        authToken: authToken.trim() || undefined,
        fromRef:   fromRef.trim(),
        toRef:     toRef.trim()     || undefined,
      });
      setActiveId(res.id);
      toast('Changelog job queued!', 'success');
      listChangelogs(0, 10).then(r => setHistory(r.content)).catch(() => {});
    } catch (e) {
      toast(e instanceof ApiError ? e.message : 'Failed to submit', 'error');
    } finally {
      setSubmitting(false);
    }
  }

  function openHistoryJob(job) {
    setActiveId(job.id);
    setPreview(null);
    if (job.status === 'COMPLETED') loadPreview(job.id);
  }

  const isComplete = status?.status === 'COMPLETED';
  const isFailed   = status?.status === 'FAILED';
  const isRunning  = activeId && !['COMPLETED', 'FAILED'].includes(status?.status ?? '');
  const pct        = status?.progressPct ?? STAGE_PCT[status?.stage] ?? 0;

  return (
    <>
      <div className="topbar">
        <div>
          <div className="page-title">Changelog Generator</div>
          <div className="page-sub">Generate a Keep a Changelog document between any two git refs</div>
        </div>
        {isComplete && activeId && (
          <div className="topbar-actions">
            <button className="btn btn-ghost btn-sm"
              onClick={() => setRenderMode(m => m === 'rendered' ? 'raw' : 'rendered')}>
              {renderMode === 'rendered' ? '{ } Raw' : '⎙ Preview'}
            </button>
            <a className="btn btn-primary btn-sm"
              href={getChangelogDownloadUrl(activeId)} download>
              ⬇ Download MD
            </a>
          </div>
        )}
      </div>

      <div className="content">
        <div style={{ display: 'grid', gridTemplateColumns: '340px 1fr', gap: 20, alignItems: 'start' }}>

          {/* ── Left panel ── */}
          <div>
            <div className="panel" style={{ padding: 24, marginBottom: 16 }}>
              <div style={{ fontSize: 14, fontWeight: 700, marginBottom: 18, paddingBottom: 12, borderBottom: '1px solid var(--border)' }}>
                Generate Changelog
              </div>
              <form onSubmit={handleSubmit} noValidate>
                <div className="field">
                  <label>Repository URL</label>
                  <input type="url" value={repoUrl}
                    onChange={e => { setRepoUrl(e.target.value); setUrlError(''); }}
                    placeholder="https://github.com/owner/repo"
                    className={urlError ? 'error-input' : ''} autoFocus />
                  {urlError
                    ? <span className="error-text">{urlError}</span>
                    : <span className="hint">Public or private repository</span>}
                </div>
                <div className="field">
                  <label>From Ref <span style={{ color: 'var(--danger)', fontWeight: 400 }}>*</span></label>
                  <input type="text" value={fromRef}
                    onChange={e => { setFromRef(e.target.value); setFromError(''); }}
                    placeholder="v1.0.0 or main or abc1234"
                    className={fromError ? 'error-input' : ''} />
                  {fromError
                    ? <span className="error-text">{fromError}</span>
                    : <span className="hint">Start of range (exclusive)</span>}
                </div>
                <div className="field">
                  <label>To Ref <span style={{ color: 'var(--dimmed)', fontWeight: 400 }}>(optional)</span></label>
                  <input type="text" value={toRef}
                    onChange={e => setToRef(e.target.value)}
                    placeholder="v1.1.0 or HEAD" />
                  <span className="hint">Defaults to HEAD</span>
                </div>
                <div className="field">
                  <label>Branch <span style={{ color: 'var(--dimmed)', fontWeight: 400 }}>(optional)</span></label>
                  <input type="text" value={branch} onChange={e => setBranch(e.target.value)} placeholder="main" />
                </div>
                <div className="field" style={{ marginBottom: 20 }}>
                  <label>Auth Token <span style={{ color: 'var(--dimmed)', fontWeight: 400 }}>(private repos)</span></label>
                  <input type="password" value={authToken}
                    onChange={e => setAuthToken(e.target.value)}
                    placeholder="ghp_…" autoComplete="off" />
                </div>
                <button type="submit" className="btn btn-primary" style={{ width: '100%' }}
                  disabled={submitting || !!isRunning}>
                  {submitting
                    ? <><span className="spinner" /> Queuing…</>
                    : isRunning
                      ? <><span className="spinner" /> Generating…</>
                      : '📋 Generate Changelog'}
                </button>
              </form>
            </div>

            {/* How it works */}
            <div className="panel" style={{ padding: 18, marginBottom: 16, fontSize: 12, color: 'var(--dimmed)' }}>
              <div style={{ fontWeight: 700, color: 'var(--text)', marginBottom: 10, fontSize: 13 }}>Keep a Changelog format</div>
              {['Added', 'Changed', 'Fixed', 'Deprecated', 'Removed', 'Security'].map(s => (
                <div key={s} style={{ display: 'flex', gap: 10, alignItems: 'center', marginBottom: 5 }}>
                  <span style={{ color: 'var(--accent)', fontWeight: 700, minWidth: 16 }}>▸</span>
                  <span>### {s}</span>
                </div>
              ))}
            </div>

            {/* History */}
            {!historyLoading && history.length > 0 && (
              <div className="panel" style={{ padding: 20 }}>
                <div style={{ fontSize: 13, fontWeight: 700, marginBottom: 14, paddingBottom: 10, borderBottom: '1px solid var(--border)' }}>
                  Recent Changelogs
                </div>
                <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                  {history.map(job => {
                    const isActive = job.id === activeId;
                    const done = job.status === 'COMPLETED';
                    const failed = job.status === 'FAILED';
                    return (
                      <button key={job.id}
                        className={`panel${isActive ? ' active' : ''}`}
                        onClick={() => openHistoryJob(job)}
                        style={{ padding: '10px 12px', textAlign: 'left', cursor: 'pointer',
                          background: isActive ? 'rgba(124,106,255,0.08)' : 'transparent',
                          border: isActive ? '1px solid var(--accent)' : '1px solid transparent',
                          borderRadius: 8, width: '100%' }}>
                        <div style={{ fontSize: 12, fontWeight: 600, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                          {repoShortName(job.repoUrl)}
                        </div>
                        <div style={{ fontSize: 11, color: 'var(--dimmed)', marginTop: 3 }}>
                          {job.fromRef} → {job.toRef || 'HEAD'}
                        </div>
                        <div style={{ display: 'flex', justifyContent: 'space-between', marginTop: 4, fontSize: 11 }}>
                          <span style={{ color: done ? 'var(--success)' : failed ? 'var(--danger)' : 'var(--warn)' }}>
                            {done ? `✓ ${job.commitCount} commits` : failed ? '✕ Failed' : '⏱ Running'}
                          </span>
                          <span style={{ color: 'var(--dimmed)' }}>{fmtDate(job.createdAt)}</span>
                        </div>
                      </button>
                    );
                  })}
                </div>
              </div>
            )}
          </div>

          {/* ── Right panel ── */}
          <div>
            {!activeId && (
              <div className="panel" style={{ padding: 48, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 12, color: 'var(--dimmed)', minHeight: 320 }}>
                <div style={{ fontSize: 36, opacity: 0.3 }}>📋</div>
                <div style={{ fontSize: 14, fontWeight: 600 }}>No changelog selected</div>
                <div style={{ fontSize: 12, textAlign: 'center', maxWidth: 280 }}>
                  Enter a repository and two refs to generate a changelog, or pick one from your history.
                </div>
              </div>
            )}

            {activeId && (
              <div className="panel" style={{ padding: 24, marginBottom: 20 }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: 20 }}>
                  {isRunning  && <ProgressRing pct={pct} />}
                  {isComplete && <div style={{ width: 64, height: 64, display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 28, color: 'var(--success)' }}>✓</div>}
                  {isFailed   && <div style={{ width: 64, height: 64, display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 28, color: 'var(--danger)' }}>✕</div>}
                  <div style={{ flex: 1 }}>
                    <div style={{ fontWeight: 700, marginBottom: 4, color: isFailed ? 'var(--danger)' : isComplete ? 'var(--success)' : 'var(--text)' }}>
                      {STAGE_LABELS[status?.stage] ?? status?.stage ?? 'Queued…'}
                    </div>
                    {status?.commitCount > 0 && (
                      <div style={{ fontSize: 12, color: 'var(--dimmed)', fontFamily: 'var(--mono)' }}>
                        {status.commitCount} commits in range
                      </div>
                    )}
                    {isFailed && status?.errorMessage && (
                      <div style={{ fontSize: 12, color: 'var(--danger)', marginTop: 6 }}>
                        {status.errorMessage}
                      </div>
                    )}
                  </div>
                </div>
              </div>
            )}

            {previewLoading && (
              <div className="panel" style={{ padding: 32, textAlign: 'center', color: 'var(--dimmed)' }}>
                <span className="spinner" style={{ marginRight: 8 }} />Loading changelog…
              </div>
            )}

            {preview && !previewLoading && (
              <div className="panel" style={{ padding: 28 }}>
                {renderMode === 'rendered'
                  ? <div className="markdown-body"><ReactMarkdown>{preview}</ReactMarkdown></div>
                  : <pre style={{ fontFamily: 'var(--mono)', fontSize: 12, color: 'var(--text)', whiteSpace: 'pre-wrap', wordBreak: 'break-word', margin: 0, maxHeight: '72vh', overflowY: 'auto' }}>{preview}</pre>
                }
              </div>
            )}
          </div>
        </div>
      </div>
    </>
  );
}
