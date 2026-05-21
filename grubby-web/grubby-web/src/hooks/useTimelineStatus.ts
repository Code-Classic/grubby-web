import { useEffect, useRef, useState, useCallback } from 'react';
import { getTimelineStatus } from '../api/brdApi';
import type { TimelineStatusResponse } from '../types';

const TERMINAL = new Set(['COMPLETED', 'FAILED']);

interface UseTimelineStatusResult {
  status: TimelineStatusResponse | null;
  loading: boolean;
  error: string | null;
  refresh: () => void;
}

export function useTimelineStatus(id: string | null, intervalMs = 3000): UseTimelineStatusResult {
  const [status, setStatus] = useState<TimelineStatusResponse | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const timerRef = useRef<ReturnType<typeof setInterval> | null>(null);

  const poll = useCallback(async () => {
    if (!id) return;
    try {
      const s = await getTimelineStatus(id);
      setStatus(s);
      setError(null);
      setLoading(false);
      if (TERMINAL.has(s.status)) {
        if (timerRef.current) clearInterval(timerRef.current);
      }
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Failed to fetch status');
      setLoading(false);
    }
  }, [id]);

  useEffect(() => {
    if (!id) return;
    setLoading(true);
    poll();
    timerRef.current = setInterval(poll, intervalMs);
    return () => { if (timerRef.current) clearInterval(timerRef.current); };
  }, [id, poll, intervalMs]);

  return { status, loading, error, refresh: poll };
}
