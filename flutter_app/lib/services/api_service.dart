import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

const apiUrl = 'http://localhost:8000';

String? get _token => Supabase.instance.client.auth.currentSession?.accessToken;

Map<String, String> get _headers => {
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };

class ApiService {
  // Clothing
  static Future<List<Map<String, dynamic>>> getClothing() async {
    final res = await http.get(Uri.parse('$apiUrl/clothing/'), headers: _headers);
    if (res.statusCode != 200) throw Exception('Error al obtener ropa');
    return List<Map<String, dynamic>>.from(jsonDecode(res.body));
  }

  static Future<Map<String, dynamic>> addClothing({
    required String name,
    required String category,
    required String filePath,
    String? color,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse('$apiUrl/clothing/'));
    request.headers['Authorization'] = 'Bearer $_token';
    request.fields['name'] = name;
    request.fields['category'] = category;
    if (color != null) request.fields['color'] = color;
    request.files.add(await http.MultipartFile.fromPath('image', filePath));
    final streamed = await request.send();
    final res = await http.Response.fromStream(streamed);
    if (res.statusCode != 200) throw Exception('Error al subir prenda');
    return jsonDecode(res.body);
  }

  static Future<void> deleteClothing(String id) async {
    await http.delete(Uri.parse('$apiUrl/clothing/$id'), headers: _headers);
  }

  // Outfits
  static Future<List<Map<String, dynamic>>> getOutfits() async {
    final res = await http.get(Uri.parse('$apiUrl/outfits/'), headers: _headers);
    if (res.statusCode != 200) throw Exception('Error al obtener outfits');
    return List<Map<String, dynamic>>.from(jsonDecode(res.body));
  }

  static Future<Map<String, dynamic>> suggestOutfits(String occasion) async {
    final res = await http.get(
      Uri.parse('$apiUrl/outfits/suggest?occasion=$occasion'),
      headers: _headers,
    );
    if (res.statusCode != 200) throw Exception(jsonDecode(res.body)['detail']);
    return jsonDecode(res.body);
  }

  static Future<void> saveOutfit(String name, List<String> ids, String notes) async {
    await http.post(
      Uri.parse('$apiUrl/outfits/'),
      headers: _headers,
      body: jsonEncode({'name': name, 'clothing_ids': ids, 'notes': notes}),
    );
  }

  // AI Chat
  static Future<String> chat(String message) async {
    final res = await http.post(
      Uri.parse('$apiUrl/ai/chat'),
      headers: _headers,
      body: jsonEncode({'message': message}),
    );
    if (res.statusCode != 200) throw Exception('Error en el chat');
    return jsonDecode(res.body)['response'];
  }

  static Future<Map<String, dynamic>> analyzeItem(String id) async {
    final res = await http.get(Uri.parse('$apiUrl/ai/analyze/$id'), headers: _headers);
    if (res.statusCode != 200) throw Exception('Error al analizar');
    return jsonDecode(res.body);
  }
}
