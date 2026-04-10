import '../repositories/dashboard_repository.dart';

class ShutdownSystemUseCase {
  ShutdownSystemUseCase(this._repository);
  final DashboardRepository _repository;

  Future<void> call() => _repository.shutdown();
}
