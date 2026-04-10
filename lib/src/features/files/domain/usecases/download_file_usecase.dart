import '../repositories/files_repository.dart';

class DownloadFileUseCase {
  DownloadFileUseCase(this._repository);
  final FilesRepository _repository;

  Future<String> call(String remotePath, String name) => _repository.download(remotePath, name);
}
