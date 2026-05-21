import { useState, useEffect, useCallback } from 'react';
import type { BrdHistoryItem, BrdStatusResponse } from '../types';

const KEY = 'grubby:brd-history';
const MAX = 50;

function load(): BrdHistoryItem[] {
  try {
    return JSON.parse(localStorage.getItem(KEY) ?? '[]');
  } catch {
    return [];
  }
}

function save(items: BrdHistoryItem[]) {
  localStorage.setItem(KEY, JSON.stringify(items.slice(0, MAX)));
}

export function useBrdHistory() {
  const [history, setHistory] = useState<BrdHistoryItem[]>(load);

  useEffect(() => { save(history); }, [history]);

  const addEntry = useCallback((id: string, repoUrl: string, branch?: string, featureContext?: string) => {
    setHistory(prev => {
      const entry: BrdHistoryItem = {
        id,
        repoUrl,
        branch,
        featureContext,
        status: 'QUEUED',
        progressPct: 0,
        stage: 'QUEUED',
        createdAt: new Date().toISOString(),
      };
      return [entry, ...prev.filter(e => e.id !== id)];
    });
  }, []);

  const updateEntry = useCallback((id: string, update: Partial<BrdStatusResponse>) => {
    setHistory(prev =>
      prev.map(e =>
        e.id === id
          ? { ...e, ...update, status: update.status ?? e.status }
          : e
      )
    );
  }, []);

  const clearHistory = useCallback(() => setHistory([]), []);

  return { history, addEntry, updateEntry, clearHistory };
}
