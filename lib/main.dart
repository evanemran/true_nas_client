import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'src/core/routes/app_pages.dart';
import 'src/core/theme/app_colors.dart';
import 'src/core/theme/app_theme.dart';

void main() {
  runApp(const TrueNasClientApp());
}

class TrueNasClientApp extends StatelessWidget {
  const TrueNasClientApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'TrueNAS Client',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      builder: (context, child) {
        return ColoredBox(
          color: AppColors.voidBlack,
          child: child,
        );
      },
      initialRoute: AppPages.auth,
      getPages: AppPages.pages,
    );
  }
}
