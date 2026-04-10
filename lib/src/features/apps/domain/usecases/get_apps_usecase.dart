import '../entities/app_entity.dart';
import '../repositories/apps_repository.dart';

class GetAppsUseCase {
  GetAppsUseCase(this._repository);
  final AppsRepository _repository;

  Future<List<AppEntity>> call() => _repository.list();
}
