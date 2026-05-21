import { useLocation, useNavigate } from 'react-router-dom';

const NAV = [
  { label: 'Dashboard',    icon: '▦', path: '/' },
  { label: 'Generate BRD', icon: '✦', path: '/generate' },
  { label: 'All BRDs',     icon: '☰', path: '/brds' },
  { label: 'Timeline',     icon: '⏱', path: '/timeline' },
  { label: 'Changelog',    icon: '📋', path: '/changelog' },
  { label: 'Settings',     icon: '◈', path: '/settings' },
];

// P1 — receives username and onLogout from App so the sidebar shows
//      the authenticated user and provides a sign-out button.
export default function Sidebar({ username, onLogout }) {
  const { pathname } = useLocation();
  const navigate = useNavigate();

  const initial = username ? username.charAt(0).toUpperCase() : 'G';

  return (
    <aside className="sidebar">
      <div className="logo">
        <div className="logo-icon">⚡</div>
        <div className="logo-text">Grubby</div>
        <div className="logo-badge">BETA</div>
      </div>

      <nav className="nav">
        <div className="nav-section">Workspace</div>
        {NAV.map(item => (
          <button
            key={item.path}
            className={`nav-item${pathname === item.path ? ' active' : ''}`}
            onClick={() => navigate(item.path)}
          >
            <span className="nav-icon">{item.icon}</span>
            {item.label}
          </button>
        ))}
      </nav>

      <div className="sidebar-footer">
        <div className="avatar">{initial}</div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div className="user-name" style={{ overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
            {username ?? 'My Workspace'}
          </div>
          <div className="user-plan">local instance</div>
        </div>
        {/* P1 — Sign out button */}
        <button
          title="Sign out"
          onClick={onLogout}
          style={{
            background: 'none', border: 'none', cursor: 'pointer',
            color: 'var(--dimmed)', fontSize: 14, padding: '2px 4px',
            flexShrink: 0
          }}
        >
          ⏻
        </button>
      </div>
    </aside>
  );
}
