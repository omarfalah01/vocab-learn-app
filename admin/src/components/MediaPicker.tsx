import { useEffect, useState } from 'react';
import { listMedia, UploadError } from '../lib/storage';
import type { MediaFile, UploadKind } from '../lib/storage';
import { Spinner } from './ui';

interface MediaPickerProps {
  kind: UploadKind;
  onPick: (url: string) => void;
  onClose: () => void;
}

function formatSize(bytes: number): string {
  if (!bytes) return '';
  if (bytes < 1024 * 1024) return `${Math.round(bytes / 1024)} KB`;
  return `${(bytes / 1024 / 1024).toFixed(1)} MB`;
}

function formatDate(iso: string | null): string {
  if (!iso) return '';
  const d = new Date(iso);
  return Number.isNaN(d.getTime()) ? '' : d.toLocaleDateString();
}

/**
 * Modal listing every file already uploaded for one media kind, so the same
 * video/audio can be reused across multiple words or exercises instead of
 * being uploaded — and duplicated in the bucket — again each time.
 */
export function MediaPicker({ kind, onPick, onClose }: MediaPickerProps) {
  const [files, setFiles] = useState<MediaFile[] | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [filter, setFilter] = useState('');

  useEffect(() => {
    let cancelled = false;
    (async () => {
      try {
        const result = await listMedia(kind);
        if (!cancelled) setFiles(result);
      } catch (err) {
        if (!cancelled) setError(err instanceof UploadError ? err.message : 'Could not load files');
      }
    })();
    return () => {
      cancelled = true;
    };
  }, [kind]);

  const visible = files?.filter((f) => f.name.toLowerCase().includes(filter.toLowerCase())) ?? [];

  return (
    <div className="modal-backdrop" onClick={onClose}>
      <div className="modal" onClick={(e) => e.stopPropagation()}>
        <div className="modal-head">
          <div>
            <h2 className="card-title">Choose existing {kind}</h2>
            <p className="card-sub">Reusing a file avoids storing the same {kind} twice.</p>
          </div>
          <button type="button" className="btn btn-ghost btn-icon" onClick={onClose} title="Close">
            ✕
          </button>
        </div>

        {files && files.length > 0 ? (
          <input
            className="input"
            style={{ marginBottom: 12 }}
            placeholder="Filter by filename…"
            value={filter}
            onChange={(e) => setFilter(e.target.value)}
            autoFocus
          />
        ) : null}

        <div className="modal-body">
          {error ? <div className="alert alert-error">{error}</div> : null}

          {!files && !error ? (
            <div className="empty">
              <Spinner /> Loading…
            </div>
          ) : null}

          {files && !files.length ? (
            <div className="empty">No {kind} files uploaded yet — upload one first.</div>
          ) : null}

          {files && files.length && !visible.length ? (
            <div className="empty">No files match "{filter}".</div>
          ) : null}

          <div className="media-list">
            {visible.map((f) => (
              <button
                key={f.path}
                type="button"
                className="media-row"
                onClick={() => onPick(f.url)}
                title={f.name}
              >
                <div className="media-row-name">{f.name}</div>
                <div className="media-row-meta">
                  {formatSize(f.sizeBytes)}
                  {f.sizeBytes && f.createdAt ? ' · ' : ''}
                  {formatDate(f.createdAt)}
                </div>
              </button>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}
