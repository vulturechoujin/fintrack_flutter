import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

class SocketService {
  late WebSocketChannel channel;
  final balanceController = StreamController.broadcast();
  final transactionController = StreamController.broadcast();
  Stream get balanceStream => balanceController.stream;
  Stream get transactionSream => transactionController.stream;
  void connect() {
    channel = WebSocketChannel.connect(
      Uri.parse('ws://10.0.2.2:8000/ws'),
    );
    channel.stream.listen((message){
      final data = jsonDecode(message);
      switch(data["type"]){
        case "balance_update":
          balanceController.add(data["new_balance"]);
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
