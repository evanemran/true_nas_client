import '../../domain/entities/app_entity.dart';
import '../../domain/repositories/apps_repository.dart';
import '../datasources/apps_remote_data_source.dart';

class AppsRepositoryImpl implements AppsRepository {
  AppsRepositoryImpl(this._remote);
  final AppsRemoteDataSource _remote;

  String? _extractIconUrl(Map<String, dynamic> app) {
    final direct = [app['icon'], app['icon_url'], app['iconUrl'], app['logo']].firstWhere(
      (v) => v is String && v.toString().trim().isNotEmpty,
      orElse: () => null,
    );
    if (direct is String) return direct;

    final metadata = app['metadata'];
    if (metadata is Map<String, dynamic>) {
      final nested = [
        metadata['icon'],
        metadata['icon_url'],
        metadata['iconUrl'],
        metadata['logo'],
      ].firstWhere(
        (v) => v is String && v.toString().trim().isNotEmpty,
        orElse: () => null,
      );
      if (nested is String) return nested;
    }
    return null;
  }

  @override
  Future<List<AppEntity>> list() async {
    final data = await _remote.list();
    return data
        .map(
          (e) => AppEntity(
            name: e['name']?.toString() ?? '-',
            state: e['state']?.toString() ?? '-',
            version: e['version']?.toString() ?? '-',
            iconUrl: _extractIconUrl(e),
          ),
        )
        .toList();
  }

  @override
  Future<void> toggle(String name, bool run) => _remote.toggle(name, run);
}
