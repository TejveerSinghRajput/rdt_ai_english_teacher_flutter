import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../storage/token_storage.dart';
import 'payload_crypto.dart';

class ApiClient {
  ApiClient(this.storage, {this.onUnauthorized}) {
    dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 60),
    ));
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await storage.read();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        if (options.data != null && options.data is! FormData) {
          options.data = await PayloadCrypto.encrypt(options.data as Object);
          options.contentType = Headers.jsonContentType;
        }
        handler.next(options);
      },
      onResponse: (response, handler) async {
        response.data = await PayloadCrypto.decrypt(response.data);
        handler.next(response);
      },
      onError: (error, handler) async {
        final data = error.response?.data;
        if (data != null) {
          try {
            error.response?.data = await PayloadCrypto.decrypt(data);
          } catch (_) {}
        }
        if (error.response?.statusCode == 401) {
          await storage.clear();
          onUnauthorized?.call();
        }
        handler.next(error);
      },
    ));
  }

  final TokenStorage storage;
  final VoidCallback? onUnauthorized;
  late final Dio dio;

  String message(DioException error) {
    final data = error.response?.data;
    if (data is Map && data['message'] is String) return data['message'] as String;
    return 'The coach could not complete that request';
  }
}
