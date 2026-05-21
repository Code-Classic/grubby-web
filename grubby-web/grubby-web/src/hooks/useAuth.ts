import { useState, useCallback, useEffect } from 'react';
import { logout as apiLogout } from '../api/brdApi';

const TOKEN_KEY  = 'grubby:token';
const USER_KEY   = 'grubby:username';
const EXPIRY_KEY = 'grubby:expiry';

// Access token TTL shown in the UI (matches jwt.expiry.ms on the server)
const SESSION_MS = 15 * 60 * 1000;

export interface AuthState {
  token: string | null;
  username: string | null;
  isAuthenticated: boolean;
  login: (token: string, displayName: string) => void;
  logout: () => void;
}

function clearStorage() {
  localStorage.removeItem(TOKEN_KEY);
  localStorage.removeItem(USER_KEY);
  localStorage.removeItem(EXPIRY_KEY);
}

export function useAuth(): AuthState {
  const [token, setToken] = useState<string | null>(() => {
    const t = localStorage.getItem(TOKEN_KEY);
    if (!t) return null;
    const exp = Number(localStorage.getItem(EXPIRY_KEY) ?? '0');
    if (Date.now() > exp) {
      clearStorage();
      return null;
    }
    return t;
  });

  const [username, setUsername] = useState<string | null>(() => localStorage.getItem(USER_KEY));

  const logout = useCallback(() => {
    apiLogout().catch(() => {/* ignore network errors on logout */});
    clearStorage();
    setToken(null);
    setUsername(null);
  }, []);

  // When the access token expiry time arrives, clear local state.
  // The refresh interceptor in brdApi.ts will renew the token transparently on the
  // next API call, so we only log the user out of the UI state here without revoking
  // the refresh token — a subsequent request will auto-refresh.
  useEffect(() => {
    if (!token) return;
    const exp = Number(localStorage.getItem(EXPIRY_KEY) ?? '0');
    const remaining = exp - Date.now();
    if (remaining <= 0) {
      clearStorage();
      setToken(null);
      setUsername(null);
      return;
    }
    const id = setTimeout(() => {
      // Clear local state so the UI shows "logged out", but keep the httpOnly cookie
      // alive so the refresh interceptor can silently re-authenticate on next action.
      clearStorage();
      setToken(null);
      setUsername(null);
    }, remaining);
    return () => clearTimeout(id);
  }, [token]);

  const login = useCallback((newToken: string, displayName: string) => {
    const expiry = Date.now() + SESSION_MS;
    localStorage.setItem(TOKEN_KEY, newToken);
    localStorage.setItem(USER_KEY, displayName);
    localStorage.setItem(EXPIRY_KEY, String(expiry));
    setToken(newToken);
    setUsername(displayName);
  }, []);

  return { token, username, isAuthenticated: !!token, login, logout };
}

/** Standalone token getter — used by brdApi.ts outside React components */
export function getStoredToken(): string | null {
  return localStorage.getItem(TOKEN_KEY);
}
