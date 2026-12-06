// Membaca seluruh konten materi dari assets/data/*.json.
// Untuk menambah materi baru cukup tambah file JSON dan daftarkan di index.json.
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/content_models.dart';

class ContentLoader {
  /// Nama file manifest konten.
  static const String manifestPath = 'assets/data/index.json';

  /// Muat semua mata kuliah. Melempar error berisi nama file yang bermasalah
  /// supaya mudah diperbaiki saat menambah materi.
  static Future<List<Subject>> loadAll() async {
    final manifestRaw = await rootBundle.loadString(manifestPath);
    final manifest = jsonDecode(manifestRaw) as Map<String, dynamic>;
    final files = ((manifest['subjects'] as List?) ?? const [])
        .map((e) => (e as Map<String, dynamic>)['file'] as String)
        .toList();

    final subjects = <Subject>[];
    for (final file in files) {
      final path = 'assets/data/$file';
      try {
        final raw = await rootBundle.loadString(path);
        final map = jsonDecode(raw) as Map<String, dynamic>;
        subjects.add(Subject.fromJson(map));
      } catch (e) {
        throw Exception('Gagal membaca $path: $e');
      }
    }
    return subjects;
  }
}
