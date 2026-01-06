import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xtc_e_ticket_client/service/server_config_service.dart';

class DebugModeNotifier extends StateNotifier<bool> {
  DebugModeNotifier() : super(false) {
    _loadDebugMode();
  }

  Future<void> _loadDebugMode() async {
    final debugMode = await ServerConfigService.getDebugMode();
    state = debugMode;
  }

  Future<void> setDebugMode(bool enabled) async {
    await ServerConfigService.setDebugMode(enabled);
    state = enabled;
  }
}

final debugModeProvider = StateNotifierProvider<DebugModeNotifier, bool>(
  (ref) => DebugModeNotifier(),
);

class ManualEntryModeNotifier extends StateNotifier<bool> {
  ManualEntryModeNotifier() : super(false);

  void setManualEntryMode(bool enabled) {
    state = enabled;
  }
}

final manualEntryModeProvider = StateNotifierProvider<ManualEntryModeNotifier, bool>(
  (ref) => ManualEntryModeNotifier(),
);