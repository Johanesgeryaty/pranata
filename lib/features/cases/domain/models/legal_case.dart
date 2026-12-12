enum CaseTone { blue, red, yellow }

class LegalCase {
  const LegalCase({
    required this.id,
    required this.category,
    required this.categoryLabel,
    required this.iconKey,
    required this.tone,
    required this.legalChip,
    required this.title,
    required this.summary,
    required this.verifiedAt,
    required this.sourceUrl,
    required this.reviewer,
    required this.status,
  });

  final String id;
  final String category;
  final String categoryLabel;
  final String iconKey;
  final CaseTone tone;
  final String legalChip;
  final String title;
  final String summary;
  final String? verifiedAt;
  final String? sourceUrl;
  final String? reviewer;
  final String status;

  factory LegalCase.fromJson(Map<String, Object?> json) {
    final String toneValue = json['tone']! as String;
    final CaseTone tone = CaseTone.values.firstWhere(
      (CaseTone value) => value.name == toneValue,
    );

    return LegalCase(
      id: json['id']! as String,
      category: json['category']! as String,
      categoryLabel: json['categoryLabel']! as String,
      iconKey: json['iconKey']! as String,
      tone: tone,
      legalChip: json['legalChip']! as String,
      title: json['title']! as String,
      summary: json['summary']! as String,
      verifiedAt: json['verified_at'] as String?,
      sourceUrl: json['source_url'] as String?,
      reviewer: json['reviewer'] as String?,
      status: json['status']! as String,
    );
  }
}
