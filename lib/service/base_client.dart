import 'dart:convert';
import 'dart:io';
import 'package:fintrack_flutter/config.dart';
import 'package:http/http.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BaseClient {
  var client = Client();  
  String baseUrl = AppConfig.apiBaseUrl;

  // Attach user's JWT token and UUID to every Flask/FastAPI request
  Map<String, String> getHeaders() {
    final session = Supabase.instance.client.auth.currentSession;
    final token = session?.accessToken ?? '';
    final userId = session?.user.id ?? '';
    return {
      'Content-Type': 'application/json',
      'Cache-control': 'private, max-age=30',
      'X-Frame-Options': 'DENY',
      'Authorization': 'Bearer $token',
      'X-User-ID': userId,
    };
  }

  // GET Request Handler
  Future<dynamic> get(String api) async {
    var url = Uri.parse(baseUrl + api);
    var response = await client.get(url, headers: getHeaders());
    if (response.statusCode == 200) {
      return response.body;
    } else {
      throw HttpException('GET request failed with status: ${response.statusCode}');
    }
  }

  // POST Request Handler (Option 1: Assumes strict 201 Created configuration rules)
  Future<dynamic> post(String api, dynamic object) async {
    var url = Uri.parse(baseUrl + api);
    var payload = json.encode(object);
    var response = await client.post(url, body: payload, headers: getHeaders());
    
    if (response.statusCode == 201) {
      return response.body;
    } else {
      // Instead of silently dropping out to null, throw a descriptive error message
      throw HttpException(
        'POST request to $api failed. Expected status 201, but backend returned code ${response.statusCode}.\n'
        'Server Response Body: ${response.body}'
      );
    }
  }

  // PUT Request Handler (Used to update an existing object lifecycle data node)
  Future<dynamic> put(String api, dynamic object) async {
    var url = Uri.parse(baseUrl + api);
    var payload = json.encode(object);
    var response = await client.put(url, body: payload, headers: getHeaders());
    if (response.statusCode == 200) {
      return response.body;
    } else {
      throw HttpException('PUT request failed with status: ${response.statusCode}');
    }
  } 

  // DELETE Request Handler
  Future<dynamic> delete(String api) async {
    var url = Uri.parse(baseUrl + api);
    var response = await client.delete(url, headers: getHeaders());
    if (response.statusCode == 200) {
      return response.body;
    } else {
      throw HttpException('DELETE request failed with status: ${response.statusCode}');
    }
  }
}