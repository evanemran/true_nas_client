import '../repositories/apps_repository.dart';

class ToggleAppUseCase {
  ToggleAppUseCase(this._repository);
  final AppsRepository _repository;

  Future<void> call(String name, bool run) => _repository.toggle(name, run);
}
