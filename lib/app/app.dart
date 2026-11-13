import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'bindings/app_binding.dart';
import 'routes/app_routes.dart';
import 'theme/app_theme.dart';

class CNemaApp extends StatelessWidget {
  const CNemaApp({super.key});

  @override
  Widget build(BuildContext context) => GetMaterialApp(
    title: 'C-Nema',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark,
    themeMode: ThemeMode.dark,
    locale: const Locale('id', 'ID'),
    supportedLocales: const [Locale('id', 'ID')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    initialBinding: AppBinding(),
    initialRoute: AppRoutes.login,
    getPages: AppRoutes.pages,
    defaultTransition: Transition.fadeIn,
    transitionDuration: const Duration(milliseconds: 180),
  );
}
