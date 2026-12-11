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
    this.lessonId,
    this.lessonTitle,
    this.chapterTitle,
    this.lessonMode,
  });

  final int sessionId;
  final String scenario;
  final String proficiencyLevel;
  final String voiceId;
  final String? status;
  final String? openingText;
  final String? openingAudioBase64;
  final int? overallFluencyScore;
  final int? lessonId;
  final String? lessonTitle;
  final String? chapterTitle;
  final String? lessonMode;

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
      lessonId: json['lessonId'] as int?,
      lessonTitle: json['lessonTitle'] as String?,
      chapterTitle: json['chapterTitle'] as String?,
      lessonMode: json['lessonMode'] as String?,
    );
  }
}
