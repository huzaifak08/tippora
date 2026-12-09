import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

class TipporaApp extends StatelessWidget {
  const TipporaApp({
    super.key,
    this.splashDuration = const Duration(seconds: 3),
  });

  /// How long the splash screen stays up. [Duration.zero] skips it.
  final Duration splashDuration;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tippora',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: splashDuration == Duration.zero
          ? const HomeScreen()
          : SplashScreen(
              duration: splashDuration,
              next: (_) => const HomeScreen(),
            ),
    );
  }
}
