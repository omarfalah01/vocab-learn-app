import { supabase } from './supabase';

// The bucket videos/audio are uploaded to. Change this if your bucket has a
// different name — nothing else in this file needs to change.
export const MEDIA_BUCKET = 'media';

export type UploadKind = 'video' | 'audio' | 'image';

const FOLDER: Record<UploadKind, string> = {
  video: 'videos',
  audio: 'audio',
  image: 'images',
};

const MAX_BYTES = 100 * 1024 * 1024; // 100MB

const ALLOWED_EXTENSIONS: Record<UploadKind, string[]> = {
  video: ['mp4', 'mov', 'webm', 'm4v'],
  audio: ['mp3', 'm4a', 'wav', 'aac', 'ogg'],
  image: ['jpg', 'jpeg', 'png', 'webp', 'gif'],
};

export class UploadError extends Error {}

function extensionOf(filename: string): string {
  const dot = filename.lastIndexOf('.');
  return dot === -1 ? '' : filename.slice(dot + 1).toLowerCase();
}

function baseNameOf(filename: string): string {
  const dot = filename.lastIndexOf('.');
  return dot === -1 ? filename : filename.slice(0, dot);
}

/** Storage keys only need to be URL-safe — this keeps names readable in the picker. */
export function slugifyFilename(name: string): string {
  return name
    .trim()
    .toLowerCase()
    .replace(/[^a-z0-9._-]+/g, '-')
    .replace(/-+/g, '-')
    .replace(/^-|-$/g, '')
    .slice(0, 100);
}

/** A reasonable starting name for the upload dialog, derived from the file itself. */
export function suggestedName(file: File): string {
  return slugifyFilename(baseNameOf(file.name)) || 'file';
}

/** True if a file with this name already exists for the given kind. */
export async function nameExists(name: string, ext: string, kind: UploadKind): Promise<boolean> {
  const folder = FOLDER[kind];
  const { data, error } = await supabase.storage.from(MEDIA_BUCKET).list(folder, {
    search: `${name}.${ext}`,
  });
  if (error) return false; // don't block the upload over a failed pre-check
  return (data ?? []).some((f) => f.name === `${name}.${ext}`);
}

/**
 * Uploads a file to the shared `media` bucket under videos/, audio/, or
 * images/, using the given name (already slugified by the caller), and
 * returns its public URL — the same kind of string the word form used to
 * accept by hand, so nothing downstream (the words table, the Flutter app's
 * playback) needs to know the file didn't start as a pasted link.
 */
export async function uploadMedia(file: File, kind: UploadKind, name?: string): Promise<string> {
  const ext = extensionOf(file.name);
  if (!ALLOWED_EXTENSIONS[kind].includes(ext)) {
    throw new UploadError(
      `"${file.name}" isn't a supported ${kind} file. Use: ${ALLOWED_EXTENSIONS[kind].join(', ')}`
    );
  }
  if (file.size > MAX_BYTES) {
    throw new UploadError(`File is too large (${Math.round(file.size / 1024 / 1024)}MB). Max is 100MB.`);
  }

  const base = slugifyFilename(name ?? baseNameOf(file.name)) || 'file';
  const path = `${FOLDER[kind]}/${base}.${ext}`;

  const { error } = await supabase.storage.from(MEDIA_BUCKET).upload(path, file, {
    cacheControl: '31536000',
    upsert: false,
  });
  if (error) {
    if (error.message.toLowerCase().includes('already exists')) {
      throw new UploadError(`"${base}.${ext}" already exists — choose a different name.`);
    }
    throw new UploadError(error.message);
  }

  const { data } = supabase.storage.from(MEDIA_BUCKET).getPublicUrl(path);
  return data.publicUrl;
}

/** Deletes a previously uploaded file, given the public URL stored in the word. */
export async function deleteMedia(publicUrl: string): Promise<void> {
  const marker = `/object/public/${MEDIA_BUCKET}/`;
  const i = publicUrl.indexOf(marker);
  if (i === -1) return; // not one of our uploads (e.g. an external URL) — nothing to clean up

  const path = publicUrl.slice(i + marker.length);
  await supabase.storage.from(MEDIA_BUCKET).remove([path]);
}

export interface MediaFile {
  name: string;
  path: string;
  url: string;
  sizeBytes: number;
  createdAt: string | null;
}

/**
 * Lists every file already uploaded for a given kind, newest first — lets the
 * picker offer "reuse this" instead of uploading the same video/audio again.
 * Only returns files that survived the extension filter (so a stray non-media
 * upload in the folder, if any, won't show up as a pickable option).
 */
export async function listMedia(kind: UploadKind): Promise<MediaFile[]> {
  const folder = FOLDER[kind];
  const { data, error } = await supabase.storage.from(MEDIA_BUCKET).list(folder, {
    limit: 500,
    sortBy: { column: 'created_at', order: 'desc' },
  });
  if (error) throw new UploadError(error.message);

  const allowed = new Set(ALLOWED_EXTENSIONS[kind]);
  return (data ?? [])
    .filter((f) => f.id !== null) // storage.list() also returns placeholder "folder" rows
    .filter((f) => allowed.has(extensionOf(f.name)))
    .map((f) => {
      const path = `${folder}/${f.name}`;
      const { data: pub } = supabase.storage.from(MEDIA_BUCKET).getPublicUrl(path);
      return {
        name: f.name,
        path,
        url: pub.publicUrl,
        sizeBytes: (f.metadata?.size as number | undefined) ?? 0,
        createdAt: f.created_at ?? null,
      };
    });
}
