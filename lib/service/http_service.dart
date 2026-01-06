import 'dart:developer';
import 'dart:convert';
import 'package:xtc_e_ticket_client/service/server_config_service.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

class HTTPService {
  void showSnackBar(BuildContext context, String msg) {
    log(msg);
    if (context.mounted) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          backgroundColor: Colors.black,
          content: Text(
            msg,
            style: const TextStyle(color: Colors.redAccent, letterSpacing: 0.5),
          ),
        ));
      });
    }
  }

  Future<http.Response> get(String endpoint) async {
    final serverUrl = await ServerConfigService.getServerUrl();
    final url = Uri.parse('$serverUrl$endpoint');
    return await http.get(url);
  }

  Future<http.Response> post(String endpoint, Map<String, dynamic> data) async {
    final serverUrl = await ServerConfigService.getServerUrl();
    final url = Uri.parse('$serverUrl$endpoint');
    return await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
  }
}
