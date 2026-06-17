import { useState, useEffect } from 'react';
import ReactMarkdown from 'react-markdown';
import {
  generateTimeline, getTimelinePreview, getTimelineDownloadUrl,
  listTimelines, shareTimeline,
  getTimelineVisualData, getTimelineContribution, getTimelineArchitecture,
  getTimelineFeatureProgress, getTimelineFeatureProgressNarrative,
  ApiError,
} from '../api/brdApi';
import { useTimelineStatus } from '../hooks/useTimelineStatus';
import { useToast } from '../components/Toast';
import TimelineVisual from '../components/TimelineVisual';
import FeatureProgressVisual from '../components/FeatureProgressVisual';

// ── Constants ────────────────────────────────────────────────────────────────

const STAGE_LABELS = {
  QUEUED:                       'Waiting in queue…',
  CLONING_REPO:                 'Cloning repository…',
  EXTRACTING_COMMITS:           'Extracting & filtering commit history…',
  GENERATING_DOCUMENT:          'Generating timeline with AI…',
  GENERATING_FEATURE_PROGRESS:  'Mapping feature progression…',
  COMPLETED:                    'Timeline ready',
  FAILED:                       'Generation failed',
};

const STAGE_PCT = {
  QUEUED: 0, CLONING_REPO: 10, EXTRACTING_COMMITS: 35,
  GENERATING_DOCUMENT: 65, COMPLETED: 100, FAILED: 0,
};

const ARCH_ICONS = {
  CI_CD: '⚙', DOCKER: '🐳', TESTING: '✓', DATABASE: '🗄',
  API_SPEC: '📋', INFRASTRUCTURE: '🏗', SECURITY: '🔒', MONITORING: '📊', BUILD_TOOL: '🔨',
};

function repoShortName(url = '') {
  try { return new URL(url).pathname.replace(/^\//, '').replace(/\.git$/, ''); }
  catch { return url; }
}

function fmtDate(iso) {
  return iso ? new Date(iso).toLocaleDateString(undefined, { year: 'numeric', month: 'short', day: 'numeric' }) : '';
}

// ── Sub-components ────────────────────────────────────────────────────────────

function ProgressRing({ pct }) {
  const r = 28, circ = 2 * Math.PI * r;
  return (
    <svg width={68} height={68} style={{ transform: 'rotate(-90deg)' }}>
      <circle cx={34} cy={34} r={r} fill="none" stroke="var(--border)" strokeWidth={5} />
      <circle cx={34} cy={34} r={r} fill="none" stroke="var(--accent)" strokeWidth={5}
        strokeDasharray={circ} strokeDashoffset={circ - (pct / 100) * circ}
        style={{ transition: 'stroke-dashoffset .5s ease' }} />
      <text x={34} y={34} textAnchor="middle" dominantBaseline="central"
        style={{ fill: 'var(--text)', fontSize: 13, fontWeight: 700, transform: 'rotate(90deg)', transformOrigin: '34px 34px' }}>
        {pct}%
      </text>
    </svg>
  );
}

function StatusPanel({ status }) {
  if (!status) return null;
  const isRunning  = !['COMPLETED', 'FAILED'].includes(status.status);
  const isFailed   = status.status === 'FAILED';
  const isComplete = status.status === 'COMPLETED';
  const pct        = status.progressPct ?? STAGE_PCT[status.stage] ?? 0;
  return (
    <div className="panel" style={{ padding: 24, marginBottom: 20 }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 20 }}>
        {isRunning  && <ProgressRing pct={pct} />}
        {isComplete && <div style={{ width: 68, height: 68, display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 32, color: 'var(--success)' }}>✓</div>}
        {isFailed   && <div style={{ width: 68, height: 68, display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 32, color: 'var(--danger)' }}>✕</div>}
        <div style={{ flex: 1 }}>
          <div style={{ fontWeight: 700, marginBottom: 4, color: isFailed ? 'var(--danger)' : isComplete ? 'var(--success)' : 'var(--text)' }}>
            {STAGE_LABELS[status.stage] ?? status.stage}
          </div>
          {status.totalCommits > 0 && (
            <div style={{ fontSize: 12, color: 'var(--dimmed)', fontFamily: 'var(--mono)' }}>
              {isComplete
                ? `Analysed ${status.analyzedCommits} of ${status.totalCommits} commits`
                : `${status.totalCommits} commits found in repo`}
            </div>
          )}
          {isFailed && status.errorMessage && (
            <div style={{ fontSize: 12, color: 'var(--danger)', marginTop: 6, fontFamily: 'var(--mono)' }}>
              {status.errorMessage}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}

// ── Main page ─────────────────────────────────────────────────────────────────

export default function Timeline() {
  const toast = useToast();

  // Form state
  const [repoUrl, setRepoUrl]     = useState('');
  const [branch, setBranch]       = useState('');
  const [authToken, setAuthToken] = useState('');
  const [urlError, setUrlError]   = useState('');
  const [submitting, setSubmitting] = useState(false);

  // Active job
  const [activeId, setActiveId]   = useState(null);
  const [activeTab, setActiveTab] = useState('document'); // 'document' | 'visual' | 'stats' | 'features'

  // Document tab
  const [preview, setPreview]     = useState(null);
  const [previewLoading, setPreviewLoading] = useState(false);
  const [renderMode, setRenderMode] = useState('rendered');

  // Visual tab
  const [commits, setCommits]           = useState([]);
  const [commitsLoading, setCommitsLoading] = useState(false);

  // Stats tab
  const [contribution, setContribution] = useState(null);
  const [architecture, setArchitecture] = useState([]);
  const [statsLoading, setStatsLoading] = useState(false);

  // Features tab
  const [featureProgress, setFeatureProgress] = useState(null);
  const [fpNarrative, setFpNarrative]         = useState(null);
  const [fpLoading, setFpLoading]             = useState(false);
  const [fpView, setFpView]                   = useState('visual'); // 'visual' | 'narrative'

  // Share
  const [shareUrl, setShareUrl]   = useState(null);
  const [shareCopied, setShareCopied] = useState(false);
  const [sharing, setSharing]     = useState(false);

  // History
  const [history, setHistory]     = useState([]);
  const [historyLoading, setHistoryLoading] = useState(true);

  const { status, error: pollError } = useTimelineStatus(activeId, 3000);

  useEffect(() => {
    listTimelines(0, 10)
      .then(r => setHistory(r.content))
      .catch(() => {})
      .finally(() => setHistoryLoading(false));
  }, []);

  // When job completes, load all data for all tabs
  useEffect(() => {
    if (status?.status === 'COMPLETED' && activeId) {
      if (!preview)          loadPreview(activeId);
      if (!commits.length)   loadVisualData(activeId);
      if (!contribution)     loadStatsData(activeId);
      if (!featureProgress)  loadFeatureProgress(activeId);
    }
  }, [status?.status]);

  async function loadPreview(id) {
    setPreviewLoading(true);
    try { setPreview(await getTimelinePreview(id)); }
    catch (e) { toast(e instanceof ApiError ? e.message : 'Failed to load preview', 'error'); }
    finally { setPreviewLoading(false); }
  }

  async function loadVisualData(id) {
    setCommitsLoading(true);
    try { setCommits(await getTimelineVisualData(id)); }
    catch { /* non-fatal */ }
    finally { setCommitsLoading(false); }
  }

  async function loadStatsData(id) {
    setStatsLoading(true);
    try {
      const [contrib, arch] = await Promise.all([
        getTimelineContribution(id),
        getTimelineArchitecture(id),
      ]);
      setContribution(contrib);
      setArchitecture(arch);
    } catch { /* non-fatal */ }
    finally { setStatsLoading(false); }
  }

  async function loadFeatureProgress(id) {
    setFpLoading(true);
    try {
      const [fp, narrative] = await Promise.all([
        getTimelineFeatureProgress(id),
        getTimelineFeatureProgressNarrative(id),
      ]);
      setFeatureProgress(fp);
      setFpNarrative(narrative);
    } catch { /* non-fatal */ }
    finally { setFpLoading(false); }
  }

  function validate() {
    if (!repoUrl.trim()) { setUrlError('Repository URL is required'); return false; }
    try {
      const u = new URL(repoUrl.trim());
      if (!['http:', 'https:', 'git:'].includes(u.protocol)) {
        setUrlError('Enter a valid URL (https:// or git://)'); return false;
      }
    } catch { setUrlError('Enter a valid URL (https:// or git://)'); return false; }
    setUrlError(''); return true;
  }

  async function handleSubmit(e) {
    e.preventDefault();
    if (!validate()) return;
    setSubmitting(true);
    setPreview(null); setCommits([]); setContribution(null); setArchitecture([]);
    setFeatureProgress(null); setFpNarrative(null);
    setActiveId(null); setShareUrl(null);
    try {
      const res = await generateTimeline({
        repoUrl: repoUrl.trim(),
        branch:    branch.trim()    || undefined,
        authToken: authToken.trim() || undefined,
      });
      setActiveId(res.id);
      setActiveTab('document');
      toast('Timeline job queued!', 'success');
      listTimelines(0, 10).then(r => setHistory(r.content)).catch(() => {});
    } catch (e) {
      toast(e instanceof ApiError ? e.message : 'Failed to submit', 'error');
    } finally { setSubmitting(false); }
  }

  function openHistoryJob(job) {
    setActiveId(job.id);
    setPreview(null); setCommits([]); setContribution(null); setArchitecture([]);
    setFeatureProgress(null); setFpNarrative(null);
    setShareUrl(null); setActiveTab('document');
    if (job.status === 'COMPLETED') {
      loadPreview(job.id);
      loadVisualData(job.id);
      loadStatsData(job.id);
      loadFeatureProgress(job.id);
    }
  }

  async function handleShare() {
    if (shareUrl) {
      navigator.clipboard.writeText(shareUrl).then(() => {
        setShareCopied(true);
        setTimeout(() => setShareCopied(false), 2000);
      });
      return;
    }
    setSharing(true);
    try {
      const res = await shareTimeline(activeId);
      setShareUrl(res.shareUrl);
      navigator.clipboard.writeText(res.shareUrl).then(() => {
        setShareCopied(true);
        setTimeout(() => setShareCopied(false), 2000);
      });
      toast('Share link copied!', 'success');
    } catch (e) {
      toast(e instanceof ApiError ? e.message : 'Failed to create share link', 'error');
    } finally { setSharing(false); }
  }

  const isComplete = status?.status === 'COMPLETED';
  const isRunning  = activeId && !['COMPLETED', 'FAILED'].includes(status?.status ?? '');

  return (
    <>
      {/* ── Topbar ── */}
      <div className="topbar">
        <div>
          <div className="page-title">Development Timeline</div>
          <div className="page-sub">Analyse a repository's git history to map how the project evolved</div>
        </div>
        {isComplete && activeId && (
          <div className="topbar-actions">
            <button className="btn btn-ghost btn-sm" disabled={sharing}
              onClick={handleShare}
              title={shareUrl ? 'Copy share link' : 'Create public share link'}>
              {shareCopied ? '✓ Copied!' : sharing ? '…' : shareUrl ? '🔗 Copy Link' : '🔗 Share'}
            </button>
            {activeTab === 'document' && (
              <button className="btn btn-ghost btn-sm"
                onClick={() => setRenderMode(m => m === 'rendered' ? 'raw' : 'rendered')}>
                {renderMode === 'rendered' ? '{ } Raw' : '⎙ Preview'}
              </button>
            )}
            <a className="btn btn-primary btn-sm" href={getTimelineDownloadUrl(activeId)} download>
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
                Analyse Repository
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
                    : <span className="hint">Public or private repo. Provide a PAT for private repos.</span>}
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
                  <span className="hint">Never stored permanently</span>
                </div>
                <button type="submit" className="btn btn-primary" style={{ width: '100%' }}
                  disabled={submitting || !!isRunning}>
                  {submitting
                    ? <><span className="spinner" /> Queuing…</>
                    : isRunning
                      ? <><span className="spinner" /> Analysing…</>
                      : '⏱ Generate Timeline'}
                </button>
              </form>
            </div>

            <div className="panel" style={{ padding: 18, marginBottom: 16, fontSize: 12, color: 'var(--dimmed)' }}>
              <div style={{ fontWeight: 700, color: 'var(--text)', marginBottom: 10, fontSize: 13 }}>What you get</div>
              {[
                ['⏱', 'Interactive visual timeline of commits'],
                ['◈', 'AI narrative: phases, features, milestones'],
                ['✦', 'Feature progress: how each area evolved stage by stage'],
                ['📊', 'Contributor stats & knowledge silos'],
                ['🏗', 'Architecture evolution signals'],
                ['🔗', 'Shareable public link'],
              ].map(([icon, text]) => (
                <div key={text} style={{ display: 'flex', gap: 10, alignItems: 'flex-start', marginBottom: 6 }}>
                  <span style={{ color: 'var(--accent)', fontWeight: 700, minWidth: 20 }}>{icon}</span>
                  <span>{text}</span>
                </div>
              ))}
            </div>

            {!historyLoading && history.length > 0 && (
              <div className="panel" style={{ padding: 20 }}>
                <div style={{ fontSize: 13, fontWeight: 700, marginBottom: 14, paddingBottom: 10, borderBottom: '1px solid var(--border)' }}>
                  Recent Timelines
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
                        <div style={{ display: 'flex', justifyContent: 'space-between', marginTop: 4, fontSize: 11 }}>
                          <span style={{ color: done ? 'var(--success)' : failed ? 'var(--danger)' : 'var(--warn)' }}>
                            {done ? `✓ ${job.totalCommits} commits` : failed ? '✕ Failed' : '⏱ Running'}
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
                <div style={{ fontSize: 36, opacity: 0.3 }}>⏱</div>
                <div style={{ fontSize: 14, fontWeight: 600 }}>No timeline selected</div>
                <div style={{ fontSize: 12, textAlign: 'center', maxWidth: 280 }}>
                  Submit a repository on the left, or pick one from your history.
                </div>
              </div>
            )}

            {activeId && <StatusPanel status={status} />}

            {pollError && (
              <div style={{ color: 'var(--danger)', fontSize: 12, marginBottom: 12 }}>
                Polling error: {pollError}
              </div>
            )}

            {/* Commit stats summary */}
            {isComplete && status?.analyzedCommits > 0 && (
              <div style={{ display: 'flex', gap: 12, marginBottom: 16 }}>
                {[
                  { label: 'Total commits',  value: status.totalCommits?.toLocaleString()    ?? '—' },
                  { label: 'Analysed',       value: status.analyzedCommits?.toLocaleString() ?? '—' },
                  { label: 'Compression',    value: status.totalCommits > 0 ? `${Math.round((1 - status.analyzedCommits / status.totalCommits) * 100)}%` : '—' },
                ].map(({ label, value }) => (
                  <div key={label} className="panel" style={{ flex: 1, padding: '12px 16px' }}>
                    <div style={{ fontSize: 11, color: 'var(--dimmed)', marginBottom: 4 }}>{label}</div>
                    <div style={{ fontSize: 20, fontWeight: 800, color: 'var(--accent)', fontFamily: 'var(--mono)' }}>{value}</div>
                  </div>
                ))}
              </div>
            )}

            {/* Tab navigation */}
            {isComplete && activeId && (
              <div style={{ display: 'flex', gap: 6, marginBottom: 16 }}>
                {[
                  { key: 'document', label: '⎙ Document' },
                  { key: 'visual',   label: '◈ Visual' },
                  { key: 'stats',    label: '📊 Stats' },
                  { key: 'features', label: '✦ Features' },
                ].map(({ key, label }) => (
                  <button key={key}
                    onClick={() => setActiveTab(key)}
                    style={{ padding: '6px 16px', borderRadius: 6, fontSize: 12, fontWeight: 600, cursor: 'pointer',
                      background: activeTab === key ? 'var(--accent)' : 'transparent',
                      color: activeTab === key ? '#fff' : 'var(--dimmed)',
                      border: `1px solid ${activeTab === key ? 'var(--accent)' : 'var(--border)'}` }}>
                    {label}
                  </button>
                ))}
              </div>
            )}

            {/* ── Document tab ── */}
            {activeTab === 'document' && (
              <>
                {previewLoading && (
                  <div className="panel" style={{ padding: 32, textAlign: 'center', color: 'var(--dimmed)' }}>
                    <span className="spinner" style={{ marginRight: 8 }} />Loading timeline…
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
              </>
            )}

            {/* ── Visual tab ── */}
            {activeTab === 'visual' && (
              <div className="panel" style={{ padding: 20 }}>
                {commitsLoading
                  ? <div style={{ textAlign: 'center', color: 'var(--dimmed)', padding: 32 }}><span className="spinner" style={{ marginRight: 8 }} />Loading visual data…</div>
                  : <TimelineVisual commits={commits} />
                }
              </div>
            )}

            {/* ── Stats tab ── */}
            {activeTab === 'stats' && (
              <>
                {statsLoading && (
                  <div className="panel" style={{ padding: 32, textAlign: 'center', color: 'var(--dimmed)' }}>
                    <span className="spinner" style={{ marginRight: 8 }} />Loading statistics…
                  </div>
                )}

                {!statsLoading && architecture.length > 0 && (
                  <div className="panel" style={{ padding: 20, marginBottom: 16 }}>
                    <div style={{ fontSize: 13, fontWeight: 700, marginBottom: 14, paddingBottom: 10, borderBottom: '1px solid var(--border)' }}>
                      Architecture Evolution
                    </div>
                    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill,minmax(220px,1fr))', gap: 10 }}>
                      {architecture.map(s => (
                        <div key={s.type} style={{ padding: '12px 14px', background: 'var(--bg)', borderRadius: 8, border: '1px solid var(--border)' }}>
                          <div style={{ fontSize: 22, marginBottom: 6 }}>{ARCH_ICONS[s.type] ?? '◈'}</div>
                          <div style={{ fontSize: 12, fontWeight: 700, marginBottom: 2 }}>{s.title}</div>
                          <div style={{ fontSize: 11, color: 'var(--dimmed)', marginBottom: 4 }}>{s.date}</div>
                          <div style={{ fontSize: 11, color: 'var(--dimmed)', lineHeight: 1.4 }}>{s.description}</div>
                        </div>
                      ))}
                    </div>
                  </div>
                )}

                {!statsLoading && contribution && contribution.authors?.length > 0 && (
                  <div className="panel" style={{ padding: 20, marginBottom: 16 }}>
                    <div style={{ fontSize: 13, fontWeight: 700, marginBottom: 14, paddingBottom: 10, borderBottom: '1px solid var(--border)' }}>
                      Contributor Intelligence
                    </div>
                    <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
                      {contribution.authors.map(a => {
                        const maxCommits = contribution.authors[0].commitCount;
                        const barPct = maxCommits > 0 ? (a.commitCount / maxCommits) * 100 : 0;
                        return (
                          <div key={a.author} style={{ padding: '12px 14px', background: 'var(--bg)', borderRadius: 8, border: '1px solid var(--border)' }}>
                            <div style={{ display: 'flex', alignItems: 'center', gap: 10, marginBottom: 8 }}>
                              <div style={{ width: 30, height: 30, borderRadius: '50%', background: 'var(--accent)', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 13, fontWeight: 700, flexShrink: 0 }}>
                                {a.author.charAt(0).toUpperCase()}
                              </div>
                              <div style={{ flex: 1, minWidth: 0 }}>
                                <div style={{ fontSize: 12, fontWeight: 600 }}>{a.author}</div>
                                <div style={{ fontSize: 11, color: 'var(--dimmed)' }}>
                                  {a.commitCount} commits · {a.firstCommit} → {a.lastCommit}
                                </div>
                              </div>
                              <div style={{ fontSize: 11, color: 'var(--dimmed)', fontFamily: 'var(--mono)' }}>
                                {a.totalFiles} files
                              </div>
                            </div>
                            <div style={{ height: 4, background: 'var(--border)', borderRadius: 2, marginBottom: 6 }}>
                              <div style={{ width: `${barPct}%`, height: '100%', background: 'var(--accent)', borderRadius: 2 }} />
                            </div>
                            {a.primaryAreas.length > 0 && (
                              <div style={{ display: 'flex', flexWrap: 'wrap', gap: 4 }}>
                                {a.primaryAreas.map(area => (
                                  <span key={area} style={{ fontSize: 10, padding: '2px 7px', background: 'rgba(124,106,255,0.12)', color: 'var(--accent)', borderRadius: 4 }}>
                                    {area}
                                  </span>
                                ))}
                              </div>
                            )}
                          </div>
                        );
                      })}
                    </div>

                    {contribution.knowledgeSilos?.length > 0 && (
                      <div style={{ marginTop: 16, padding: '12px 14px', background: 'rgba(251,191,36,0.06)', borderRadius: 8, border: '1px solid rgba(251,191,36,0.2)' }}>
                        <div style={{ fontSize: 12, fontWeight: 700, color: '#f59e0b', marginBottom: 6 }}>
                          ⚠ Knowledge Silos Detected
                        </div>
                        <div style={{ fontSize: 11, color: 'var(--dimmed)', marginBottom: 8 }}>
                          These areas have only been worked on by a single contributor:
                        </div>
                        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 6 }}>
                          {contribution.knowledgeSilos.map(s => (
                            <span key={s} style={{ fontSize: 11, padding: '3px 8px', background: 'rgba(251,191,36,0.1)', color: '#f59e0b', borderRadius: 4, fontFamily: 'var(--mono)' }}>
                              {s}
                            </span>
                          ))}
                        </div>
                      </div>
                    )}
                  </div>
                )}

                {!statsLoading && !architecture.length && !contribution && (
                  <div className="panel" style={{ padding: 32, textAlign: 'center', color: 'var(--dimmed)' }}>
                    No statistics available for this timeline.
                  </div>
                )}
              </>
            )}

            {/* ── Features tab ── */}
            {activeTab === 'features' && (
              <>
                {fpLoading && (
                  <div className="panel" style={{ padding: 32, textAlign: 'center', color: 'var(--dimmed)' }}>
                    <span className="spinner" style={{ marginRight: 8 }} />Mapping feature progression…
                  </div>
                )}

                {!fpLoading && (featureProgress || fpNarrative) && (
                  <>
                    {/* Sub-toggle: Visual / Narrative */}
                    <div style={{ display: 'flex', gap: 6, marginBottom: 16, padding: '4px', background: 'var(--bg)', borderRadius: 8, border: '1px solid var(--border)', width: 'fit-content' }}>
                      {[
                        { key: 'visual',    label: '◈ Clusters' },
                        { key: 'narrative', label: '⎙ Narrative' },
                      ].map(({ key, label }) => (
                        <button key={key}
                          onClick={() => setFpView(key)}
                          style={{ padding: '5px 14px', borderRadius: 6, fontSize: 12, fontWeight: 600, cursor: 'pointer', border: 'none',
                            background: fpView === key ? 'var(--surface)' : 'transparent',
                            color: fpView === key ? 'var(--text)' : 'var(--dimmed)',
                            boxShadow: fpView === key ? '0 1px 3px rgba(0,0,0,0.2)' : 'none' }}>
                          {label}
                        </button>
                      ))}
                    </div>

                    {fpView === 'visual' && (
                      <FeatureProgressVisual data={featureProgress} />
                    )}

                    {fpView === 'narrative' && fpNarrative && (
                      <div className="panel" style={{ padding: 28 }}>
                        <div className="markdown-body">
                          <ReactMarkdown>{fpNarrative}</ReactMarkdown>
                        </div>
                      </div>
                    )}

                    {fpView === 'narrative' && !fpNarrative && (
                      <div className="panel" style={{ padding: 32, textAlign: 'center', color: 'var(--dimmed)' }}>
                        Feature narrative not available for this timeline.
                      </div>
                    )}
                  </>
                )}

                {!fpLoading && !featureProgress && !fpNarrative && (
                  <div className="panel" style={{ padding: 32, textAlign: 'center', color: 'var(--dimmed)' }}>
                    Feature progress data not available for this timeline.
                  </div>
                )}
              </>
            )}
          </div>
        </div>
      </div>
    </>
  );
}
