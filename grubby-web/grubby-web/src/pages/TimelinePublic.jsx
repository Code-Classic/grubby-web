import { useState, useEffect } from 'react';
import { useParams } from 'react-router-dom';
import ReactMarkdown from 'react-markdown';
import { getPublicTimeline } from '../api/brdApi';
import TimelineVisual from '../components/TimelineVisual';

function repoShortName(url = '') {
  try { return new URL(url).pathname.replace(/^\//, '').replace(/\.git$/, ''); }
  catch { return url; }
}

function fmtDate(iso) {
  return iso ? new Date(iso).toLocaleDateString(undefined, { year: 'numeric', month: 'long', day: 'numeric' }) : '';
}

function safeParse(json, fallback) {
  try { return JSON.parse(json); } catch { return fallback; }
}

const ARCH_ICONS = {
  CI_CD: '⚙', DOCKER: '🐳', TESTING: '✓', DATABASE: '🗄',
  API_SPEC: '📋', INFRASTRUCTURE: '🏗', SECURITY: '🔒', MONITORING: '📊', BUILD_TOOL: '🔨',
};

export default function TimelinePublic() {
  const { token } = useParams();
  const [data, setData]       = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError]     = useState(null);
  const [view, setView]       = useState('visual'); // 'visual' | 'document'

  useEffect(() => {
    if (!token) return;
    getPublicTimeline(token)
      .then(setData)
      .catch(e => setError(e.message || 'Timeline not found'))
      .finally(() => setLoading(false));
  }, [token]);

  if (loading) {
    return (
      <div style={{ minHeight: '100vh', display: 'flex', alignItems: 'center', justifyContent: 'center', background: 'var(--bg, #0f0f11)' }}>
        <div style={{ textAlign: 'center', color: 'var(--dimmed, #888)' }}>
          <div className="spinner" style={{ width: 32, height: 32, margin: '0 auto 16px' }} />
          <div>Loading timeline…</div>
        </div>
      </div>
    );
  }

  if (error) {
    return (
      <div style={{ minHeight: '100vh', display: 'flex', alignItems: 'center', justifyContent: 'center', background: 'var(--bg, #0f0f11)' }}>
        <div style={{ textAlign: 'center', color: 'var(--danger, #f87171)' }}>
          <div style={{ fontSize: 48, marginBottom: 16 }}>⚠</div>
          <div style={{ fontSize: 18, fontWeight: 700 }}>Timeline Not Available</div>
          <div style={{ fontSize: 13, marginTop: 8, color: 'var(--dimmed, #888)' }}>{error}</div>
          <a href="/" style={{ display: 'inline-block', marginTop: 24, color: 'var(--accent, #7c6aff)', fontSize: 13 }}>
            ← Generate your own timeline
          </a>
        </div>
      </div>
    );
  }

  const commits      = safeParse(data.commitDataJson, []);
  const contribution = safeParse(data.contributionJson, { authors: [], knowledgeSilos: [] });
  const architecture = safeParse(data.architectureJson, []);
  const repoName     = repoShortName(data.repoUrl);

  return (
    <div style={{ minHeight: '100vh', background: 'var(--bg, #0f0f11)', color: 'var(--text, #e8e8e8)' }}>
      {/* ── Header ── */}
      <div style={{ borderBottom: '1px solid var(--border, #222)', padding: '20px 32px', display: 'flex', alignItems: 'center', gap: 16 }}>
        <div style={{ fontSize: 22, fontWeight: 800 }}>⏱ {repoName}</div>
        <div style={{ flex: 1, fontSize: 12, color: 'var(--dimmed, #888)' }}>
          {data.repoUrl} · {data.totalCommits?.toLocaleString()} commits · Generated {fmtDate(data.createdAt)}
        </div>
        <a href="/"
          style={{ background: 'var(--accent, #7c6aff)', color: '#fff', padding: '7px 16px', borderRadius: 6, fontSize: 12, fontWeight: 600, textDecoration: 'none' }}>
          Generate yours →
        </a>
      </div>

      <div style={{ maxWidth: 1100, margin: '0 auto', padding: '24px 32px' }}>
        {/* ── Stats bar ── */}
        <div style={{ display: 'flex', gap: 12, marginBottom: 24 }}>
          {[
            { label: 'Total commits', value: data.totalCommits?.toLocaleString() ?? '—' },
            { label: 'Analysed',      value: data.analyzedCommits?.toLocaleString() ?? '—' },
            { label: 'Contributors',  value: contribution.totalAuthors ?? '—' },
            { label: 'Arch signals',  value: architecture.length },
          ].map(({ label, value }) => (
            <div key={label} style={{ flex: 1, padding: '12px 16px', background: 'var(--surface, #1a1a1f)', borderRadius: 8, border: '1px solid var(--border, #222)' }}>
              <div style={{ fontSize: 11, color: 'var(--dimmed, #888)', marginBottom: 4 }}>{label}</div>
              <div style={{ fontSize: 22, fontWeight: 800, color: 'var(--accent, #7c6aff)', fontFamily: 'var(--mono)' }}>{value}</div>
            </div>
          ))}
        </div>

        {/* ── View toggle ── */}
        <div style={{ display: 'flex', gap: 8, marginBottom: 20 }}>
          {['visual', 'document'].map(v => (
            <button key={v} onClick={() => setView(v)}
              style={{ padding: '6px 16px', borderRadius: 6, fontSize: 12, fontWeight: 600, cursor: 'pointer',
                background: view === v ? 'var(--accent, #7c6aff)' : 'transparent',
                color: view === v ? '#fff' : 'var(--dimmed, #888)',
                border: `1px solid ${view === v ? 'var(--accent, #7c6aff)' : 'var(--border, #333)'}` }}>
              {v === 'visual' ? '◈ Visual' : '⎙ Document'}
            </button>
          ))}
        </div>

        {/* ── Visual timeline ── */}
        {view === 'visual' && (
          <>
            <div style={{ background: 'var(--surface, #1a1a1f)', borderRadius: 10, border: '1px solid var(--border, #222)', padding: 20, marginBottom: 20 }}>
              <TimelineVisual commits={commits} />
            </div>

            {/* Architecture signals */}
            {architecture.length > 0 && (
              <div style={{ marginBottom: 20 }}>
                <div style={{ fontSize: 13, fontWeight: 700, marginBottom: 12 }}>Architecture Milestones</div>
                <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill,minmax(240px,1fr))', gap: 10 }}>
                  {architecture.map(s => (
                    <div key={s.type} style={{ background: 'var(--surface, #1a1a1f)', borderRadius: 8, border: '1px solid var(--border, #222)', padding: '12px 14px' }}>
                      <div style={{ fontSize: 20, marginBottom: 6 }}>{ARCH_ICONS[s.type] ?? '◈'}</div>
                      <div style={{ fontSize: 12, fontWeight: 700 }}>{s.title}</div>
                      <div style={{ fontSize: 11, color: 'var(--dimmed, #888)', marginTop: 3 }}>{s.date}</div>
                    </div>
                  ))}
                </div>
              </div>
            )}

            {/* Contributors */}
            {contribution.authors?.length > 0 && (
              <div>
                <div style={{ fontSize: 13, fontWeight: 700, marginBottom: 12 }}>Contributors</div>
                <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                  {contribution.authors.map(a => (
                    <div key={a.author} style={{ display: 'flex', alignItems: 'center', gap: 12, background: 'var(--surface, #1a1a1f)', borderRadius: 8, border: '1px solid var(--border, #222)', padding: '10px 14px' }}>
                      <div style={{ width: 32, height: 32, borderRadius: '50%', background: 'var(--accent, #7c6aff)', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 14, fontWeight: 700, flexShrink: 0 }}>
                        {a.author.charAt(0).toUpperCase()}
                      </div>
                      <div style={{ flex: 1, minWidth: 0 }}>
                        <div style={{ fontSize: 12, fontWeight: 600 }}>{a.author}</div>
                        <div style={{ fontSize: 11, color: 'var(--dimmed, #888)' }}>
                          {a.commitCount} commits · {a.firstCommit} → {a.lastCommit}
                        </div>
                      </div>
                      <div style={{ fontSize: 11, color: 'var(--dimmed, #888)', fontFamily: 'var(--mono)', textAlign: 'right' }}>
                        {a.primaryAreas.slice(0, 3).join(', ')}
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            )}
          </>
        )}

        {/* ── Document view ── */}
        {view === 'document' && data.markdownContent && (
          <div style={{ background: 'var(--surface, #1a1a1f)', borderRadius: 10, border: '1px solid var(--border, #222)', padding: 28 }}>
            <div className="markdown-body">
              <ReactMarkdown>{data.markdownContent}</ReactMarkdown>
            </div>
          </div>
        )}
      </div>

      {/* ── Footer ── */}
      <div style={{ textAlign: 'center', padding: '32px 0', fontSize: 12, color: 'var(--dimmed, #888)', borderTop: '1px solid var(--border, #222)', marginTop: 40 }}>
        Generated by <a href="/" style={{ color: 'var(--accent, #7c6aff)', textDecoration: 'none' }}>Grubby</a> — AI-powered development intelligence
      </div>
    </div>
  );
}
