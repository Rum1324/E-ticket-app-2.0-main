import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xtc_e_ticket_client/service/server_config_service.dart';
import 'package:xtc_e_ticket_client/provider/debug_mode_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _serverUrlController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await ServerConfigService.getAllSettings();
    setState(() {
      _serverUrlController.text = settings['serverUrl'];
      _isLoading = false;
    });
  }

  Future<void> _saveSettings() async {
    await ServerConfigService.setServerUrl(_serverUrlController.text);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('設定が保存されました')),
      );
    }
  }

  Future<void> _resetToDefaults() async {
    await ServerConfigService.resetToDefaults();
    await _loadSettings();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('デフォルト設定に戻しました')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final debugMode = ref.watch(debugModeProvider);
    
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Card(
      clipBehavior: Clip.hardEdge,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'サーバー設定',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 20),
            
            Row(
              children: [
                Text(
                  'デバッグモード',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(width: 20),
                Switch(
                  value: debugMode,
                  onChanged: (value) {
                    ref.read(debugModeProvider.notifier).setDebugMode(value);
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            Row(
              children: [
                Text(
                  'Manual Entry Mode',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(width: 20),
                Switch(
                  value: ref.watch(manualEntryModeProvider),
                  onChanged: (value) {
                    ref.read(manualEntryModeProvider.notifier).setManualEntryMode(value);
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            if (debugMode) ...[
              _buildTextField(
                controller: _serverUrlController,
                label: 'Flask Server URL',
                hint: 'https://your-server.example.com/api/v1/entry/validate/',
              ),
              const SizedBox(height: 30),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: _saveSettings,
                    icon: const Icon(Icons.save),
                    label: const Text('保存'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _resetToDefaults,
                    icon: const Icon(Icons.restore),
                    label: const Text('デフォルトに戻す'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    ),
                  ),
                ],
              ),
            ] else ...[
              const Text(
                'デバッグモードを有効にすると、Flask サーバー設定を変更できます。',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              const Text(
                'Manual Entry Mode: QRコードスキャナーの代わりに手動でチケットコードを入力できます。',
                style: TextStyle(fontSize: 16),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    bool obscureText = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          decoration: InputDecoration(
            hintText: hint,
            border: const OutlineInputBorder(),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _serverUrlController.dispose();
    super.dispose();
  }
}
