import 'dart:convert';

Map<String, String> normalizeBipartitePrefill(Map<String, dynamic> prefill) {
  final result = <String, String>{};
  void set(String target, Iterable<String> aliases) {
    for (final alias in aliases) {
      final value = prefill[alias];
      if (value is String && value.trim().isNotEmpty) {
        result[target] = value.trim();
        return;
      }
    }
  }

  set('invitedPartyName', <String>[
    'invitedPartyName',
    'recipientName',
    'leaderName',
  ]);
  set('invitedPartyRole', <String>[
    'invitedPartyRole',
    'recipientRole',
    'leaderTitle',
  ]);
  set('meetingDate', <String>[
    'meetingDate',
    'meetingTime',
    'proposedDateTime',
  ]);
  set('meetingPlace', <String>['meetingPlace', 'place', 'location']);
  set('discussionPoints', <String>[
    'topic',
    'discussionPoints',
    'story',
    'rawStory',
  ]);
  set('desiredOutcome', <String>[
    'desiredOutcome',
    'purpose',
    'requestedOutcome',
  ]);
  final context = prefill.values.whereType<String>().join(' ').toLowerCase();
  if (!result.containsKey('invitedPartyName') &&
      RegExp(
        r'\b(phk|pesangon|pemutusan hubungan kerja|ketenagakerjaan|perusahaan|potong gaji|upah|gaji)\b',
      ).hasMatch(context)) {
    result['invitedPartyName'] = 'Pimpinan perusahaan';
  }
  return result;
}

Map<String, String> normalizeLetterPrefill(
  Map<String, dynamic> prefill,
  String type,
) {
  final result = normalizeBipartitePrefill(prefill);
  void set(String target, Iterable<String> aliases) {
    for (final alias in aliases) {
      final value = prefill[alias];
      if (value is String && value.trim().isNotEmpty) {
        result[target] = value.trim();
        return;
      }
    }
  }

  set('name', <String>['name', 'fullName', 'applicantName', 'employeeName']);
  set('phone', <String>['phone', 'phoneNumber', 'mobile']);
  set('story', <String>['rawStory', 'story', 'caseDescription']);
  set('city', <String>['city', 'locationCity']);
  switch (type) {
    case 'salary_phk_complaint':
      set('company', <String>['companyName', 'company', 'employer']);
      set('position', <String>['position', 'jobTitle']);
      set('duration', <String>['duration', 'employmentDuration']);
      set('incidentType', <String>['incidentType', 'issueType']);
      set('incidentDate', <String>['incidentDate', 'eventDate']);
      break;
    case 'loan_collection_rejection':
      set('collector', <String>['collector', 'appName', 'lenderName']);
      set('collectionDate', <String>['collectionDate', 'incidentDate']);
      set('threatType', <String>['threatType', 'collectionBehavior']);
      break;
    case 'family_power_of_attorney':
      set('grantor', <String>['grantor', 'grantorName']);
      set('grantee', <String>['grantee', 'granteeName', 'representativeName']);
      set('purpose', <String>['purpose', 'matter']);
      set('relationship', <String>['relationship', 'familyRelationship']);
      set('authorityLimits', <String>['authorityLimits', 'scopeAndLimits']);
      break;
    case 'bipartite_invitation':
      break;
  }
  return result;
}

String resolveBipartiteTemplate(String body, Map<String, String> fields) => body
    .replaceAll(
      '[NAMA PIHAK YANG DIUNDANG]',
      fields['invitedPartyName'] ?? 'Belum diisi',
    )
    .replaceAll('[JABATAN ATAU HUBUNGAN]', fields['invitedPartyRole'] ?? '')
    .replaceAll(
      '[CERITA / HAL YANG INGIN DIBAHAS]',
      fields['discussionPoints'] ?? 'Belum diisi',
    )
    .replaceAll(
      '[PERIKSA DAN LENGKAPI TUJUAN SURAT]',
      fields['desiredOutcome'] ?? 'Belum diisi',
    )
    .replaceAllMapped(
      RegExp(
        r'\[(?:KOTA|TANGGAL|NAMA PIMPINAN|NAMA PERUSAHAAN|TANGGAL DAN WAKTU|TEMPAT|TANDA TANGAN PEMOHON)\]',
      ),
      (_) => 'Belum diisi',
    );

Map<String, dynamic>? decodePrefill(String? encoded) {
  if (encoded == null || encoded.isEmpty || encoded.length > 12000) return null;
  try {
    final decoded = jsonDecode(encoded);
    return decoded is Map<String, dynamic> ? decoded : null;
  } on FormatException {
    return null;
  }
}
