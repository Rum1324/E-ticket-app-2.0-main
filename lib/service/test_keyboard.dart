// main.dart
import 'package:flutter/material.dart';
import 'keyboard_service.dart';

class QRScannerPage extends StatefulWidget {
  const QRScannerPage({super.key});

  @override
  _QRScannerPageState createState() => _QRScannerPageState();
}

class _QRScannerPageState extends State<QRScannerPage> {
  final KeyboardService _keyboardService = KeyboardService();
  String _lastScannedCode = '';

  @override
  void initState() {
    super.initState();
    _keyboardService.inputStream.listen((String input) {
      setState(() {
        _lastScannedCode = input;
      });
      // Process the scanned QR code here
      processQRCode(input);
    });
  }

  void processQRCode(String code) {
    // Add your QR code processing logic here
    print('Processed QR Code: $code');
  }

  @override
  void dispose() {
    _keyboardService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('QR Scanner')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Last Scanned Code:'),
            Text(_lastScannedCode,
                style: Theme.of(context).textTheme.headlineMedium),
          ],
        ),
      ),
    );
  }
}
