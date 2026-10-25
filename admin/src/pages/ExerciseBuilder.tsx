import { useCallback, useEffect, useMemo, useState } from 'react';
import { endpoints } from '../lib/api';
import type { Exercise } from '../lib/api';
import { deleteMedia, uploadMedia, UploadError } from '../lib/storage';
import { useStore } from '../lib/store';
import { useNav } from '../lib/nav';
import { SectionLevelPicker } from '../components/SectionLevelPicker';
import { ExerciseTypePicker } from '../components/ExerciseTypePicker';
import { EXERCISE_TYPES, buildData, emptyValues, findType } from '../lib/exerciseTypes';
import type { ChatStep, ExerciseTypeSpec, FieldSpec } from '../lib/exerciseTypes';
import {
  Alert,
  Card,
  EmptyState,
  Field,
  FileField,
  ListField,
  MediaListField,
  NumberField,
  PageHead,
  Spinner,
  StepTitle,
  TextField,
  useToast,
} from '../components/ui';
import { Icon } from '../components/icons';

const ACCEPT: Record<'video' | 'audio', string> = { video: 'video/*', audio: 'audio/*' };

export default function ExerciseBuilder() {
  const { sections, levels, refresh } = useStore();
  const { params, go } = useNav();
  const toast = useToast();

  // Opened from a level shortcut? Land straight on that level's sequence.
  const [levelId, setLevelId] = useState<number>(params.levelId ?? levels[0]?.id ?? 0);
  const [spec, setSpec] = useState<ExerciseTypeSpec>(EXERCISE_TYPES[0]);
  const [values, setValues] = useState<Record<string, unknown>>(() => emptyValues(EXERCISE_TYPES[0]));
  const [wordId, setWordId] = useState<number | ''>('');
  const [sortOrder, setSortOrder] = useState(1);
  const [orderTouched, setOrderTouched] = useState(false);
  const [editingId, setEditingId] = useState<number | null>(null);

  const [exercises, setExercises] = useState<Exercise[]>([]);
  const [loadingLevel, setLoadingLevel] = useState(false);
  const [busy, setBusy] = useState(false);
  const [reordering, setReordering] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const [showJson, setShowJson] = useState(false);

  // 'fieldKey' while a `media` field uploads, or 'fieldKey:index' for one row
  // of a `mediaList` field. Only one upload runs at a time across the form.
  const [uploadingKey, setUploadingKey] = useState<string | null>(null);

  const { data, errors } = useMemo(() => buildData(spec, values), [spec, values]);

  const ordered = useMemo(
    () => [...exercises].sort((a, b) => a.sortOrder - b.sortOrder || a.id - b.id),
    [exercises]
  );

  const level = levels.find((l) => l.id === levelId);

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
      setOrderTouched(false);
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
    setSortOrder(exercises.length ? Math.max(...exercises.map((x) => x.sortOrder)) + 1 : 1);
    setOrderTouched(false);
  }

  /** Load an existing exercise back into the form so it can be edited in place. */
  function editExercise(ex: Exercise) {
    const target = findType(ex.type);
    if (!target) {
      toast(`“${ex.type}” has no builder in this dashboard — edit it via the API.`, 'error');
      return;
    }
    const next = emptyValues(target);
    for (const field of target.fields) {
      // A row saved under the old, now-merged arrange_lines type stored its
      // words under 'parts' — fall back to that if the current key is empty.
      const stored = ex.data[field.key] ?? (field.key === 'words' ? ex.data['parts'] : undefined);
      if (stored === undefined) continue;
      next[field.key] = hydrate(field, stored);
    }
    setSpec(target);
    setValues(next);
    setWordId(ex.wordId ?? '');
    setSortOrder(ex.sortOrder);
    setOrderTouched(true);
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
        toast(`Step #${editingId} updated`, 'success');
      } else {
        await endpoints.createExercise(payload);
        toast(`${spec.label} added to the lesson`, 'success');
      }
      resetForm();
      await Promise.all([loadLevel(levelId), refresh()]);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not save exercise');
    } finally {
      setBusy(false);
    }
  }

  /**
   * Move one step up or down the lesson. The whole level is renumbered from the
   * new arrangement, so orders stay 1..n even if they were sparse or duplicated
   * before — only the rows whose number actually changed get written.
   */
  async function move(ex: Exercise, direction: -1 | 1) {
    const from = ordered.findIndex((x) => x.id === ex.id);
    const to = from + direction;
    if (from < 0 || to < 0 || to >= ordered.length) return;

    const next = [...ordered];
    [next[from], next[to]] = [next[to], next[from]];

    setReordering(true);
    try {
      await Promise.all(
        next
          .map((item, index) => ({ item, order: index + 1 }))
          .filter(({ item, order }) => item.sortOrder !== order)
          .map(({ item, order }) => endpoints.updateExercise(item.id, { sortOrder: order }))
      );
      await loadLevel(levelId);
    } catch (err) {
      toast(err instanceof Error ? err.message : 'Could not reorder', 'error');
    } finally {
      setReordering(false);
    }
  }

  async function remove(ex: Exercise) {
    const meta = findType(ex.type);
    if (!confirm(`Delete step ${ex.sortOrder} (${meta?.label ?? ex.type})? This cannot be undone.`))
      return;
    try {
      await endpoints.deleteExercise(ex.id);
      toast('Step deleted', 'success');
      if (editingId === ex.id) resetForm();
      await loadLevel(levelId);
    } catch (err) {
      toast(err instanceof Error ? err.message : 'Could not delete exercise', 'error');
    }
  }

  if (!levels.length) {
    return (
      <>
        <PageHead title="Exercise builder" />
        <Card>
          <EmptyState
            icon="levels"
            title="No levels to build for"
            actions={
              <>
                <button className="btn btn-sm" onClick={() => go('section')}>
                  Create a section
                </button>
                <button className="btn btn-primary btn-sm" onClick={() => go('level')}>
                  Create a level
                </button>
              </>
            }
          >
            Exercises belong to a level, so a section and a level come first.
          </EmptyState>
        </Card>
      </>
    );
  }

  return (
    <>
      <PageHead
        title="Exercise builder"
        sub="Build the ordered lesson steps for a level. The form adapts to the exercise type you pick and validates as you type."
      />

      <Card
        title={<StepTitle step={1}>Choose a level</StepTitle>}
        sub={
          loadingLevel
            ? 'Loading this level…'
            : `${ordered.length} step${ordered.length === 1 ? '' : 's'} in ${
                level ? `${level.code} — ${level.name}` : 'this level'
              }.`
        }
      >
        <div className="grid-2">
          <SectionLevelPicker sections={sections} levelId={levelId} onChange={setLevelId} />
        </div>
      </Card>

      <Card
        title={<StepTitle step={2}>Pick an exercise type</StepTitle>}
        sub="What the learner does in this step — tap to browse or search every type."
      >
        <ExerciseTypePicker value={spec} onChange={pickType} />
      </Card>

      <div className="split" style={{ marginTop: 16 }}>
        <form className="card" onSubmit={submit}>
          <div className="card-head">
            <div>
              <h2 className="card-title">
                <StepTitle step={3}>
                  {editingId ? `Edit step ${sortOrder}` : 'Fill in the content'}
                </StepTitle>
              </h2>
              <p className="card-sub">
                {editingId
                  ? 'Editing an existing step — saving overwrites it.'
                  : `Adds a new ${spec.label.toLowerCase()} step to the lesson.`}
              </p>
            </div>
            {editingId ? (
              <div className="card-actions">
                <span className="pill pill-accent">Editing #{editingId}</span>
              </div>
            ) : null}
          </div>

          {error ? <Alert kind="error">{error}</Alert> : null}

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

          <div className="divider" />

          {orderTouched ? (
            <NumberField
              label="Position in the lesson"
              value={sortOrder}
              onChange={setSortOrder}
              min={0}
              hint="Steps play in ascending order."
            />
          ) : (
            <div className="field-hint" style={{ marginBottom: 14 }}>
              Goes last in the lesson (step <span className="mono">{sortOrder}</span>).{' '}
              <button
                type="button"
                className="btn btn-ghost btn-sm"
                onClick={() => setOrderTouched(true)}
              >
                Change
              </button>
            </div>
          )}

          {errors.length ? (
            <Alert kind="error">
              Fix these before saving:
              <ul>
                {errors.map((msg, i) => (
                  <li key={i}>{msg}</li>
                ))}
              </ul>
            </Alert>
          ) : null}

          <details open={showJson} onToggle={(e) => setShowJson(e.currentTarget.open)}>
            <summary
              className="btn btn-ghost btn-sm"
              style={{ display: 'inline-flex', cursor: 'pointer', listStyle: 'none' }}
            >
              <Icon name="code" size={14} />
              {showJson ? 'Hide' : 'Show'} the JSON this saves
            </summary>
            <pre className="json-preview" style={{ marginTop: 10 }}>
              {JSON.stringify(data, null, 2)}
            </pre>
          </details>

          <div className="form-actions">
            <button
              className="btn btn-primary"
              disabled={busy || uploadingKey !== null || errors.length > 0}
            >
              {busy ? <Spinner /> : <Icon name={editingId ? 'check' : 'plus'} size={15} />}
              {busy ? 'Saving…' : editingId ? 'Save changes' : 'Add to lesson'}
            </button>
            <button type="button" className="btn btn-ghost" onClick={resetForm}>
              {editingId ? 'Cancel edit' : 'Clear form'}
            </button>
          </div>
        </form>

        <Card
          className="sticky-side"
          title="Lesson sequence"
          sub={
            loadingLevel
              ? 'Loading…'
              : `${ordered.length} step${ordered.length === 1 ? '' : 's'}, in play order.`
          }
          actions={
            <button
              type="button"
              className="btn btn-ghost btn-icon btn-sm"
              onClick={() => void loadLevel(levelId)}
              disabled={loadingLevel}
              title="Refresh"
              aria-label="Refresh sequence"
            >
              <Icon name="refresh" size={14} />
            </button>
          }
        >
          {ordered.length ? (
            <div className="seq-list">
              {ordered.map((ex, index) => {
                const meta = findType(ex.type);
                return (
                  <div
                    className={`seq-item ${editingId === ex.id ? 'editing' : ''}`}
                    key={ex.id}
                  >
                    <div className="seq-move">
                      <button
                        type="button"
                        onClick={() => void move(ex, -1)}
                        disabled={index === 0 || reordering}
                        title="Move up"
                        aria-label="Move up"
                      >
                        <Icon name="chevronUp" size={11} />
                      </button>
                      <button
                        type="button"
                        onClick={() => void move(ex, 1)}
                        disabled={index === ordered.length - 1 || reordering}
                        title="Move down"
                        aria-label="Move down"
                      >
                        <Icon name="chevronDown" size={11} />
                      </button>
                    </div>
                    <span className="seq-order">{index + 1}</span>
                    <div className="grow">
                      <div className="seq-title">{meta?.label ?? ex.type}</div>
                      <div className="seq-summary truncate">{summarize(ex.data)}</div>
                    </div>
                    <button
                      type="button"
                      className="btn btn-ghost btn-icon btn-sm"
                      onClick={() => editExercise(ex)}
                      title="Edit this step"
                      aria-label="Edit step"
                    >
                      <Icon name="edit" size={14} />
                    </button>
                    <button
                      type="button"
                      className="btn btn-danger btn-icon btn-sm"
                      onClick={() => void remove(ex)}
                      title="Delete this step"
                      aria-label="Delete step"
                    >
                      <Icon name="trash" size={14} />
                    </button>
                  </div>
                );
              })}
            </div>
          ) : (
            <EmptyState icon="exercises" title={loadingLevel ? 'Loading…' : 'Empty lesson'}>
              {loadingLevel ? null : 'Fill in the form and the first step lands here.'}
            </EmptyState>
          )}
        </Card>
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
            <span className="step-num">Message {i + 1}</span>
            <button
              type="button"
              className="btn btn-danger btn-sm"
              onClick={() => onChange(steps.filter((_, j) => j !== i))}
              disabled={steps.length <= 1}
            >
              <Icon name="trash" size={13} /> Remove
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
        <Icon name="plus" size={14} /> Add message
      </button>
    </Field>
  );
}

/** One-line gist of an exercise payload for the sequence list. */
function summarize(data: Record<string, unknown>): string {
  for (const key of ['word', 'prompt', 'words', 'parts', 'answer', 'steps']) {
    const value = data[key];
    if (typeof value === 'string' && value) return value;
    if (Array.isArray(value) && value.length) {
      if (typeof value[0] === 'string') return value.join(' · ');
      return `${value.length} messages`;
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
