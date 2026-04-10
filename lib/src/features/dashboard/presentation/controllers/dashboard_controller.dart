import 'package:get/get.dart';

import '../../domain/entities/dashboard_entity.dart';
import '../../domain/usecases/get_dashboard_usecase.dart';
import '../../domain/usecases/reboot_system_usecase.dart';
import '../../domain/usecases/shutdown_system_usecase.dart';

class DashboardController extends GetxController {
  DashboardController(this._getDashboard, this._rebootSystem, this._shutdownSystem);
  final GetDashboardUseCase _getDashboard;
  final RebootSystemUseCase _rebootSystem;
  final ShutdownSystemUseCase _shutdownSystem;

  final loading = false.obs;
  final actionLoading = false.obs;
  final data = Rxn<DashboardEntity>();
  final error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    try {
      loading.value = true;
      error.value = '';
      data.value = await _getDashboard();
    } catch (e) {
      error.value = e.toString();
    } finally {
      loading.value = false;
    }
  }

  Future<void> rebootSystem() async {
    actionLoading.value = true;
    try {
      await _rebootSystem();
    } finally {
      actionLoading.value = false;
    }
  }

  Future<void> shutdownSystem() async {
    actionLoading.value = true;
    try {
      await _shutdownSystem();
    } finally {
      actionLoading.value = false;
    }
  }
}
