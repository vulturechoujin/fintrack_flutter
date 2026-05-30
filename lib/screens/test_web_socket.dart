import 'package:fintrack_flutter/service/socket_io.dart';
import 'package:flutter/material.dart';

class SocketStream extends StatefulWidget {
  const SocketStream({super.key});
  @override
  State<SocketStream> createState() => _SocketStreamState();
}

class _SocketStreamState extends State<SocketStream> {
  final socket = socketService;
  @override
  void dispose(){
    socket.disconnect();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(stream: socket.balanceStream, builder: (context,snapshot){
      if(snapshot.hasData){
        return Text(snapshot.data!);
      }
      else if(snapshot.hasError){
        return Text('${snapshot.error}');
      }
      else{
        return Text("Not yet");
      }
    });
  }
}