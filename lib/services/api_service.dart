import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' hide Category;
import 'package:assgnment_mobie/models/category.dart';
import 'package:http/http.dart' as http;
import 'package:assgnment_mobie/models/event.dart';

class ApiService {
  // Use platform-aware host so emulators/devices can reach local backend.
  static String get _baseUrl {
    if (kIsWeb) return 'http://localhost:1337/api';
    if (Platform.isAndroid) return 'http://10.0.2.2:1337/api'; // Android emulator
    // For iOS simulator and desktop, localhost usually works. For real devices, set a device-accessible IP.
    return 'http://localhost:1337/api';
  }

  // Global request settings
  static const Duration _timeout = Duration(seconds: 30);
  static const int _maxRetries = 3; // number of attempts for retryable requests


  static Future<List<Event>> getEvents(int page, int pageSize, {int? categoryId}) async {
    String url = '$_baseUrl/events?pagination[page]=$page&pagination[pageSize]=$pageSize';
    if (categoryId != null) {
      url += '&filters[category][id][\$eq]=$categoryId';
    }

    if (kDebugMode) print('🔧 ApiService GET $url');

    final response = await http
        .get(Uri.parse(url))
        .timeout(_timeout, onTimeout: () => throw Exception('Request timed out after ${_timeout.inSeconds}s'));

    if (kDebugMode) print('📥 GET $url -> ${response.statusCode}: ${response.body}');

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> eventData = data['data'];
      final events = eventData.map((json) => Event.fromJson(json)).toList();
      if (kDebugMode) print('✅ Parsed ${events.length} events');
      return events;
    } else {
      throw Exception('Failed to load events (${response.statusCode}): ${response.body}');
    }
  }

  static Future<List<Category>> getCategories() async {
    final url = '$_baseUrl/categories';
    if (kDebugMode) print('🔧 ApiService GET $url');

    final response = await http
        .get(Uri.parse(url))
        .timeout(_timeout, onTimeout: () => throw Exception('Request timed out after ${_timeout.inSeconds}s'));

    if (kDebugMode) print('📥 GET $url -> ${response.statusCode}: ${response.body}');

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> categoryData = data['data'];
      return categoryData.map((json) => Category.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load categories (${response.statusCode}): ${response.body}');
    }
  }

  static Future<void> submitRegistration(String name, String email, String phone, {int eventId = 1}) async {
    final url = '$_baseUrl/registrations';
    final Map<String, dynamic> payloadMap = {
      'data': {
        // Strapi content-type uses 'fullName' per your schema
        'fullName': name,
        'email': email,
        'phone': phone,
        'event': eventId,
      }
    };
    final payload = jsonEncode(payloadMap);

    if (kDebugMode) print('🔧 ApiService POST $url payload=$payload');

    int attempt = 0;
    while (true) {
      attempt++;
      try {
        final response = await http
            .post(
              Uri.parse(url),
              headers: <String, String>{
                'Content-Type': 'application/json; charset=UTF-8',
              },
              body: payload,
            )
            .timeout(_timeout, onTimeout: () => throw Exception('Request timed out after ${_timeout.inSeconds}s'));

        if (kDebugMode) print('📥 POST $url attempt $attempt -> ${response.statusCode}: ${response.body}');

        if (response.statusCode == 200 || response.statusCode == 201) {
          return; // success
        }

        // Non-success status -> don't retry (server returned response)
        throw Exception('Failed to submit registration (${response.statusCode}): ${response.body}');
      } catch (e) {
        if (attempt >= _maxRetries) {
          throw Exception('Failed to submit registration after $attempt attempts: $e');
        }
        final backoffSeconds = 1 << (attempt - 1); // 1,2,4
        if (kDebugMode) print('⚠️ POST $url attempt $attempt failed: $e — retrying in ${backoffSeconds}s');
        await Future.delayed(Duration(seconds: backoffSeconds));
        continue;
      }
    }
  }
}
