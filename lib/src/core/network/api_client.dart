import 'package:dio/dio.dart';

import '../storage/secure_storage_service.dart';

class ApiClient {
  ApiClient(this._storage) {
    _dio = Dio();
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final baseUrl = await _storage.readBaseUrl();
          final apiKey = await _storage.readApiKey();
          options.baseUrl = baseUrl;
          options.headers['Authorization'] = 'Bearer $apiKey';
          handler.next(options);
        },
      ),
    );
  }

  final SecureStorageService _storage;
  late final Dio _dio;

  Future<dynamic> get(String path) async => (await _dio.get(path)).data;
  Future<dynamic> post(String path, {dynamic data}) async => (await _dio.post(path, data: data)).data;
  Future<void> download(String path, String savePath, {Map<String, dynamic>? query}) async {
    await _dio.download(path, savePath, queryParameters: query);
  }
}
