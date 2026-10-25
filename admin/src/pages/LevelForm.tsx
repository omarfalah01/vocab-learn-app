import { useMemo, useState } from 'react';
import { endpoints } from '../lib/api';
import type { Level } from '../lib/api';
import { useStore } from '../lib/store';
import { useNav } from '../lib/nav';
import {
  Alert,
  Card,
  EmptyState,
  NumberField,
  PageHead,
  SelectField,
  Spinner,
  TextField,
  useToast,
} from '../components/ui';
import { Icon } from '../components/icons';

const CODE_SUGGESTIONS = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

export default function LevelForm() {
  const { sections, refresh } = useStore();
  const { params, go } = useNav();
  const toast = useToast();

  // Opened from a section's "Add a level" shortcut? Start on that section.
  const [sectionId, setSectionId] = useState<number>(
    params.sectionId ?? sections[0]?.id ?? 0
  );
  const [code, setCode] = useState('');
  const [name, setName] = useState('');
  const [sortOrderTouched, setSortOrderTouched] = useState(false);
  const [sortOrder, setSortOrder] = useState(0);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [created, setCreated] = useState<Level | null>(null);
  const [advanced, setAdvanced] = useState(false);

  const section = sections.find((s) => s.id === sectionId);

  // Default the order to the end of the chosen section unless it was edited.
  const effectiveSortOrder = useMemo(
    () => (sortOrderTouched ? sortOrder : (section?.levels.length ?? 0)),
    [sortOrderTouched, sortOrder, section]
  );

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    setBusy(true);
    try {
      const level = await endpoints.createLevel({
        sectionId,
        code: code.trim(),
        name: name.trim(),
        sortOrder: effectiveSortOrder,
      });
      toast(`Level “${code.trim()}” created`, 'success');
      setCreated(level);
      setCode('');
      setName('');
      setSortOrderTouched(false);
      await refresh();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not create level');
    } finally {
      setBusy(false);
    }
  }

  if (!sections.length) {
    return (
      <>
        <PageHead title="Levels" />
        <Card>
          <EmptyState
            icon="sections"
            title="No sections yet"
            actions={
              <button className="btn btn-primary btn-sm" onClick={() => go('section')}>
                <Icon name="plus" size={14} /> Create a section
              </button>
            }
          >
            Levels have to live inside a section, so that comes first.
          </EmptyState>
        </Card>
      </>
    );
  }

  return (
    <>
      <PageHead
        title="Levels"
        sub="A level is one lesson unit — it holds the words and the exercise sequence learners work through."
      />

      <div className="split">
        <Card
          as="form"
          onSubmit={submit}
          title="New level"
          sub="The code must be unique within its section."
        >
          {error ? <Alert kind="error">{error}</Alert> : null}

          {created ? (
            <Alert kind="success">
              <strong>
                {created.code} — {created.name}
              </strong>{' '}
              is ready for content.{' '}
              <button
                type="button"
                className="btn btn-ghost btn-sm"
                onClick={() => go('exercise', { levelId: created.id })}
              >
                Build its exercises <Icon name="arrowRight" size={13} />
              </button>
            </Alert>
          ) : null}

          <SelectField
            label="Section"
            value={sectionId}
            onChange={(v) => {
              setSectionId(v);
              setSortOrderTouched(false);
            }}
            options={sections.map((s) => ({ value: s.id, label: s.title }))}
          />

          <TextField
            label="Code"
            dir="ltr"
            value={code}
            onChange={setCode}
            placeholder="A1"
            hint="Short CEFR-style identifier."
          />
          <div className="chip-row" style={{ margin: '-8px 0 15px' }}>
            {CODE_SUGGESTIONS.map((suggestion) => (
              <button
                key={suggestion}
                type="button"
                className={`pill ${code === suggestion ? 'pill-accent' : ''}`}
                style={{ cursor: 'pointer' }}
                onClick={() => setCode(suggestion)}
              >
                {suggestion}
              </button>
            ))}
          </div>

          <TextField
            label="Name"
            value={name}
            onChange={setName}
            placeholder="Greetings"
            hint="The human-readable lesson title."
          />

          {advanced ? (
            <NumberField
              label="Sort order"
              value={effectiveSortOrder}
              onChange={(v) => {
                setSortOrderTouched(true);
                setSortOrder(v);
              }}
              min={0}
              hint="Position of this level inside its section."
            />
          ) : (
            <div className="field-hint" style={{ marginTop: -6, marginBottom: 14 }}>
              Goes to the end of {section?.title ?? 'the section'} (position{' '}
              <span className="mono">{effectiveSortOrder}</span>).{' '}
              <button
                type="button"
                className="btn btn-ghost btn-sm"
                onClick={() => setAdvanced(true)}
              >
                Change
              </button>
            </div>
          )}

          <div className="form-actions">
            <button className="btn btn-primary" disabled={busy || !code.trim() || !name.trim()}>
              {busy ? <Spinner /> : <Icon name="plus" size={15} />}
              {busy ? 'Creating…' : 'Create level'}
            </button>
          </div>
        </Card>

        <Card
          className="sticky-side"
          title={`Levels in ${section?.title ?? '—'}`}
          sub={`${section?.levels.length ?? 0} in this section.`}
        >
          {section?.levels.length ? (
            <div className="seq-list">
              {[...section.levels]
                .sort((a, b) => a.sortOrder - b.sortOrder)
                .map((l) => (
                  <div className="seq-item" key={l.id}>
                    <span className="pill pill-accent">{l.code}</span>
                    <div className="grow">
                      <div className="seq-title truncate">{l.name}</div>
                      <div className="seq-summary">{l._count?.words ?? 0} words</div>
                    </div>
                    <button
                      className="btn btn-ghost btn-sm"
                      onClick={() => go('exercise', { levelId: l.id })}
                    >
                      Exercises <Icon name="arrowRight" size={13} />
                    </button>
                  </div>
                ))}
            </div>
          ) : (
            <EmptyState icon="levels" title="No levels here yet">
              The first one you create shows up in this list.
            </EmptyState>
          )}
        </Card>
      </div>
    </>
  );
}
