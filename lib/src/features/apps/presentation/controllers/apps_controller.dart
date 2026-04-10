import 'package:get/get.dart';

import '../../domain/entities/app_entity.dart';
import '../../domain/usecases/get_apps_usecase.dart';
import '../../domain/usecases/toggle_app_usecase.dart';

class AppsController extends GetxController {
  AppsController(this._getApps, this._toggle);
  final GetAppsUseCase _getApps;
  final ToggleAppUseCase _toggle;

  final loading = false.obs;
  final apps = <AppEntity>[].obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    loading.value = true;
    apps.assignAll(await _getApps());
    loading.value = false;
  }

  Future<void> toggle(AppEntity app) async {
    await _toggle(app.name, app.state.toUpperCase() != 'RUNNING');
    await load();
  }
}
