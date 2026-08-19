import { useState } from 'react';
import { endpoints } from '../lib/api';
import { useStore } from '../lib/store';
import { NumberField, Spinner, TextField, useToast } from '../components/ui';

/** Turn a title into a URL-safe slug, the same shape the seed data uses. */
function slugify(text: string): string {
  return text
    .toLowerCase()
    .trim()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
}

export default function SectionForm() {
  const { sections, refresh } = useStore();
  const toast = useToast();

  const [title, setTitle] = useState('');
  const [slug, setSlug] = useState('');
  const [slugTouched, setSlugTouched] = useState(false);
  const [sortOrder, setSortOrder] = useState(sections.length);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const effectiveSlug = slugTouched ? slug : slugify(title);

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    setBusy(true);
    try {
      await endpoints.createSection({
        title: title.trim(),
        slug: effectiveSlug,
        sortOrder,
      });
      toast(`Section "${title.trim()}" created`, 'success');
      setTitle('');
      setSlug('');
      setSlugTouched(false);
      setSortOrder((n) => n + 1);
      await refresh();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not create section');
    } finally {
      setBusy(false);
    }
  }

  return (
    <>
      <div className="page-head">
        <h1 className="page-title">New section</h1>
        <p className="page-sub">
          Sections are the top level of the tree — each one holds an ordered list of levels.
        </p>
      </div>

      <div className="grid-2">
        <form className="card" onSubmit={submit}>
          <div className="card-head">
            <div>
              <h2 className="card-title">Section details</h2>
              <p className="card-sub">Title and slug must be unique across the app.</p>
            </div>
          </div>

          {error ? <div className="alert alert-error">{error}</div> : null}

          <TextField
            label="Title"
            value={title}
            onChange={setTitle}
            placeholder="Beginner"
            hint="Shown to learners on the home screen."
          />
          <TextField
            label="Slug"
            dir="ltr"
            value={effectiveSlug}
            onChange={(v) => {
              setSlugTouched(true);
              setSlug(v);
            }}
            placeholder="beginner"
            hint="Auto-filled from the title. Lowercase, dashes instead of spaces."
          />
          <NumberField
            label="Sort order"
            value={sortOrder}
            onChange={setSortOrder}
            min={0}
            hint="Lower numbers appear first."
          />

          <div className="form-actions">
            <button className="btn btn-primary" disabled={busy || !title.trim() || !effectiveSlug}>
              {busy ? <Spinner /> : null}
              {busy ? 'Creating…' : 'Create section'}
            </button>
          </div>
        </form>

        <div className="card" style={{ marginTop: 0 }}>
          <div className="card-head">
            <div>
              <h2 className="card-title">Existing sections</h2>
              <p className="card-sub">{sections.length} in the database.</p>
            </div>
          </div>

          {sections.length ? (
            <div className="table-wrap">
              <table>
                <thead>
                  <tr>
                    <th>#</th>
                    <th>Title</th>
                    <th>Slug</th>
                    <th>Order</th>
                    <th>Levels</th>
                  </tr>
                </thead>
                <tbody>
                  {sections.map((s) => (
                    <tr key={s.id}>
                      <td className="mono">{s.id}</td>
                      <td>{s.title}</td>
                      <td className="mono">{s.slug}</td>
                      <td className="mono">{s.sortOrder}</td>
                      <td>{s.levels.length}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          ) : (
            <div className="empty">Nothing yet — the one you create will show up here.</div>
          )}
        </div>
      </div>
    </>
  );
}
