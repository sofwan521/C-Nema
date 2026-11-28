import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'bindings/app_binding.dart';
import 'routes/app_routes.dart';
import 'theme/app_theme.dart';
import 'services/tmdb_config.dart';
import 'repositories/movie_repository.dart';
import 'services/supabase_bootstrap.dart';

class CNemaApp extends StatelessWidget {
  const CNemaApp({
    super.key,
    this.config = const TmdbConfig.fromEnvironment(),
    this.repository,
    this.portfolioDemo = false,
    this.authentication = const SupabaseBootstrap(),
  });
  final bool portfolioDemo;
  final TmdbConfig config;
  final MovieRepository? repository;
  final SupabaseBootstrap authentication;

  @override
  Widget build(BuildContext context) => GetMaterialApp(
    title: 'C-Nema',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark,
    themeMode: ThemeMode.dark,
    locale: const Locale('en', 'US'),
    supportedLocales: const [Locale('en', 'US')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    initialBinding: AppBinding(
      portfolioDemo: portfolioDemo,
      config: config,
      repository: repository,
      authentication: authentication,
    ),
    initialRoute: portfolioDemo ? AppRoutes.home : AppRoutes.login,
    getPages: AppRoutes.pages,
    defaultTransition: Transition.fadeIn,
    transitionDuration: const Duration(milliseconds: 180),
  );
}
