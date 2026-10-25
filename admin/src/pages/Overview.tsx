import { useMemo, useState } from 'react';
import { useStore } from '../lib/store';
import { useNav } from '../lib/nav';
import { Alert, Card, EmptyState, PageHead, SearchInput } from '../components/ui';
import { Icon } from '../components/icons';

export default function Overview() {
  const { sections, levels, loadingContent, contentError, refresh } = useStore();
  const { go } = useNav();
  const [open, setOpen] = useState<number[]>([]);
  const [query, setQuery] = useState('');

  const totalWords = levels.reduce((sum, l) => sum + (l._count?.words ?? 0), 0);

  // Searching matches a section by its title/slug, or by any level inside it —
  // and a matched section shows only the levels that matched, so a hit deep in
  // the tree is visible without expanding everything by hand.
  const visible = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return sections.map((s) => ({ section: s, levels: s.levels }));

    return sections
      .map((section) => {
        const sectionHit =
          section.title.toLowerCase().includes(q) || section.slug.toLowerCase().includes(q);
        const matched = section.levels.filter(
          (l) => l.code.toLowerCase().includes(q) || l.name.toLowerCase().includes(q)
        );
        if (!sectionHit && !matched.length) return null;
        return { section, levels: sectionHit ? section.levels : matched };
      })
      .filter((x): x is { section: (typeof sections)[number]; levels: typeof levels } => x !== null);
  }, [sections, levels, query]);

  const searching = query.trim().length > 0;
  const allOpen = open.length >= sections.length && sections.length > 0;

  function toggle(id: number) {
    setOpen((prev) => (prev.includes(id) ? prev.filter((x) => x !== id) : [...prev, id]));
  }

  return (
    <>
      <PageHead
        title="Overview"
        sub="Everything the app serves, in one tree — and the quickest way into each part of it."
        actions={
          <>
            <button className="btn" onClick={() => go('section')}>
              <Icon name="plus" size={15} /> New section
            </button>
            <button className="btn btn-primary" onClick={() => go('exercise')}>
              <Icon name="exercises" size={15} /> Build a lesson
            </button>
          </>
        }
      />

      {contentError ? <Alert kind="error">{contentError}</Alert> : null}

      <div className="stat-grid">
        <div className="stat">
          <div className="stat-icon">
            <Icon name="sections" size={19} />
          </div>
          <div>
            <div className="stat-label">Sections</div>
            <div className="stat-value">{sections.length}</div>
          </div>
        </div>
        <div className="stat">
          <div className="stat-icon green">
            <Icon name="levels" size={19} />
          </div>
          <div>
            <div className="stat-label">Levels</div>
            <div className="stat-value">{levels.length}</div>
          </div>
        </div>
        <div className="stat">
          <div className="stat-icon amber">
            <Icon name="words" size={19} />
          </div>
          <div>
            <div className="stat-label">Words</div>
            <div className="stat-value">{totalWords}</div>
          </div>
        </div>
      </div>

      <Card
        title="Content tree"
        sub="Sections, the levels inside them, and how many words each level holds."
        actions={
          <>
            <button
              className="btn btn-ghost btn-sm"
              onClick={() => setOpen(allOpen ? [] : sections.map((s) => s.id))}
              disabled={!sections.length}
            >
              {allOpen ? 'Collapse all' : 'Expand all'}
            </button>
            <button
              className="btn btn-sm"
              onClick={() => void refresh()}
              disabled={loadingContent}
              title="Reload from Supabase"
            >
              <Icon name="refresh" size={14} />
              {loadingContent ? 'Refreshing…' : 'Refresh'}
            </button>
          </>
        }
      >
        {sections.length > 1 ? (
          <div style={{ marginBottom: 12 }}>
            <SearchInput
              value={query}
              onChange={setQuery}
              placeholder="Search sections and levels…"
            />
          </div>
        ) : null}

        {loadingContent && !sections.length ? (
          <div style={{ display: 'grid', gap: 10 }}>
            <div className="skeleton" style={{ height: 44 }} />
            <div className="skeleton" style={{ height: 44 }} />
            <div className="skeleton" style={{ height: 44 }} />
          </div>
        ) : null}

        {!loadingContent && !sections.length ? (
          <EmptyState
            icon="sections"
            title="No content yet"
            actions={
              <button className="btn btn-primary btn-sm" onClick={() => go('section')}>
                <Icon name="plus" size={14} /> Create the first section
              </button>
            }
          >
            A section is the top of the tree — levels and their exercises live inside one.
          </EmptyState>
        ) : null}

        {sections.length > 0 && !visible.length ? (
          <EmptyState icon="search" title={`Nothing matches “${query}”`}>
            Try a section title, a level name, or a code like A1.
          </EmptyState>
        ) : null}

        {visible.map(({ section, levels: shown }) => {
          const isOpen = open.includes(section.id) || searching;
          return (
            <div className="tree-section" key={section.id}>
              <button className="tree-head" onClick={() => toggle(section.id)}>
                <span className={`tree-caret ${isOpen ? 'open' : ''}`}>
                  <Icon name="chevronRight" size={15} />
                </span>
                <span className="tree-title grow truncate">{section.title}</span>
                <span className="mono faint">{section.slug}</span>
                <span className="pill">
                  {section.levels.length} level{section.levels.length === 1 ? '' : 's'}
                </span>
              </button>

              {isOpen ? (
                <div className="tree-body">
                  {shown.length ? (
                    shown.map((level) => (
                      <div className="level-row" key={level.id}>
                        <span className="pill pill-accent">{level.code}</span>
                        <span className="grow truncate">{level.name}</span>
                        <span className="pill">{level._count?.words ?? 0} words</span>
                        <button
                          className="btn btn-ghost btn-sm hover-action"
                          onClick={() => go('exercise', { levelId: level.id })}
                        >
                          Exercises <Icon name="arrowRight" size={13} />
                        </button>
                      </div>
                    ))
                  ) : (
                    <div className="empty" style={{ padding: '18px 12px' }}>
                      No levels in this section yet.
                    </div>
                  )}

                  <div style={{ padding: '8px 10px 2px' }}>
                    <button
                      className="btn btn-ghost btn-sm"
                      onClick={() => go('level', { sectionId: section.id })}
                    >
                      <Icon name="plus" size={14} /> Add a level to {section.title}
                    </button>
                  </div>
                </div>
              ) : null}
            </div>
          );
        })}
      </Card>
    </>
  );
}
