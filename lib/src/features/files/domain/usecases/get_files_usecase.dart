import '../entities/file_item_entity.dart';
import '../repositories/files_repository.dart';

class GetFilesUseCase {
  GetFilesUseCase(this._repository);
  final FilesRepository _repository;

  Future<List<FileItemEntity>> call(String path) => _repository.list(path);
}
