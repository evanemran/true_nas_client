import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';

abstract class AppsRemoteDataSource {
  Future<List<Map<String, dynamic>>> list();
  Future<void> toggle(String name, bool run);
}

class AppsRemoteDataSourceImpl implements AppsRemoteDataSource {
  AppsRemoteDataSourceImpl(this._client);
  final ApiClient _client;

  @override
  Future<List<Map<String, dynamic>>> list() async {
    final data = await _client.get(ApiEndpoints.apps);
    if (data is! List) return [];
    return data.cast<Map<String, dynamic>>();
  }

  @override
  Future<void> toggle(String name, bool run) async {
    await _client.post(run ? ApiEndpoints.appStart : ApiEndpoints.appStop, data: {'app_name': name});
  }
}
