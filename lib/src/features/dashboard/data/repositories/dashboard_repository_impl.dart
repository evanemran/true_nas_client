import '../../domain/entities/dashboard_entity.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_data_source.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._remote);
  final DashboardRemoteDataSource _remote;

  @override
  Future<DashboardEntity> fetch() async => (await _remote.fetch()).toEntity();

  @override
  Future<void> reboot() => _remote.reboot();

  @override
  Future<void> shutdown() => _remote.shutdown();
}
