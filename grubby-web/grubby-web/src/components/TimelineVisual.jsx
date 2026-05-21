import { useState, useMemo, useRef, useEffect } from 'react';

// ── Helpers ───────────────────────────────────────────────────────────────────

function daysBetween(a, b) {
  return Math.max(1, Math.round((new Date(b) - new Date(a)) / 86400000));
}

function commitColor(c) {
  if (c.isFirst)  return 'var(--accent)';
  if (c.isTagged) return '#f59e0b';
  if (c.isMerge)  return '#818cf8';
  if (c.score >= 15) return '#10b981';
  if (c.score >= 8)  return '#3b82f6';
  return 'var(--border-strong, #555)';
}

function commitSize(c) {
  if (c.isFirst || c.isTagged) return 14;
  if (c.score >= 15) return 11;
  if (c.score >= 8)  return 9;
  return 6;
}

function monthsBetween(startDate, endDate) {
  const start = new Date(startDate);
  const end   = new Date(endDate);
  const months = [];
  const cur = new Date(start.getFullYear(), start.getMonth(), 1);
  while (cur <= end) {
    months.push(new Date(cur));
    cur.setMonth(cur.getMonth() + 1);
  }
  return months;
}

function fmtMonth(d) {
  return d.toLocaleDateString(undefined, { month: 'short', year: '2-digit' });
}

const CHANGE_SYMBOL = { ADD: '+', MODIFY: '~', DELETE: '-', RENAME: '→', COPY: 'c' };

// ── Component ─────────────────────────────────────────────────────────────────

export default function TimelineVisual({ commits }) {
  const [selected, setSelected] = useState(null);
  const [tooltip, setTooltip]   = useState(null); // { commit, x, y }
  const [filterAuthor, setFilterAuthor] = useState('all');
  const trackRef = useRef(null);

  const authors = useMemo(() => {
    const set = new Set(commits.map(c => c.author));
    return ['all', ...Array.from(set)];
  }, [commits]);

  const visible = useMemo(() =>
    filterAuthor === 'all' ? commits : commits.filter(c => c.author === filterAuthor),
  [commits, filterAuthor]);

  const { firstDate, lastDate, totalDays } = useMemo(() => {
    if (!visible.length) return { firstDate: '', lastDate: '', totalDays: 1 };
    const first = visible[0].date;
    const last  = visible[visible.length - 1].date;
    return { firstDate: first, lastDate: last, totalDays: daysBetween(first, last) };
  }, [visible]);

  const months = useMemo(() =>
    firstDate ? monthsBetween(firstDate, lastDate) : [],
  [firstDate, lastDate]);

  function pct(date) {
    const d = daysBetween(firstDate, date);
    return Math.min(98, Math.max(1, (d / totalDays) * 100));
  }

  function handleDotMouseEnter(e, commit) {
    const rect = e.currentTarget.getBoundingClientRect();
    const trackRect = trackRef.current?.getBoundingClientRect();
    if (!trackRect) return;
    setTooltip({ commit, x: rect.left - trackRect.left + rect.width / 2, y: rect.top - trackRect.top });
  }

  function handleDotMouseLeave() {
    setTooltip(null);
  }

  if (!commits.length) {
    return (
      <div style={{ padding: 40, textAlign: 'center', color: 'var(--dimmed)' }}>
        No commit data available for visual rendering.
      </div>
    );
  }

  return (
    <div className="tl-visual-root">
      {/* ── Controls ── */}
      <div className="tl-controls">
        <span style={{ fontSize: 12, color: 'var(--dimmed)' }}>Filter by author:</span>
        {authors.map(a => (
          <button
            key={a}
            className={`tl-filter-btn${filterAuthor === a ? ' active' : ''}`}
            onClick={() => setFilterAuthor(a)}
          >
            {a === 'all' ? 'All' : a}
          </button>
        ))}
        <span style={{ marginLeft: 'auto', fontSize: 11, color: 'var(--dimmed)' }}>
          {visible.length} commits · {totalDays} days
        </span>
      </div>

      {/* ── Legend ── */}
      <div className="tl-legend">
        {[
          { color: 'var(--accent)',  label: 'Initial' },
          { color: '#f59e0b',        label: 'Release' },
          { color: '#818cf8',        label: 'Merge' },
          { color: '#10b981',        label: 'Feature' },
          { color: '#3b82f6',        label: 'Change' },
          { color: 'var(--border-strong, #555)', label: 'Other' },
        ].map(({ color, label }) => (
          <span key={label} className="tl-legend-item">
            <span style={{ background: color }} className="tl-legend-dot" />
            {label}
          </span>
        ))}
      </div>

      {/* ── Track ── */}
      <div className="tl-track-wrap" ref={trackRef}>
        {/* Month axis labels */}
        <div className="tl-axis">
          {months.map(m => (
            <span
              key={m.toISOString()}
              className="tl-month-label"
              style={{ left: `${pct(m.toISOString().slice(0, 10))}%` }}
            >
              {fmtMonth(m)}
            </span>
          ))}
        </div>

        {/* The timeline bar + dots */}
        <div className="tl-track">
          <div className="tl-bar" />
          {visible.map(c => {
            const size = commitSize(c);
            const color = commitColor(c);
            const left = pct(c.date);
            const isSelected = selected?.shortHash === c.shortHash;
            return (
              <button
                key={c.shortHash}
                className={`tl-dot${isSelected ? ' tl-dot-selected' : ''}`}
                style={{
                  left: `${left}%`,
                  width: size,
                  height: size,
                  background: color,
                  boxShadow: isSelected ? `0 0 0 3px ${color}44` : undefined,
                }}
                onMouseEnter={e => handleDotMouseEnter(e, c)}
                onMouseLeave={handleDotMouseLeave}
                onClick={() => setSelected(isSelected ? null : c)}
                aria-label={`${c.date} — ${c.subject}`}
              />
            );
          })}
        </div>

        {/* Floating tooltip on hover */}
        {tooltip && (
          <div
            className="tl-tooltip"
            style={{ left: tooltip.x, top: tooltip.y - 8 }}
          >
            <div className="tl-tt-date">{tooltip.commit.date}</div>
            <div className="tl-tt-subject">{tooltip.commit.subject}</div>
            <div className="tl-tt-meta">
              {tooltip.commit.author} · {tooltip.commit.fileCount} files
              {tooltip.commit.isTagged && <span className="tl-tt-badge release">RELEASE</span>}
              {tooltip.commit.isFirst  && <span className="tl-tt-badge initial">INITIAL</span>}
              {tooltip.commit.isMerge  && <span className="tl-tt-badge merge">MERGE</span>}
            </div>
          </div>
        )}
      </div>

      {/* ── Expanded commit detail ── */}
      {selected && (
        <div className="tl-detail">
          <div className="tl-detail-header">
            <div>
              <span className="tl-detail-hash" style={{ background: commitColor(selected) }}>
                {selected.shortHash}
              </span>
              <span className="tl-detail-subject">{selected.subject}</span>
            </div>
            <button className="tl-detail-close" onClick={() => setSelected(null)}>✕</button>
          </div>
          <div className="tl-detail-meta">
            <span>{selected.date}</span>
            <span>·</span>
            <span>{selected.author}</span>
            <span>·</span>
            <span>{selected.fileCount} files changed</span>
            {selected.isTagged && <span className="tl-tt-badge release">RELEASE</span>}
            {selected.isFirst  && <span className="tl-tt-badge initial">INITIAL</span>}
            {selected.isMerge  && <span className="tl-tt-badge merge">MERGE</span>}
          </div>
          {selected.changedFiles?.length > 0 && (
            <div className="tl-detail-files">
              {selected.changedFiles.slice(0, 20).map((f, i) => (
                <div key={i} className="tl-file-row">
                  <span className={`tl-file-type tl-ft-${f.changeType.toLowerCase()}`}>
                    {CHANGE_SYMBOL[f.changeType] ?? '~'}
                  </span>
                  <span className="tl-file-path">{f.path}</span>
                </div>
              ))}
              {selected.changedFiles.length > 20 && (
                <div style={{ fontSize: 11, color: 'var(--dimmed)', marginTop: 4 }}>
                  … and {selected.changedFiles.length - 20} more files
                </div>
              )}
            </div>
          )}
        </div>
      )}
    </div>
  );
}
