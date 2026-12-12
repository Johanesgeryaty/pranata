import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/mock_case_repository.dart';
import '../../domain/models/legal_case.dart';
import '../../domain/repositories/case_repository.dart';

final Provider<CaseRepository> caseRepositoryProvider =
    Provider<CaseRepository>((Ref ref) => const MockCaseRepository());

final FutureProvider<List<LegalCase>> caseListProvider =
    FutureProvider<List<LegalCase>>(
      (Ref ref) => ref.watch(caseRepositoryProvider).getCases(),
    );
