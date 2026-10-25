import { createContext, useCallback, useContext, useEffect, useState } from 'react';
import type { ReactNode } from 'react';
import { supabase } from './supabase';
import { endpoints } from './api';
import type { AuthUser, Level, Section } from './api';

interface Store {
  user: AuthUser | null;
  booting: boolean;
  sections: Section[];
  levels: Level[];
  loadingContent: boolean;
  contentError: string | null;
  login: (email: string, password: string) => Promise<void>;
  logout: () => void;
  refresh: () => Promise<void>;
}

const StoreContext = createContext<Store | null>(null);

export function useStore(): Store {
  const ctx = useContext(StoreContext);
  if (!ctx) throw new Error('useStore must be used inside <StoreProvider>');
  return ctx;
}

export function StoreProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<AuthUser | null>(null);
  const [booting, setBooting] = useState(true);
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

  // Supabase persists the session in localStorage itself and keeps the access
  // token refreshed in the background, so on boot we just ask it whether a
  // session already exists rather than managing a token by hand.
  useEffect(() => {
    let cancelled = false;
    (async () => {
      const { data } = await supabase.auth.getSession();
      if (!data.session) {
        setBooting(false);
        return;
      }
      try {
        const me = await endpoints.me();
        // isAdmin is re-read from `profiles` on every boot (not cached in the
        // JWT), so revoking access takes effect on the next load even if the
        // Supabase session itself is still technically valid.
        if (!me.isAdmin) {
          await supabase.auth.signOut();
        } else if (!cancelled) {
          setUser(me);
        }
      } catch {
        await supabase.auth.signOut();
      } finally {
        if (!cancelled) setBooting(false);
      }
    })();
    return () => {
      cancelled = true;
    };
  }, []);

  // If the session disappears elsewhere (token expiry, sign-out in another
  // tab), fall back to the login screen instead of showing a stale dashboard.
  useEffect(() => {
    const { data: sub } = supabase.auth.onAuthStateChange((event) => {
      if (event === 'SIGNED_OUT') setUser(null);
    });
    return () => sub.subscription.unsubscribe();
  }, []);

  useEffect(() => {
    if (user) void refresh();
  }, [user, refresh]);

  const login = useCallback(async (email: string, password: string) => {
    const me = await endpoints.login(email, password);

    // Correct credentials are not enough — RLS is the real gate on every
    // write, but a non-admin session would just hit a wall of denied inserts
    // with no functioning dashboard. Sign back out and say so clearly instead.
    if (!me.isAdmin) {
      await supabase.auth.signOut();
      throw new Error('This account does not have admin access.');
    }

    setUser(me);
  }, []);

  const logout = useCallback(() => {
    void supabase.auth.signOut();
    setUser(null);
    setSections([]);
  }, []);

  const levels = sections.flatMap((s) => s.levels);

  return (
    <StoreContext.Provider
      value={{
        user,
        booting,
        sections,
        levels,
        loadingContent,
        contentError,
        login,
        logout,
        refresh,
      }}
    >
      {children}
    </StoreContext.Provider>
  );
}
