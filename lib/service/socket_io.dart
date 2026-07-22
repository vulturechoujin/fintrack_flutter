import 'dart:async';
import 'dart:convert';

import 'package:fintrack_flutter/config.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
class SocketService {
  late WebSocketChannel channel;
  final notificationController = StreamController.broadcast();
  Stream get notificationStream => notificationController.stream;
  void connect() {
    final session = Supabase.instance.client.auth.currentSession;
    final token = session?.accessToken ?? '';
    final userId = session?.user.id ?? '';
    try{
      channel = WebSocketChannel.connect(
        Uri.parse(AppConfig.webSocketBaseUrl),
      );
      channel.sink.add(jsonEncode({"app_account_id":userId}));
      channel.stream.listen((message){
          Map<String,dynamic> data = jsonDecode(message);
          switch(data["type"]){
          case "notification":
            print(data["data"]);
            notificationController.add(data["data"]);
          case "test":
            print(data["data"]);
          break;
        }
      });
    }
    catch(err){
      print(err);
    }
  }
  void disconnect() {
    channel.sink.close();
  }
}
final socketService = SocketService();
