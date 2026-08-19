import { useCallback, useEffect, useMemo, useState } from 'react';
import { endpoints } from '../lib/api';
import type { Exercise } from '../lib/api';
import { deleteMedia, uploadMedia, UploadError } from '../lib/storage';
import { useStore } from '../lib/store';
import { SectionLevelPicker } from '../components/SectionLevelPicker';
import {
  EXERCISE_TYPES,
  buildData,
  emptyValues,
  findType,
} from '../lib/exerciseTypes';
import type { ChatStep, ExerciseTypeSpec, FieldSpec } from '../lib/exerciseTypes';
import {
  Field,
  FileField,
  ListField,
  MediaListField,
  NumberField,
  Spinner,
  TextField,
  useToast,
} from '../components/ui';

const ACCEPT: Record<'video' | 'audio', string> = { video: 'video/*', audio: 'audio/*' };

export default function ExerciseBuilder() {
  const { sections, levels, refresh } = useStore();
  const toast = useToast();

  const [levelId, setLevelId] = useState<number>(levels[0]?.id ?? 0);
  const [spec, setSpec] = useState<ExerciseTypeSpec>(EXERCISE_TYPES[0]);
  const [values, setValues] = useState<Record<string, unknown>>(() => emptyValues(EXERCISE_TYPES[0]));
  const [wordId, setWordId] = useState<number | ''>('');
  const [sortOrder, setSortOrder] = useState(1);
  const [editingId, setEditingId] = useState<number | null>(null);

  const [exercises, setExercises] = useState<Exercise[]>([]);
  const [loadingLevel, setLoadingLevel] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  // 'fieldKey' while a `media` field uploads, or 'fieldKey:index' for one row
  // of a `mediaList` field. Only one upload runs at a time across the form.
  const [uploadingKey, setUploadingKey] = useState<string | null>(null);

  const { data, errors } = useMemo(() => buildData(spec, values), [spec, values]);

  async function uploadInto(
    slot: string,
    field: FieldSpec,
    file: File,
    name: string,
    apply: (url: string) => void,
    previousUrl: string
  ) {
    setUploadingKey(slot);
    try {
      const url = await uploadMedia(file, field.mediaKind!, name);
      apply(url);
      if (previousUrl) void deleteMedia(previousUrl);
      toast(`${field.label} uploaded`, 'success');
    } catch (err) {
      toast(err instanceof UploadError ? err.message : 'Upload failed', 'error');
    } finally {
      setUploadingKey(null);
    }
  }

  const loadLevel = useCallback(async (id: number) => {
    if (!id) return;
    setLoadingLevel(true);
    try {
      const e = await endpoints.levelExercises(id);
      setExercises(e);
      setSortOrder(e.length ? Math.max(...e.map((x) => x.sortOrder)) + 1 : 1);
    } catch {
      setExercises([]);
    } finally {
      setLoadingLevel(false);
    }
  }, []);

  useEffect(() => {
    if (!levelId && levels.length) setLevelId(levels[0].id);
  }, [levels, levelId]);

  useEffect(() => {
    void loadLevel(levelId);
  }, [levelId, loadLevel]);

  function pickType(next: ExerciseTypeSpec) {
    setSpec(next);
    setValues(emptyValues(next));
    setEditingId(null);
  }

  function resetForm() {
    setValues(emptyValues(spec));
    setWordId('');
    setEditingId(null);
    setError(null);
  }

  /** Load an existing exercise back into the form so it can be edited in place. */
  function editExercise(ex: Exercise) {
    const target = findType(ex.type);
    if (!target) {
      toast(`"${ex.type}" has no builder in this dashboard — edit it via the API.`, 'error');
      return;
    }
    const next = emptyValues(target);
    for (const field of target.fields) {
      // A row saved under the old, now-merged arrange_lines type stored its
      // words under 'parts' — fall back to that if the current key is empty.
      const stored =
        ex.data[field.key] ?? (field.key === 'words' ? ex.data['parts'] : undefined);
      if (stored === undefined) continue;
      next[field.key] = hydrate(field, stored);
    }
    setSpec(target);
    setValues(next);
    setWordId(ex.wordId ?? '');
    setSortOrder(ex.sortOrder);
    setEditingId(ex.id);
    setError(null);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  }

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    if (errors.length) return;
    setError(null);
    setBusy(true);

    const payload = {
      levelId,
      wordId: wordId === '' ? null : wordId,
      type: spec.type,
      sortOrder,
      data,
    };

    try {
      if (editingId) {
        await endpoints.updateExercise(editingId, {
          wordId: payload.wordId,
          type: payload.type,
          sortOrder: payload.sortOrder,
          data: payload.data,
        });
        toast(`Exercise #${editingId} updated`, 'success');
      } else {
        await endpoints.createExercise(payload);
        toast(`${spec.label} exercise added`, 'success');
      }
      resetForm();
      await Promise.all([loadLevel(levelId), refresh()]);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not save exercise');
    } finally {
      setBusy(false);
    }
  }

  async function remove(ex: Exercise) {
    if (!confirm(`Delete exercise #${ex.id} (${ex.type})? This cannot be undone.`)) return;
    try {
      await endpoints.deleteExercise(ex.id);
      toast(`Exercise #${ex.id} deleted`, 'success');
      if (editingId === ex.id) resetForm();
      await loadLevel(levelId);
    } catch (err) {
      toast(err instanceof Error ? err.message : 'Could not delete exercise', 'error');
    }
  }

  if (!levels.length) {
    return (
      <>
        <div className="page-head">
          <h1 className="page-title">Exercise builder</h1>
        </div>
        <div className="card">
          <div className="empty">Create a section and a level first.</div>
        </div>
      </>
    );
  }

  return (
    <>
      <div className="page-head">
        <h1 className="page-title">Exercise builder</h1>
        <p className="page-sub">
          Build the ordered lesson steps for a level. The form adapts to the exercise type and shows
          the exact JSON the app will receive.
        </p>
      </div>

      <div className="card">
        <div className="card-head">
          <div>
            <h2 className="card-title">1 · Choose a level</h2>
            <p className="card-sub">Exercises are played in sort-order within their level.</p>
          </div>
        </div>
        <SectionLevelPicker sections={sections} levelId={levelId} onChange={setLevelId} />
      </div>

      <div className="card">
        <div className="card-head">
          <div>
            <h2 className="card-title">2 · Pick an exercise type</h2>
            <p className="card-sub">{EXERCISE_TYPES.length} types supported by the app.</p>
          </div>
        </div>
        <div className="type-grid">
          {EXERCISE_TYPES.map((t) => (
            <button
              key={t.type}
              type="button"
              className={`type-card ${t.type === spec.type ? 'active' : ''}`}
              onClick={() => pickType(t)}
            >
              <div className="type-card-title">{t.label}</div>
              <div className="type-card-desc">{t.description}</div>
            </button>
          ))}
        </div>
      </div>

      <div className="grid-2">
        <form className="card" style={{ marginTop: 18 }} onSubmit={submit}>
          <div className="card-head">
            <div>
              <h2 className="card-title">
                3 · {editingId ? `Edit exercise #${editingId}` : 'Fill in the content'}
              </h2>
              <p className="card-sub">
                <span className="mono">{spec.type}</span> — {spec.description}
              </p>
            </div>
          </div>

          {error ? <div className="alert alert-error">{error}</div> : null}

          <NumberField
            label="Sort order"
            value={sortOrder}
            onChange={setSortOrder}
            min={0}
            hint="Position of this step within the lesson."
          />

          <div className="divider" />

          {spec.fields.map((field) => (
            <FieldInput
              key={field.key}
              field={field}
              values={values}
              onChange={(key, value) => setValues((v) => ({ ...v, [key]: value }))}
              uploadingKey={uploadingKey}
              onUpload={uploadInto}
            />
          ))}

          {errors.length ? (
            <div className="alert alert-error">
              Fix these before saving:
              <ul>
                {errors.map((msg, i) => (
                  <li key={i}>{msg}</li>
                ))}
              </ul>
            </div>
          ) : null}

          <div className="form-actions">
            <button className="btn btn-primary" disabled={busy || uploadingKey !== null || errors.length > 0}>
              {busy ? <Spinner /> : null}
              {busy ? 'Saving…' : editingId ? 'Save changes' : 'Add exercise'}
            </button>
            <button type="button" className="btn btn-ghost" onClick={resetForm}>
              {editingId ? 'Cancel edit' : 'Clear'}
            </button>
          </div>
        </form>

        <div className="card" style={{ marginTop: 18 }}>
          <div className="card-head">
            <div>
              <h2 className="card-title">JSON preview</h2>
              <p className="card-sub">Exactly what gets stored in the exercise `data` column.</p>
            </div>
          </div>
          <pre className="json-preview">{JSON.stringify(data, null, 2)}</pre>
        </div>
      </div>

      <div className="card">
        <div className="card-head">
          <div>
            <h2 className="card-title">Lesson sequence</h2>
            <p className="card-sub">
              {loadingLevel
                ? 'Loading…'
                : `${exercises.length} step${exercises.length === 1 ? '' : 's'} in this level.`}
            </p>
          </div>
          <button
            type="button"
            className="btn btn-sm"
            onClick={() => void loadLevel(levelId)}
            disabled={loadingLevel}
          >
            ↻ Refresh
          </button>
        </div>

        {exercises.length ? (
          <div className="table-wrap">
            <table>
              <thead>
                <tr>
                  <th>Order</th>
                  <th>Type</th>
                  <th>Summary</th>
                  <th style={{ width: 1 }} />
                </tr>
              </thead>
              <tbody>
                {[...exercises]
                  .sort((a, b) => a.sortOrder - b.sortOrder)
                  .map((ex) => {
                    const meta = findType(ex.type);
                    return (
                      <tr key={ex.id}>
                        <td className="mono">{ex.sortOrder}</td>
                        <td>
                          <span className="pill pill-accent">{meta?.label ?? ex.type}</span>
                        </td>
                        <td className="mono" style={{ color: 'var(--text-muted)' }}>
                          {summarize(ex.data)}
                        </td>
                        <td>
                          <div className="row">
                            <button
                              type="button"
                              className="btn btn-ghost btn-sm"
                              onClick={() => editExercise(ex)}
                            >
                              Edit
                            </button>
                            <button
                              type="button"
                              className="btn btn-danger btn-sm"
                              onClick={() => void remove(ex)}
                            >
                              Delete
                            </button>
                          </div>
                        </td>
                      </tr>
                    );
                  })}
              </tbody>
            </table>
          </div>
        ) : (
          <div className="empty">
            {loadingLevel ? 'Loading…' : 'No exercises in this level yet — add the first step above.'}
          </div>
        )}
      </div>
    </>
  );
}

// ── Field rendering ─────────────────────────────────────────────────────────

interface FieldInputProps {
  field: FieldSpec;
  values: Record<string, unknown>;
  onChange: (key: string, value: unknown) => void;
  uploadingKey: string | null;
  onUpload: (
    slot: string,
    field: FieldSpec,
    file: File,
    name: string,
    apply: (url: string) => void,
    previousUrl: string
  ) => void;
}

function FieldInput({ field, values, onChange, uploadingKey, onUpload }: FieldInputProps) {
  const value = values[field.key];

  switch (field.kind) {
    case 'list':
    case 'pattern':
    case 'numberList':
      return (
        <ListField
          label={field.label}
          hint={field.hint}
          placeholder={field.placeholder}
          blankable={field.kind === 'pattern'}
          values={(value as string[]) ?? []}
          onChange={(v) => onChange(field.key, v)}
        />
      );

    case 'media': {
      const current = String(value ?? '');
      return (
        <FileField
          label={field.label}
          hint={field.hint}
          value={current}
          onChange={(v) => onChange(field.key, v)}
          accept={ACCEPT[field.mediaKind!]}
          mediaKind={field.mediaKind!}
          uploading={uploadingKey === field.key}
          onUpload={(file, name) =>
            onUpload(field.key, field, file, name, (url) => onChange(field.key, url), current)
          }
        />
      );
    }

    case 'mediaList': {
      const items = (value as string[]) ?? [];
      return (
        <MediaListField
          label={field.label}
          hint={field.hint}
          values={items}
          onChange={(v) => onChange(field.key, v)}
          accept={ACCEPT[field.mediaKind!]}
          mediaKind={field.mediaKind!}
          uploadingIndex={
            uploadingKey?.startsWith(`${field.key}:`)
              ? Number(uploadingKey.slice(field.key.length + 1))
              : null
          }
          onUpload={(index, file, name) =>
            onUpload(
              `${field.key}:${index}`,
              field,
              file,
              name,
              (url) => onChange(field.key, items.map((x, i) => (i === index ? url : x))),
              items[index] ?? ''
            )
          }
        />
      );
    }

    case 'number':
      return (
        <NumberField
          label={field.label}
          hint={field.hint}
          min={0}
          value={value as number}
          onChange={(v) => onChange(field.key, v)}
        />
      );

    case 'answerIndex': {
      const options = ((values[field.optionsKey!] as string[]) ?? [])
        .map((s, i) => ({ raw: s.trim(), i }))
        .filter((o) => o.raw);
      return (
        <Field label={field.label} hint={field.hint ?? 'Pick which entry is correct.'}>
          <select
            className="select"
            value={String(value ?? 0)}
            onChange={(e) => onChange(field.key, Number(e.target.value))}
          >
            {options.length ? (
              options.map((o) => (
                <option key={o.i} value={o.i}>
                  {o.i} — {o.raw}
                </option>
              ))
            ) : (
              <option value="0">Fill in {field.optionsKey} first</option>
            )}
          </select>
        </Field>
      );
    }

    case 'chatSteps':
      return (
        <ChatStepsField
          label={field.label}
          steps={(value as ChatStep[]) ?? []}
          onChange={(v) => onChange(field.key, v)}
        />
      );

    default:
      return (
        <TextField
          label={field.label}
          hint={field.hint}
          placeholder={field.placeholder}
          value={String(value ?? '')}
          onChange={(v) => onChange(field.key, v)}
        />
      );
  }
}

interface ChatStepsFieldProps {
  label: string;
  steps: ChatStep[];
  onChange: (steps: ChatStep[]) => void;
}

function ChatStepsField({ label, steps, onChange }: ChatStepsFieldProps) {
  const update = (i: number, patch: Partial<ChatStep>) =>
    onChange(steps.map((s, j) => (j === i ? { ...s, ...patch } : s)));

  return (
    <Field label={label} hint="Each step shows one message and a set of replies to choose from.">
      {steps.map((step, i) => (
        <div className="step-card" key={i}>
          <div className="step-head">
            <span className="step-num">Step {i + 1}</span>
            <button
              type="button"
              className="btn btn-danger btn-sm"
              onClick={() => onChange(steps.filter((_, j) => j !== i))}
              disabled={steps.length <= 1}
            >
              Remove
            </button>
          </div>

          <TextField
            label="Message"
            value={step.message}
            onChange={(v) => update(i, { message: v })}
            placeholder="Hi! How are you?"
          />
          <ListField
            label="Reply options"
            values={step.options}
            onChange={(v) => update(i, { options: v })}
          />
          <Field label="Correct reply">
            <select
              className="select"
              value={step.answer}
              onChange={(e) => update(i, { answer: Number(e.target.value) })}
            >
              {step.options
                .map((o, idx) => ({ o: o.trim(), idx }))
                .filter((x) => x.o)
                .map((x) => (
                  <option key={x.idx} value={x.idx}>
                    {x.idx} — {x.o}
                  </option>
                ))}
            </select>
          </Field>
        </div>
      ))}

      <button
        type="button"
        className="btn btn-ghost btn-sm"
        style={{ marginTop: 10 }}
        onClick={() => onChange([...steps, { message: '', options: ['', ''], answer: 0 }])}
      >
        + Add step
      </button>
    </Field>
  );
}

/** One-line gist of an exercise payload for the sequence table. */
function summarize(data: Record<string, unknown>): string {
  for (const key of ['word', 'prompt', 'words', 'parts', 'answer', 'steps']) {
    const value = data[key];
    if (typeof value === 'string' && value) return value;
    if (Array.isArray(value) && value.length) {
      if (typeof value[0] === 'string') return value.join(' · ');
      return `${value.length} steps`;
    }
  }
  return Object.keys(data).join(', ');
}

/** Convert a stored value back into the form's editable shape. */
function hydrate(field: FieldSpec, stored: unknown): unknown {
  switch (field.kind) {
    case 'list':
    case 'mediaList':
      return Array.isArray(stored) ? stored.map(String) : [''];
    case 'pattern':
      return Array.isArray(stored) ? stored.map((x) => (x === null ? '' : String(x))) : [''];
    case 'numberList':
      return Array.isArray(stored) ? stored.map(String) : [''];
    case 'number':
    case 'answerIndex':
      return Number(stored) || 0;
    case 'chatSteps':
      return Array.isArray(stored)
        ? (stored as ChatStep[]).map((s) => ({
            message: String(s.message ?? ''),
            options: Array.isArray(s.options) ? s.options.map(String) : ['', ''],
            answer: Number(s.answer) || 0,
          }))
        : [{ message: '', options: ['', ''], answer: 0 }];
    default:
      return String(stored ?? '');
  }
}
