/// <reference types="vite/client" />
import type {
  BrdAnalysisResponse,
  BrdVersionContent,
  BrdVersionSummary,
  PushRequest,
  PushResponse,
  GenerateBrdRequest,
  GenerateBrdResponse,
  BrdStatusResponse,
  BrdPreviewResponse,
  BrdPageResponse,
  DashboardStats,
  DownloadFormat,
  TimelineStatusResponse,
} from '../types';
import { getStoredToken } from '../hooks/useAuth';

// eslint-disable-next-line @typescript-eslint/no-explicit-any
const _nodeEnv = (globalThis as any).process?.env as Record<string, string> | undefined;
const BASE = (
  import.meta.env?.VITE_API_BASE_URL ??
  _nodeEnv?.['VITE_API_BASE_URL'] ??
  'http://localhost:8080'
).replace(/\/+$/, '');

export class ApiError extends Error {
  constructor(public status: number, message: string) {
    super(message);
    this.name = 'ApiError';
  }
}

// Module-level refresh lock to prevent concurrent refresh storms
let isRefreshing = false;
let pendingQueue: Array<{ resolve: (t: string) => void; reject: (e: unknown) => void }> = [];

async function tryRefresh(): Promise<string> {
  const res = await fetch(`${BASE}/api/v1/auth/refresh`, {
    method: 'POST',
    credentials: 'include',
    headers: { 'Content-Type': 'application/json' },
  });
  if (!res.ok) throw new ApiError(401, 'Session expired — please log in again');
  const data = await res.json() as AuthResponse;
  localStorage.setItem('grubby:token', data.token);
  return data.token;
}

/**
 * Central fetch wrapper.
 * Attaches Bearer token, sends cookies (for refresh token), and transparently
 * rotates the access token via /auth/refresh on a 401 before retrying once.
 */
async function request<T>(path: string, init?: RequestInit): Promise<T> {
  const token = getStoredToken();
  const { headers: extraHeaders, ...restInit } = init ?? {};

  const headers: Record<string, string> = {
    'Content-Type': 'application/json',
    ...(extraHeaders as Record<string, string> | undefined),
  };
  if (token) {
    headers['Authorization'] = `Bearer ${token}`;
  }

  const res = await fetch(`${BASE}${path}`, { ...restInit, headers, credentials: 'include' });

  if (res.status === 401) {
    // Try to rotate the refresh token, then retry the original request once
    if (!isRefreshing) {
      isRefreshing = true;
      try {
        const newToken = await tryRefresh();
        pendingQueue.forEach(p => p.resolve(newToken));
        pendingQueue = [];
        isRefreshing = false;
        return request<T>(path, init); // retry with new token in localStorage
      } catch (err) {
        pendingQueue.forEach(p => p.reject(err));
        pendingQueue = [];
        isRefreshing = false;
        localStorage.removeItem('grubby:token');
        localStorage.removeItem('grubby:username');
        localStorage.removeItem('grubby:expiry');
        throw new ApiError(401, 'Session expired — please log in again');
      }
    } else {
      // Another refresh is in flight — queue and wait
      return new Promise<T>((resolve, reject) => {
        pendingQueue.push({
          resolve: (_token) => request<T>(path, init).then(resolve).catch(reject),
          reject,
        });
      });
    }
  }

  if (!res.ok) {
    let msg = `HTTP ${res.status}`;
    try {
      const err = await res.json();
      msg = err.message ?? msg;
    } catch {}
    throw new ApiError(res.status, msg);
  }
  return res.json() as Promise<T>;
}

// ── Auth (P1) ──────────────────────────────────────────────────────────────

export interface AuthResponse {
  token: string;
  username: string;   // email used as auth principal
  firstName: string;
  lastName: string;
  roles: string;
}

export async function login(req: { email: string; password: string }): Promise<AuthResponse> {
  return request<AuthResponse>('/api/v1/auth/login', {
    method: 'POST',
    body: JSON.stringify(req),
  });
}

export async function register(req: {
  firstName: string;
  lastName: string;
  email: string;
  phone?: string;
  password: string;
}): Promise<AuthResponse> {
  return request<AuthResponse>('/api/v1/auth/register', {
    method: 'POST',
    body: JSON.stringify(req),
  });
}

export async function logout(): Promise<void> {
  await fetch(`${BASE}/api/v1/auth/logout`, { method: 'POST', credentials: 'include' });
  localStorage.removeItem('grubby:token');
  localStorage.removeItem('grubby:username');
  localStorage.removeItem('grubby:expiry');
}

export interface UserProfile {
  email: string;
  firstName: string;
  lastName: string;
  phone: string | null;
  githubLogin: string | null;
  githubConnected: boolean;
  slackWebhookUrl: string | null;
}

export async function getProfile(): Promise<UserProfile> {
  return request<UserProfile>('/api/v1/auth/me');
}

export async function updateProfile(req: {
  firstName?: string;
  lastName?: string;
  phone?: string;
  slackWebhookUrl?: string;
}): Promise<UserProfile> {
  return request<UserProfile>('/api/v1/auth/me', {
    method: 'PUT',
    body: JSON.stringify(req),
  });
}

export async function getGithubAuthUrl(): Promise<string> {
  const data = await request<{ url: string }>('/api/v1/auth/github/authorize');
  return data.url;
}

export async function disconnectGithub(): Promise<void> {
  await request<void>('/api/v1/auth/github/disconnect', { method: 'DELETE' });
}

// ── Multipart helper (for file uploads) ───────────────────────────────────

async function requestMultipart<T>(path: string, body: FormData): Promise<T> {
  const token = getStoredToken();
  const headers: Record<string, string> = {};
  if (token) headers['Authorization'] = `Bearer ${token}`;

  const res = await fetch(`${BASE}${path}`, {
    method: 'POST',
    headers, // intentionally omit Content-Type — browser sets multipart/form-data + boundary
    body,
    credentials: 'include',
  });

  if (res.status === 401) {
    if (!isRefreshing) {
      isRefreshing = true;
      try {
        const newToken = await tryRefresh();
        pendingQueue.forEach(p => p.resolve(newToken));
        pendingQueue = [];
        isRefreshing = false;
        return requestMultipart<T>(path, body);
      } catch (err) {
        pendingQueue.forEach(p => p.reject(err));
        pendingQueue = [];
        isRefreshing = false;
        localStorage.removeItem('grubby:token');
        localStorage.removeItem('grubby:username');
        localStorage.removeItem('grubby:expiry');
        throw new ApiError(401, 'Session expired — please log in again');
      }
    }
  }

  if (!res.ok) {
    let msg = `HTTP ${res.status}`;
    try {
      const err = await res.json();
      msg = err.message ?? msg;
    } catch {}
    throw new ApiError(res.status, msg);
  }
  return res.json() as Promise<T>;
}

// ── BRD API ────────────────────────────────────────────────────────────────

// POST /api/v1/brd/generate (multipart/form-data)
export async function generateBrd(req: GenerateBrdRequest, files: File[] = []): Promise<GenerateBrdResponse> {
  const formData = new FormData();
  formData.append('request', JSON.stringify(req));
  files.forEach(file => formData.append('files', file));
  return requestMultipart<GenerateBrdResponse>('/api/v1/brd/generate', formData);
}

// GET /api/v1/brd/:id/context-documents
export async function listContextDocuments(id: string): Promise<import('../types').BrdContextDocument[]> {
  return request<import('../types').BrdContextDocument[]>(`/api/v1/brd/${id}/context-documents`);
}

// GET /api/v1/brd/:id/status
export async function getBrdStatus(id: string): Promise<BrdStatusResponse> {
  return request<BrdStatusResponse>(`/api/v1/brd/${id}/status`);
}

// GET /api/v1/brd/:id/preview?format=markdown
export async function getBrdPreview(
  id: string,
  format = 'markdown'
): Promise<BrdPreviewResponse> {
  return request<BrdPreviewResponse>(`/api/v1/brd/${id}/preview?format=${format}`);
}

// Construct download URL (opened in new tab — token passed as query param for file downloads)
export function getDownloadUrl(id: string, format: DownloadFormat): string {
  const token = getStoredToken();
  const params = new URLSearchParams({ format });
  if (token) params.set('token', token);
  return `${BASE}/api/v1/brd/${id}/download?${params}`;
}

// GET /api/v1/brd/stats
export async function getDashboardStats(): Promise<DashboardStats> {
  return request<DashboardStats>('/api/v1/brd/stats');
}

// GET /api/v1/brd?q=...&status=...&page=0&size=20
export async function listBrds(
  q = '',
  status = 'All',
  page = 0,
  size = 20
): Promise<BrdPageResponse> {
  const params = new URLSearchParams({
    q,
    status,
    page: String(page),
    size: String(size),
  });
  return request<BrdPageResponse>(`/api/v1/brd?${params}`);
}

// GET /api/v1/brd/:id/analysis
export async function getBrdAnalysis(id: string): Promise<BrdAnalysisResponse> {
  return request<BrdAnalysisResponse>(`/api/v1/brd/${id}/analysis`);
}

// GET /api/v1/brd/:id/versions
export async function listVersions(id: string): Promise<BrdVersionSummary[]> {
  return request<BrdVersionSummary[]>(`/api/v1/brd/${id}/versions`);
}

// GET /api/v1/brd/:id/versions/:versionNumber
export async function getVersionContent(id: string, versionNumber: number): Promise<BrdVersionContent> {
  return request<BrdVersionContent>(`/api/v1/brd/${id}/versions/${versionNumber}`);
}

// PUT /api/v1/brd/:id/content
export async function saveContent(id: string, content: string): Promise<BrdVersionSummary> {
  return request<BrdVersionSummary>(`/api/v1/brd/${id}/content`, {
    method: 'PUT',
    body: JSON.stringify({ content }),
  });
}

// POST /api/v1/brd/:id/refine
export async function refineWithAi(id: string, prompt: string): Promise<BrdVersionContent> {
  return request<BrdVersionContent>(`/api/v1/brd/${id}/refine`, {
    method: 'POST',
    body: JSON.stringify({ prompt }),
  });
}

// POST /api/v1/brd/:id/push/jira
export async function pushToJira(id: string, req: PushRequest): Promise<PushResponse> {
  return request<PushResponse>(`/api/v1/brd/${id}/push/jira`, {
    method: 'POST',
    body: JSON.stringify(req),
  });
}

// POST /api/v1/brd/:id/push/linear
export async function pushToLinear(id: string, req: PushRequest): Promise<PushResponse> {
  return request<PushResponse>(`/api/v1/brd/${id}/push/linear`, {
    method: 'POST',
    body: JSON.stringify(req),
  });
}

// ── Timeline API ───────────────────────────────────────────────────────────

export interface TimelineSubmitResponse {
  id: string;
  status: string;
  message: string;
}

export async function generateTimeline(req: {
  repoUrl: string;
  branch?: string;
  authToken?: string;
}): Promise<TimelineSubmitResponse> {
  return request<TimelineSubmitResponse>('/api/v1/timeline/generate', {
    method: 'POST',
    body: JSON.stringify(req),
  });
}

export async function getTimelineStatus(id: string): Promise<TimelineStatusResponse> {
  return request<TimelineStatusResponse>(`/api/v1/timeline/${id}/status`);
}

export async function getTimelinePreview(id: string): Promise<string> {
  const token = getStoredToken();
  const headers: Record<string, string> = { 'Content-Type': 'application/json' };
  if (token) headers['Authorization'] = `Bearer ${token}`;
  const res = await fetch(`${BASE}/api/v1/timeline/${id}/preview`, { headers, credentials: 'include' });
  if (!res.ok) throw new ApiError(res.status, `HTTP ${res.status}`);
  return res.text();
}

export function getTimelineDownloadUrl(id: string): string {
  const token = getStoredToken();
  const params = new URLSearchParams();
  if (token) params.set('token', token);
  return `${BASE}/api/v1/timeline/${id}/download?${params}`;
}

export async function listTimelines(page = 0, size = 20) {
  return request<{
    content: Array<{
      id: string; repoUrl: string; branch: string; status: string;
      progressPct: number; totalCommits: number; analyzedCommits: number; createdAt: string;
    }>;
    page: number; totalElements: number; totalPages: number; last: boolean;
  }>(`/api/v1/timeline?page=${page}&size=${size}`);
}

export async function getTimelineVisualData(id: string): Promise<import('../types').CommitSnapshot[]> {
  const raw = await request<string>(`/api/v1/timeline/${id}/visual`);
  return typeof raw === 'string' ? JSON.parse(raw) : (raw as unknown as import('../types').CommitSnapshot[]);
}

export async function getTimelineContribution(id: string): Promise<import('../types').ContributionSummary> {
  const raw = await request<string>(`/api/v1/timeline/${id}/contribution`);
  return typeof raw === 'string' ? JSON.parse(raw) : (raw as unknown as import('../types').ContributionSummary);
}

export async function getTimelineArchitecture(id: string): Promise<import('../types').ArchitectureSignal[]> {
  const raw = await request<string>(`/api/v1/timeline/${id}/architecture`);
  return typeof raw === 'string' ? JSON.parse(raw) : (raw as unknown as import('../types').ArchitectureSignal[]);
}

export async function shareTimeline(id: string): Promise<import('../types').ShareTimelineResponse> {
  return request<import('../types').ShareTimelineResponse>(`/api/v1/timeline/${id}/share`, { method: 'POST' });
}

export async function getPublicTimeline(token: string): Promise<import('../types').TimelinePublicData> {
  const res = await fetch(`${BASE}/api/v1/timeline/public/${token}`);
  if (!res.ok) throw new ApiError(res.status, `HTTP ${res.status}`);
  return res.json() as Promise<import('../types').TimelinePublicData>;
}

export async function getTimelineFeatureProgress(id: string): Promise<import('../types').FeatureProgressResult> {
  const raw = await request<string>(`/api/v1/timeline/${id}/feature-progress`);
  return typeof raw === 'string' ? JSON.parse(raw) : (raw as unknown as import('../types').FeatureProgressResult);
}

export async function getTimelineFeatureProgressNarrative(id: string): Promise<string> {
  const token = getStoredToken();
  const headers: Record<string, string> = { 'Content-Type': 'application/json' };
  if (token) headers['Authorization'] = `Bearer ${token}`;
  const res = await fetch(`${BASE}/api/v1/timeline/${id}/feature-progress/narrative`, { headers, credentials: 'include' });
  if (!res.ok) throw new ApiError(res.status, `HTTP ${res.status}`);
  return res.text();
}

// ── Changelog API ──────────────────────────────────────────────────────────

export interface ChangelogSubmitRequest {
  repoUrl: string;
  branch?: string;
  authToken?: string;
  fromRef: string;
  toRef?: string;
}

export async function generateChangelog(req: ChangelogSubmitRequest) {
  return request<{ id: string; status: string; message: string }>('/api/v1/changelog/generate', {
    method: 'POST',
    body: JSON.stringify(req),
  });
}

export async function getChangelogStatus(id: string): Promise<import('../types').ChangelogStatusResponse> {
  return request<import('../types').ChangelogStatusResponse>(`/api/v1/changelog/${id}/status`);
}

export async function getChangelogPreview(id: string): Promise<string> {
  const token = getStoredToken();
  const headers: Record<string, string> = { 'Content-Type': 'application/json' };
  if (token) headers['Authorization'] = `Bearer ${token}`;
  const res = await fetch(`${BASE}/api/v1/changelog/${id}/preview`, { headers, credentials: 'include' });
  if (!res.ok) throw new ApiError(res.status, `HTTP ${res.status}`);
  return res.text();
}

export function getChangelogDownloadUrl(id: string): string {
  const token = getStoredToken();
  const params = new URLSearchParams();
  if (token) params.set('token', token);
  return `${BASE}/api/v1/changelog/${id}/download?${params}`;
}

export async function listChangelogs(page = 0, size = 20) {
  return request<{
    content: import('../types').ChangelogListItem[];
    page: number; totalElements: number; totalPages: number; last: boolean;
  }>(`/api/v1/changelog?page=${page}&size=${size}`);
}

// POST /api/v1/brd/:id/push/confluence
export async function pushToConfluence(id: string, req: {
  confluenceUrl: string;
  email: string;
  apiToken: string;
  spaceKey: string;
  parentPageId?: string;
  pageTitle?: string;
}): Promise<PushResponse> {
  return request<PushResponse>(`/api/v1/brd/${id}/push/confluence`, {
    method: 'POST',
    body: JSON.stringify(req),
  });
}
