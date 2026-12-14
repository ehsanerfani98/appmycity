import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'data/local/database_helper.dart';
import 'modules/auth/auth_controller.dart';
import 'modules/city/city_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // آماده‌سازی اولیه دیتابیس SQLite آفلاین و داده‌های نمونه
  await DatabaseHelper.instance.database;

  // کنترلرهای سراسری برنامه
  Get.put(AuthController(), permanent: true);
  Get.put(CityController(), permanent: true);

  runApp(const AppMyCity());
}

class AppMyCity extends StatelessWidget {
  const AppMyCity({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'شهر من',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      locale: const Locale('fa', 'IR'),
      fallbackLocale: const Locale('fa', 'IR'),
      supportedLocales: const [
        Locale('fa', 'IR'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
    );
  }
}
