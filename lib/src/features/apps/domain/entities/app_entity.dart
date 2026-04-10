class AppEntity {
  AppEntity({
    required this.name,
    required this.state,
    required this.version,
    this.iconUrl,
  });
  final String name;
  final String state;
  final String version;
  final String? iconUrl;
}
