import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/models/legal_case.dart';
import '../../domain/repositories/case_repository.dart';

class MockCaseRepository implements CaseRepository {
  const MockCaseRepository();

  @override
  Future<List<LegalCase>> getCases() async {
    final String source = await rootBundle.loadString(
      'assets/content/cases.json',
    );
    final List<Object?> records = jsonDecode(source) as List<Object?>;

    return records
        .map(
          (Object? record) =>
              LegalCase.fromJson(Map<String, Object?>.from(record! as Map)),
        )
        .toList(growable: false);
  }
}
