import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../domain/entities/file_item_entity.dart';
import '../../domain/repositories/files_repository.dart';
import '../datasources/files_remote_data_source.dart';

class FilesRepositoryImpl implements FilesRepository {
  FilesRepositoryImpl(this._remote);
  final FilesRemoteDataSource _remote;

  int? _readItemCount(Map<String, dynamic> row) {
    final candidates = [
      row['item_count'],
      row['items'],
      row['children'],
      row['child_count'],
      row['count'],
    ];
    for (final c in candidates) {
      if (c is num) return c.toInt();
    }
    return null;
  }

  @override
  Future<List<FileItemEntity>> list(String path) async {
    final rows = await _remote.list(path);
    return rows
        .map(
          (e) => FileItemEntity(
            path: e['path']?.toString() ?? '',
            name: e['name']?.toString() ?? '',
            isDirectory: (e['type']?.toString().toUpperCase().contains('DIRECTORY') ?? false),
            size: (e['size'] as num?)?.toInt() ?? 0,
            itemCount: _readItemCount(e),
          ),
        )
        .toList();
  }

  @override
  Future<void> upload(String targetPath, String localPath) => _remote.upload(targetPath, localPath);

  @override
  Future<String> download(String remotePath, String name) async {
    final dir = await getTemporaryDirectory();
    final localPath = '${dir.path}/$name';
    await _remote.download(remotePath, localPath);
    return File(localPath).path;
  }
}
