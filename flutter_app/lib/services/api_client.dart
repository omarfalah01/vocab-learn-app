import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/level.dart';
import '../models/word.dart';
import '../models/user.dart';
import '../models/progress.dart';

const _tokenKey = 'jwt_token';

class ApiClient {
  late final Dio _dio;
  final _storage = const FlutterSecureStorage();

  ApiClient({String baseUrl = 'https://your-api.railway.app'}) {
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

  // ── Levels ──────────────────────────────────────────────────────────────────

  Future<List<Level>> getLevels() async {
    final res = await _dio.get<List<dynamic>>('/levels');
    return res.data!.map((e) => Level.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Word>> getLevelWords(int levelId) async {
    final res = await _dio.get<List<dynamic>>('/levels/$levelId/words');
    return res.data!.map((e) => Word.fromJson(e as Map<String, dynamic>)).toList();
  }

  // ── Review ──────────────────────────────────────────────────────────────────

  Future<List<ReviewItem>> getDueReviews({int limit = 20}) async {
    final res = await _dio.get<List<dynamic>>('/review/due', queryParameters: {'limit': limit});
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
}

final apiClientProvider = Provider<ApiClient>((ref) => throw UnimplementedError());
