class CoachSessionModel {
  CoachSessionModel({
    required this.sessionId,
    required this.scenario,
    required this.proficiencyLevel,
    required this.voiceId,
    this.status,
    this.openingText,
    this.openingAudioBase64,
    this.overallFluencyScore,
  });

  final int sessionId;
  final String scenario;
  final String proficiencyLevel;
  final String voiceId;
  final String? status;
  final String? openingText;
  final String? openingAudioBase64;
  final int? overallFluencyScore;

  factory CoachSessionModel.fromJson(Map<String, dynamic> json) {
    return CoachSessionModel(
      sessionId: json['sessionId'] as int,
      scenario: json['scenario'] as String? ?? '',
      proficiencyLevel: json['proficiencyLevel'] as String? ?? '',
      voiceId: json['voiceId'] as String? ?? 'af_bella',
      status: json['status'] as String?,
      openingText: json['openingText'] as String?,
      openingAudioBase64: json['openingAudioBase64'] as String?,
      overallFluencyScore: json['overallFluencyScore'] as int?,
    );
  }
}
