import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { getDashboardStats, listBrds, ApiError } from '../api/brdApi';
import BrdListItem from '../components/BrdListItem';

export default function Dashboard() {
  const navigate = useNavigate();

  const [stats, setStats] = useState({ total: 0, completed: 0, inProgress: 0, failed: 0 });
  const [recentBrds, setRecentBrds] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    let cancelled = false;

    async function fetchAll() {
      try {
        const [statsData, pageData] = await Promise.all([
          getDashboardStats(),
          listBrds('', 'All', 0, 6),
        ]);
        if (cancelled) return;
        setStats(statsData);
        setRecentBrds(pageData.content);
      } catch (err) {
        if (cancelled) return;
        setError(err instanceof ApiError ? err.message : 'Failed to load dashboard');
      } finally {
        if (!cancelled) setLoading(false);
      }
    }

    fetchAll();
    return () => { cancelled = true; };
  }, []);

  const successRate = stats.total > 0 ? Math.round((stats.completed / stats.total) * 100) : 0;

  return (
    <>
      <div className="topbar">
        <div>
          <div className="page-title">Dashboard</div>
          <div className="page-sub">Overview of your BRD generation activity</div>
        </div>
        <div className="topbar-actions">
          <button className="btn btn-primary" onClick={() => navigate('/generate')}>
            ✦ New BRD
          </button>
        </div>
      </div>

      <div className="content">
        {error && (
          <div style={{ marginBottom: 16, padding: '10px 16px', background: 'var(--danger-bg, #2d1b1b)', color: 'var(--danger, #f87171)', borderRadius: 6, fontSize: 13 }}>
            {error}
          </div>
        )}

        {/* Stats */}
        <div className="stats-grid">
          <div className="stat-card">
            <div className="stat-label">Total BRDs</div>
            <div className="stat-value">{loading ? '—' : stats.total}</div>
            <div className="stat-delta neutral">all time</div>
          </div>
          <div className="stat-card">
            <div className="stat-label">Completed</div>
            <div className="stat-value">{loading ? '—' : stats.completed}</div>
            <div className="stat-delta up">{loading ? '' : `${successRate}% success rate`}</div>
          </div>
          <div className="stat-card">
            <div className="stat-label">In Progress</div>
            <div className="stat-value">{loading ? '—' : stats.inProgress}</div>
            <div className="stat-delta neutral">active jobs</div>
          </div>
          <div className="stat-card">
            <div className="stat-label">Failed</div>
            <div className="stat-value">{loading ? '—' : stats.failed}</div>
            <div className="stat-delta neutral">check errors</div>
          </div>
        </div>

        <div className="two-col">
          {/* Recent BRDs */}
          <div className="panel">
            <div className="panel-header">
              <span className="panel-title">Recent BRDs</span>
              <button className="btn btn-ghost btn-sm" onClick={() => navigate('/brds')}>
                View all →
              </button>
            </div>
            {loading ? (
              <div style={{ padding: '24px 20px', color: 'var(--muted)', fontSize: 13 }}>Loading…</div>
            ) : recentBrds.length === 0 ? (
              <div className="empty-state">
                <div className="empty-icon">📄</div>
                <div className="empty-title">No BRDs yet</div>
                <div className="empty-sub">Generate your first BRD to get started</div>
                <button className="btn btn-primary btn-sm" onClick={() => navigate('/generate')}>
                  ✦ Generate BRD
                </button>
              </div>
            ) : (
              recentBrds.map(item => <BrdListItem key={item.id} item={item} />)
            )}
          </div>

          {/* Quick Actions + Tips */}
          <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
            <div className="panel">
              <div className="panel-header"><span className="panel-title">Quick Actions</span></div>
              <div style={{ padding: '14px 16px', display: 'flex', flexDirection: 'column', gap: 10 }}>
                <button
                  className="btn btn-primary"
                  style={{ justifyContent: 'flex-start' }}
                  onClick={() => navigate('/generate')}
                >
                  ✦ Generate New BRD
                </button>
                <button
                  className="btn btn-ghost"
                  style={{ justifyContent: 'flex-start' }}
                  onClick={() => navigate('/brds')}
                >
                  ☰ Browse All BRDs
                </button>
                <button
                  className="btn btn-ghost"
                  style={{ justifyContent: 'flex-start' }}
                  onClick={() => navigate('/settings')}
                >
                  ◈ Configure API Key
                </button>
              </div>
            </div>

            <div className="panel">
              <div className="panel-header"><span className="panel-title">How It Works</span></div>
              <div style={{ padding: '16px 20px', display: 'flex', flexDirection: 'column', gap: 14 }}>
                {[
                  { n: 1, t: 'Enter your repo URL', d: 'Paste a public or private GitHub/GitLab URL' },
                  { n: 2, t: 'Describe the feature', d: 'Provide business context for a sharper BRD' },
                  { n: 3, t: 'AI generates the BRD', d: 'The codebase is analyzed and an LLM drafts the document' },
                  { n: 4, t: 'Download or share', d: 'Export as PDF, DOCX, or Markdown' },
                ].map(s => (
                  <div key={s.n} style={{ display: 'flex', gap: 12, alignItems: 'flex-start' }}>
                    <div style={{
                      width: 22, height: 22, borderRadius: '50%', background: 'var(--accent)',
                      color: 'white', fontSize: 11, fontWeight: 700, display: 'flex',
                      alignItems: 'center', justifyContent: 'center', flexShrink: 0
                    }}>{s.n}</div>
                    <div>
                      <div style={{ fontSize: 13, fontWeight: 600 }}>{s.t}</div>
                      <div style={{ fontSize: 12, color: 'var(--muted)', marginTop: 2 }}>{s.d}</div>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          </div>
        </div>
      </div>
    </>
  );
}
