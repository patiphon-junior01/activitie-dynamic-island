import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router/app_router.dart';

void main() {
  runApp(const ProviderScope(child: LabApp()));
}

class LabApp extends ConsumerWidget {
  const LabApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    const background = Color(0xFF0B0F1A);
    const neonCyan = Color(0xFF00E5FF);
    const electricPurple = Color(0xFF9B5CFF);

    final theme = ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        surface: Color(0xFF111729),
        primary: neonCyan,
        secondary: electricPurple,
        onPrimary: Color(0xFF001115),
        onSecondary: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      cardColor: const Color(0xFF121A30),
      useMaterial3: true,
    );

    return MaterialApp.router(
      title: 'Smart Building Delivery',
      theme: theme,
      routerConfig: router,
    );
  }
}
