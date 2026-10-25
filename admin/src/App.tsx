import { useState } from 'react';
import Overview from './pages/Overview';
import SectionForm from './pages/SectionForm';
import LevelForm from './pages/LevelForm';
import WordForm from './pages/WordForm';
import ExerciseBuilder from './pages/ExerciseBuilder';
import Login from './pages/Login';
import { NavProvider, useNav } from './lib/nav';
import type { PageKey } from './lib/nav';
import { useStore } from './lib/store';
import { useTheme } from './lib/theme';
import { Spinner } from './components/ui';
import { useKeyboardInset } from './lib/viewport';
import { Icon } from './components/icons';
import type { IconName } from './components/icons';

export type { PageKey };

// 'word' (Words) is hidden from the nav for now but kept wired below so it
// can be re-enabled later — just add its entry back here.
const NAV: { key: PageKey; label: string; group: string; icon: IconName }[] = [
  { key: 'overview', label: 'Overview', group: 'Dashboard', icon: 'overview' },
  { key: 'section', label: 'Sections', group: 'Content', icon: 'sections' },
  { key: 'level', label: 'Levels', group: 'Content', icon: 'levels' },
  { key: 'exercise', label: 'Exercises', group: 'Content', icon: 'exercises' },
];

export default function App() {
  // Only affects layout below the mobile breakpoint (see .sidebar-open in
  // styles.css) — the sidebar is always visible on desktop regardless.
  const [navOpen, setNavOpen] = useState(false);

  // Keeps fields reachable when a phone keyboard covers the bottom of the screen.
  useKeyboardInset();

  const { user, booting } = useStore();

  if (booting) {
    return (
      <div className="login-wrap">
        <Spinner />
      </div>
    );
  }

  if (!user) return <Login />;

  return (
    <NavProvider onNavigate={() => setNavOpen(false)}>
      <Shell navOpen={navOpen} setNavOpen={setNavOpen} />
    </NavProvider>
  );
}

function Shell({
  navOpen,
  setNavOpen,
}: {
  navOpen: boolean;
  setNavOpen: (open: boolean) => void;
}) {
  const { page, go } = useNav();
  const { user, sections, levels, loadingContent, refresh, logout } = useStore();
  const { theme, toggle } = useTheme();

  const groups = [...new Set(NAV.map((n) => n.group))];
  const current = NAV.find((n) => n.key === page);

  const counts: Partial<Record<PageKey, number>> = {
    section: sections.length,
    level: levels.length,
  };

  return (
    <div className={`shell ${navOpen ? 'sidebar-open' : ''}`}>
      {navOpen ? (
        <div className="nav-backdrop" onClick={() => setNavOpen(false)} aria-hidden="true" />
      ) : null}

      <aside className="sidebar">
        <div className="brand">
          <div className="brand-mark">V</div>
          <div>
            <div className="brand-name">Vocab Admin</div>
            <div className="brand-sub">Content studio</div>
          </div>
        </div>

        {groups.map((group) => (
          <div key={group}>
            <div className="nav-label">{group}</div>
            {NAV.filter((n) => n.group === group).map((item) => (
              <button
                key={item.key}
                className={`nav-item ${page === item.key ? 'active' : ''}`}
                onClick={() => go(item.key)}
              >
                <Icon name={item.icon} />
                {item.label}
                {counts[item.key] !== undefined ? (
                  <span className="nav-count">{counts[item.key]}</span>
                ) : null}
              </button>
            ))}
          </div>
        ))}

        <div className="sidebar-footer">
          <div className="user-chip">
            <span className="avatar">{(user?.name || user?.email || '?').slice(0, 1).toUpperCase()}</span>
            <div className="grow" style={{ minWidth: 0 }}>
              <div className="user-name truncate">{user?.name || 'Admin'}</div>
              <div className="user-email truncate">{user?.email}</div>
            </div>
            <button
              type="button"
              className="btn btn-ghost btn-icon btn-sm"
              onClick={logout}
              title="Sign out"
              aria-label="Sign out"
            >
              <Icon name="close" size={14} />
            </button>
          </div>
          <div className="sidebar-note">
            Changes save straight to Supabase and show up in the app right away.
          </div>
        </div>
      </aside>

      <div className="content">
        <header className="topbar">
          <button
            type="button"
            className="nav-toggle"
            onClick={() => setNavOpen(!navOpen)}
            aria-expanded={navOpen}
            aria-label="Open navigation"
          >
            <Icon name="menu" size={18} />
          </button>

          <nav className="crumb" aria-label="Breadcrumb">
            <span className="truncate">{current?.group ?? 'Dashboard'}</span>
            <Icon name="chevronRight" size={13} />
            <span className="crumb-current">{current?.label ?? ''}</span>
          </nav>

          <div className="topbar-actions">
            <button
              type="button"
              className="icon-btn"
              onClick={() => void refresh()}
              disabled={loadingContent}
              title="Reload content from Supabase"
              aria-label="Reload content"
            >
              {loadingContent ? <span className="spinner" /> : <Icon name="refresh" size={17} />}
            </button>
            <button
              type="button"
              className="icon-btn"
              onClick={toggle}
              title={theme === 'dark' ? 'Switch to light theme' : 'Switch to dark theme'}
              aria-label="Toggle theme"
            >
              <Icon name={theme === 'dark' ? 'sun' : 'moon'} size={17} />
            </button>
          </div>
        </header>

        <main className="main">
          <div className="page">
            {page === 'overview' ? <Overview /> : null}
            {page === 'section' ? <SectionForm /> : null}
            {page === 'level' ? <LevelForm /> : null}
            {page === 'word' ? <WordForm /> : null}
            {page === 'exercise' ? <ExerciseBuilder /> : null}
          </div>
        </main>
      </div>
    </div>
  );
}
