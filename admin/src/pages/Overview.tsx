import { useState } from 'react';
import { useStore } from '../lib/store';

export default function Overview() {
  const { sections, levels, loadingContent, contentError, refresh } = useStore();
  const [open, setOpen] = useState<number | null>(null);

  const totalWords = levels.reduce((sum, l) => sum + (l._count?.words ?? 0), 0);

  return (
    <>
      <div className="page-head">
        <h1 className="page-title">Overview</h1>
        <p className="page-sub">The full content tree, and shortcuts to add to it.</p>
      </div>

      {contentError ? <div className="alert alert-error">{contentError}</div> : null}

      <div className="stat-grid">
        <div className="stat">
          <div className="stat-label">Sections</div>
          <div className="stat-value">{sections.length}</div>
        </div>
        <div className="stat">
          <div className="stat-label">Levels</div>
          <div className="stat-value">{levels.length}</div>
        </div>
        <div className="stat">
          <div className="stat-label">Words</div>
          <div className="stat-value">{totalWords}</div>
        </div>
      </div>

      <div className="card">
        <div className="card-head">
          <div>
            <h2 className="card-title">Content tree</h2>
            <p className="card-sub">Sections, their levels, and how many words each holds.</p>
          </div>
          <div className="row">
            <button className="btn btn-sm" onClick={() => void refresh()} disabled={loadingContent}>
              {loadingContent ? 'Refreshing…' : '↻ Refresh'}
            </button>
          </div>
        </div>

        {!sections.length && !loadingContent ? (
          <div className="empty">
            No sections yet. Create one from the <strong>Section</strong> page to get started.
          </div>
        ) : null}

        {sections.map((section) => (
          <div className="tree-section" key={section.id}>
            <button
              className="tree-head"
              onClick={() => setOpen(open === section.id ? null : section.id)}
            >
              <span style={{ color: 'var(--text-faint)' }}>{open === section.id ? '▾' : '▸'}</span>
              <span className="tree-title grow">{section.title}</span>
              <span className="mono" style={{ color: 'var(--text-faint)' }}>
                {section.slug}
              </span>
              <span className="pill">{section.levels.length} levels</span>
            </button>

            {open === section.id ? (
              <div className="tree-body">
                {section.levels.length ? (
                  section.levels.map((level) => (
                    <div className="level-row" key={level.id}>
                      <span className="pill pill-accent">{level.code}</span>
                      <span className="grow">{level.name}</span>
                      <span className="pill">{level._count?.words ?? 0} words</span>
                      <span className="mono" style={{ color: 'var(--text-faint)' }}>
                        #{level.id}
                      </span>
                    </div>
                  ))
                ) : (
                  <div className="empty">No levels in this section yet.</div>
                )}
              </div>
            ) : null}
          </div>
        ))}
      </div>
    </>
  );
}
