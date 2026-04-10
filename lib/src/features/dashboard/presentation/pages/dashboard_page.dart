import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/sci_fi_card.dart';
import '../controllers/dashboard_controller.dart';

class DashboardPage extends GetView<DashboardController> {
  const DashboardPage({super.key});

  static double _pieSlice(double v) => math.max(v.abs(), 0.5);
  static String _formatBytes(double bytes) {
    if (bytes <= 0) return '0 MB';
    const mb = 1024 * 1024;
    const gb = 1024 * 1024 * 1024;
    if (bytes >= gb) {
      return '${(bytes / gb).toStringAsFixed(1)} GB';
    }
    return '${(bytes / mb).toStringAsFixed(1)} MB';
  }

  Future<void> _confirmAndRun({
    required BuildContext context,
    required String title,
    required String message,
    required Future<void> Function() action,
    required String successMessage,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await action();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMessage)),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Action failed: $e')),
      );
    }
  }

  void _openShellHelp(BuildContext context, String host) {
    final command = 'ssh root@$host';
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Open Shell',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              const Text('Use this SSH command in your terminal:'),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.panel,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(command),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: command));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('SSH command copied')),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copy command'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    return Obx(() {
      if (controller.loading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.error.value.isNotEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SciFiCard(
              accent: AppColors.danger,
              child: Text(
                controller.error.value,
                style: tt.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      }
      final d = controller.data.value;
      if (d == null) {
        return const Center(child: Text('No data'));
      }

      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: controller.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            SciFiCard(
              accent: AppColors.primary,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'System',
                    style: tt.labelLarge?.copyWith(fontSize: 11),
                  ),
                  const SizedBox(height: 8),
                  Text(d.hostname, style: tt.headlineSmall),
                  const SizedBox(height: 6),
                  Text(
                    'Version ${d.version}',
                    style: tt.bodyMedium?.copyWith(color: AppColors.primary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Uptime ${d.uptime}',
                    style: tt.bodyMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'CPU ${d.cpuModel}',
                    style: tt.bodyMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Obx(
              () => SciFiCard(
                accent: AppColors.primary,
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Tooltip(
                      message: 'Reboot',
                      child: IconButton.outlined(
                        onPressed: controller.actionLoading.value
                            ? null
                            : () => _confirmAndRun(
                                  context: context,
                                  title: 'Reboot system?',
                                  message: 'This will reboot your TrueNAS server immediately.',
                                  action: controller.rebootSystem,
                                  successMessage: 'Reboot request sent',
                                ),
                        icon: const Icon(Icons.restart_alt_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                          foregroundColor: AppColors.primary,
                          iconSize: 24,
                          padding: const EdgeInsets.all(14),
                        ),
                      ),
                    ),
                    Tooltip(
                      message: 'Power Off',
                      child: IconButton.outlined(
                        onPressed: controller.actionLoading.value
                            ? null
                            : () => _confirmAndRun(
                                  context: context,
                                  title: 'Power off system?',
                                  message: 'This will shut down your TrueNAS server immediately.',
                                  action: controller.shutdownSystem,
                                  successMessage: 'Shutdown request sent',
                                ),
                        icon: const Icon(Icons.power_settings_new_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                          foregroundColor: AppColors.primary,
                          iconSize: 24,
                          padding: const EdgeInsets.all(14),
                        ),
                      ),
                    ),
                    Tooltip(
                      message: 'Open Shell',
                      child: IconButton.outlined(
                        onPressed: () => _openShellHelp(context, d.hostname),
                        icon: const Icon(Icons.terminal_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                          foregroundColor: AppColors.primary,
                          iconSize: 24,
                          padding: const EdgeInsets.all(14),
                        ),
                      ),
                    ),
                    Tooltip(
                      message: 'Update',
                      child: IconButton.outlined(
                        onPressed: () => _openShellHelp(context, d.hostname),
                        icon: const Icon(Icons.system_update_alt),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                          foregroundColor: AppColors.primary,
                          iconSize: 24,
                          padding: const EdgeInsets.all(14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.35,
              children: [
                _metricCard(context, 'CPU', '${d.cpu.toStringAsFixed(1)}%', AppColors.primary, Icons.memory_rounded),
                _metricCard(context, 'Memory', _formatBytes(d.memory), AppColors.secondary, Icons.layers_rounded),
                _metricCard(context, 'Disk', '${d.disk.toStringAsFixed(1)}%', AppColors.accent, Icons.storage_rounded),
                _metricCard(context, 'Version', d.version, AppColors.textMuted, Icons.tag_rounded),
              ],
            ),
            const SizedBox(height: 20),
            SciFiCard(
              accent: AppColors.accent,
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Resource usage',
                    style: tt.labelLarge?.copyWith(fontSize: 11),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 220,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 52,
                        sections: [
                          PieChartSectionData(
                            value: _pieSlice(d.cpu),
                            title: 'CPU',
                            color: AppColors.primary,
                            radius: 58,
                            titleStyle: const TextStyle(
                              color: AppColors.voidBlack,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          PieChartSectionData(
                            value: _pieSlice(d.memory),
                            title: 'RAM',
                            color: AppColors.secondary,
                            radius: 58,
                            titleStyle: const TextStyle(
                              color: AppColors.voidBlack,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          PieChartSectionData(
                            value: _pieSlice(d.disk),
                            title: 'DSK',
                            color: AppColors.accent,
                            radius: 58,
                            titleStyle: const TextStyle(
                              color: AppColors.voidBlack,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _metricCard(
    BuildContext context,
    String label,
    String value,
    Color accent,
    IconData icon,
  ) {
    final tt = Theme.of(context).textTheme;
    return SciFiCard(
      accent: accent,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: accent, size: 22),
          const SizedBox(height: 12),
          Text(
            label,
            style: tt.labelLarge?.copyWith(
              fontSize: 10,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tt.titleLarge?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
