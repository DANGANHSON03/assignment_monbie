import 'dart:convert';
import 'package:assgnment_mobie/models/category.dart';
import 'package:http/http.dart' as http;
import 'package:assgnment_mobie/models/event.dart';

class ApiService {
  static const String _baseUrl = 'http://localhost:1337/api';

  static Future<List<Event>> getEvents(int page, int pageSize, {int? categoryId}) async {
    String url = '$_baseUrl/events?pagination[page]=$page&pagination[pageSize]=$pageSize';
    if (categoryId != null) {
      url += '&filters[category][id][\$eq]=$categoryId';
    }
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> eventData = data['data'];
      return eventData.map((json) => Event.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load events');
    }
  }

  static Future<List<Category>> getCategories() async {
    final response = await http.get(Uri.parse('$_baseUrl/categories'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> categoryData = data['data'];
      return categoryData.map((json) => Category.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  static Future<void> submitRegistration(String name, String email, String phone) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/registrations'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, dynamic>{
        'data': {
          'name': name,
          'email': email,
          'phone': phone,
        }
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to submit registration');
    }
  }
}
