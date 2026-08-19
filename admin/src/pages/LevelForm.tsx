import { useMemo, useState } from 'react';
import { endpoints } from '../lib/api';
import { useStore } from '../lib/store';
import { NumberField, SelectField, Spinner, TextField, useToast } from '../components/ui';

export default function LevelForm() {
  const { sections, refresh } = useStore();
  const toast = useToast();

  const [sectionId, setSectionId] = useState<number>(sections[0]?.id ?? 0);
  const [code, setCode] = useState('');
  const [name, setName] = useState('');
  const [sortOrderTouched, setSortOrderTouched] = useState(false);
  const [sortOrder, setSortOrder] = useState(0);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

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
      await endpoints.createLevel({
        sectionId,
        code: code.trim(),
        name: name.trim(),
        sortOrder: effectiveSortOrder,
      });
      toast(`Level "${code.trim()}" created`, 'success');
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
        <div className="page-head">
          <h1 className="page-title">New level</h1>
        </div>
        <div className="card">
          <div className="empty">Create a section first — levels have to live inside one.</div>
        </div>
      </>
    );
  }

  return (
    <>
      <div className="page-head">
        <h1 className="page-title">New level</h1>
        <p className="page-sub">
          A level is one lesson unit: it holds the words and the exercise sequence learners work
          through.
        </p>
      </div>

      <div className="grid-2">
        <form className="card" onSubmit={submit}>
          <div className="card-head">
            <div>
              <h2 className="card-title">Level details</h2>
              <p className="card-sub">The code must be unique within its section.</p>
            </div>
          </div>

          {error ? <div className="alert alert-error">{error}</div> : null}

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
            hint="Short CEFR-style identifier, e.g. A1, A2, B1."
          />
          <TextField
            label="Name"
            value={name}
            onChange={setName}
            placeholder="Greetings"
            hint="The human-readable lesson title."
          />
          <NumberField
            label="Sort order"
            value={effectiveSortOrder}
            onChange={(v) => {
              setSortOrderTouched(true);
              setSortOrder(v);
            }}
            min={0}
            hint="Defaults to the end of the selected section."
          />

          <div className="form-actions">
            <button className="btn btn-primary" disabled={busy || !code.trim() || !name.trim()}>
              {busy ? <Spinner /> : null}
              {busy ? 'Creating…' : 'Create level'}
            </button>
          </div>
        </form>

        <div className="card" style={{ marginTop: 0 }}>
          <div className="card-head">
            <div>
              <h2 className="card-title">Levels in {section?.title ?? '—'}</h2>
              <p className="card-sub">{section?.levels.length ?? 0} in this section.</p>
            </div>
          </div>

          {section?.levels.length ? (
            <div className="table-wrap">
              <table>
                <thead>
                  <tr>
                    <th>#</th>
                    <th>Code</th>
                    <th>Name</th>
                    <th>Order</th>
                    <th>Words</th>
                  </tr>
                </thead>
                <tbody>
                  {section.levels.map((l) => (
                    <tr key={l.id}>
                      <td className="mono">{l.id}</td>
                      <td>
                        <span className="pill pill-accent">{l.code}</span>
                      </td>
                      <td>{l.name}</td>
                      <td className="mono">{l.sortOrder}</td>
                      <td>{l._count?.words ?? 0}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          ) : (
            <div className="empty">This section has no levels yet.</div>
          )}
        </div>
      </div>
    </>
  );
}
