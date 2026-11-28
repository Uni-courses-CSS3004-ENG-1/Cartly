import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/diary_entry.dart';

class DiaryStorage {
  static const key = 'photo_diary_entries';

  static Future<String> photosDir() async =>
      (await getApplicationDocumentsDirectory()).path;

  static Future<List<DiaryEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(key);
    if (text == null) return [];

    try {
      final dir = await photosDir();
      final list = jsonDecode(text) as List;
      return list.map((item) => DiaryEntry.fromJson(item, dir)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> save(List<DiaryEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final text = jsonEncode(entries.map((e) => e.toJson()).toList());
    await prefs.setString(key, text);
  }

  static Future<String> keepPhoto(String tempPath) async {
    final name = 'diary_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final copy = await File(tempPath).copy('${await photosDir()}/$name');
    return copy.path;
  }

  static Future<void> deletePhoto(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
