import 'dart:convert';

typedef JsonMap = Map<String, dynamic>;

final class ChatAnswer {
  const ChatAnswer({
    required this.outOfScope,
    required this.category,
    required this.sessionTitle,
    required this.empathy,
    required this.clarifyingQuestions,
    required this.steps,
    required this.followUps,
    required this.sources,
    required this.confidence,
    required this.disclaimer,
    this.letterOffer,
    this.referral,
  });

  final bool outOfScope;
  final String category;
  final String sessionTitle;
  final String empathy;
  final List<String> clarifyingQuestions;
  final List<ChatStep> steps;
  final ChatLetterOffer? letterOffer;
  final List<String> followUps;
  final List<ChatSource> sources;
  final String confidence;
  final String? referral;
  final String disclaimer;

  factory ChatAnswer.fromJson(JsonMap json) => ChatAnswer(
    outOfScope: json['outOfScope'] == true,
    category: _string(json['category']),
    sessionTitle: _string(json['sessionTitle']),
    empathy: _string(json['empathy']),
    clarifyingQuestions: _strings(json['clarifyingQuestions']),
    steps: _maps(json['steps']).map(ChatStep.fromJson).toList(),
    letterOffer: json['letterOffer'] is Map<String, dynamic>
        ? ChatLetterOffer.fromJson(json['letterOffer'] as JsonMap)
        : null,
    followUps: _strings(json['followUps']),
    sources: _maps(json['sources']).map(ChatSource.fromJson).toList(),
    confidence: _string(json['confidence'], fallback: 'low'),
    referral: json['referral'] is String ? json['referral'] as String : null,
    disclaimer: _string(json['disclaimer']),
  );

  JsonMap toJson() => <String, dynamic>{
    'outOfScope': outOfScope,
    'category': category,
    'sessionTitle': sessionTitle,
    'empathy': empathy,
    'clarifyingQuestions': clarifyingQuestions,
    'steps': steps.map((step) => step.toJson()).toList(),
    'letterOffer': letterOffer?.toJson(),
    'followUps': followUps,
    'sources': sources.map((source) => source.toJson()).toList(),
    'confidence': confidence,
    'referral': referral,
    'disclaimer': disclaimer,
  };
}

final class ChatStep {
  const ChatStep({required this.title, required this.body, this.legalBasis});
  final String title;
  final String body;
  final String? legalBasis;

  factory ChatStep.fromJson(JsonMap json) => ChatStep(
    title: _string(json['title']),
    body: _string(json['body']),
    legalBasis: json['legalBasis'] is String
        ? json['legalBasis'] as String
        : null,
  );

  JsonMap toJson() => <String, dynamic>{
    'title': title,
    'body': body,
    'legalBasis': legalBasis,
  };
}

final class ChatLetterOffer {
  const ChatLetterOffer({
    required this.type,
    required this.label,
    required this.prefill,
  });
  final String type;
  final String label;
  final JsonMap prefill;

  factory ChatLetterOffer.fromJson(JsonMap json) => ChatLetterOffer(
    type: _string(json['type']),
    label: _string(json['label']),
    prefill: json['prefill'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(json['prefill'] as Map<String, dynamic>)
        : <String, dynamic>{},
  );

  JsonMap toJson() => <String, dynamic>{
    'type': type,
    'label': label,
    'prefill': prefill,
  };
}

final class ChatSource {
  const ChatSource({required this.name, required this.note});
  final String name;
  final String note;

  factory ChatSource.fromJson(JsonMap json) =>
      ChatSource(name: _string(json['name']), note: _string(json['note']));

  JsonMap toJson() => <String, dynamic>{'name': name, 'note': note};
}

final class ChatEntry {
  const ChatEntry({
    required this.id,
    required this.sessionId,
    required this.role,
    required this.content,
    required this.createdAt,
    this.answer,
    this.feedback,
  });

  final String id;
  final String sessionId;
  final String role;
  final String content;
  final DateTime createdAt;
  final ChatAnswer? answer;
  final int? feedback;

  bool get isUser => role == 'user';

  ChatEntry copyWith({int? feedback, bool clearFeedback = false}) => ChatEntry(
    id: id,
    sessionId: sessionId,
    role: role,
    content: content,
    createdAt: createdAt,
    answer: answer,
    feedback: clearFeedback ? null : (feedback ?? this.feedback),
  );

  factory ChatEntry.fromRecord({
    required String id,
    required String sessionId,
    required String role,
    required String content,
    required DateTime createdAt,
    String? answerJson,
    int? feedback,
  }) {
    ChatAnswer? answer;
    if (answerJson != null) {
      try {
        final decoded = jsonDecode(answerJson);
        if (decoded is Map<String, dynamic>) {
          answer = ChatAnswer.fromJson(decoded);
        }
      } on FormatException {
        answer = null;
      }
    }
    return ChatEntry(
      id: id,
      sessionId: sessionId,
      role: role,
      content: content,
      createdAt: createdAt,
      answer: answer,
      feedback: feedback,
    );
  }
}

String _string(Object? value, {String fallback = ''}) =>
    value is String ? value : fallback;

List<String> _strings(Object? value) => value is List
    ? value.whereType<String>().toList(growable: false)
    : const <String>[];

List<JsonMap> _maps(Object? value) => value is List
    ? value.whereType<Map<String, dynamic>>().toList(growable: false)
    : const <JsonMap>[];
