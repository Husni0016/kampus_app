import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // 1. SET URL KE PUNYA HUSNI
  static const String baseUrl = 'https://husni.copium.id/api';

  // --- LOGIN ---
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'email': email, 'password': password}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Koneksi Error: $e'};
    }
  }

  // --- GET HEADERS ---
  static Future<Map<String, String>> getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // --- GET LIST (SMART VERSION) ---
  static Future<List<dynamic>> getList(String endpoint) async {
    try {
      final headers = await getHeaders();
      final url = Uri.parse('$baseUrl/$endpoint');
      
      print("REQUEST LIST: $url");
      
      final response = await http.get(url, headers: headers);
      
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        
        if (decoded is List) return decoded;
        
        if (decoded is Map && decoded.containsKey('data')) {
          var innerData = decoded['data'];
          if (innerData is List) return innerData;
          // Handle Pagination
          if (innerData is Map && innerData.containsKey('data') && innerData['data'] is List) {
            return innerData['data'];
          }
        }
        return [];
      } else if (response.statusCode == 401) {
        throw Exception('401 Unauthorized'); 
      }
      throw Exception('Gagal load data: ${response.statusCode}');
    } catch (e) {
      rethrow;
    }
  }

  // --- SAVE DATA ---
  static Future<bool> saveData(String endpoint, Map<String, dynamic> data, {int? id}) async {
    try {
      final headers = await getHeaders();
      final urlStr = id == null ? '$baseUrl/$endpoint' : '$baseUrl/$endpoint/$id';
      final url = Uri.parse(urlStr);

      print("REQUEST SAVE: $url");

      http.Response response;
      if (id == null) {
        response = await http.post(url, headers: headers, body: jsonEncode(data));
      } else {
        response = await http.put(url, headers: headers, body: jsonEncode(data));
      }
      
      print("SAVE STATUS: ${response.statusCode}");
      print("SAVE BODY: ${response.body}");
      
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("SAVE ERROR: $e");
      return false;
    }
  }

  // --- DELETE DATA ---
  static Future<bool> deleteData(String endpoint, int id) async {
    try {
      final headers = await getHeaders();
      final response = await http.delete(Uri.parse('$baseUrl/$endpoint/$id'), headers: headers);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}