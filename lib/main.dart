import 'package:flutter/material.dart';

import 'app.dart';
import 'services/notifications.dart';
import 'state/app_state.dart';

/// Titik masuk aplikasi MesinMind.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();

  // Notifikasi disiapkan lebih dulu (best effort; aplikasi tetap jalan
  // walau notifikasi gagal disiapkan di perangkat tertentu).
  try {
    await Notifications.init();
  } catch (_) {
    // diabaikan
  }

  await state.init();

  if (state.data.settings.reminderEnabled) {
    try {
      await Notifications.scheduleDaily(
        state.data.settings.reminderHour,
        state.data.settings.reminderMinute,
      );
    } catch (_) {
      // diabaikan
    }
  }

  runApp(MesinMindApp(state: state));
}
