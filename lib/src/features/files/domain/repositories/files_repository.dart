import '../entities/file_item_entity.dart';

abstract class FilesRepository {
  Future<List<FileItemEntity>> list(String path);
  Future<void> upload(String targetPath, String localPath);
  Future<String> download(String remotePath, String name);
}
