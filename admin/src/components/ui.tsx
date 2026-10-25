import { createContext, useCallback, useContext, useMemo, useState } from 'react';
import type { ReactNode } from 'react';
import { MediaPicker } from './MediaPicker';
import { UploadNameDialog } from './UploadNameDialog';
import { Icon } from './icons';
import type { IconName } from './icons';
import type { UploadKind } from '../lib/storage';

// ── Toasts ──────────────────────────────────────────────────────────────────

type ToastKind = 'success' | 'error' | 'info';
interface Toast {
  id: number;
  kind: ToastKind;
  message: string;
}

const ToastContext = createContext<(message: string, kind?: ToastKind) => void>(() => {});

export function useToast() {
  return useContext(ToastContext);
}

export function ToastProvider({ children }: { children: ReactNode }) {
  const [toasts, setToasts] = useState<Toast[]>([]);

  const push = useCallback((message: string, kind: ToastKind = 'info') => {
    const id = Date.now() + Math.random();
    setToasts((prev) => [...prev, { id, kind, message }]);
    setTimeout(() => setToasts((prev) => prev.filter((t) => t.id !== id)), 4000);
  }, []);

  return (
    <ToastContext.Provider value={push}>
      {children}
      <div className="toast-stack">
        {toasts.map((t) => (
          <div key={t.id} className={`toast ${t.kind}`}>
            <Icon name={t.kind === 'success' ? 'check' : t.kind === 'error' ? 'alert' : 'info'} size={16} />
            <span>{t.message}</span>
          </div>
        ))}
      </div>
    </ToastContext.Provider>
  );
}

// ── Page furniture ──────────────────────────────────────────────────────────

interface PageHeadProps {
  title: string;
  sub?: ReactNode;
  actions?: ReactNode;
}

export function PageHead({ title, sub, actions }: PageHeadProps) {
  return (
    <div className="page-head">
      <div>
        <h1 className="page-title">{title}</h1>
        {sub ? <p className="page-sub">{sub}</p> : null}
      </div>
      {actions ? <div className="page-head-actions">{actions}</div> : null}
    </div>
  );
}

interface CardProps {
  title?: ReactNode;
  sub?: ReactNode;
  actions?: ReactNode;
  children: ReactNode;
  as?: 'div' | 'form';
  onSubmit?: (e: React.FormEvent) => void;
  className?: string;
}

/** A titled panel — the one container every page section is built from. */
export function Card({ title, sub, actions, children, as = 'div', onSubmit, className }: CardProps) {
  const head =
    title || sub || actions ? (
      <div className="card-head">
        <div>
          {title ? <h2 className="card-title">{title}</h2> : null}
          {sub ? <p className="card-sub">{sub}</p> : null}
        </div>
        {actions ? <div className="card-actions">{actions}</div> : null}
      </div>
    ) : null;

  const classes = `card${className ? ` ${className}` : ''}`;

  if (as === 'form') {
    return (
      <form className={classes} onSubmit={onSubmit}>
        {head}
        {children}
      </form>
    );
  }
  return (
    <div className={classes}>
      {head}
      {children}
    </div>
  );
}

/** Numbered heading used by the exercise builder's step-by-step flow. */
export function StepTitle({ step, children }: { step: number; children: ReactNode }) {
  return (
    <>
      <span className="step-badge">{step}</span>
      {children}
    </>
  );
}

interface EmptyStateProps {
  icon?: IconName;
  title: string;
  children?: ReactNode;
  actions?: ReactNode;
}

export function EmptyState({ icon = 'inbox', title, children, actions }: EmptyStateProps) {
  return (
    <div className="empty">
      <div className="empty-icon">
        <Icon name={icon} size={21} />
      </div>
      <div className="empty-title">{title}</div>
      {children}
      {actions ? <div className="empty-actions">{actions}</div> : null}
    </div>
  );
}

export function Alert({
  kind = 'info',
  children,
}: {
  kind?: 'error' | 'success' | 'info';
  children: ReactNode;
}) {
  return (
    <div className={`alert alert-${kind}`}>
      <Icon name={kind === 'success' ? 'check' : kind === 'error' ? 'alert' : 'info'} size={16} />
      <div className="grow">{children}</div>
    </div>
  );
}

/** Text input with a leading magnifier — used wherever a list needs filtering. */
export function SearchInput({
  value,
  onChange,
  placeholder = 'Search…',
}: {
  value: string;
  onChange: (value: string) => void;
  placeholder?: string;
}) {
  return (
    <div className="search">
      <Icon name="search" size={15} />
      <input
        className="input"
        value={value}
        placeholder={placeholder}
        onChange={(e) => onChange(e.target.value)}
      />
    </div>
  );
}

// ── Form primitives ─────────────────────────────────────────────────────────

interface FieldProps {
  label: string;
  hint?: string;
  children: ReactNode;
}

export function Field({ label, hint, children }: FieldProps) {
  return (
    <div className="field">
      <label className="field-label">{label}</label>
      {children}
      {hint ? <div className="field-hint">{hint}</div> : null}
    </div>
  );
}

interface TextFieldProps {
  label: string;
  value: string;
  onChange: (value: string) => void;
  placeholder?: string;
  hint?: string;
  type?: string;
  dir?: 'ltr' | 'rtl' | 'auto';
}

export function TextField({
  label,
  value,
  onChange,
  placeholder,
  hint,
  type = 'text',
  dir = 'auto',
}: TextFieldProps) {
  return (
    <Field label={label} hint={hint}>
      <input
        className="input"
        type={type}
        dir={dir}
        value={value}
        placeholder={placeholder}
        onChange={(e) => onChange(e.target.value)}
      />
    </Field>
  );
}

interface NumberFieldProps {
  label: string;
  value: number | string;
  onChange: (value: number) => void;
  hint?: string;
  min?: number;
}

export function NumberField({ label, value, onChange, hint, min }: NumberFieldProps) {
  return (
    <Field label={label} hint={hint}>
      <input
        className="input"
        type="number"
        min={min}
        value={value}
        onChange={(e) => onChange(Number(e.target.value))}
      />
    </Field>
  );
}

interface SelectFieldProps<T extends string | number> {
  label: string;
  value: T;
  onChange: (value: T) => void;
  options: { value: T; label: string }[];
  hint?: string;
  placeholder?: string;
}

export function SelectField<T extends string | number>({
  label,
  value,
  onChange,
  options,
  hint,
  placeholder,
}: SelectFieldProps<T>) {
  // Coerce back to the type the caller passed in. An empty placeholder choice
  // always stays the empty string, even on a numeric select.
  const isNumeric = typeof value === 'number';
  return (
    <Field label={label} hint={hint}>
      <select
        className="select"
        value={String(value)}
        onChange={(e) => {
          const raw = e.target.value;
          onChange((isNumeric && raw !== '' ? Number(raw) : raw) as T);
        }}
      >
        {placeholder ? <option value="">{placeholder}</option> : null}
        {options.map((o) => (
          <option key={String(o.value)} value={String(o.value)}>
            {o.label}
          </option>
        ))}
      </select>
    </Field>
  );
}

/** Editable list of strings with add/remove controls. */
interface ListFieldProps {
  label: string;
  values: string[];
  onChange: (values: string[]) => void;
  hint?: string;
  placeholder?: string;
  /** Renders empty rows as an explicit "blank" slot (sentence patterns). */
  blankable?: boolean;
}

export function ListField({
  label,
  values,
  onChange,
  hint,
  placeholder,
  blankable,
}: ListFieldProps) {
  const set = (i: number, v: string) => onChange(values.map((x, j) => (j === i ? v : x)));
  const add = () => onChange([...values, '']);
  const remove = (i: number) => onChange(values.filter((_, j) => j !== i));

  return (
    <Field label={label} hint={hint}>
      {values.map((v, i) => (
        <div className="row" key={i}>
          <span className="row-index">{i}</span>
          <input
            className="input"
            dir="auto"
            value={v}
            placeholder={blankable && !v ? '(blank)' : placeholder}
            onChange={(e) => set(i, e.target.value)}
          />
          <button
            type="button"
            className="btn btn-danger btn-icon"
            onClick={() => remove(i)}
            disabled={values.length <= 1}
            title="Remove row"
            aria-label="Remove row"
          >
            <Icon name="close" size={14} />
          </button>
        </div>
      ))}
      <button type="button" className="btn btn-ghost btn-sm" style={{ marginTop: 8 }} onClick={add}>
        <Icon name="plus" size={14} /> Add row
      </button>
    </Field>
  );
}

export function Spinner() {
  return <span className="spinner" />;
}

/**
 * Upload-a-file-or-keep-a-URL field. Used for word and exercise media: it
 * shows the current URL (whether pasted or from a previous upload), a file
 * picker that uploads and replaces it, a "choose existing" option that reuses
 * a file already in storage instead of duplicating it, and a way to clear it.
 */
interface FileFieldProps {
  label: string;
  value: string;
  onChange: (value: string) => void;
  accept: string;
  mediaKind: UploadKind;
  hint?: string;
  uploading: boolean;
  onUpload: (file: File, name: string) => void;
}

export function FileField({
  label,
  value,
  onChange,
  accept,
  mediaKind,
  hint,
  uploading,
  onUpload,
}: FileFieldProps) {
  const inputId = `file-${label.replace(/\s+/g, '-').toLowerCase()}`;
  const [pickerOpen, setPickerOpen] = useState(false);
  const [pendingFile, setPendingFile] = useState<File | null>(null);

  return (
    <Field label={label} hint={hint}>
      <div className="row">
        <input
          className="input"
          dir="ltr"
          value={value}
          placeholder="No file uploaded — pick one, or paste a URL"
          onChange={(e) => onChange(e.target.value)}
        />
        {value ? (
          <button
            type="button"
            className="btn btn-ghost btn-icon"
            onClick={() => onChange('')}
            title="Clear"
            aria-label="Clear file"
          >
            <Icon name="close" size={14} />
          </button>
        ) : null}
      </div>
      <div className="row" style={{ marginTop: 8 }}>
        <label htmlFor={inputId} className={`btn btn-sm ${uploading ? '' : 'btn-ghost'}`} style={{ cursor: uploading ? 'default' : 'pointer' }}>
          {uploading ? <Spinner /> : <Icon name="upload" size={14} />}
          {uploading ? 'Uploading…' : 'Upload file'}
        </label>
        <input
          id={inputId}
          type="file"
          accept={accept}
          disabled={uploading}
          style={{ display: 'none' }}
          onChange={(e) => {
            const file = e.target.files?.[0];
            e.target.value = ''; // allow re-selecting the same file later
            if (file) setPendingFile(file);
          }}
        />
        <button
          type="button"
          className="btn btn-ghost btn-sm"
          disabled={uploading}
          onClick={() => setPickerOpen(true)}
        >
          Choose existing
        </button>
        {value ? (
          <a href={value} target="_blank" rel="noreferrer" className="pill" style={{ textDecoration: 'none' }}>
            <Icon name="play" size={12} /> Preview
          </a>
        ) : null}
      </div>
      {pickerOpen ? (
        <MediaPicker
          kind={mediaKind}
          onPick={(url) => {
            onChange(url);
            setPickerOpen(false);
          }}
          onClose={() => setPickerOpen(false)}
        />
      ) : null}
      {pendingFile ? (
        <UploadNameDialog
          file={pendingFile}
          kind={mediaKind}
          onConfirm={(name) => {
            onUpload(pendingFile, name);
            setPendingFile(null);
          }}
          onCancel={() => setPendingFile(null)}
        />
      ) : null}
    </Field>
  );
}

/**
 * Like `ListField`, but each row is a `FileField` — an independent upload slot
 * with its own progress state, plus a "choose existing" option to reuse a file
 * already in storage. Used for exercise fields that hold several clips (e.g.
 * `watch`'s `clips` array).
 */
interface MediaListFieldProps {
  label: string;
  values: string[];
  onChange: (values: string[]) => void;
  accept: string;
  mediaKind: UploadKind;
  hint?: string;
  uploadingIndex: number | null;
  onUpload: (index: number, file: File, name: string) => void;
}

export function MediaListField({
  label,
  values,
  onChange,
  accept,
  mediaKind,
  hint,
  uploadingIndex,
  onUpload,
}: MediaListFieldProps) {
  const set = (i: number, v: string) => onChange(values.map((x, j) => (j === i ? v : x)));
  const add = () => onChange([...values, '']);
  const remove = (i: number) => onChange(values.filter((_, j) => j !== i));
  const [pickerIndex, setPickerIndex] = useState<number | null>(null);
  const [pendingUpload, setPendingUpload] = useState<{ index: number; file: File } | null>(null);

  return (
    <Field label={label} hint={hint}>
      {values.map((v, i) => {
        const inputId = `medialist-${label.replace(/\s+/g, '-').toLowerCase()}-${i}`;
        const uploading = uploadingIndex === i;
        return (
          <div key={i} style={{ marginBottom: 10 }}>
            <div className="row">
              <span className="row-index">{i}</span>
              <input
                className="input"
                dir="ltr"
                value={v}
                placeholder="No file uploaded — pick one, or paste a URL"
                onChange={(e) => set(i, e.target.value)}
              />
              <button
                type="button"
                className="btn btn-danger btn-icon"
                onClick={() => remove(i)}
                disabled={values.length <= 1}
                title="Remove row"
                aria-label="Remove row"
              >
                <Icon name="close" size={14} />
              </button>
            </div>
            <div className="row" style={{ marginTop: 6, marginLeft: 28 }}>
              <label
                htmlFor={inputId}
                className={`btn btn-sm ${uploading ? '' : 'btn-ghost'}`}
                style={{ cursor: uploading ? 'default' : 'pointer' }}
              >
                {uploading ? <Spinner /> : <Icon name="upload" size={14} />}
                {uploading ? 'Uploading…' : 'Upload file'}
              </label>
              <input
                id={inputId}
                type="file"
                accept={accept}
                disabled={uploadingIndex !== null}
                style={{ display: 'none' }}
                onChange={(e) => {
                  const file = e.target.files?.[0];
                  e.target.value = '';
                  if (file) setPendingUpload({ index: i, file });
                }}
              />
              <button
                type="button"
                className="btn btn-ghost btn-sm"
                disabled={uploadingIndex !== null}
                onClick={() => setPickerIndex(i)}
              >
                Choose existing
              </button>
              {v ? (
                <a href={v} target="_blank" rel="noreferrer" className="pill" style={{ textDecoration: 'none' }}>
                  <Icon name="play" size={12} /> Preview
                </a>
              ) : null}
            </div>
            {pickerIndex === i ? (
              <MediaPicker
                kind={mediaKind}
                onPick={(url) => {
                  set(i, url);
                  setPickerIndex(null);
                }}
                onClose={() => setPickerIndex(null)}
              />
            ) : null}
          </div>
        );
      })}
      <button type="button" className="btn btn-ghost btn-sm" onClick={add}>
        <Icon name="plus" size={14} /> Add row
      </button>
      {pendingUpload ? (
        <UploadNameDialog
          file={pendingUpload.file}
          kind={mediaKind}
          onConfirm={(name) => {
            onUpload(pendingUpload.index, pendingUpload.file, name);
            setPendingUpload(null);
          }}
          onCancel={() => setPendingUpload(null)}
        />
      ) : null}
    </Field>
  );
}

export function useLocalState<T>(initial: T) {
  const [value, setValue] = useState<T>(initial);
  return useMemo(() => [value, setValue] as const, [value]);
}
