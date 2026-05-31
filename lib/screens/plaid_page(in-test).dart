import 'package:fintrack_flutter/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:plaid_flutter/plaid_flutter.dart';

class PlaidPage extends StatefulWidget {
  const PlaidPage({super.key});

  @override
  State<PlaidPage> createState() => _PlaidPageState();
}

class _PlaidPageState extends State<PlaidPage> {

  Future<void> openPlaid(BuildContext context) async {

    //Get link token from backend
    final response = await http.get(
      Uri.parse("https://fintrackflutter-production.up.railway.app/create_link_token"),
    ); //10.0.2.2 is for android simulator, for chrome, using localhost
    final data = jsonDecode(response.body);

    final linkToken = data["link_token"];

    //Open Plaid Link
    LinkTokenConfiguration configuration = LinkTokenConfiguration(
      token: linkToken,
    );
    await PlaidLink.create(configuration: configuration);

    PlaidLink.open();

    // Listen for success
    PlaidLink.onSuccess.listen((success) async {

      final publicToken = success.publicToken;
      // Send public token to backend
      await http.post(
        Uri.parse("http://10.0.2.2:8000/exchange_public_token"), //change 10.0.2.2 if needed
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "public_token": publicToken,
        }),
      );
      print("Bank linked successfully!");
      if(context.mounted){
        Navigator.of(context).push( MaterialPageRoute<void>(
        builder: (context) => const HomeScreen(), //Transition to home screen
            ),
        );
    }
    });

    PlaidLink.onExit.listen((exit) {
      print("User exited Plaid");
    });
  }
  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body:Center(
          child:ElevatedButton(
          onPressed: ()=>openPlaid(context),
          child: const Text("Connect Bank"),
        )
      )
    );
  }
}