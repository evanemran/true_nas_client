import '../entities/dashboard_entity.dart';

abstract class DashboardRepository {
  Future<DashboardEntity> fetch();
  Future<void> reboot();
  Future<void> shutdown();
}
