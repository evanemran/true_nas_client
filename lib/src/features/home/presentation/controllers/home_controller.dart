import 'package:get/get.dart';

class HomeController extends GetxController {
  final tab = 0.obs;
  final activeMenu = 'Reporting'.obs;

  void setTab(int value) {
    tab.value = value;
    switch (value) {
      case 0:
        activeMenu.value = 'Reporting';
        break;
      case 1:
        activeMenu.value = 'Datasets';
        break;
      case 2:
        activeMenu.value = 'Instances';
        break;
    }
  }

  void setMenu(String menu) {
    activeMenu.value = menu;
    switch (menu) {
      case 'Reporting':
      case 'System':
        tab.value = 0;
        break;
      case 'Datasets':
      case 'Shares':
      case 'Network':
        tab.value = 1;
        break;
      case 'Instances':
        tab.value = 2;
        break;
    }
  }
}
