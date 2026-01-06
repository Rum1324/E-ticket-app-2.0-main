import 'package:xtc_e_ticket_client/screen/layout_scaffold.dart';
import 'package:xtc_e_ticket_client/theme/custom_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
      
  initializeDateFormatting('fr_FR', null)
      .then((_) => runApp(const ProviderScope(child: MyApp())));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'XTC E-Ticket Client',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      home: const LayoutScaffold(),
      // home: AudioPlayerPage(),
    );
  }
}
