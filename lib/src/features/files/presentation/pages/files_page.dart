import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/sci_fi_card.dart';
import '../controllers/files_controller.dart';

class FilesPage extends GetView<FilesController> {
  const FilesPage({super.key});

  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    const kb = 1024.0;
    const mb = 1024.0 * 1024.0;
    const gb = 1024.0 * 1024.0 * 1024.0;
    if (bytes >= gb) return '${(bytes / gb).toStringAsFixed(2)} GB';
    if (bytes >= mb) return '${(bytes / mb).toStringAsFixed(2)} MB';
    return '${(bytes / kb).toStringAsFixed(2)} KB';
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    return Obx(
      () => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SciFiCard(
              accent: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  const Icon(Icons.folder_open_rounded, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Path',
                          style: tt.labelLarge?.copyWith(
                            fontSize: 9,
                            color: AppColors.textMuted,
                          ),
                        ),
                        Text(
                          controller.currentPath.value,
                          style: tt.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.panelElevated,
                      foregroundColor: AppColors.primary,
                    ),
                    onPressed: controller.up,
                    icon: const Icon(Icons.arrow_upward_rounded),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: controller.uploadFile,
                    icon: const Icon(Icons.upload_rounded, size: 20),
                    label: const Text('Upload'),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: controller.loading.value
                ? const Center(child: CircularProgressIndicator())
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: controller.files.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final file = controller.files[i];
                      return SciFiCard(
                        accent: file.isDirectory ? AppColors.accent : AppColors.primary,
                        padding: EdgeInsets.zero,
                        radius: 18,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          onTap: () => controller.enter(file),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: (file.isDirectory ? AppColors.accent : AppColors.primary)
                                    .withValues(alpha: 0.35),
                              ),
                            ),
                            child: Icon(
                              file.isDirectory ? Icons.folder_rounded : Icons.insert_drive_file_rounded,
                              size: 22,
                            ),
                          ),
                          title: Text(file.name),
                          subtitle: Text(
                            file.isDirectory
                                ? (file.itemCount != null
                                      ? 'Directory • ${file.itemCount} items'
                                      : 'Directory')
                                : _formatBytes(file.size),
                            style: tt.bodyMedium?.copyWith(fontSize: 12),
                          ),
                          trailing: file.isDirectory
                              ? Icon(
                                  Icons.chevron_right_rounded,
                                  color: AppColors.textMuted.withValues(alpha: 0.8),
                                )
                              : IconButton.filledTonal(
                                  style: IconButton.styleFrom(
                                    backgroundColor: AppColors.panelElevated,
                                    foregroundColor: AppColors.primary,
                                  ),
                                  onPressed: () => controller.downloadFile(file),
                                  icon: const Icon(Icons.download_rounded),
                                ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
