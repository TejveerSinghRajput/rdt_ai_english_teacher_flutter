class CoachTurnModel {
  CoachTurnModel({
    required this.turnId,
    required this.turnNumber,
    required this.userTranscript,
    required this.correctedText,
    required this.naturalPhrasing,
    required this.grammarExplanation,
    required this.fillerWordCount,
    required this.fluencyScore,
    required this.aiReplyText,
    this.audioBase64,
  });

  final int turnId;
  final int turnNumber;
  final String userTranscript;
  final String correctedText;
  final String naturalPhrasing;
  final String grammarExplanation;
  final int fillerWordCount;
  final int fluencyScore;
  final String aiReplyText;
  final String? audioBase64;

  factory CoachTurnModel.fromJson(Map<String, dynamic> json) {
    return CoachTurnModel(
      turnId: json['turnId'] as int? ?? 0,
      turnNumber: json['turnNumber'] as int? ?? 0,
      userTranscript: json['userTranscript'] as String? ?? '',
      correctedText: json['correctedText'] as String? ?? '',
      naturalPhrasing: json['naturalPhrasing'] as String? ?? '',
      grammarExplanation: json['grammarExplanation'] as String? ?? '',
      fillerWordCount: json['fillerWordCount'] as int? ?? 0,
      fluencyScore: json['fluencyScore'] as int? ?? 0,
      aiReplyText: json['aiReplyText'] as String? ?? '',
      audioBase64: json['audioBase64'] as String?,
    );
  }
}
