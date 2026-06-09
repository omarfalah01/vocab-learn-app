import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/user.dart';
import '../services/api_client.dart';

part 'auth_provider.g.dart';

@riverpod
class AuthState extends _$AuthState {
  @override
  Future<User?> build() async {
    final api = ref.read(apiClientProvider);
    final token = await api.getToken();
    if (token == null) return null;
    try {
      return await api.getMe();
    } catch (_) {
      await api.logout();
      return null;
    }
  }

  Future<void> login({required String email, required String password}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final auth = await ref.read(apiClientProvider).login(email: email, password: password);
      return auth.user;
    });
  }

  Future<void> register({required String name, required String email, required String password}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final auth = await ref.read(apiClientProvider).register(name: name, email: email, password: password);
      return auth.user;
    });
  }

  Future<void> logout() async {
    await ref.read(apiClientProvider).logout();
    state = const AsyncValue.data(null);
  }

  Future<void> refreshUser() async {
    final token = await ref.read(apiClientProvider).getToken();
    if (token == null) {
      state = const AsyncValue.data(null);
      return;
    }
    state = await AsyncValue.guard(() => ref.read(apiClientProvider).getMe());
  }
}
