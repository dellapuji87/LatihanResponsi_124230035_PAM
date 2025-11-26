import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/amiibo.dart';

class ApiService {
  static const String baseUrl = 'https://www.amiiboapi.com/api/amiibo';

  static Future<List<Amiibo>> getAllAmiibo() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final amiiboArray = data['amiibo'] as List?; // Null-safe access
        if (amiiboArray == null || amiiboArray.isEmpty) {
          return [];
        }
        return amiiboArray
            .where((e) => e != null) // Filter null items kalau ada
            .map((e) {
              if (e is! Map<String, dynamic>) return null;
              return Amiibo.fromJson(e);
            })
            .whereType<Amiibo>()
            .toList();
      } else {
        throw Exception('Failed to load amiibo: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading amiibo: $e');
    }
  }
}

/*import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/amiibo.dart';

class ApiService {
  static const String baseUrl = 'https://www.amiiboapi.com/api/amiibo';

  static Future<List<Amiibo>> getAllAmiibo() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List list = data['amiibo'];
      return list.map((e) => Amiibo.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load amiibo');
    }
  }
}*/