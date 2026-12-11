import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../models/coach_session_model.dart';
import '../models/coach_turn_model.dart';

class EnglishCoachRepository {
  EnglishCoachRepository(this.api);

  final ApiClient api;

  Future<List<Map<String, dynamic>>> chapters() async {
    final response = await api.dio.get('${AppConfig.coachBase}/chapters');
    final rows = response.data as List<dynamic>;
    return rows.map((row) => Map<String, dynamic>.from(row as Map)).toList();
  }

  Future<CoachSessionModel> startLesson(int lessonId) async {
    final response = await api.dio.post('${AppConfig.coachBase}/sessions', data: {
      'lessonId': lessonId,
      'voiceId': 'af_bella',
    });
    return CoachSessionModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<Map<String, dynamic>> adminStats() async {
    final response = await api.dio.get('${AppConfig.coachBase}/admin/stats');
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<List<Map<String, dynamic>>> adminSessions() async {
    final response = await api.dio.get('${AppConfig.coachBase}/admin/sessions');
    final rows = response.data as List<dynamic>;
    return rows.map((row) => Map<String, dynamic>.from(row as Map)).toList();
  }

  Future<CoachTurnModel> turn(int sessionId, File audio) async {
    final form = FormData.fromMap({
      'audio': await MultipartFile.fromFile(audio.path, filename: 'answer.m4a'),
    });
    final response = await api.dio.post('${AppConfig.coachBase}/sessions/$sessionId/turn', data: form);
    return CoachTurnModel.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<Map<String, dynamic>> complete(int sessionId) async {
    final response = await api.dio.post('${AppConfig.coachBase}/sessions/$sessionId/complete');
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<List<CoachSessionModel>> list() async {
    final response = await api.dio.get('${AppConfig.coachBase}/sessions');
    final rows = response.data as List<dynamic>;
    return rows.map((row) => CoachSessionModel.fromJson(Map<String, dynamic>.from(row as Map))).toList();
  }

  Future<List<CoachTurnModel>> turns(int sessionId) async {
    final response = await api.dio.get('${AppConfig.coachBase}/sessions/$sessionId');
    final body = Map<String, dynamic>.from(response.data as Map);
    final rows = body['turns'] as List<dynamic>? ?? [];
    return rows.map((row) => CoachTurnModel.fromJson(Map<String, dynamic>.from(row as Map))).toList();
  }
}
