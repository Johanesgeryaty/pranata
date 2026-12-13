typedef JsonMap = Map<String, dynamic>;

final class DocumentAnalysis {
  const DocumentAnalysis({
    required this.documentType,
    required this.category,
    required this.title,
    required this.indicatorSummary,
    required this.findings,
    required this.keyPoints,
    required this.recommendations,
    required this.unreadableParts,
    required this.confidence,
    required this.needsLawyer,
    required this.disclaimer,
  });

  final String documentType;
  final String category;
  final String title;
  final Map<String, int> indicatorSummary;
  final List<DocumentFinding> findings;
  final List<DocumentKeyPoint> keyPoints;
  final List<String> recommendations;
  final List<String> unreadableParts;
  final String confidence;
  final bool needsLawyer;
  final String disclaimer;

  bool get isNotLegalDocument => documentType == 'bukan_dokumen_hukum';
  bool get isUnreadable => unreadableParts.isNotEmpty;

  factory DocumentAnalysis.fromJson(JsonMap json) {
    final rawSummary = _map(json['indicatorSummary']);
    return DocumentAnalysis(
      documentType: _string(json['documentType'], 'lainnya'),
      category: _string(json['category'], 'Dokumen'),
      title: _string(json['title'], 'Hasil pemeriksaan surat'),
      indicatorSummary: <String, int>{
        'danger': _int(rawSummary['danger']),
        'warning': _int(rawSummary['warning']),
        'safe': _int(rawSummary['safe']),
      },
      findings: _objects(json['findings'])
          .map(DocumentFinding.fromJson)
          .toList(),
      keyPoints: _objects(json['keyPoints'])
          .map(DocumentKeyPoint.fromJson)
          .toList(),
      recommendations: _strings(json['recommendations']),
      unreadableParts: _strings(json['unreadableParts']),
      confidence: _string(json['confidence'], 'low'),
      needsLawyer: json['needsLawyer'] == true,
      disclaimer: _string(json['disclaimer']),
    );
  }

  JsonMap toJson() => <String, dynamic>{
    'documentType': documentType,
    'category': category,
    'title': title,
    'indicatorSummary': indicatorSummary,
    'findings': findings.map((finding) => finding.toJson()).toList(),
    'keyPoints': keyPoints.map((point) => point.toJson()).toList(),
    'recommendations': recommendations,
    'unreadableParts': unreadableParts,
    'confidence': confidence,
    'needsLawyer': needsLawyer,
    'disclaimer': disclaimer,
  };
}

final class DocumentFinding {
  const DocumentFinding({
    required this.level,
    required this.title,
    required this.clauseQuote,
    required this.explanation,
    this.legalBasis,
    this.recommendation,
    this.regulationId,
  });

  final String level;
  final String title;
  final String clauseQuote;
  final String explanation;
  final String? legalBasis;
  final String? recommendation;
  final String? regulationId;

  factory DocumentFinding.fromJson(JsonMap json) => DocumentFinding(
    level: _string(json['level'], 'warning'),
    title: _string(json['title'], 'Perlu diperiksa'),
    clauseQuote: _string(json['clauseQuote']),
    explanation: _string(json['explanation']),
    legalBasis: json['legalBasis'] is String
        ? json['legalBasis'] as String
        : null,
    recommendation: json['recommendation'] is String
        ? json['recommendation'] as String
        : null,
    regulationId: json['regulationId'] is String
        ? json['regulationId'] as String
        : null,
  );

  JsonMap toJson() => <String, dynamic>{
    'level': level,
    'title': title,
    'clauseQuote': clauseQuote,
    'explanation': explanation,
    if (legalBasis != null) 'legalBasis': legalBasis,
    if (recommendation != null) 'recommendation': recommendation,
    if (regulationId != null) 'regulationId': regulationId,
  };
}

final class DocumentKeyPoint {
  const DocumentKeyPoint({
    required this.title,
    required this.body,
    this.callout,
  });

  final String title;
  final String body;
  final String? callout;

  factory DocumentKeyPoint.fromJson(JsonMap json) => DocumentKeyPoint(
    title: _string(json['title'], 'Hal yang perlu diperiksa'),
    body: _string(json['body']),
    callout: json['callout'] is String ? json['callout'] as String : null,
  );

  JsonMap toJson() => <String, dynamic>{
    'title': title,
    'body': body,
    if (callout != null) 'callout': callout,
  };
}

String _string(Object? value, [String fallback = '']) =>
    value is String ? value : fallback;

int _int(Object? value) => value is int && value >= 0 ? value : 0;

JsonMap _map(Object? value) =>
    value is Map<String, dynamic> ? value : <String, dynamic>{};

List<JsonMap> _objects(Object? value) => value is List
    ? value.whereType<Map<String, dynamic>>().toList(growable: false)
    : <JsonMap>[];

List<String> _strings(Object? value) => value is List
    ? value.whereType<String>().toList(growable: false)
    : <String>[];
