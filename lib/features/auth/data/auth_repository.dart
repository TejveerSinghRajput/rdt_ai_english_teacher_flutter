import 'package:dio/dio.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';

class AuthRepository {
  AuthRepository(this.api);

  final ApiClient api;

  Future<String> login(String email, String password) async {
    final response = await api.dio.post('${AppConfig.authBase}/login', data: {
      'loginId': email,
      'password': password,
      'userType': 'ENGLISH_COACH',
    });
    final token = response.data['data']?['token'] as String?;
    final role = response.data['data']?['user']?['userRole'] as String? ?? 'USER';
    if (token == null || token.isEmpty) {
      throw DioException(requestOptions: response.requestOptions, message: 'Sign-in did not return a token');
    }
    await api.storage.write(token);
    await api.storage.writeRole(role);
    return role;
  }

  Future<void> sendRegistrationOtp(String email, String fullName, String password) async {
    await api.dio.post('${AppConfig.authBase}/register/send-otp', data: {
      'email': email,
      'fullName': fullName,
      'password': password,
      'product': 'ENGLISH_COACH',
    });
  }

  Future<void> sendPasswordReset(String email) async {
    await api.dio.post('${AppConfig.authBase}/forgot-password/send-otp', data: {
      'email': email,
      'product': 'ENGLISH_COACH',
    });
  }

  Future<void> confirmPasswordReset(String email, String otp, String newPassword) async {
    await api.dio.post('${AppConfig.authBase}/forgot-password/confirm', data: {
      'email': email,
      'otp': otp,
      'newPassword': newPassword,
      'product': 'ENGLISH_COACH',
    });
  }

  Future<void> verifyRegistrationOtp(String email, String otp) async {
    await api.dio.post('${AppConfig.authBase}/register/verify-otp', data: {
      'email': email,
      'otp': otp,
      'product': 'ENGLISH_COACH',
    });
  }

  Future<void> logout() => api.storage.clear();
}
