import 'package:socket_io_client/socket_io_client.dart';

//Create a class for socket service
class SocketService {
  late Socket socket;

  void connect() {
    socket = io(
      'https://catching-whiff-emu.ngrok-free.dev/plaid/webhook',
      OptionBuilder()
          .setTransports(['websocket']) // for Flutter or Dart VM
          .disableAutoConnect() // disable auto-connection
          .build(),
    );

    socket.connect(); //connnect

    socket.onConnect((_) {
      print('connected');
    });
    socket.on('message', (data) {
      print('received: $data');
    });
  }

  void disconnect() {
    socket.disconnect();
  }
}
