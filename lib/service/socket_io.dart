// import 'dart:async';
// import 'dart:convert';

// import 'package:fintrack_flutter/config.dart';
// import 'package:web_socket_channel/web_socket_channel.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// class SocketService {
//   late WebSocketChannel channel;
//   final balanceController = StreamController.broadcast();
//   final transactionController = StreamController.broadcast();
//   final startSyncingController = StreamController.broadcast();
//   final completeSyncingController = StreamController.broadcast();
//   Stream get balanceStream => balanceController.stream;
//   Stream get transactionSream => transactionController.stream;
//   Stream get startSyncingStream => startSyncingController.stream;
//   Stream get completeSyncingStream => completeSyncingController.stream;
//   void connect() {
//     final session = Supabase.instance.client.auth.currentSession;
//     final token = session?.accessToken ?? '';
//     final userId = session?.user.id ?? '';
//     channel = WebSocketChannel.connect(
//       Uri.parse(AppConfig.webSocketBaseUrl),
//     );
//     channel.sink.add(jsonEncode({"app_account_id":userId}));
//     channel.stream.listen((message){
//       final data = jsonDecode(message);
//       switch(data["type"]){
//         case "sync_started":
//           startSyncingController.add(null);
//         case "sync_complete":
//           completeSyncingController.add(null);
//         break;
//       }
//     });
//   }
//   void disconnect() {
//     channel.sink.close();
//   }
// }
// final socketService = SocketService();
