import { useState } from 'react';
import { endpoints } from '../lib/api';
import type { Section } from '../lib/api';
import { useStore } from '../lib/store';
import { useNav } from '../lib/nav';
import {
  Alert,
  Card,
  EmptyState,
  NumberField,
  PageHead,
  Spinner,
  TextField,
  useToast,
} from '../components/ui';
import { Icon } from '../components/icons';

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
  const { go } = useNav();
  const toast = useToast();

  const [title, setTitle] = useState('');
  const [slug, setSlug] = useState('');
  const [slugTouched, setSlugTouched] = useState(false);
  const [sortOrder, setSortOrder] = useState(sections.length);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  // Kept after a successful save so the next obvious step — putting a level
  // inside the new section — is one click away instead of a re-navigation.
  const [created, setCreated] = useState<Section | null>(null);
  const [advanced, setAdvanced] = useState(false);

  const effectiveSlug = slugTouched ? slug : slugify(title);

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    setBusy(true);
    try {
      const section = await endpoints.createSection({
        title: title.trim(),
        slug: effectiveSlug,
        sortOrder,
      });
      toast(`Section “${title.trim()}” created`, 'success');
      setCreated(section);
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
      <PageHead
        title="Sections"
        sub="Sections are the top of the tree — each one holds an ordered list of levels."
      />

      <div className="split">
        <Card
          as="form"
          onSubmit={submit}
          title="New section"
          sub="The title is what learners see; the slug is auto-filled from it."
        >
          {error ? <Alert kind="error">{error}</Alert> : null}

          {created ? (
            <Alert kind="success">
              <strong>{created.title}</strong> is live.{' '}
              <button
                type="button"
                className="btn btn-ghost btn-sm"
                onClick={() => go('level', { sectionId: created.id })}
              >
                Add a level to it <Icon name="arrowRight" size={13} />
              </button>
            </Alert>
          ) : null}

          <TextField
            label="Title"
            value={title}
            onChange={setTitle}
            placeholder="Beginner"
            hint="Shown to learners on the home screen."
          />

          {advanced ? (
            <>
              <TextField
                label="Slug"
                dir="ltr"
                value={effectiveSlug}
                onChange={(v) => {
                  setSlugTouched(true);
                  setSlug(v);
                }}
                placeholder="beginner"
                hint="Lowercase, dashes instead of spaces. Must be unique."
              />
              <NumberField
                label="Sort order"
                value={sortOrder}
                onChange={setSortOrder}
                min={0}
                hint="Lower numbers appear first."
              />
            </>
          ) : (
            <div className="field-hint" style={{ marginTop: -6, marginBottom: 14 }}>
              Saves as <span className="mono">{effectiveSlug || 'slug'}</span>, at position{' '}
              <span className="mono">{sortOrder}</span>.{' '}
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
            <button className="btn btn-primary" disabled={busy || !title.trim() || !effectiveSlug}>
              {busy ? <Spinner /> : <Icon name="plus" size={15} />}
              {busy ? 'Creating…' : 'Create section'}
            </button>
          </div>
        </Card>

        <Card
          className="sticky-side"
          title="Existing sections"
          sub={`${sections.length} in the database.`}
        >
          {sections.length ? (
            <div className="table-wrap">
              <table>
                <thead>
                  <tr>
                    <th>Title</th>
                    <th>Slug</th>
                    <th>Levels</th>
                  </tr>
                </thead>
                <tbody>
                  {[...sections]
                    .sort((a, b) => a.sortOrder - b.sortOrder)
                    .map((s) => (
                      <tr key={s.id}>
                        <td>{s.title}</td>
                        <td className="mono faint">{s.slug}</td>
                        <td>
                          <span className="pill">{s.levels.length}</span>
                        </td>
                      </tr>
                    ))}
                </tbody>
              </table>
            </div>
          ) : (
            <EmptyState icon="sections" title="Nothing yet">
              The section you create will show up here.
            </EmptyState>
          )}
        </Card>
      </div>
    </>
  );
}
