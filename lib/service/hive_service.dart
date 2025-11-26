// lib/services/hive_service.dart

import 'package:hive/hive.dart';
import '../models/amiibo.dart';

class HiveService {
  // Langsung ambil box yang sudah dibuka di main.dart (TIDAK PERLU init() lagi!)
  static final Box _box = Hive.box('favorites');

  static bool isFavorite(Amiibo amiibo) {
    return _box.containsKey(amiibo.key);
  }

 static Future<void> toggleFavorite(Amiibo amiibo) async {
    if (isFavorite(amiibo)) {
      await _box.delete(amiibo.key);
    } else {
      // PAKSA SEMUA VALUE JADI STRING (bukan null) biar aman saat disimpan Hive
      await _box.put(amiibo.key, {
        'head': amiibo.head,
        'tail': amiibo.tail,
        'name': amiibo.name,
        'amiiboSeries': amiibo.amiiboSeries,
        'character': amiibo.character,
        'gameSeries': amiibo.gameSeries,
        'image': amiibo.image,
        'type': amiibo.type,
        'release': amiibo.release.map((k, v) => MapEntry(k, v ?? '')),
      });
    }
  }

  static List<Amiibo> getFavorites() {
    final List<Amiibo> list = [];
    for (final dynamic raw in _box.values) {
      try {
        if (raw is Map) {
          final map = Map<String, dynamic>.from(raw);

          if (map['release'] is Map) {
            final releaseMap = map['release'] as Map;
            final fixedRelease = <String, String?>{};
            releaseMap.forEach((key, value) {
              fixedRelease[key.toString()] = value == '' ? null : value.toString();
            });
            map['release'] = fixedRelease;
          }

          list.add(Amiibo.fromJson(map));
        }
      } catch (e) {
        continue; // skip data rusak
      }
    }
    return list;
  }

  static Future<void> removeFavorite(String key) async {
    await _box.delete(key);
  }
}