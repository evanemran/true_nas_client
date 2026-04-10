import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/sci_fi_card.dart';
import '../controllers/apps_controller.dart';

class AppsPage extends GetView<AppsController> {
  const AppsPage({super.key});

  Widget _appAvatar(String? iconUrl, bool running, Color accent) {
    final fallback = Icon(
      running ? Icons.play_arrow_rounded : Icons.pause_rounded,
      color: accent,
      size: 28,
    );
    final url = iconUrl?.trim();
    if (url == null || url.isEmpty) {
      return fallback;
    }
    return ClipOval(
      child: Image.network(
        url,
        width: 44,
        height: 44,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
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

      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: controller.load,
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: controller.apps.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final app = controller.apps[i];
            final running = app.state.toUpperCase() == 'RUNNING';
            final accent = running ? AppColors.primary : AppColors.danger;

            return SciFiCard(
              accent: accent,
              padding: EdgeInsets.zero,
              radius: 18,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: accent.withValues(alpha: 0.45)),
                  ),
                  child: _appAvatar(app.iconUrl, running, accent),
                ),
                title: Text(app.name),
                subtitle: Text(
                  'v${app.version} · ${app.state}',
                  style: tt.bodyMedium?.copyWith(fontSize: 12),
                ),
                trailing: FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    backgroundColor: running
                        ? AppColors.danger.withValues(alpha: 0.2)
                        : AppColors.primary.withValues(alpha: 0.2),
                    foregroundColor: running ? AppColors.danger : AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: (running ? AppColors.danger : AppColors.primary)
                            .withValues(alpha: 0.45),
                      ),
                    ),
                  ),
                  onPressed: () => controller.toggle(app),
                  child: Text(running ? 'Stop' : 'Start'),
                ),
              ),
            );
          },
        ),
      );
    });
  }
}
