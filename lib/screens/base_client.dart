import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart';

const String baseUrl = "http://10.0.2.2:8000";
class BaseClient {
  //Get
  var client = Client();
  Future<dynamic> get(String api) async{
    var url = Uri.parse(baseUrl + api);
    var headers = {
      'Content-Type':'application/json',
      'Cache-control':'private, max-age=30',
      'X-Frame-Options':'DENY',//prevent agains Click Jackup 
    };
    var response = await client.get(url, headers : headers);
    print(response.statusCode);
    if(response.statusCode==200){
      return response.body;
    }
    else{
      throw const HttpException('Invalid response');
    }
  }
  Future<dynamic> post(String api,dynamic object) async{
    var url = Uri.parse(baseUrl + api);
    var payload = json.encode(object);
    var headers = {
      'Content-Type':'application/json',
      'Cache-control':'private, max-age=30',
      'X-Frame-Options':'DENY',//prevent agains Click Jackup 
    };
    var response = await client.post(url,body:payload,headers:headers);
    if(response.statusCode == 201){
      return response.body;
    }
  }
  //Put to change existing object.
  Future<dynamic> put(String api,dynamic object) async{
    var url = Uri.parse(baseUrl + api);
    var payload = json.encode(object);
    var headers = {
      'Content-Type':'application/json',
      'Cache-control':'private, max-age=30',
      'X-Frame-Options':'DENY',//prevent agains Click Jackup 
    };
    var response = await client.put(url,body:payload,headers:headers);
    if(response.statusCode == 200){//differentitate between creating a new one and changing
      return response.body;
    }
  } 
  Future<dynamic> delete(String api) async{
    var url = Uri.parse(baseUrl + api);
    var headers = {
      'Content-Type':'application/json',
      'Cache-control':'private, max-age=30',
      'X-Frame-Options':'DENY',//prevent agains Click Jackup 
    };
    var response = await client.delete(url,headers: headers,);
    if(response.statusCode==200){
      return response.body;
    }
  }
}