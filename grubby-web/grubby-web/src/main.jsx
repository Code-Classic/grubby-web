import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import './index.css';

import { ToastProvider } from './components/Toast';
import { useAuth }       from './hooks/useAuth';
import Sidebar       from './components/Sidebar';
import Dashboard     from './pages/Dashboard';
import Generate      from './pages/Generate';
import AllBrds       from './pages/AllBrds';
import BrdDetail     from './pages/BrdDetail';
import Settings      from './pages/Settings';
import Timeline      from './pages/Timeline';
import TimelinePublic from './pages/TimelinePublic';
import Changelog     from './pages/Changelog';
import Login         from './pages/Login';

/**
 * P1 — Route guard. Unauthenticated users are sent to /login.
 * Authenticated users trying to reach /login are sent to /.
 */
function ProtectedRoute({ children, isAuthenticated }) {
  return isAuthenticated ? children : <Navigate to="/login" replace />;
}

function App() {
  const { isAuthenticated, login, logout, username } = useAuth();

  if (!isAuthenticated) {
    return (
      <ToastProvider>
        <Routes>
          <Route path="/login"                   element={<Login onAuthSuccess={login} />} />
          <Route path="/timeline/public/:token"  element={<TimelinePublic />} />
          <Route path="*"                        element={<Navigate to="/login" replace />} />
        </Routes>
      </ToastProvider>
    );
  }

  return (
    <ToastProvider>
      <div className="layout">
        <Sidebar username={username} onLogout={logout} />
        <main className="main">
          <Routes>
            <Route path="/"         element={<Dashboard />} />
            <Route path="/generate" element={<Generate />} />
            <Route path="/brds"     element={<AllBrds />} />
            <Route path="/brds/:id" element={<BrdDetail />} />
            <Route path="/timeline"                  element={<Timeline />} />
            <Route path="/timeline/public/:token"   element={<TimelinePublic />} />
            <Route path="/changelog"                element={<Changelog />} />
            <Route path="/settings"                 element={<Settings />} />
            <Route path="/login"                    element={<Navigate to="/" replace />} />
            <Route path="*"                         element={<Navigate to="/" replace />} />
          </Routes>
        </main>
      </div>
    </ToastProvider>
  );
}

createRoot(document.getElementById('root')).render(
  <StrictMode>
    <BrowserRouter>
      <App />
    </BrowserRouter>
  </StrictMode>
);
