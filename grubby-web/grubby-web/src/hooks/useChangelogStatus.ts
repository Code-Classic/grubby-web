import { useEffect, useRef, useState, useCallback } from 'react';
import { getChangelogStatus } from '../api/brdApi';
import type { ChangelogStatusResponse } from '../types';

const TERMINAL = new Set(['COMPLETED', 'FAILED']);

export function useChangelogStatus(id: string | null, intervalMs = 3000) {
  const [status, setStatus] = useState<ChangelogStatusResponse | null>(null);
  const [error, setError]   = useState<string | null>(null);
  const timerRef = useRef<ReturnType<typeof setInterval> | null>(null);

  const poll = useCallback(async () => {
    if (!id) return;
    try {
      const s = await getChangelogStatus(id);
      setStatus(s);
      setError(null);
      if (TERMINAL.has(s.status) && timerRef.current) {
        clearInterval(timerRef.current);
      }
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Failed to fetch status');
    }
  }, [id]);

  useEffect(() => {
    if (!id) return;
    poll();
    timerRef.current = setInterval(poll, intervalMs);
    return () => { if (timerRef.current) clearInterval(timerRef.current); };
  }, [id, poll, intervalMs]);

  return { status, error, refresh: poll };
}
