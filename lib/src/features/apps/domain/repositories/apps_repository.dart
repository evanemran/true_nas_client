import '../entities/app_entity.dart';

abstract class AppsRepository {
  Future<List<AppEntity>> list();
  Future<void> toggle(String name, bool run);
}
