import { useState, useEffect, useRef, useCallback } from 'react';
import { useNavigate } from 'react-router-dom';
import BrdListItem from '../components/BrdListItem';
import { useToast } from '../components/Toast';
import { listBrds, getBrdStatus } from '../api/brdApi';

const STATUS_FILTERS = ['All', 'COMPLETED', 'FAILED', 'Running'];
const PAGE_SIZE = 20;
const POLL_INTERVAL_MS = 4000;

export default function AllBrds() {
  const navigate = useNavigate();
  const toast = useToast();

  const [search, setSearch]             = useState('');
  const [statusFilter, setStatusFilter] = useState('All');
  const [page, setPage]                 = useState(0);

  const [items, setItems]               = useState([]);
  const [totalElements, setTotalElements] = useState(0);
  const [totalPages, setTotalPages]     = useState(0);
  const [loading, setLoading]           = useState(true);
  const [error, setError]               = useState(null);

  const intervalRef  = useRef(null);
  const latestSearch = useRef(search);
  const latestStatus = useRef(statusFilter);
  const latestPage   = useRef(page);

  latestSearch.current = search;
  latestStatus.current = statusFilter;
  latestPage.current   = page;

  // ── Fetch a page from the DB ──────────────────────────────────────────────
  const fetchPage = useCallback(async (q, status, pg, silent = false) => {
    if (!silent) setLoading(true);
    setError(null);
    try {
      const data = await listBrds(q, status, pg, PAGE_SIZE);
      setItems(data.content);
      setTotalElements(data.totalElements);
      setTotalPages(data.totalPages);
    } catch (err) {
      setError('Failed to load BRDs — is the backend running?');
      console.error(err);
    } finally {
      if (!silent) setLoading(false);
    }
  }, []);

  // Re-fetch whenever search / filter / page changes
  useEffect(() => {
    fetchPage(search, statusFilter, page);
  }, [search, statusFilter, page, fetchPage]);

  // ── Poll live status for running jobs ─────────────────────────────────────
  useEffect(() => {
    async function pollRunning() {
      const runningItems = items.filter(
        item => !['COMPLETED', 'FAILED'].includes(item.status)
      );
      if (runningItems.length === 0) return;

      const updates = await Promise.allSettled(
        runningItems.map(item => getBrdStatus(item.id))
      );

      let anyJustFinished = false;
      let changed = false;

      const next = items.map(item => {
        const idx = runningItems.findIndex(r => r.id === item.id);
        if (idx === -1) return item;
        const result = updates[idx];
        if (result.status !== 'fulfilled') return item;
        const s = result.value;
        changed = true;
        if (['COMPLETED', 'FAILED'].includes(s.status)) anyJustFinished = true;
        return { ...item, status: s.status, stage: s.stage, progressPct: s.progressPct, errorMessage: s.errorMessage };
      });

      if (changed) setItems(next);

      // Silent re-fetch when a job finishes so totals and filter stay accurate
      if (anyJustFinished) {
        fetchPage(latestSearch.current, latestStatus.current, latestPage.current, true);
      }
    }

    intervalRef.current = setInterval(pollRunning, POLL_INTERVAL_MS);
    return () => clearInterval(intervalRef.current);
  }, [items, fetchPage]);

  function handleSearchChange(e) {
    setSearch(e.target.value);
    setPage(0);
  }

  function handleStatusChange(e) {
    setStatusFilter(e.target.value);
    setPage(0);
  }

  const showPagination = totalPages > 1;

  return (
    <>
      <div className="topbar">
        <div>
          <div className="page-title">All BRDs</div>
          <div className="page-sub">
            {loading
              ? 'Loading…'
              : `${totalElements} document${totalElements !== 1 ? 's' : ''} in database`}
          </div>
        </div>
        <div className="topbar-actions">
          <button className="btn btn-primary" onClick={() => navigate('/generate')}>
            ✦ New BRD
          </button>
        </div>
      </div>

      <div className="content">
        <div className="toolbar">
          <input
            className="search-box"
            type="text"
            placeholder="🔍  Search by repo, feature context, or job ID…"
            value={search}
            onChange={handleSearchChange}
          />
          <select
            className="filter-select"
            value={statusFilter}
            onChange={handleStatusChange}
          >
            {STATUS_FILTERS.map(f => <option key={f}>{f}</option>)}
          </select>
        </div>

        {error && (
          <div style={{
            background: 'rgba(255,95,87,0.08)', border: '1px solid rgba(255,95,87,0.2)',
            borderRadius: 8, padding: '12px 16px', marginBottom: 16,
            fontSize: 13, color: 'var(--danger)', display: 'flex',
            alignItems: 'center', justifyContent: 'space-between'
          }}>
            <span>✕ {error}</span>
            <button
              className="btn btn-ghost btn-sm"
              onClick={() => fetchPage(search, statusFilter, page)}
            >↺ Retry</button>
          </div>
        )}

        <div className="panel">
          {loading ? (
            <div style={{ display: 'flex', justifyContent: 'center', padding: 60 }}>
              <span className="spinner spinner-lg" />
            </div>
          ) : items.length === 0 ? (
            <div className="empty-state">
              <div className="empty-icon">{totalElements === 0 && !search ? '📄' : '🔍'}</div>
              <div className="empty-title">
                {totalElements === 0 && !search ? 'No BRDs yet' : 'No results match your search'}
              </div>
              <div className="empty-sub">
                {totalElements === 0 && !search
                  ? 'Generate your first BRD to see it here'
                  : 'Try adjusting the search or status filter'}
              </div>
              {totalElements === 0 && !search && (
                <button className="btn btn-primary btn-sm" onClick={() => navigate('/generate')}>
                  ✦ Generate BRD
                </button>
              )}
            </div>
          ) : (
            items.map(item => <BrdListItem key={item.id} item={item} />)
          )}
        </div>

        {showPagination && (
          <div className="pagination">
            <button
              className="btn btn-ghost btn-sm"
              disabled={page === 0}
              onClick={() => setPage(p => p - 1)}
            >← Prev</button>
            <span className="page-info">Page {page + 1} of {totalPages}</span>
            <button
              className="btn btn-ghost btn-sm"
              disabled={page >= totalPages - 1}
              onClick={() => setPage(p => p + 1)}
            >Next →</button>
          </div>
        )}
      </div>
    </>
  );
}
