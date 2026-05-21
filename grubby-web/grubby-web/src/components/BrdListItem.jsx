import { useNavigate } from 'react-router-dom';

const STATUS_ICON  = { COMPLETED: '📄', FAILED: '✕', QUEUED: '◷' };
const STATUS_CLASS = { COMPLETED: 'completed', FAILED: 'failed', QUEUED: 'running' };

function repoShortName(url = '') {
  try { return new URL(url).pathname.replace(/^\//, ''); } catch { return url; }
}

function timeAgo(iso) {
  const diff = Date.now() - new Date(iso).getTime();
  const m = Math.floor(diff / 60000);
  if (m < 1)  return 'just now';
  if (m < 60) return `${m}m ago`;
  const h = Math.floor(m / 60);
  if (h < 24) return `${h}h ago`;
  return `${Math.floor(h / 24)}d ago`;
}

export default function BrdListItem({ item }) {
  const navigate = useNavigate();
  const isRunning = !['COMPLETED','FAILED'].includes(item.status);
  const iconClass = isRunning ? 'running' : STATUS_CLASS[item.status] ?? 'running';

  return (
    <div className="brd-item" onClick={() => navigate(`/brds/${item.id}`)}>
      <div className={`brd-item-icon ${iconClass}`}>
        {isRunning ? '⟳' : (STATUS_ICON[item.status] ?? '📄')}
      </div>
      <div className="brd-item-info">
        <div className="brd-item-title">
          {item.featureContext?.slice(0, 60) || repoShortName(item.repoUrl)}
        </div>
        <div className="brd-item-meta">
          {repoShortName(item.repoUrl)}
          {item.branch ? ` · ${item.branch}` : ''}
          {' · '}{timeAgo(item.createdAt)}
        </div>
      </div>
      <div className="brd-item-badges">
        {isRunning ? (
          <span className="badge badge-running">{item.progressPct}%</span>
        ) : (
          <span className={`badge badge-${item.status?.toLowerCase()}`}>
            {item.status}
          </span>
        )}
      </div>
    </div>
  );
}
