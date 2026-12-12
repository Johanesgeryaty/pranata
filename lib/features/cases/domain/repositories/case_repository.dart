import '../models/legal_case.dart';

abstract interface class CaseRepository {
  Future<List<LegalCase>> getCases();
}
