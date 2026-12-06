// Penyimpanan lokal: satu file JSON di folder aplikasi (offline, tanpa server).
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/app_data.dart';

class Storage {
  static const String fileName = 'mesinmind_data.json';

  /// Folder data aplikasi (tidak perlu izin tambahan di Android).
  static Future<Directory> _dir() async => getApplicationSupportDirectory();

  /// Path file database JSON.
  static Future<String> dataFilePath() async {
    final dir = await _dir();
    return '${dir.path}${Platform.pathSeparator}$fileName';
  }

  /// Muat data; jika file belum ada atau rusak, kembalikan data kosong.
  static Future<AppData> load() async {
    try {
      final file = File(await dataFilePath());
      if (!await file.exists()) return const AppData();
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return const AppData();
      return AppData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      // Jangan pernah membuat aplikasi gagal start karena file rusak.
      return const AppData();
    }
  }

  /// Simpan data secara atomik (tulis ke .tmp lalu rename).
  static Future<void> save(AppData data) async {
    final path = await dataFilePath();
    final tmp = File('$path.tmp');
    await tmp.writeAsString(jsonEncode(data.toJson()), flush: true);
    await tmp.rename(path);
  }

  /// Tulis file backup sementara untuk dibagikan lewat share sheet.
  static Future<String> writeExport(String json) async {
    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now()
        .toIso8601String()
        .substring(0, 19)
        .replaceAll(':', '-')
        .replaceAll('T', '_');
    final file = File('${dir.path}${Platform.pathSeparator}mesinmind-backup-$stamp.json');
    await file.writeAsString(json, flush: true);
    return file.path;
  }
}
