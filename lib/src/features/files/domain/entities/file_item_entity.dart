class FileItemEntity {
  FileItemEntity({
    required this.path,
    required this.name,
    required this.isDirectory,
    required this.size,
    this.itemCount,
  });
  final String path;
  final String name;
  final bool isDirectory;
  final int size;
  final int? itemCount;
}
