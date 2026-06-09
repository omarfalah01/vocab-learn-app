import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/level.dart';
import '../models/section.dart';
import '../models/word.dart';
import '../models/exercise.dart';
import '../models/user.dart';
import '../models/progress.dart';

const _tokenKey = 'jwt_token';

class ApiClient {
  late final Dio _dio;
  final _storage = const FlutterSecureStorage();

  ApiClient({String baseUrl = 'http://192.168.1.139:3000'}) {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: _tokenKey);
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        handler.next(error);
      },
    ));
  }

  // ── Auth ────────────────────────────────────────────────────────────────────

  Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>('/auth/register', data: {
      'name': name,
      'email': email,
      'password': password,
    });
    final auth = AuthResponse.fromJson(res.data!);
    await _storage.write(key: _tokenKey, value: auth.token);
    return auth;
  }

  Future<AuthResponse> login({required String email, required String password}) async {
    final res = await _dio.post<Map<String, dynamic>>('/auth/login', data: {
      'email': email,
      'password': password,
    });
    final auth = AuthResponse.fromJson(res.data!);
    await _storage.write(key: _tokenKey, value: auth.token);
    return auth;
  }

  Future<User> getMe() async {
    final res = await _dio.get<Map<String, dynamic>>('/auth/me');
    return User.fromJson(res.data!);
  }

  Future<void> logout() => _storage.delete(key: _tokenKey);

  Future<String?> getToken() => _storage.read(key: _tokenKey);

  // ── Sections & levels ─────────────────────────────────────────────────────

  Future<List<Section>> getSections() async {
    final res = await _dio.get<List<dynamic>>('/sections');
    return res.data!.map((e) => Section.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Level>> getLevels() async {
    final res = await _dio.get<List<dynamic>>('/levels');
    return res.data!.map((e) => Level.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Word>> getLevelWords(int levelId) async {
    final res = await _dio.get<List<dynamic>>('/levels/$levelId/words');
    return res.data!.map((e) => Word.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Exercise>> getLevelExercises(int levelId) async {
    final res = await _dio.get<List<dynamic>>('/levels/$levelId/exercises');
    return res.data!.map((e) => Exercise.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<User> completeLevel({
    required int levelId,
    int xpEarned = 0,
    int stars = 0,
    int score = 0,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>('/levels/$levelId/complete', data: {
      'xpEarned': xpEarned,
      'stars': stars,
      'score': score,
    });
    return User.fromJson(res.data!['user'] as Map<String, dynamic>);
  }

  // ── Review ──────────────────────────────────────────────────────────────────

  Future<List<ReviewItem>> getDueReviews({int limit = 100, String? puzzle}) async {
    final res = await _dio.get<List<dynamic>>('/review/due', queryParameters: {
      'limit': limit,
      if (puzzle != null) 'puzzle': puzzle,
    });
    return res.data!.map((e) => ReviewItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  // ── Progress ────────────────────────────────────────────────────────────────

  Future<ProgressResponse> recordProgress({required int wordId, required int rating}) async {
    final res = await _dio.post<Map<String, dynamic>>('/progress', data: {
      'wordId': wordId,
      'rating': rating,
    });
    return ProgressResponse.fromJson(res.data!);
  }

  // ── Admin (temporary content entry) ───────────────────────────────────────

  Future<Map<String, dynamic>> adminCreateSection({
    required String slug,
    required String title,
    required int sortOrder,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>('/admin/sections', data: {
      'slug': slug,
      'title': title,
      'sortOrder': sortOrder,
    });
    return res.data!;
  }

  Future<Map<String, dynamic>> adminCreateLevel({
    required int sectionId,
    required String code,
    required String name,
    required int sortOrder,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>('/admin/levels', data: {
      'sectionId': sectionId,
      'code': code,
      'name': name,
      'sortOrder': sortOrder,
    });
    return res.data!;
  }

  Future<Map<String, dynamic>> adminCreateWord({
    required int levelId,
    required String englishText,
    required String kurdishText,
    String? phonetic,
    String? partOfSpeech,
    String? englishExample,
    String? kurdishExample,
    String mediaType = 'none',
    String? videoUrl,
    String? audioUrl,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>('/admin/words', data: {
      'levelId': levelId,
      'englishText': englishText,
      'kurdishText': kurdishText,
      if (phonetic != null && phonetic.isNotEmpty) 'phonetic': phonetic,
      if (partOfSpeech != null && partOfSpeech.isNotEmpty) 'partOfSpeech': partOfSpeech,
      if (englishExample != null && englishExample.isNotEmpty) 'englishExample': englishExample,
      if (kurdishExample != null && kurdishExample.isNotEmpty) 'kurdishExample': kurdishExample,
      'mediaType': mediaType,
      if (videoUrl != null && videoUrl.isNotEmpty) 'videoUrl': videoUrl,
      if (audioUrl != null && audioUrl.isNotEmpty) 'audioUrl': audioUrl,
    });
    return res.data!;
  }

  Future<Map<String, dynamic>> adminCreateExercise({
    required int levelId,
    required String type,
    required int sortOrder,
    required Map<String, dynamic> data,
    int? wordId,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>('/admin/exercises', data: {
      'levelId': levelId,
      'type': type,
      'sortOrder': sortOrder,
      'data': data,
      if (wordId != null) 'wordId': wordId,
    });
    return res.data!;
  }

  Future<Map<String, dynamic>> adminUpdateExercise({
    required int id,
    String? type,
    int? sortOrder,
    Map<String, dynamic>? data,
    int? wordId,
    bool clearWordId = false,
  }) async {
    final res = await _dio.put<Map<String, dynamic>>('/admin/exercises/$id', data: {
      if (type != null) 'type': type,
      if (sortOrder != null) 'sortOrder': sortOrder,
      if (data != null) 'data': data,
      if (clearWordId) 'wordId': null,
      if (wordId != null) 'wordId': wordId,
    });
    return res.data!;
  }

  Future<void> adminDeleteExercise(int id) async {
    await _dio.delete<void>('/admin/exercises/$id');
  }
}

final apiClientProvider = Provider<ApiClient>((ref) => throw UnimplementedError());
