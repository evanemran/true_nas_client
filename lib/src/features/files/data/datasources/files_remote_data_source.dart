import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';

abstract class FilesRemoteDataSource {
  Future<List<Map<String, dynamic>>> list(String path);
  Future<void> upload(String targetPath, String localPath);
  Future<void> download(String remotePath, String savePath);
}

class FilesRemoteDataSourceImpl implements FilesRemoteDataSource {
  FilesRemoteDataSourceImpl(this._client);
  final ApiClient _client;

  @override
  Future<List<Map<String, dynamic>>> list(String path) async {
    final data = await _client.post(ApiEndpoints.listDir, data: {'path': path});
    if (data is! List) return [];
    return data.cast<Map<String, dynamic>>();
  }

  @override
  Future<void> upload(String targetPath, String localPath) async {
    await _client.post(
      ApiEndpoints.upload,
      data: FormData.fromMap({
        'path': targetPath,
        'file': await MultipartFile.fromFile(localPath),
      }),
    );
  }

  @override
  Future<void> download(String remotePath, String savePath) async {
    await _client.download(
      ApiEndpoints.download,
      savePath,
      query: {'path': remotePath},
    );
  }
}
