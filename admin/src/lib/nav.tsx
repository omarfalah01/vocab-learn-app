import { createContext, useCallback, useContext, useMemo, useState } from 'react';
import type { ReactNode } from 'react';

export type PageKey = 'overview' | 'section' | 'level' | 'word' | 'exercise';

/**
 * Optional context a page can be opened with, so a shortcut elsewhere in the
 * app can land you on a form that's already pointed at the right section or
 * level instead of making you re-pick it.
 */
export interface NavParams {
  sectionId?: number;
  levelId?: number;
}

interface Nav {
  page: PageKey;
  params: NavParams;
  go: (page: PageKey, params?: NavParams) => void;
}

const NavContext = createContext<Nav | null>(null);

export function useNav(): Nav {
  const ctx = useContext(NavContext);
  if (!ctx) throw new Error('useNav must be used inside <NavProvider>');
  return ctx;
}

export function NavProvider({
  children,
  onNavigate,
}: {
  children: ReactNode;
  /** Called after every navigation — the shell uses it to close the mobile drawer. */
  onNavigate?: () => void;
}) {
  const [page, setPage] = useState<PageKey>('overview');
  const [params, setParams] = useState<NavParams>({});

  const go = useCallback(
    (next: PageKey, nextParams: NavParams = {}) => {
      setPage(next);
      setParams(nextParams);
      onNavigate?.();
    },
    [onNavigate]
  );

  const value = useMemo(() => ({ page, params, go }), [page, params, go]);

  return <NavContext.Provider value={value}>{children}</NavContext.Provider>;
}
