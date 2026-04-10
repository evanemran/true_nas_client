import '../repositories/dashboard_repository.dart';

class RebootSystemUseCase {
  RebootSystemUseCase(this._repository);
  final DashboardRepository _repository;

  Future<void> call() => _repository.reboot();
}
