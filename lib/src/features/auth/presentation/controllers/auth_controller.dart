import 'package:get/get.dart';

import '../../../../core/routes/app_pages.dart';
import '../../../../core/storage/secure_storage_service.dart';

class AuthController extends GetxController {
  AuthController(this._storage);

  final SecureStorageService _storage;
  final baseUrl = ''.obs;
  final apiKey = ''.obs;

  Future<void> bootstrap() async {
    if (await _storage.hasSession()) {
      Get.offAllNamed(AppPages.home);
    }
  }

  Future<void> connect() async {
    if (baseUrl.value.isEmpty || apiKey.value.isEmpty) {
      Get.snackbar('Required', 'Enter base URL and API key');
      return;
    }
    await _storage.save(baseUrl.value, apiKey.value);
    Get.offAllNamed(AppPages.home);
  }
}
