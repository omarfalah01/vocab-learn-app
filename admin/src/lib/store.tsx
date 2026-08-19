import { createContext, useCallback, useContext, useEffect, useState } from 'react';
import type { ReactNode } from 'react';
import { endpoints } from './api';
import type { Level, Section } from './api';

interface Store {
  sections: Section[];
  levels: Level[];
  loadingContent: boolean;
  contentError: string | null;
  refresh: () => Promise<void>;
}

const StoreContext = createContext<Store | null>(null);

export function useStore(): Store {
  const ctx = useContext(StoreContext);
  if (!ctx) throw new Error('useStore must be used inside <StoreProvider>');
  return ctx;
}

export function StoreProvider({ children }: { children: ReactNode }) {
  const [sections, setSections] = useState<Section[]>([]);
  const [loadingContent, setLoadingContent] = useState(false);
  const [contentError, setContentError] = useState<string | null>(null);

  const refresh = useCallback(async () => {
    setLoadingContent(true);
    setContentError(null);
    try {
      setSections(await endpoints.sections());
    } catch (err) {
      setContentError(err instanceof Error ? err.message : 'Failed to load content');
    } finally {
      setLoadingContent(false);
    }
  }, []);

  useEffect(() => {
    void refresh();
  }, [refresh]);

  const levels = sections.flatMap((s) => s.levels);

  return (
    <StoreContext.Provider
      value={{
        sections,
        levels,
        loadingContent,
        contentError,
        refresh,
      }}
    >
      {children}
    </StoreContext.Provider>
  );
}
