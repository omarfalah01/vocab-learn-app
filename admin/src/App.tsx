import { useState } from 'react';
import Overview from './pages/Overview';
import SectionForm from './pages/SectionForm';
import LevelForm from './pages/LevelForm';
import WordForm from './pages/WordForm';
import ExerciseBuilder from './pages/ExerciseBuilder';

export type PageKey = 'overview' | 'section' | 'level' | 'word' | 'exercise';

// 'word' (Words) is hidden from the nav for now but kept wired below so it
// can be re-enabled later — just add its entry back here.
const NAV: { key: PageKey; label: string; group: string }[] = [
  { key: 'overview', label: 'Overview', group: 'Dashboard' },
  { key: 'section', label: 'Sections', group: 'Add content' },
  { key: 'level', label: 'Levels', group: 'Add content' },
  { key: 'exercise', label: 'Exercises', group: 'Add content' },
];

export default function App() {
  const [page, setPage] = useState<PageKey>('overview');
  // Only affects layout below the mobile breakpoint (see .sidebar-open in
  // styles.css) — the sidebar is always visible on desktop regardless of this.
  const [navOpen, setNavOpen] = useState(false);

  const groups = [...new Set(NAV.map((n) => n.group))];
  const currentLabel = NAV.find((n) => n.key === page)?.label ?? '';

  function go(next: PageKey) {
    setPage(next);
    setNavOpen(false);
  }

  return (
    <div className={`shell ${navOpen ? 'sidebar-open' : ''}`}>
      <button
        type="button"
        className="nav-toggle"
        onClick={() => setNavOpen((v) => !v)}
        aria-expanded={navOpen}
        aria-label={navOpen ? 'Collapse navigation' : 'Expand navigation'}
      >
        <span className="nav-toggle-current">{currentLabel}</span>
        <span className="nav-toggle-icon">{navOpen ? '▴' : '▾'}</span>
      </button>

      {navOpen ? (
        <div className="nav-backdrop" onClick={() => setNavOpen(false)} aria-hidden="true" />
      ) : null}

      <aside className="sidebar">
        {groups.map((group) => (
          <div key={group}>
            <div className="nav-label">{group}</div>
            {NAV.filter((n) => n.group === group).map((item) => (
              <button
                key={item.key}
                className={`nav-item ${page === item.key ? 'active' : ''}`}
                onClick={() => go(item.key)}
              >
                {item.label}
              </button>
            ))}
          </div>
        ))}
      </aside>

      <main className="main">
        {page === 'overview' ? <Overview /> : null}
        {page === 'section' ? <SectionForm /> : null}
        {page === 'level' ? <LevelForm /> : null}
        {page === 'word' ? <WordForm /> : null}
        {page === 'exercise' ? <ExerciseBuilder /> : null}
      </main>
    </div>
  );
}
