import 'dart:async';
import 'dart:convert';

import 'package:fintrack_flutter/config.dart';
import 'package:fintrack_flutter/global_state.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
class SocketService {
  late WebSocketChannel channel;
  final balanceController = StreamController.broadcast();
  final transactionController = StreamController.broadcast();
  Stream get balanceStream => balanceController.stream;
  Stream get transactionSream => transactionController.stream;
  void connect() {
    final session = Supabase.instance.client.auth.currentSession;
    final token = session?.accessToken ?? '';
    final userId = session?.user.id ?? '';
    print(AppConfig.webSocketBaseUrl);
    channel = WebSocketChannel.connect(
      Uri.parse(AppConfig.webSocketBaseUrl),
    );
    channel.sink.add(jsonEncode({"app_account_id":userId}));
    channel.stream.listen((message){
      final data = jsonDecode(message);
      switch(data["type"]){
        case "sync_started":
          globalSyncState.startSync();
          break;
        case "sync_complete":
          globalSyncState.completeSync();
          break;
        case "transaction_update":
          transactionController.add(data["new_transactions"]);
      }
    });
  }
  void disconnect() {
    channel.sink.close();
  }
}
final socketService = SocketService();
