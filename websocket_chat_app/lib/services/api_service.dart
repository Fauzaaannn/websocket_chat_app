import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://localhost:3000";

  static Future<bool> register(String username, String password) async {
    final res = await http.post(
      Uri.parse("$baseUrl/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"username": username, "password": password}),
    );
    return res.statusCode == 200;
  }

  static Future<bool> login(String username, String password) async {
    final res = await http.post(
      Uri.parse("$baseUrl/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"username": username, "password": password}),
    );
    return res.statusCode == 200;
  }

  static Future<List<String>> getUsers() async {
    final res = await http.get(Uri.parse("$baseUrl/users"));
    if (res.statusCode == 200) {
      final List<dynamic> data = jsonDecode(res.body);
      return data.map((u) => u['username'] as String).toList();
    }
    return [];
  }

  static Future<int> getUserCount() async {
    final res = await http.get(Uri.parse("$baseUrl/users/count"));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data['count'];
    }
    return 0;
  }
}
