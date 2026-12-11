import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

import '../../../../core/network/api_client.dart';
import '../../data/models/coach_session_model.dart';
import '../../data/models/coach_turn_model.dart';
import '../../data/repositories/english_coach_repository.dart';

class CoachProvider extends ChangeNotifier {
  CoachProvider(this.repository, this.api);

  final EnglishCoachRepository repository;
  final ApiClient api;
  final AudioRecorder recorder = AudioRecorder();
  final AudioPlayer player = AudioPlayer();

  String scenario = 'JOB_INTERVIEW';
  String level = 'INTERMEDIATE';
  String voiceId = 'af_bella';

  void chooseScenario(String value) {
    scenario = value;
    notifyListeners();
  }

  void chooseLevel(String value) {
    level = value;
    notifyListeners();
  }

  void chooseVoice(String value) {
    voiceId = value;
    notifyListeners();
  }
  CoachSessionModel? session;
  List<CoachTurnModel> turns = [];
  List<CoachSessionModel> history = [];
  bool recording = false;
  bool busy = false;
  double speed = 1;
  String? error;
  String? summary;

  Future<void> loadHistory() async {
    history = await repository.list();
    notifyListeners();
  }

  Future<void> start() async {
    busy = true;
    error = null;
    summary = null;
    turns = [];
    notifyListeners();
    try {
      session = await repository.start(scenario, level, voiceId);
      final audio = session?.openingAudioBase64;
      if (audio != null) await playBase64(audio);
    } catch (err) {
      error = _message(err);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> toggleMic() async {
    if (busy) return;
    if (player.playing) await player.stop();
    if (recording) {
      final path = await recorder.stop();
      recording = false;
      notifyListeners();
      if (path != null && session != null) await _upload(File(path));
      return;
    }
    final allowed = await Permission.microphone.request();
    if (!allowed.isGranted) {
      error = 'Microphone permission is required.';
      notifyListeners();
      return;
    }
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/answer-${DateTime.now().millisecondsSinceEpoch}.m4a';
    await recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc, sampleRate: 16000, numChannels: 1),
      path: path,
    );
    recording = true;
    error = null;
    notifyListeners();
  }

  Future<void> _upload(File audio) async {
    busy = true;
    notifyListeners();
    try {
      final turn = await repository.turn(session!.sessionId, audio);
      turns = [...turns, turn];
      if (turn.audioBase64 != null) await playBase64(turn.audioBase64!);
    } catch (err) {
      error = _message(err);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> finish() async {
    if (session == null) return;
    busy = true;
    notifyListeners();
    try {
      final result = await repository.complete(session!.sessionId);
      summary = 'Average fluency ${result['overallFluencyScore']} across ${result['turnCount']} turns.';
      session = null;
    } catch (err) {
      error = _message(err);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> openReview(int sessionId) async {
    turns = await repository.turns(sessionId);
    session = null;
    notifyListeners();
  }

  Future<void> playBase64(String base64Audio) async {
    final bytes = base64Decode(base64Audio);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/coach-${DateTime.now().millisecondsSinceEpoch}.mp3');
    await file.writeAsBytes(bytes, flush: true);
    await player.setFilePath(file.path);
    await player.setSpeed(speed);
    await player.play();
  }

  Future<void> toggleSpeed() async {
    speed = speed == 1 ? 0.85 : 1;
    await player.setSpeed(speed);
    notifyListeners();
  }

  String _message(Object err) {
    if (err is DioException) return api.message(err);
    return err.toString();
  }

  @override
  void dispose() {
    recorder.dispose();
    player.dispose();
    super.dispose();
  }
}
