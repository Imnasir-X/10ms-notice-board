import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/settings/theme_mode_controller.dart';
import '../core/theme/app_theme.dart';
import 'router.dart';

class NoticeBoardApp extends ConsumerWidget {
  const NoticeBoardApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => 'app.title'.tr(),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(themeModeControllerProvider),
      routerConfig: ref.watch(routerProvider),
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: [
        // material_ui (and the cupertino_ui it builds on) ship their own
        // localization types. easy_localization's list only covers the
        // legacy flutter/material ones, so without these Bangla has no
        // Material/Cupertino strings.
        ...GlobalMaterialLocalizations.delegates,
        ...context.localizationDelegates,
      ],
    );
  }
}
