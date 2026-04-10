import '../repositories/files_repository.dart';

class UploadFileUseCase {
  UploadFileUseCase(this._repository);
  final FilesRepository _repository;

  Future<void> call(String targetPath, String localPath) => _repository.upload(targetPath, localPath);
}
