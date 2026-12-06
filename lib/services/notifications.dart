// Notifikasi pengingat belajar harian (lokal, tanpa server).
// Memakai penjadwalan "inexact" agar tidak perlu izin alarm eksak di Android.
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class Notifications {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int _dailyId = 1001;
  static const String _channelId = 'daily_reminder';
  static bool _inited = false;

  /// Siapkan plugin, zona waktu, dan channel Android.
  static Future<void> init() async {
    if (_inited) return;
    tzdata.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings();
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: darwin),
    );
    _inited = true;
  }

  static AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  /// Minta izin notifikasi (Android 13+). Mengembalikan true bila diizinkan.
  static Future<bool> requestPermission() async {
    final granted = await _android?.requestNotificationsPermission();
    return granted ?? true;
  }

  /// Jadwalkan pengingat harian pada jam tertentu.
  static Future<void> scheduleDaily(int hour, int minute) async {
    await init();
    await cancelDaily();
    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        'Pengingat harian',
        channelDescription: 'Pengingat untuk mengulang kartu di MesinMind',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      _dailyId,
      'MesinMind - waktunya belajar',
      'Ulangi kartu hari ini dan jaga streak-mu. 10 menit saja cukup.',
      next,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Batalkan pengingat harian.
  static Future<void> cancelDaily() async {
    await init();
    await _plugin.cancel(_dailyId);
  }

  /// Tampilkan notifikasi percobaan (tombol "Tes notifikasi").
  static Future<void> showTest() async {
    await init();
    await _plugin.show(
      999,
      'MesinMind',
      'Notifikasi aktif. Pengingat akan muncul sesuai jam yang kamu atur.',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'Pengingat harian',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}
