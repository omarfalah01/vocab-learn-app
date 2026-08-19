import { supabase } from './supabase';

// Mirrors flutter_app/lib/services/api_client.dart: same tables, same
// snake_case columns, same RPCs. RLS policies are the actual gate — a
// non-admin session gets a PostgrestError on any admin insert/update, which
// surfaces here as a thrown ApiError with that message.

export class ApiError extends Error {}

function unwrap<T>(res: { data: T | null; error: { message: string } | null }): T {
  if (res.error) throw new ApiError(res.error.message);
  return res.data as T;
}

// ── Domain types (mirror the Flutter freezed models) ────────────────────────

export interface Level {
  id: number;
  sectionId: number;
  code: string;
  name: string;
  sortOrder: number;
  stars?: number;
  _count?: { words: number };
}

export interface Section {
  id: number;
  slug: string;
  title: string;
  sortOrder: number;
  levels: Level[];
}

export type MediaType = 'video' | 'image' | 'none';

export interface Word {
  id: number;
  levelId: number;
  englishText: string;
  kurdishText: string;
  phonetic: string | null;
  partOfSpeech: string | null;
  englishExample: string | null;
  kurdishExample: string | null;
  mediaType: MediaType;
  videoUrl: string | null;
  audioUrl: string | null;
}

export interface Exercise {
  id: number;
  levelId: number;
  wordId: number | null;
  type: string;
  sortOrder: number;
  data: Record<string, unknown>;
}

export interface AuthUser {
  id: string;
  name: string;
  email: string;
  isAdmin: boolean;
}

const WORD_COLUMNS =
  'id, levelId:level_id, englishText:english_text, kurdishText:kurdish_text, ' +
  'phonetic, partOfSpeech:part_of_speech, englishExample:english_example, ' +
  'kurdishExample:kurdish_example, mediaType:media_type, videoUrl:video_url, ' +
  'audioUrl:audio_url';

const EXERCISE_COLUMNS = 'id, levelId:level_id, wordId:word_id, type, sortOrder:sort_order, data';

export const endpoints = {
  async login(email: string, password: string): Promise<AuthUser> {
    const { error } = await supabase.auth.signInWithPassword({ email, password });
    if (error) throw new ApiError(error.message);
    return endpoints.me();
  },

  async logout(): Promise<void> {
    await supabase.auth.signOut();
  },

  /**
   * Reads the signed-in user's profile, including the admin flag. `profiles`
   * is RLS-scoped to "your own row", so this never leaks other users' status —
   * it just tells the UI whether to show the dashboard or an access-denied page.
   */
  async me(): Promise<AuthUser> {
    const { data: auth } = await supabase.auth.getUser();
    const user = auth.user;
    if (!user) throw new ApiError('Not signed in');

    const { data, error } = await supabase
      .from('profiles')
      .select('name, is_admin')
      .eq('id', user.id)
      .single();
    if (error) throw new ApiError(error.message);

    return {
      id: user.id,
      email: user.email ?? '',
      name: (data?.name as string) ?? '',
      isAdmin: Boolean(data?.is_admin),
    };
  },

  async sections(): Promise<Section[]> {
    const { data, error } = await supabase.rpc('get_sections');
    if (error) throw new ApiError(error.message);
    return (data ?? []) as Section[];
  },

  async levelWords(levelId: number): Promise<Word[]> {
    const res = await supabase.from('words').select(WORD_COLUMNS).eq('level_id', levelId).order('id');
    return unwrap<Word[]>(res as never);
  },

  async levelExercises(levelId: number): Promise<Exercise[]> {
    const res = await supabase
      .from('exercises')
      .select(EXERCISE_COLUMNS)
      .eq('level_id', levelId)
      .order('sort_order')
      .order('id');
    return unwrap<Exercise[]>(res as never);
  },

  async createSection(input: { slug: string; title: string; sortOrder: number }): Promise<Section> {
    const res = await supabase
      .from('sections')
      .insert({ slug: input.slug, title: input.title, sort_order: input.sortOrder })
      .select()
      .single();
    return unwrap<Section>(res as never);
  },

  async createLevel(input: {
    sectionId: number;
    code: string;
    name: string;
    sortOrder: number;
  }): Promise<Level> {
    const res = await supabase
      .from('levels')
      .insert({
        section_id: input.sectionId,
        code: input.code,
        name: input.name,
        sort_order: input.sortOrder,
      })
      .select()
      .single();
    return unwrap<Level>(res as never);
  },

  async createWord(input: {
    levelId: number;
    englishText: string;
    kurdishText: string;
    phonetic?: string | null;
    partOfSpeech?: string | null;
    englishExample?: string | null;
    kurdishExample?: string | null;
    mediaType: MediaType;
    videoUrl?: string | null;
    audioUrl?: string | null;
  }): Promise<Word> {
    const res = await supabase
      .from('words')
      .insert({
        level_id: input.levelId,
        english_text: input.englishText,
        kurdish_text: input.kurdishText,
        phonetic: input.phonetic || null,
        part_of_speech: input.partOfSpeech || null,
        english_example: input.englishExample || null,
        kurdish_example: input.kurdishExample || null,
        media_type: input.mediaType,
        video_url: input.videoUrl || null,
        audio_url: input.audioUrl || null,
      })
      .select(WORD_COLUMNS)
      .single();
    return unwrap<Word>(res as never);
  },

  async createExercise(input: {
    levelId: number;
    wordId?: number | null;
    type: string;
    sortOrder: number;
    data: Record<string, unknown>;
  }): Promise<Exercise> {
    const res = await supabase
      .from('exercises')
      .insert({
        level_id: input.levelId,
        word_id: input.wordId ?? null,
        type: input.type,
        sort_order: input.sortOrder,
        data: input.data,
      })
      .select(EXERCISE_COLUMNS)
      .single();
    return unwrap<Exercise>(res as never);
  },

  async updateExercise(
    id: number,
    input: {
      wordId?: number | null;
      type?: string;
      sortOrder?: number;
      data?: Record<string, unknown>;
    }
  ): Promise<Exercise> {
    const patch: Record<string, unknown> = {};
    if (input.type !== undefined) patch.type = input.type;
    if (input.sortOrder !== undefined) patch.sort_order = input.sortOrder;
    if (input.data !== undefined) patch.data = input.data;
    if (input.wordId !== undefined) patch.word_id = input.wordId;

    const res = await supabase.from('exercises').update(patch).eq('id', id).select(EXERCISE_COLUMNS).single();
    return unwrap<Exercise>(res as never);
  },

  async deleteExercise(id: number): Promise<void> {
    const { error } = await supabase.from('exercises').delete().eq('id', id);
    if (error) throw new ApiError(error.message);
  },
};
