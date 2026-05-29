import 'package:web_socket_channel/web_socket_channel.dart';

class SocketService {
  late WebSocketChannel channel;

  void connect() {
    channel = WebSocketChannel.connect(
      Uri.parse('ws://10.0.2.2:8000/ws'),
    );
  }

  Stream get stream => channel.stream;
  void disconnect() {
    channel.sink.close();
  }
}
final socketService = SocketService();
