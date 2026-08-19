import { useEffect, useState } from 'react';
import { nameExists, slugifyFilename, suggestedName } from '../lib/storage';
import type { UploadKind } from '../lib/storage';
import { Spinner } from './ui';

interface UploadNameDialogProps {
  file: File;
  kind: UploadKind;
  onConfirm: (name: string) => void;
  onCancel: () => void;
}

function extensionOf(filename: string): string {
  const dot = filename.lastIndexOf('.');
  return dot === -1 ? '' : filename.slice(dot + 1).toLowerCase();
}

/**
 * Asks for a storage filename before an upload proceeds, pre-filled from the
 * original file. Naming files yourself (instead of a random id) is what makes
 * the "choose existing" picker actually scannable later.
 */
export function UploadNameDialog({ file, kind, onConfirm, onCancel }: UploadNameDialogProps) {
  const ext = extensionOf(file.name);
  const [name, setName] = useState(() => suggestedName(file));
  const [checking, setChecking] = useState(false);
  const [taken, setTaken] = useState(false);

  const slug = slugifyFilename(name) || 'file';

  useEffect(() => {
    let cancelled = false;
    setChecking(true);
    const t = setTimeout(async () => {
      const exists = await nameExists(slug, ext, kind);
      if (!cancelled) {
        setTaken(exists);
        setChecking(false);
      }
    }, 300); // debounce so every keystroke doesn't hit storage
    return () => {
      cancelled = true;
      clearTimeout(t);
    };
  }, [slug, ext, kind]);

  function submit() {
    if (taken || checking) return;
    onConfirm(slug);
  }

  // This dialog renders while it's inside the Word/Exercise <form>, so it must
  // not be a <form> itself — a nested <form> is invalid HTML, and clicking a
  // type="submit" button then bubbles up and submits the OUTER form instead,
  // reloading the page before onConfirm ever runs and dropping the upload.
  return (
    <div className="modal-backdrop" onClick={onCancel}>
      <div
        className="modal modal-narrow"
        onClick={(e) => e.stopPropagation()}
        onKeyDown={(e) => {
          if (e.key === 'Enter') {
            e.preventDefault();
            submit();
          }
        }}
      >
        <div className="modal-head">
          <div>
            <h2 className="card-title">Name this file</h2>
            <p className="card-sub">
              Give it a name you'll recognize later — this is what shows up in "Choose existing".
            </p>
          </div>
        </div>

        <div className="field">
          <label className="field-label">File name</label>
          <div className="row">
            <input
              className="input"
              dir="ltr"
              value={name}
              onChange={(e) => setName(e.target.value)}
              autoFocus
              onFocus={(e) => e.target.select()}
            />
            <span className="pill mono">.{ext}</span>
          </div>
          <div className="field-hint">
            Saved as <span className="mono">{slug}.{ext}</span>
            {checking ? (
              <>
                {' · '}
                <Spinner /> checking…
              </>
            ) : taken ? (
              <span style={{ color: 'var(--danger)' }}> · already taken — pick another name</span>
            ) : (
              <span style={{ color: 'var(--success)' }}> · available</span>
            )}
          </div>
        </div>

        <div className="form-actions">
          <button
            type="button"
            className="btn btn-primary"
            disabled={checking || taken || !slug}
            onClick={submit}
          >
            Upload
          </button>
          <button type="button" className="btn btn-ghost" onClick={onCancel}>
            Cancel
          </button>
        </div>
      </div>
    </div>
  );
}
