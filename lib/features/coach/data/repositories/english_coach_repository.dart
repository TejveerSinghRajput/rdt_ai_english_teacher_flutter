import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../models/coach_session_model.dart';
import '../models/coach_turn_model.dart';

class EnglishCoachRepository {
  EnglishCoachRepository(this.api);

  final ApiClient api;

  Future<CoachSessionModel> start(String scenario, String level, String voiceId) async {
    final response = await api.dio.post('${AppConfig.coachBase}/sessions', data: {
      'scenario': scenario,
      'proficiencyLevel': level,
      'voiceId': voiceId,
    });
    return CoachSessionModel.fromJson(Map<String, dynamic>.from(response.data as Map));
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
