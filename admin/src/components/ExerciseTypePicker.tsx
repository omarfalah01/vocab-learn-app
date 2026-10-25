import { useEffect, useMemo, useRef, useState } from 'react';
import { EXERCISE_TYPES } from '../lib/exerciseTypes';
import type { ExerciseTypeSpec } from '../lib/exerciseTypes';
import { Icon, exerciseIcon } from './icons';

// Groups for the picker list. A type that isn't named here still shows up,
// under "More" — so adding an exercise type to exerciseTypes.ts alone is still
// all it takes for the builder to support it.
const CATEGORIES: { label: string; types: string[] }[] = [
  { label: 'Watch & listen', types: ['watch', 'listen_word', 'listen_pick', 'listen_understand'] },
  {
    label: 'Word practice',
    types: ['complete_word', 'missing_letters', 'partial_word', 'keyboard_spelling'],
  },
  {
    label: 'Sentence practice',
    types: ['fill_blanks', 'sentence_blanks', 'arrange_sentence', 'tap_words_order'],
  },
  { label: 'Conversation', types: ['chat_simulation'] },
];

function grouped(types: ExerciseTypeSpec[]): { label: string; items: ExerciseTypeSpec[] }[] {
  const claimed = new Set(CATEGORIES.flatMap((c) => c.types));
  const groups = CATEGORIES.map((category) => ({
    label: category.label,
    items: category.types
      .map((type) => types.find((t) => t.type === type))
      .filter((t): t is ExerciseTypeSpec => Boolean(t)),
  }));
  const rest = types.filter((t) => !claimed.has(t.type));
  if (rest.length) groups.push({ label: 'More', items: rest });
  return groups.filter((g) => g.items.length);
}

interface Props {
  value: ExerciseTypeSpec;
  onChange: (spec: ExerciseTypeSpec) => void;
}

/**
 * One-line summary of the chosen type that opens a searchable list — the same
 * shape as a select, but with a description and an icon per option, and typing
 * filters instead of scrolling a 13-item menu.
 */
export function ExerciseTypePicker({ value, onChange }: Props) {
  const [open, setOpen] = useState(false);

  return (
    <>
      <button type="button" className="picker-trigger" onClick={() => setOpen(true)}>
        <span className="picker-icon">
          <Icon name={exerciseIcon(value.type)} size={17} />
        </span>
        <span className="grow">
          <span className="picker-trigger-label">{value.label}</span>
          <span className="picker-trigger-desc">{value.description}</span>
        </span>
        <span className="pill">Change</span>
        <Icon name="chevronDown" size={15} />
      </button>

      {open ? (
        <TypeDialog
          value={value}
          onPick={(spec) => {
            onChange(spec);
            setOpen(false);
          }}
          onClose={() => setOpen(false)}
        />
      ) : null}
    </>
  );
}

function TypeDialog({
  value,
  onPick,
  onClose,
}: {
  value: ExerciseTypeSpec;
  onPick: (spec: ExerciseTypeSpec) => void;
  onClose: () => void;
}) {
  const [query, setQuery] = useState('');
  const [highlight, setHighlight] = useState(0);
  const listRef = useRef<HTMLDivElement>(null);

  const matches = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return EXERCISE_TYPES;
    return EXERCISE_TYPES.filter((t) =>
      `${t.label} ${t.description} ${t.type}`.toLowerCase().includes(q)
    );
  }, [query]);

  const groups = useMemo(() => grouped(matches), [matches]);
  // Flat order of what's on screen, so the arrow keys walk the list the way it
  // reads rather than the order EXERCISE_TYPES happens to be declared in.
  const flat = useMemo(() => groups.flatMap((g) => g.items), [groups]);

  useEffect(() => {
    setHighlight(0);
  }, [query]);

  // Keep the keyboard-highlighted row inside the scrolled list.
  useEffect(() => {
    listRef.current
      ?.querySelector('.picker-row.highlight')
      ?.scrollIntoView({ block: 'nearest' });
  }, [highlight]);

  function onKeyDown(e: React.KeyboardEvent) {
    if (e.key === 'ArrowDown') {
      e.preventDefault();
      setHighlight((i) => Math.min(i + 1, flat.length - 1));
    } else if (e.key === 'ArrowUp') {
      e.preventDefault();
      setHighlight((i) => Math.max(i - 1, 0));
    } else if (e.key === 'Enter') {
      e.preventDefault();
      if (flat[highlight]) onPick(flat[highlight]);
    } else if (e.key === 'Escape') {
      e.preventDefault();
      onClose();
    }
  }

  return (
    <div className="modal-backdrop" onClick={onClose}>
      <div className="modal" onClick={(e) => e.stopPropagation()} onKeyDown={onKeyDown}>
        <div className="modal-head">
          <div>
            <h2 className="card-title">Choose an exercise type</h2>
            <p className="card-sub">What the learner does in this step.</p>
          </div>
          <button
            type="button"
            className="btn btn-ghost btn-icon"
            onClick={onClose}
            title="Close"
            aria-label="Close"
          >
            <Icon name="close" size={15} />
          </button>
        </div>

        <div className="search" style={{ marginBottom: 12 }}>
          <Icon name="search" size={15} />
          <input
            className="input"
            value={query}
            placeholder="Type to search — listen, spelling, sentence…"
            onChange={(e) => setQuery(e.target.value)}
            autoFocus
          />
        </div>

        <div className="modal-body" ref={listRef}>
          {flat.length ? (
            groups.map((group) => (
              <div key={group.label}>
                <div className="picker-group">{group.label}</div>
                {group.items.map((t) => {
                  const index = flat.indexOf(t);
                  return (
                    <button
                      key={t.type}
                      type="button"
                      className={`picker-row ${t.type === value.type ? 'active' : ''} ${
                        index === highlight ? 'highlight' : ''
                      }`}
                      onMouseEnter={() => setHighlight(index)}
                      onClick={() => onPick(t)}
                    >
                      <span className="picker-icon">
                        <Icon name={exerciseIcon(t.type)} size={16} />
                      </span>
                      <span className="grow">
                        <span className="picker-row-label">{t.label}</span>
                        <span className="picker-row-desc">{t.description}</span>
                      </span>
                      {t.type === value.type ? <Icon name="check" size={15} /> : null}
                    </button>
                  );
                })}
              </div>
            ))
          ) : (
            <div className="empty">Nothing matches “{query}”.</div>
          )}
        </div>
      </div>
    </div>
  );
}
