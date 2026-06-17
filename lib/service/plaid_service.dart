import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:plaid_flutter/plaid_flutter.dart';

class PlaidService {
  // Replace with your local machine's IP or deployed backend URL
  // (Note: Use 10.0.2.2 instead of localhost if testing on an Android Emulator)
  final String baseUrl = "http://10.0.2.2:8000/api/plaid"; 
  final String currentUserId = "user_id_kien_123";

  Future<void> openPlaidLink(BuildContext context, Function(String) onLinkSuccess) async {
    try {
      // 1. Fetch the link_token from your FastAPI backend
      final tokenResponse = await http.post(
        Uri.parse('$baseUrl/create_link_token'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'userId': currentUserId}),
      );

      if (tokenResponse.statusCode != 200) {
        throw Exception("Failed to create link token: ${tokenResponse.body}");
      }

      final linkToken = jsonDecode(tokenResponse.body)['link_token'];

      // 2. Pass the token to the Plaid configuration framework
      LinkTokenConfiguration configuration = LinkTokenConfiguration(token: linkToken);
      
      // 3. Mount stream listeners to handle UI interactions
      PlaidLink.onSuccess.listen((LinkSuccess success) async {
        debugPrint("Successfully authenticated with bank! Public Token: ${success.publicToken}");
        
        // 4. Send public token back to FastAPI to exchange for the access_token
        await _exchangePublicToken(success.publicToken);
        
        // Callback to refresh your main UI state
        onLinkSuccess(success.publicToken);
      });

      PlaidLink.onExit.listen((LinkExit exit) {
        debugPrint("User closed the Plaid view panel. Reason: ${exit.error?.description}");
      });

      // 5. Present the native independent Plaid UI screen overlay
      await PlaidLink.create(configuration: configuration);
      PlaidLink.open();

    } catch (e) {
      debugPrint("Error initializing Plaid Link interface: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not open bank link interface: $e")),
      );
    }
  }

  // Securely passes the client-side public token up to your server layer
  Future<void> _exchangePublicToken(String publicToken) async {
    final response = await http.post(
      Uri.parse('$baseUrl/exchange_public_token'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'public_token': publicToken,
        'userId': currentUserId,
      }),
    );
    
    if (response.statusCode != 200) {
      throw Exception("Failed token exchange handshake: ${response.body}");
    }
  }
}