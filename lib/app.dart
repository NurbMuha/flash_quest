import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/theme_provider.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class FlashQuestApp extends StatelessWidget {
  const FlashQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    // context.watch: rebuild the app whenever the theme changes.
    final themeMode = context.watch<ThemeProvider>().themeMode;

    return MaterialApp.router(
      title: 'FlashQuest',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: appRouter,
    );
  }
}
