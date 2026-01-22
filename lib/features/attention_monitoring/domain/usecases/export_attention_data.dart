import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/attention_repository.dart';

/// Use case for exporting attention data
class ExportAttentionData {
  final AttentionRepository repository;

  ExportAttentionData(this.repository);

  /// Export as JSON
  Future<Either<Failure, String>> asJson({
    required String userId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return repository.exportAttentionDataAsJson(
      userId: userId,
      startDate: startDate,
      endDate: endDate,
    );
  }

  /// Export as CSV
  Future<Either<Failure, String>> asCsv({
    required String userId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return repository.exportAttentionDataAsCsv(
      userId: userId,
      startDate: startDate,
      endDate: endDate,
    );
  }
}
