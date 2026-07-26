import 'dart:async';
import 'dart:convert';

import 'package:fintrack_flutter/config.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
class SocketService {
  WebSocketChannel? channel;
  bool _isConnected = false;
  final notificationController = StreamController.broadcast();
  Stream get notificationStream => notificationController.stream;
  void connect() {
    // Already have a live connection - don't open a second one on top of it.
    if (_isConnected) return;

    final session = Supabase.instance.client.auth.currentSession;
    final token = session?.accessToken ?? '';
    final userId = session?.user.id ?? '';
    try{
      channel = WebSocketChannel.connect(
        Uri.parse(AppConfig.webSocketBaseUrl),
      );
      _isConnected = true;
      channel!.sink.add(jsonEncode({"app_account_id":userId}));
      channel!.stream.listen((message){
          Map<String,dynamic> data = jsonDecode(message);
          switch(data["type"]){
          case "notification":
            notificationController.add(data["data"]);
          case "test":
          break;
        }
      },
      onDone: () => _isConnected = false,
      onError: (_) => _isConnected = false,
      );
    }
    catch(err){
      _isConnected = false;
      print(err);
    }
  }
  void disconnect() {
    channel?.sink.close();
    _isConnected = false;
  }
}
final socketService = SocketService();