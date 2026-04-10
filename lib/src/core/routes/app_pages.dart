import 'package:get/get.dart';

import '../../features/auth/presentation/bindings/auth_binding.dart';
import '../../features/auth/presentation/pages/auth_page.dart';
import '../../features/home/presentation/bindings/home_binding.dart';
import '../../features/home/presentation/pages/home_page.dart';

class AppPages {
  static const auth = '/auth';
  static const home = '/home';

  static final pages = <GetPage<dynamic>>[
    GetPage(name: auth, page: () => const AuthPage(), binding: AuthBinding()),
    GetPage(name: home, page: () => const HomePage(), binding: HomeBinding()),
  ];
}
