import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';

import '../../domain/entities/file_item_entity.dart';
import '../../domain/usecases/download_file_usecase.dart';
import '../../domain/usecases/get_files_usecase.dart';
import '../../domain/usecases/upload_file_usecase.dart';

class FilesController extends GetxController {
  FilesController(this._getFiles, this._upload, this._download);
  final GetFilesUseCase _getFiles;
  final UploadFileUseCase _upload;
  final DownloadFileUseCase _download;

  final currentPath = '/mnt'.obs;
  final loading = false.obs;
  final files = <FileItemEntity>[].obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    loading.value = true;
    files.assignAll(await _getFiles(currentPath.value));
    loading.value = false;
  }

  Future<void> enter(FileItemEntity file) async {
    if (!file.isDirectory) return;
    currentPath.value = file.path;
    await load();
  }

  Future<void> up() async {
    final parts = currentPath.value.split('/')..removeWhere((e) => e.isEmpty);
    if (parts.isEmpty) return;
    parts.removeLast();
    currentPath.value = '/${parts.join('/')}';
    if (currentPath.value == '/') currentPath.value = '/mnt';
    await load();
  }

  Future<void> uploadFile() async {
    final picked = await FilePicker.platform.pickFiles();
    final local = picked?.files.single.path;
    if (local == null) return;
    await _upload(currentPath.value, local);
    await load();
    Get.snackbar('Upload complete', 'Uploaded to ${currentPath.value}');
  }

  Future<void> downloadFile(FileItemEntity file) async {
    final localPath = await _download(file.path, file.name);
    await OpenFilex.open(localPath);
  }
}
