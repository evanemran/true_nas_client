import 'package:get/get.dart';

import '../../../../core/storage/secure_storage_service.dart';
import '../controllers/auth_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SecureStorageService());
    Get.lazyPut(() => AuthController(Get.find<SecureStorageService>()));
  }
}
