import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _baseUrl = 'base_url';
  static const _apiKey = 'api_key';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> save(String baseUrl, String apiKey) async {
    await _storage.write(key: _baseUrl, value: baseUrl);
    await _storage.write(key: _apiKey, value: apiKey);
  }

  Future<String> readBaseUrl() async => await _storage.read(key: _baseUrl) ?? '';
  Future<String> readApiKey() async => await _storage.read(key: _apiKey) ?? '';

  Future<bool> hasSession() async {
    final baseUrl = await readBaseUrl();
    final apiKey = await readApiKey();
    return baseUrl.isNotEmpty && apiKey.isNotEmpty;
  }
}
