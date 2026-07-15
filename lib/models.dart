class DiaryEntry {
  const DiaryEntry({
    required this.id,
    required this.createdAt,
    required this.text,
    required this.correctedText,
    required this.reason,
    required this.nativeExpression,
    required this.reply,
    required this.followUpQuestion,
    required this.mood,
    required this.topic,
  });

  final String id;
  final DateTime createdAt;
  final String text;
  final String correctedText;
  final String reason;
  final String nativeExpression;
  final String reply;
  final String followUpQuestion;
  final String mood;
  final String topic;

  Map<String, Object?> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'text': text,
    'correctedText': correctedText,
    'reason': reason,
    'nativeExpression': nativeExpression,
    'reply': reply,
    'followUpQuestion': followUpQuestion,
    'mood': mood,
    'topic': topic,
  };

  factory DiaryEntry.fromJson(Map<String, dynamic> json) => DiaryEntry(
    id: json['id'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    text: json['text'] as String? ?? '',
    correctedText: json['correctedText'] as String? ?? '',
    reason: json['reason'] as String? ?? '',
    nativeExpression: json['nativeExpression'] as String? ?? '',
    reply: json['reply'] as String? ?? '',
    followUpQuestion: json['followUpQuestion'] as String? ?? '',
    mood: json['mood'] as String? ?? '🙂',
    topic: json['topic'] as String? ?? '日常',
  );
}

enum CorrectionStyle {
  light('最低限'),
  standard('標準'),
  thorough('しっかり');

  const CorrectionStyle(this.label);
  final String label;
}

class AiFeedback {
  const AiFeedback({
    required this.correctedText,
    required this.reason,
    required this.nativeExpression,
    required this.reply,
    required this.followUpQuestion,
  });

  final String correctedText;
  final String reason;
  final String nativeExpression;
  final String reply;
  final String followUpQuestion;
}
