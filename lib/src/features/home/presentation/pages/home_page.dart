import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/sci_fi_background.dart';
import '../../../apps/presentation/pages/apps_page.dart';
import '../../../dashboard/presentation/pages/dashboard_page.dart';
import '../../../files/presentation/pages/files_page.dart';
import '../controllers/home_controller.dart';
import 'truenas_resource_page.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  void _onDrawerMenuTap(BuildContext context, String menu) {
    Navigator.of(context).pop();
    controller.setMenu(menu);
  }

  @override
  Widget build(BuildContext context) {
    const tabPages = [DashboardPage(), FilesPage(), AppsPage()];
    const menus = [
      ('Datasets', Icons.dataset_rounded),
      ('Shares', Icons.folder_shared_rounded),
      ('Network', Icons.router_rounded),
      ('Instances', Icons.view_in_ar_rounded),
      ('Reporting', Icons.bar_chart_rounded),
      ('System', Icons.settings_rounded),
    ];

    return Obx(
      () => SciFiBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          drawer: Drawer(
            backgroundColor: AppColors.deepSpace,
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    margin: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                    decoration: BoxDecoration(
                      color: AppColors.panel,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.textMuted.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                          child: Image.asset("assets/images/app_icon.png", height: 58, width: 58,),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'TrueNAS Client',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Manage your NAS from one place',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      itemCount: menus.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 2),
                      itemBuilder: (context, i) {
                        final menu = menus[i].$1;
                        final icon = menus[i].$2;
                        return ListTile(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          leading: Icon(icon),
                          title: Text(menu),
                          onTap: () => _onDrawerMenuTap(context, menu),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          appBar: AppBar(
            title: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Text(controller.activeMenu.value),
              ],
            ),
            flexibleSpace: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.panel.withValues(alpha: 0.92),
                    AppColors.panel.withValues(alpha: 0.55),
                    Colors.transparent,
                  ],
                ),
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.textMuted.withValues(alpha: 0.2),
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
            ),
          ),
          body: SafeArea(
            bottom: false,
            child: _buildBody(controller.activeMenu.value, tabPages),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: DecoratedBox(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 24,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
              child: NavigationBar(
                selectedIndex: controller.tab.value,
                onDestinationSelected: controller.setTab,
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.dashboard_rounded),
                    label: 'Overview',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.folder_rounded),
                    label: 'Files',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.widgets_rounded),
                    label: 'Apps',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(String menu, List<Widget> tabPages) {
    switch (menu) {
      case 'Datasets':
        return tabPages[1];
      case 'Shares':
        return const TrueNasResourcePage(
          title: 'Shares',
          endpoint: ApiEndpoints.shares,
          emptyMessage: 'No SMB shares found.',
        );
      case 'Network':
        return const TrueNasResourcePage(
          title: 'Network',
          endpoint: ApiEndpoints.networkInterfaces,
          emptyMessage: 'No network interfaces found.',
        );
      case 'Instances':
        return tabPages[2];
      case 'System':
      case 'Reporting':
        return tabPages[0];
      default:
        return tabPages[controller.tab.value];
    }
  }
}
