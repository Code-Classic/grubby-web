const STAGES = [
  { key: 'CLONING_REPO',        label: 'Clone' },
  { key: 'ANALYZING_CODE',      label: 'Analyze' },
  { key: 'GENERATING_AI_TEXT',  label: 'AI Gen' },
  { key: 'FORMATTING_DOCUMENT', label: 'Format' },
  { key: 'STORING_OUTPUT',      label: 'Store' },
  { key: 'COMPLETED',           label: 'Done' },
];

const ORDER = ['QUEUED', 'CLONING_REPO', 'ANALYZING_CODE', 'GENERATING_AI_TEXT', 'FORMATTING_DOCUMENT', 'STORING_OUTPUT', 'COMPLETED', 'FAILED'];

function stageState(stageKey, currentStage, overallStatus) {
  if (overallStatus === 'FAILED') {
    const stageIdx   = ORDER.indexOf(stageKey);
    const currentIdx = ORDER.indexOf(currentStage);
    if (stageIdx < currentIdx) return 'done';
    if (stageIdx === currentIdx) return 'error';
    return 'pending';
  }
  const stageIdx   = ORDER.indexOf(stageKey);
  const currentIdx = ORDER.indexOf(currentStage);
  if (stageIdx < currentIdx) return 'done';
  if (stageIdx === currentIdx) return 'active';
  return 'pending';
}

const ICONS = { done: '✓', active: '◉', error: '✕', pending: '○' };

export default function Pipeline({ stage, status }) {
  return (
    <div className="pipeline">
      {STAGES.map(s => {
        const state = stageState(s.key, stage, status);
        return (
          <div key={s.key} className={`pipe-step ${state}`}>
            <div className="pipe-circle">{ICONS[state]}</div>
            <div className="pipe-label">{s.label}</div>
          </div>
        );
      })}
    </div>
  );
}
