import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:fintrack_flutter/config.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BaseClient {
  var client = Client();
  String baseUrl = AppConfig.apiBaseUrl;
  //attach user's JWT token and UUID to every Flask request
  Map<String, String> getHeaders() {
    final session = Supabase.instance.client.auth.currentSession;
    final token = session?.accessToken ?? '';
    final userId = session?.user.id ?? '';
    return {
      'Content-Type': 'application/json',
      'X-Frame-Options': 'DENY',
      'Authorization': 'Bearer $token',
      'X-User-ID': userId,
      'Cache-Control': 'no-cache, no-store, must-revalidate',
      'Pragma': 'no-cache',
      'Expires': '0',
    };
  }

  //Get
  Future<dynamic> get(String api) async {
    var url = Uri.parse(baseUrl + api);
    var response = await client.get(url, headers: getHeaders());
    if (response.statusCode == 200) {
      return response.body;
    } else {
      throw const HttpException('Get Error occurs');
    }
  }

  Future<dynamic> post(String api, dynamic object) async {
    var url = Uri.parse(baseUrl + api);
    var payload = json.encode(object);
    var response = await client.post(url, body: (payload), headers: getHeaders());
    if (response.statusCode == 201) {
      return response.body;
    }
  }

  //Put to change existing object.
  Future<dynamic> put(String api, dynamic object) async {
    var url = Uri.parse(baseUrl + api);
    var payload = json.encode(object);
    var response = await client.put(url, body: payload, headers: getHeaders());
    if (response.statusCode == 200) {
      //differentitate between creating a new one and changing
      return response.body;
    }
    else{
      throw const HttpException('Something wrong with update');
    }
  }
  Future<dynamic> patch(String api,dynamic object) async{
    var url = Uri.parse(baseUrl + api);
    var payload = json.encode(object);
    var response = await client.patch(url, body: payload, headers: getHeaders());
    if (response.statusCode == 200) {
      //differentitate between creating a new one and changing
      return response.body;
    }
    else{
      throw(HttpException('Patch error'));
    }
  }

  Future<dynamic> delete(String api) async {
    var url = Uri.parse(baseUrl + api);
    var response = await client.delete(url, headers: getHeaders());
    if (response.statusCode == 200) {
      return response.body;
    }
    else{
      throw(HttpException('Delete error'));
    }
  }

  Future<dynamic> sendPDF(PlatformFile file) async {
    var request = MultipartRequest('POST', Uri.parse('$baseUrl/upload'));
    request.files.add(await MultipartFile.fromPath('file', file.path!));
    request.headers.addAll(getHeaders());
    var response = await request.send();
    if (response.statusCode != 200) {
      debugPrint('Something');
    }
  }
}
