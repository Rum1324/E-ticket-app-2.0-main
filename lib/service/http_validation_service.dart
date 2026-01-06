import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:xtc_e_ticket_client/service/server_config_service.dart';

class TicketValidationResponse {
  final bool result;
  final String message;
  final int code;
  final String timestamp;

  TicketValidationResponse({
    required this.result,
    required this.message,
    required this.code,
    required this.timestamp,
  });
}

class HttpValidationService {
  final int currentDay;

  HttpValidationService({
    required this.currentDay,
  }) {
    if (currentDay != 1 && currentDay != 2) {
      throw ArgumentError('Day must be either 1 or 2');
    }
  }

  String _getCurrentTime() {
    return DateFormat('HH:mm:ss').format(DateTime.now()).toString();
  }

  Future<TicketValidationResponse> validateEntry(String ticketHash) async {
    final timestamp = _getCurrentTime();

    try {
      final serverUrl = await ServerConfigService.getServerUrl();
      final url = Uri.parse('$serverUrl$ticketHash');

      log('Making request to: $url');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      log('Response status: ${response.statusCode}');
      log('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        // Check if the server returned an error in the response body
        final serverResult = responseData['result'] ?? true;
        final serverCode = responseData['code'] ?? 200;
        final serverMessage = responseData['msg'] ?? responseData['message'] ?? 'Validation successful';

        return TicketValidationResponse(
          result: serverResult,
          message: serverMessage,
          code: serverCode,
          timestamp: timestamp,
        );
      } else {
        // HTTP error - try to parse error message from response body
        try {
          final responseData = json.decode(response.body);
          final errorMessage = responseData['msg'] ?? responseData['message'] ?? 'Validation failed';
          
          return TicketValidationResponse(
            result: false,
            message: errorMessage,
            code: response.statusCode,
            timestamp: timestamp,
          );
        } catch (e) {
          // If response body is not valid JSON, use status code
          return TicketValidationResponse(
            result: false,
            message: 'HTTP Error ${response.statusCode}',
            code: response.statusCode,
            timestamp: timestamp,
          );
        }
      }
    } catch (e) {
      log('Error during validation: $e');
      return TicketValidationResponse(
        result: false,
        message: 'Server connection error: ${e.toString()}',
        code: 500,
        timestamp: timestamp,
      );
    }
  }

  Future<TicketValidationResponse> validateExit(String ticketHash) async {
    final timestamp = _getCurrentTime();

    try {
      final serverUrl = await ServerConfigService.getServerUrl();
      final url = Uri.parse('${serverUrl}exit/$ticketHash');

      log('Making exit request to: $url');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      log('Exit response status: ${response.statusCode}');
      log('Exit response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        // Check if the server returned an error in the response body
        final serverResult = responseData['result'] ?? true;
        final serverCode = responseData['code'] ?? 200;
        final serverMessage = responseData['msg'] ?? responseData['message'] ?? 'Exit successful';

        return TicketValidationResponse(
          result: serverResult,
          message: serverMessage,
          code: serverCode,
          timestamp: timestamp,
        );
      } else {
        // HTTP error - try to parse error message from response body
        try {
          final responseData = json.decode(response.body);
          final errorMessage = responseData['msg'] ?? responseData['message'] ?? 'Exit failed';
          
          return TicketValidationResponse(
            result: false,
            message: errorMessage,
            code: response.statusCode,
            timestamp: timestamp,
          );
        } catch (e) {
          // If response body is not valid JSON, use status code
          return TicketValidationResponse(
            result: false,
            message: 'HTTP Error ${response.statusCode}',
            code: response.statusCode,
            timestamp: timestamp,
          );
        }
      }
    } catch (e) {
      log('Error during exit validation: $e');
      return TicketValidationResponse(
        result: false,
        message: 'Server connection error: ${e.toString()}',
        code: 500,
        timestamp: timestamp,
      );
    }
  }
}
