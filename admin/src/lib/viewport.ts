import { useEffect } from 'react';

const FIELDS = 'input, select, textarea';

/**
 * Makes room for the phone's on-screen keyboard.
 *
 * The layout is a fixed-height shell — only `.main` scrolls — so when the
 * keyboard slides up, the browser has nowhere to scroll the bottom fields to
 * and they end up hidden behind it. `visualViewport` tells us how much of the
 * window the keyboard covers; that number is published as `--keyboard-inset`,
 * which the CSS adds to the scrollable area's bottom padding. The page can then
 * scroll far enough that the last field sits right above the keyboard.
 *
 * On top of that, a field that would open underneath the keyboard is scrolled
 * into view — but only when it's actually out of sight, so focusing a field
 * that's already visible (every case on desktop) never moves the page.
 */
export function useKeyboardInset() {
  useEffect(() => {
    const vv = window.visualViewport;
    if (!vv) return;

    const root = document.documentElement;
    let frame = 0;

    function revealFocused(smooth: boolean) {
      const el = document.activeElement as HTMLElement | null;
      if (!el || typeof el.matches !== 'function' || !el.matches(FIELDS)) return;

      const viewport = window.visualViewport;
      if (!viewport) return;

      // Visible band of the layout viewport, in the same coordinates as
      // getBoundingClientRect(), with a little breathing room at each edge.
      const top = viewport.offsetTop + 12;
      const bottom = viewport.offsetTop + viewport.height - 12;
      const rect = el.getBoundingClientRect();

      if (rect.bottom > bottom || rect.top < top) {
        el.scrollIntoView({ block: 'center', behavior: smooth ? 'smooth' : 'auto' });
      }
    }

    function apply() {
      const viewport = window.visualViewport;
      if (!viewport) return;
      const inset = Math.max(0, window.innerHeight - viewport.height - viewport.offsetTop);
      root.style.setProperty('--keyboard-inset', `${Math.round(inset)}px`);
      if (inset > 0) revealFocused(false);
    }

    function schedule() {
      cancelAnimationFrame(frame);
      frame = requestAnimationFrame(apply);
    }

    function onFocusIn(e: FocusEvent) {
      const el = e.target as HTMLElement | null;
      if (!el || typeof el.matches !== 'function' || !el.matches(FIELDS)) return;
      // The keyboard animates in after focus, so the useful check is a beat
      // later — once the viewport has actually shrunk.
      setTimeout(() => revealFocused(true), 300);
    }

    vv.addEventListener('resize', schedule);
    vv.addEventListener('scroll', schedule);
    document.addEventListener('focusin', onFocusIn);
    apply();

    return () => {
      cancelAnimationFrame(frame);
      vv.removeEventListener('resize', schedule);
      vv.removeEventListener('scroll', schedule);
      document.removeEventListener('focusin', onFocusIn);
      root.style.removeProperty('--keyboard-inset');
    };
  }, []);
}
