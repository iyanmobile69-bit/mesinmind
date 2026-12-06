// Kerangka aplikasi: penyedia state, tema, skala font, dan navigasi bawah.
import 'package:flutter/material.dart';

import 'screens/root_shell.dart';
import 'state/app_state.dart';
import 'theme.dart';

/// Menyediakan [AppState] ke seluruh widget di bawahnya.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope tidak ditemukan di atas widget ini');
    return scope!.notifier!;
  }
}

class MesinMindApp extends StatelessWidget {
  const MesinMindApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          final s = state.data.settings;
          final mode = s.themeMode == 'light'
              ? ThemeMode.light
              : (s.themeMode == 'dark' ? ThemeMode.dark : ThemeMode.system);
          return MaterialApp(
            title: 'MesinMind',
            debugShowCheckedModeBanner: false,
            theme: buildLightTheme(),
            darkTheme: buildDarkTheme(),
            themeMode: mode,
            builder: (context, child) {
              // Skala font global dari pengaturan (aksesibilitas).
              final media = MediaQuery.of(context);
              return MediaQuery(
                data: media.copyWith(
                  textScaler: TextScaler.linear(s.fontScale),
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: const RootShell(),
          );
        },
      ),
    );
  }
}
