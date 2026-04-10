import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../models/dashboard_model.dart';

abstract class DashboardRemoteDataSource {
  Future<DashboardModel> fetch();
  Future<void> reboot();
  Future<void> shutdown();
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  DashboardRemoteDataSourceImpl(this._client);
  final ApiClient _client;

  @override
  Future<DashboardModel> fetch() async {
    final info = await _client.get(ApiEndpoints.systemInfo) as Map<String, dynamic>;
    final version = await _client.get(ApiEndpoints.systemVersion).then((v) => v.toString());
    final pools = await _client.get(ApiEndpoints.pools);
    // TrueNAS `reporting.get_data` expects:
    // - `graphs`: list of { "name": "<enum>" } (not raw strings)
    // - `reporting_query`: { "unit", "page", "aggregate" } — not top-level `aggregate`
    // Valid names include cpu, memory, disk (there is no `disk_space`).
    final graphs = <Map<String, String>>[
      {'name': 'cpu'},
      {'name': 'memory'},
      {'name': 'disk'},
    ];
    final query = {
      'unit': 'HOUR',
      'page': 1,
      'aggregate': true,
    };

    dynamic report;
    try {
      report = await _client.post(
        ApiEndpoints.reporting,
        data: {
          'graphs': graphs,
          'reporting_query': query,
        },
      );
    } on DioException catch (e) {
      // Some SCALE builds accept `query` (JSON-RPC param name) instead of `reporting_query`.
      if (e.response?.statusCode == 400) {
        report = await _client.post(
          ApiEndpoints.reporting,
          data: {
            'graphs': graphs,
            'query': query,
          },
        );
      } else {
        rethrow;
      }
    }

    double readMetric(String graphName) {
      if (report is! List) return 0;
      final rows = report.cast<Map<String, dynamic>>().where((e) => e['name'] == graphName).toList();
      if (rows.isEmpty) return 0;
      return _scalarFromReportingGraph(rows.first, graphName);
    }

    final diskPercent = _diskUsagePercentFromPools(pools) ?? readMetric('disk').clamp(0, 100);

    return DashboardModel(
      hostname: info['hostname']?.toString() ?? 'TrueNAS',
      version: version,
      uptime: _readUptime(info),
      cpuModel: _readCpuModel(info),
      cpu: readMetric('cpu'),
      memory: readMetric('memory'),
      disk: diskPercent,
    );
  }

  static double? _diskUsagePercentFromPools(dynamic pools) {
    if (pools is! List || pools.isEmpty) return null;

    double totalUsed = 0;
    double totalSize = 0;
    for (final item in pools) {
      if (item is! Map) continue;
      final pool = Map<String, dynamic>.from(item);
      final allocated = _readNumeric(pool['allocated']) ?? _readNumeric(pool['used']);
      final size = _readNumeric(pool['size']);
      if (allocated != null && size != null && size > 0) {
        totalUsed += allocated;
        totalSize += size;
      }
    }

    if (totalSize <= 0) return null;
    return (totalUsed / totalSize * 100).clamp(0, 100);
  }

  static double? _readNumeric(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    if (value is Map) {
      final map = Map<String, dynamic>.from(value);
      final raw = map['rawvalue'] ?? map['rawValue'] ?? map['value'];
      if (raw is num) return raw.toDouble();
      if (raw is String) return double.tryParse(raw);
    }
    return null;
  }

  @override
  Future<void> reboot() async {
    await _client.post(ApiEndpoints.systemReboot, data: {'delay': 0});
  }

  @override
  Future<void> shutdown() async {
    await _client.post(ApiEndpoints.systemShutdown, data: {'delay': 0});
  }

  static String _readCpuModel(Map<String, dynamic> info) {
    final direct = [
      info['cpu_model'],
      info['cpuModel'],
      info['model'],
    ].firstWhere((v) => v != null && v.toString().trim().isNotEmpty, orElse: () => null);
    if (direct != null) return direct.toString();

    final cpuInfo = info['cpu_info'];
    if (cpuInfo is Map<String, dynamic>) {
      final nested = [
        cpuInfo['model'],
        cpuInfo['model_name'],
        cpuInfo['cpu_model'],
      ].firstWhere((v) => v != null && v.toString().trim().isNotEmpty, orElse: () => null);
      if (nested != null) return nested.toString();
    }
    return 'Unknown';
  }

  static String _readUptime(Map<String, dynamic> info) {
    final directText = [
      info['uptime'],
      info['uptime_text'],
      info['uptime_human'],
    ].firstWhere((v) => v is String && v.toString().trim().isNotEmpty, orElse: () => null);
    if (directText != null) {
      final text = directText.toString().trim();
      final numericText = num.tryParse(text);
      if (numericText != null) {
        return _formatDuration(numericText.toInt());
      }
      return text;
    }

    final secondsLike = [
      info['uptime_seconds'],
      info['uptime_sec'],
      info['uptimeSecs'],
      info['uptime_raw'],
    ].firstWhere((v) => v is num, orElse: () => null);
    if (secondsLike is num) {
      return _formatDuration(secondsLike.toInt());
    }
    return 'Unknown';
  }

  static String _formatDuration(int totalSeconds) {
    if (totalSeconds <= 0) return '0m';
    final days = totalSeconds ~/ 86400;
    final hours = (totalSeconds % 86400) ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    if (days > 0) return '${days}d ${hours}h ${minutes}m';
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes}m';
  }

  /// Parses both legacy time-series rows and aggregate responses (aggregations + legend).
  static double _scalarFromReportingGraph(Map<String, dynamic> graph, String graphName) {
    final data = graph['data'];
    if (data is! List || data.isEmpty) return 0;

    for (final item in data) {
      if (item is! Map) continue;
      final row = Map<String, dynamic>.from(item);
      final aggs = row['aggregations'];
      final legend = row['legend'];
      if (aggs is Map<String, dynamic>) {
        final mean = aggs['mean'];
        if (mean is List && mean.isNotEmpty) {
          if (graphName == 'cpu' && legend is List) {
            final idleIdx = legend.indexWhere(
              (e) => e.toString().toLowerCase() == 'idle',
            );
            if (idleIdx >= 0 && idleIdx < mean.length) {
              final idle = (mean[idleIdx] as num?)?.toDouble() ?? 0;
              return (100 - idle).clamp(0, 100);
            }
          }
          final nums = mean.whereType<num>().map((n) => n.toDouble()).toList();
          if (nums.isNotEmpty) {
            return nums.reduce((a, b) => a + b) / nums.length;
          }
        }
        if (mean is Map) {
          final vals = mean.values.whereType<num>().map((n) => n.toDouble()).toList();
          if (vals.isNotEmpty) {
            return vals.reduce((a, b) => a + b) / vals.length;
          }
        }
      }
    }

    final last = data.last;
    if (last is List && last.length > 1 && last[1] is num) {
      return (last[1] as num).toDouble();
    }
    return 0;
  }
}
