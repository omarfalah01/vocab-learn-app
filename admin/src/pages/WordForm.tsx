import { useCallback, useEffect, useState } from 'react';
import { endpoints } from '../lib/api';
import type { MediaType, Word } from '../lib/api';
import { deleteMedia, uploadMedia, UploadError } from '../lib/storage';
import { useStore } from '../lib/store';
import { SectionLevelPicker } from '../components/SectionLevelPicker';
import { FileField, SelectField, Spinner, TextField, useToast } from '../components/ui';

const PARTS_OF_SPEECH = [
  'noun',
  'verb',
  'adjective',
  'adverb',
  'pronoun',
  'preposition',
  'conjunction',
  'interjection',
  'phrase',
];

const emptyForm = {
  englishText: '',
  kurdishText: '',
  phonetic: '',
  partOfSpeech: '',
  englishExample: '',
  kurdishExample: '',
  mediaType: 'none' as MediaType,
  videoUrl: '',
  audioUrl: '',
};

export default function WordForm() {
  const { sections, levels, refresh } = useStore();
  const toast = useToast();

  const [levelId, setLevelId] = useState<number>(levels[0]?.id ?? 0);
  const [form, setForm] = useState(emptyForm);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [words, setWords] = useState<Word[]>([]);
  const [loadingWords, setLoadingWords] = useState(false);
  const [uploadingVideo, setUploadingVideo] = useState(false);
  const [uploadingAudio, setUploadingAudio] = useState(false);

  const set = <K extends keyof typeof form>(key: K, value: (typeof form)[K]) =>
    setForm((f) => ({ ...f, [key]: value }));

  async function handleUpload(
    file: File,
    name: string,
    kind: 'video' | 'audio' | 'image',
    field: 'videoUrl' | 'audioUrl',
    setUploading: (v: boolean) => void
  ) {
    setUploading(true);
    setError(null);
    try {
      // Replacing an existing upload: clean up the old file so the bucket
      // doesn't accumulate orphans every time someone re-uploads.
      const previous = form[field];
      const url = await uploadMedia(file, kind, name);
      set(field, url);
      if (previous) void deleteMedia(previous);
      toast(`${kind === 'video' ? 'Video' : kind === 'audio' ? 'Audio' : 'Image'} uploaded`, 'success');
    } catch (err) {
      setError(err instanceof UploadError ? err.message : 'Upload failed');
    } finally {
      setUploading(false);
    }
  }

  const loadWords = useCallback(async (id: number) => {
    if (!id) return;
    setLoadingWords(true);
    try {
      setWords(await endpoints.levelWords(id));
    } catch {
      setWords([]);
    } finally {
      setLoadingWords(false);
    }
  }, []);

  useEffect(() => {
    if (!levelId && levels.length) setLevelId(levels[0].id);
  }, [levels, levelId]);

  useEffect(() => {
    void loadWords(levelId);
  }, [levelId, loadWords]);

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    setBusy(true);
    try {
      await endpoints.createWord({
        levelId,
        englishText: form.englishText.trim(),
        kurdishText: form.kurdishText.trim(),
        phonetic: form.phonetic.trim() || null,
        partOfSpeech: form.partOfSpeech || null,
        englishExample: form.englishExample.trim() || null,
        kurdishExample: form.kurdishExample.trim() || null,
        mediaType: form.mediaType,
        videoUrl: form.videoUrl.trim() || null,
        audioUrl: form.audioUrl.trim() || null,
      });
      toast(`Added "${form.englishText.trim()}"`, 'success');
      setForm(emptyForm);
      await Promise.all([loadWords(levelId), refresh()]);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not create word');
    } finally {
      setBusy(false);
    }
  }

  if (!levels.length) {
    return (
      <>
        <div className="page-head">
          <h1 className="page-title">New word</h1>
        </div>
        <div className="card">
          <div className="empty">Create a section and a level first — words belong to a level.</div>
        </div>
      </>
    );
  }

  return (
    <>
      <div className="page-head">
        <h1 className="page-title">New word</h1>
        <p className="page-sub">
          Add vocabulary to a level. Only the English and Kurdish text are required — everything
          else is optional detail.
        </p>
      </div>

      <div className="grid-2">
        <form className="card" onSubmit={submit}>
          <div className="card-head">
            <div>
              <h2 className="card-title">Word details</h2>
              <p className="card-sub">Kurdish fields accept Sorani script and render right to left.</p>
            </div>
          </div>

          {error ? <div className="alert alert-error">{error}</div> : null}

          <SectionLevelPicker sections={sections} levelId={levelId} onChange={setLevelId} />

          <TextField
            label="English"
            dir="ltr"
            value={form.englishText}
            onChange={(v) => set('englishText', v)}
            placeholder="water"
            hint="The word learners see in English. Required."
          />
          <TextField
            label="Kurdish (Sorani)"
            dir="rtl"
            value={form.kurdishText}
            onChange={(v) => set('kurdishText', v)}
            placeholder="ئاو"
            hint="The word's Sorani translation. Required."
          />
          <TextField
            label="Phonetic"
            dir="ltr"
            value={form.phonetic}
            onChange={(v) => set('phonetic', v)}
            placeholder="/ˈwɔː.tər/"
            hint="Optional pronunciation guide."
          />
          <SelectField
            label="Part of speech"
            value={form.partOfSpeech}
            onChange={(v) => set('partOfSpeech', v)}
            placeholder="— none —"
            options={PARTS_OF_SPEECH.map((p) => ({ value: p, label: p }))}
            hint="Optional grammar tag shown next to the word."
          />

          <div className="divider" />

          <TextField
            label="English example"
            dir="ltr"
            value={form.englishExample}
            onChange={(v) => set('englishExample', v)}
            placeholder="I drink water every day."
            hint="Optional example sentence shown in English."
          />
          <TextField
            label="Kurdish example"
            dir="rtl"
            value={form.kurdishExample}
            onChange={(v) => set('kurdishExample', v)}
            placeholder="من هەموو ڕۆژێک ئاو دەخۆمەوە."
            hint="Optional example sentence shown in Sorani."
          />

          <div className="divider" />

          <SelectField
            label="Media type"
            value={form.mediaType}
            onChange={(v) => set('mediaType', v)}
            options={[
              { value: 'none', label: 'None' },
              { value: 'video', label: 'Video' },
              { value: 'image', label: 'Image' },
            ]}
            hint="What kind of visual to show with this word, if any."
          />
          {form.mediaType !== 'none' ? (
            <FileField
              label={form.mediaType === 'video' ? 'Video' : 'Image'}
              value={form.videoUrl}
              onChange={(v) => set('videoUrl', v)}
              accept={form.mediaType === 'video' ? 'video/*' : 'image/*'}
              mediaKind={form.mediaType === 'video' ? 'video' : 'image'}
              hint="Uploads to the media bucket in Supabase Storage, or reuse one already uploaded."
              uploading={uploadingVideo}
              onUpload={(file, name) =>
                void handleUpload(
                  file,
                  name,
                  form.mediaType === 'video' ? 'video' : 'image',
                  'videoUrl',
                  setUploadingVideo
                )
              }
            />
          ) : null}
          <FileField
            label="Audio"
            value={form.audioUrl}
            onChange={(v) => set('audioUrl', v)}
            accept="audio/*"
            mediaKind="audio"
            hint="Optional pronunciation clip. Uploads to the media bucket, or reuse one already uploaded."
            uploading={uploadingAudio}
            onUpload={(file, name) => void handleUpload(file, name, 'audio', 'audioUrl', setUploadingAudio)}
          />

          <div className="form-actions">
            <button
              className="btn btn-primary"
              disabled={
                busy ||
                uploadingVideo ||
                uploadingAudio ||
                !form.englishText.trim() ||
                !form.kurdishText.trim()
              }
            >
              {busy ? <Spinner /> : null}
              {busy ? 'Saving…' : 'Add word'}
            </button>
            <button type="button" className="btn btn-ghost" onClick={() => setForm(emptyForm)}>
              Clear
            </button>
          </div>
        </form>

        <div className="card" style={{ marginTop: 0 }}>
          <div className="card-head">
            <div>
              <h2 className="card-title">Words in this level</h2>
              <p className="card-sub">
                {loadingWords ? 'Loading…' : `${words.length} word${words.length === 1 ? '' : 's'}`}
              </p>
            </div>
          </div>

          {words.length ? (
            <div className="table-wrap">
              <table>
                <thead>
                  <tr>
                    <th>#</th>
                    <th>English</th>
                    <th>Kurdish</th>
                    <th>Type</th>
                  </tr>
                </thead>
                <tbody>
                  {words.map((w) => (
                    <tr key={w.id}>
                      <td className="mono">{w.id}</td>
                      <td>
                        {w.englishText}
                        {w.phonetic ? (
                          <div className="mono" style={{ color: 'var(--text-faint)' }}>
                            {w.phonetic}
                          </div>
                        ) : null}
                      </td>
                      <td dir="rtl">{w.kurdishText}</td>
                      <td>
                        <span className="pill">{w.partOfSpeech ?? w.mediaType}</span>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          ) : (
            <div className="empty">{loadingWords ? 'Loading…' : 'No words in this level yet.'}</div>
          )}
        </div>
      </div>
    </>
  );
}
