import 'package:get/get.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../apps/data/datasources/apps_remote_data_source.dart';
import '../../../apps/data/repositories/apps_repository_impl.dart';
import '../../../apps/domain/repositories/apps_repository.dart';
import '../../../apps/domain/usecases/get_apps_usecase.dart';
import '../../../apps/domain/usecases/toggle_app_usecase.dart';
import '../../../apps/presentation/controllers/apps_controller.dart';
import '../../../dashboard/data/datasources/dashboard_remote_data_source.dart';
import '../../../dashboard/data/repositories/dashboard_repository_impl.dart';
import '../../../dashboard/domain/repositories/dashboard_repository.dart';
import '../../../dashboard/domain/usecases/get_dashboard_usecase.dart';
import '../../../dashboard/domain/usecases/reboot_system_usecase.dart';
import '../../../dashboard/domain/usecases/shutdown_system_usecase.dart';
import '../../../dashboard/presentation/controllers/dashboard_controller.dart';
import '../../../files/data/datasources/files_remote_data_source.dart';
import '../../../files/data/repositories/files_repository_impl.dart';
import '../../../files/domain/repositories/files_repository.dart';
import '../../../files/domain/usecases/get_files_usecase.dart';
import '../../../files/domain/usecases/download_file_usecase.dart';
import '../../../files/domain/usecases/upload_file_usecase.dart';
import '../../../files/presentation/controllers/files_controller.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SecureStorageService());
    Get.lazyPut(() => ApiClient(Get.find<SecureStorageService>()));
    Get.lazyPut(() => ApiEndpoints());

    Get.lazyPut<DashboardRemoteDataSource>(() => DashboardRemoteDataSourceImpl(Get.find<ApiClient>()));
    Get.lazyPut<DashboardRepository>(() => DashboardRepositoryImpl(Get.find<DashboardRemoteDataSource>()));
    Get.lazyPut(() => GetDashboardUseCase(Get.find<DashboardRepository>()));
    Get.lazyPut(() => RebootSystemUseCase(Get.find<DashboardRepository>()));
    Get.lazyPut(() => ShutdownSystemUseCase(Get.find<DashboardRepository>()));
    Get.lazyPut(
      () => DashboardController(
        Get.find<GetDashboardUseCase>(),
        Get.find<RebootSystemUseCase>(),
        Get.find<ShutdownSystemUseCase>(),
      ),
    );

    Get.lazyPut<AppsRemoteDataSource>(() => AppsRemoteDataSourceImpl(Get.find<ApiClient>()));
    Get.lazyPut<AppsRepository>(() => AppsRepositoryImpl(Get.find<AppsRemoteDataSource>()));
    Get.lazyPut(() => GetAppsUseCase(Get.find<AppsRepository>()));
    Get.lazyPut(() => ToggleAppUseCase(Get.find<AppsRepository>()));
    Get.lazyPut(() => AppsController(Get.find<GetAppsUseCase>(), Get.find<ToggleAppUseCase>()));

    Get.lazyPut<FilesRemoteDataSource>(() => FilesRemoteDataSourceImpl(Get.find<ApiClient>()));
    Get.lazyPut<FilesRepository>(() => FilesRepositoryImpl(Get.find<FilesRemoteDataSource>()));
    Get.lazyPut(() => GetFilesUseCase(Get.find<FilesRepository>()));
    Get.lazyPut(() => DownloadFileUseCase(Get.find<FilesRepository>()));
    Get.lazyPut(() => UploadFileUseCase(Get.find<FilesRepository>()));
    Get.lazyPut(() => FilesController(Get.find<GetFilesUseCase>(), Get.find<UploadFileUseCase>(), Get.find<DownloadFileUseCase>()));

    Get.lazyPut(() => HomeController());
  }
}
