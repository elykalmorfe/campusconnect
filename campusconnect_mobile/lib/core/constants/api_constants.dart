
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiConstants {
  ApiConstants._();

  /// Local default. Web deploys override this from `/config.json`.
  /// A release build can also pass `--dart-define=API_BASE_URL=https://.../api/v1`.
  static String baseUrl = const String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000/api/v1',
  );

  static Future<void> load() async {
    const fromEnv = String.fromEnvironment('API_BASE_URL');
    if (fromEnv.isNotEmpty) {
      baseUrl = fromEnv;
      return;
    }

    if (!kIsWeb) return;

    try {
      final response = await Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
        ),
      ).getUri(Uri.base.resolve('config.json'));

      final raw = response.data;
      final data = raw is String ? jsonDecode(raw) : raw;
      final url = data is Map ? data['apiBaseUrl'] : null;
      if (url is String && url.trim().isNotEmpty) {
        baseUrl = url.trim().replaceAll(RegExp(r'/+$'), '');
      }
    } catch (_) {
      // Keep the local default when config.json is missing.
    }
  }

  // Student endpoints
  static const String students = '/students';
  static String student(int id) => '/students/$id';

  // Auth endpoints (from Module 14)
  static const String login = '/login';
  static const String logout = '/logout';
  static const String me = '/user';

  // Pagination
  static const int defaultPerPage = 10;
}
