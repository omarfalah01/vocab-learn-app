import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User, AuthResponse;
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../models/level.dart';
import '../models/section.dart';
import '../models/word.dart';
import '../models/exercise.dart';
import '../models/user.dart';
import '../models/progress.dart';

/// Tables store snake_case columns; the models expect camelCase keys, so every
/// select aliases the columns back to what `fromJson` reads.
const _wordColumns =
    'id, levelId:level_id, englishText:english_text, kurdishText:kurdish_text, '
    'phonetic, partOfSpeech:part_of_speech, englishExample:english_example, '
    'kurdishExample:kurdish_example, mediaType:media_type, videoUrl:video_url, '
    'audioUrl:audio_url';

const _exerciseColumns = 'id, levelId:level_id, wordId:word_id, type, sortOrder:sort_order, data';

/// Talks to Supabase: Auth for sign-in, PostgREST for content reads, and RPCs
/// for anything that needs server-side rules (SM-2 scheduling, level unlocking).
class ApiClient {
  ApiClient({SupabaseClient? client}) : _db = client ?? Supabase.instance.client;

  final SupabaseClient _db;

  // ── Auth ────────────────────────────────────────────────────────────────────

  Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await _db.auth.signUp(
      email: email,
      password: password,
      data: {'name': name},
    );
    return _authResponse(res.session);
  }

  Future<AuthResponse> login({required String email, required String password}) async {
    final res = await _db.auth.signInWithPassword(email: email, password: password);
    return _authResponse(res.session);
  }

  /// A signup with email confirmation on returns no session — the account
  /// exists but cannot be used until the link is clicked.
  Future<AuthResponse> _authResponse(supabase.Session? session) async {
    if (session == null) {
      throw const AuthException('Check your email to confirm your account before signing in.');
    }
    return AuthResponse(token: session.accessToken, user: await getMe());
  }

  Future<User> getMe() async {
    final data = await _db.rpc<Map<String, dynamic>?>('get_me');
    if (data == null) throw const AuthException('No profile found for the signed-in user.');
    return User.fromJson(data);
  }

  Future<void> logout() => _db.auth.signOut();

  Future<String?> getToken() async => _db.auth.currentSession?.accessToken;

  // ── Sections & levels ─────────────────────────────────────────────────────

  Future<List<Section>> getSections() async {
    final data = await _db.rpc<List<dynamic>>('get_sections');
    return data.map((e) => Section.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Level>> getLevels() async {
    final data = await _db.rpc<List<dynamic>>('get_levels');
    return data.map((e) => Level.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Word>> getLevelWords(int levelId) async {
    // postgrest-dart's .order() defaults to ascending: false (descending) —
    // the opposite of SQL and of postgrest-js — so this must be explicit.
    final data = await _db
        .from('words')
        .select(_wordColumns)
        .eq('level_id', levelId)
        .order('id', ascending: true);
    return data.map(Word.fromJson).toList();
  }

  Future<List<Exercise>> getLevelExercises(int levelId) async {
    // See the ascending note in getLevelWords above — without it, exercises
    // play in reverse sort_order (observed as 15, 14, 13, ... in the app).
    final data = await _db
        .from('exercises')
        .select(_exerciseColumns)
        .eq('level_id', levelId)
        .order('sort_order', ascending: true)
        .order('id', ascending: true);
    return data.map(Exercise.fromJson).toList();
  }

  Future<User> completeLevel({
    required int levelId,
    int xpEarned = 0,
    int stars = 0,
    int score = 0,
  }) async {
    final data = await _db.rpc<Map<String, dynamic>>('complete_level', params: {
      'p_level_id': levelId,
      'p_xp': xpEarned,
      'p_stars': stars,
      'p_score': score,
    });
    return User.fromJson(data['user'] as Map<String, dynamic>);
  }

  // ── Review ──────────────────────────────────────────────────────────────────

  Future<List<ReviewItem>> getDueReviews({int limit = 100, String? puzzle}) async {
    final data = await _db.rpc<List<dynamic>>('get_due_reviews', params: {
      'p_limit': limit,
      'p_puzzle': puzzle,
    });
    return data.map((e) => ReviewItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  // ── Progress ────────────────────────────────────────────────────────────────

  Future<ProgressResponse> recordProgress({required int wordId, required int rating}) async {
    final data = await _db.rpc<Map<String, dynamic>>('record_progress', params: {
      'p_word_id': wordId,
      'p_rating': rating,
    });
    return ProgressResponse.fromJson(data);
  }
}

final apiClientProvider = Provider<ApiClient>((ref) => throw UnimplementedError());
