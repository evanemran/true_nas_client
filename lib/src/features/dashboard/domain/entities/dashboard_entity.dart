class DashboardEntity {
  DashboardEntity({
    required this.hostname,
    required this.version,
    required this.uptime,
    required this.cpuModel,
    required this.cpu,
    required this.memory,
    required this.disk,
  });

  final String hostname;
  final String version;
  final String uptime;
  final String cpuModel;
  final double cpu;
  final double memory;
  final double disk;
}
