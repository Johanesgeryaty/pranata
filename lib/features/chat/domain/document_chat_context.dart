import 'dart:math' as math;

import 'chat_answer.dart';

JsonMap buildDocumentChatContext({
  required String title,
  required String category,
  required Map<String, int> counts,
  required List<JsonMap> findings,
}) {
  final safeFindings = findings
      .take(8)
      .map((finding) {
        final safe = <String, dynamic>{
          'title': _cleanText(finding['title'] as String? ?? '', 120),
          'explanation': _cleanText(
            finding['explanation'] as String? ?? '',
            300,
          ),
        };
        final regulationId = finding['regulationId'];
        if (regulationId is String && regulationId.trim().isNotEmpty) {
          safe['regulationId'] = _cleanText(regulationId, 80);
        }
        return safe;
      })
      .toList(growable: false);
  return <String, dynamic>{
    'title': _cleanText(title, 120),
    'category': _cleanText(category, 80),
    'counts': <String, int>{
      'danger': math.max(0, counts['danger'] ?? 0),
      'warning': math.max(0, counts['warning'] ?? 0),
      'safe': math.max(0, counts['safe'] ?? 0),
    },
    'findings': safeFindings,
  };
}

JsonMap aiDocumentContext(JsonMap documentContext) => <String, dynamic>{
  'title': documentContext['title'],
  'category': documentContext['category'],
  'findings': (documentContext['findings'] as List<dynamic>? ?? [])
      .whereType<Map<String, dynamic>>()
      .take(8)
      .map(
        (finding) => <String, dynamic>{
          'title': finding['title'],
          'explanation': finding['explanation'],
          if (finding['regulationId'] is String)
            'regulationId': finding['regulationId'],
        },
      )
      .toList(growable: false),
};

String _cleanText(String value, int maxLength) {
  var cleaned = value
      .replaceAll(RegExp(r'[\r\n\t]+'), ' ')
      .replaceAll(RegExp(r'\s{2,}'), ' ')
      .replaceAll(
        RegExp(
          r'\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b',
          caseSensitive: false,
        ),
        '[data pribadi dihapus]',
      )
      .replaceAll(RegExp(r'\b\d{16}\b'), '[data pribadi dihapus]')
      .replaceAll(
        RegExp(r'(?<!\w)(?:\+?62|0)\d(?:[\s-]?\d){7,13}(?!\w)'),
        '[data pribadi dihapus]',
      )
      .replaceAll(
        RegExp(
          r'\b(?:nama(?: lengkap)?|alamat|domisili|nomor hp|no\. ?hp|telepon)\s*[:=]\s*[^;]+',
          caseSensitive: false,
        ),
        '[data pribadi dihapus]',
      )
      .replaceAll(
        RegExp(
          r'\b(?:atas nama|nama pengguna|nama pemohon|bernama)\s+[A-Za-z][A-Za-z .\x27-]{1,60}',
          caseSensitive: false,
        ),
        '[data pribadi dihapus]',
      )
      .replaceAll(
        RegExp(
          r'\b(?:beralamat|alamatnya|domisili)\s+(?:di\s+)?[A-Za-z0-9][^;]+',
          caseSensitive: false,
        ),
        '[data pribadi dihapus]',
      )
      .trim();
  if (cleaned.length > maxLength) cleaned = cleaned.substring(0, maxLength);
  return cleaned.isEmpty ? 'Ringkasan tidak tersedia.' : cleaned;
}
