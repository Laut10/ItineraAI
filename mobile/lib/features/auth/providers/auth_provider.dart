import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/storage/secure_storage.dart';
import '../models/auth_user.dart';

final authStateProvider =
    AsyncNotifierProvider<AuthNotifier, AuthUser?>(() => AuthNotifier());

class AuthNotifier extends AsyncNotifier<AuthUser?> {
  @override
  Future<AuthUser?> build() async {
    final token = await SecureStorage.instance.getAccessToken();
    if (token == null) return null;
    try {
      return await _fetchCurrentUser();
    } catch (_) {
      await SecureStorage.instance.clear();
      return null;
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final response = await DioClient.instance.post<Map<String, dynamic>>(
        ApiConstants.register,
        data: {'name': name, 'email': email, 'password': password},
      );
      final user = AuthUser.fromJson(response['user'] as Map<String, dynamic>);
      final tokens = AuthTokens.fromJson(response['tokens'] as Map<String, dynamic>);
      await SecureStorage.instance.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      await SecureStorage.instance.saveUserId(user.id);
      return user;
    });
  }

  Future<void> login({required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final response = await DioClient.instance.post<Map<String, dynamic>>(
        ApiConstants.login,
        data: {'email': email, 'password': password},
      );
      final user = AuthUser.fromJson(response['user'] as Map<String, dynamic>);
      final tokens = AuthTokens.fromJson(response['tokens'] as Map<String, dynamic>);
      await SecureStorage.instance.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      await SecureStorage.instance.saveUserId(user.id);
      return user;
    });
  }

  Future<void> logout() async {
    final refreshToken = await SecureStorage.instance.getRefreshToken();
    if (refreshToken != null) {
      try {
        await DioClient.instance.post<void>(ApiConstants.logout);
      } catch (_) {}
    }
    await SecureStorage.instance.clear();
    state = const AsyncData(null);
  }

  Future<AuthUser?> _fetchCurrentUser() async {
    final data = await DioClient.instance.get<Map<String, dynamic>>(ApiConstants.me);
    return AuthUser.fromJson(data);
  }
}
