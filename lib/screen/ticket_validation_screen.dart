import 'dart:async';
import 'dart:developer';

import 'package:audioplayers/audioplayers.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:xtc_e_ticket_client/service/http_validation_service.dart';
import 'package:xtc_e_ticket_client/models/response_schema.dart';
import 'package:xtc_e_ticket_client/service/keyboard_service.dart';
import 'package:xtc_e_ticket_client/provider/debug_mode_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TicketValidationScreen extends ConsumerStatefulWidget {
  const TicketValidationScreen(
      {super.key,
      required this.setIsError,
      required this.setMainAppErrorMessage});

  final Function setIsError;
  final Function setMainAppErrorMessage;

  @override
  ConsumerState<TicketValidationScreen> createState() => _TicketValidationScreenState();
}

class _TicketValidationScreenState extends ConsumerState<TicketValidationScreen> {
  final httpValidationService = HttpValidationService(currentDay: 1);
  final KeyboardService _keyboardService = KeyboardService();
  late AudioPlayer _audioPlayer;
  late Timer timeTimer, dateTimer;
  final TextEditingController _manualEntryController = TextEditingController();
  final FocusNode _manualEntryFocusNode = FocusNode();

  final activePageIndex = 0;
  var displayTextColor = Colors.black;
  final ScrollController scrollController = ScrollController();

  String currentScannedCode = "";
  late Row currentScannedCodeRow;
  Map<String, String> displayValidationResponse = {};
  final logList = <Row>[];
  StreamSubscription<String>? _keyboardSubscription;

  void _onValidation(bool success) async {
    try {
      await _audioPlayer.stop();
      if (success) {
        log('true');
        await _audioPlayer.play(AssetSource('SFX/ok.mp3'));
      } else {
        log('false');
        // await _audioPlayer.play(AssetSource('SFX/error.mp3'));
        await _audioPlayer.play(AssetSource('SFX/ok2.mp3'));
      }
    } catch (e) {
      log('Error playing audio: $e');
    }
  }

  void _addNewLog(String input) async {
    final ValidationResponseSchema response = await _validateTicketEntry(input);
    displayValidationResponse = {"msg": response.msg};
    if (mounted) {
      displayTextColor = response.code == 200
          ? Theme.of(context).colorScheme.onSurface
          : const Color.fromRGBO(216, 83, 66, 1.0);
      currentScannedCodeRow = Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Expanded(
            flex: 1,
            child: Text(
              response.timestamp,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium!
                  .copyWith(color: displayTextColor),
            ),
          ),
          const SizedBox(
            width: 100,
          ),
          Expanded(
              flex: 2,
              child: Text(
                response.msg,
                textAlign: TextAlign.start,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium!
                    .copyWith(color: displayTextColor),
              ))
        ],
      );
      setState(() {
        logList.add(currentScannedCodeRow);
      });
      // Auto-scroll to show latest entry
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scrollController.hasClients) {
          scrollController.animateTo(
            scrollController.position.maxScrollExtent, // Scroll to show newest entry (appears at visual top due to reverse: true)
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }


  Future<ValidationResponseSchema> _validateTicketEntry(String qrcode) async {
    final ticketHash = qrcode.trim();
    final response = await httpValidationService.validateEntry(ticketHash);

    _onValidation(response.result);

    return ValidationResponseSchema(
        code: response.code,
        timestamp: response.timestamp,
        msg: response.message);
  }

  void _setupKeyboardListener() {
    _keyboardSubscription?.cancel();
    _keyboardSubscription = _keyboardService.inputStream.listen((String input) {
      setState(() {
        currentScannedCode = input;
        _addNewLog(input);
      });
    });
  }

  void _processManualEntry() {
    final input = _manualEntryController.text.trim();
    if (input.isNotEmpty) {
      setState(() {
        currentScannedCode = input;
        _addNewLog(input);
      });
      _manualEntryController.clear();
    }
  }

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _setupKeyboardListener();
  }

  @override
  void dispose() {
    super.dispose();
    _audioPlayer.dispose();
    _keyboardService.dispose();
    _keyboardSubscription?.cancel();
    _manualEntryController.dispose();
    _manualEntryFocusNode.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final manualEntryMode = ref.watch(manualEntryModeProvider);
    
    // Manage keyboard listener based on manual entry mode
    if (manualEntryMode) {
      _keyboardService.disable();
      if (_keyboardSubscription != null) {
        _keyboardSubscription?.cancel();
        _keyboardSubscription = null;
      }
    } else {
      _keyboardService.enable();
      if (_keyboardSubscription == null) {
        _setupKeyboardListener();
      }
    }
    
    return mainValidationCard(context, manualEntryMode);
  }

  Card mainValidationCard(BuildContext context, bool manualEntryMode) {
    return Card(
      clipBehavior: Clip.hardEdge,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: SizedBox(
        height: MediaQuery.of(context).size.height - 200, // Provide bounded height
        child: Column(
          children: [
          // Manual Entry Input Field (only shown when manual entry mode is active)
          if (manualEntryMode)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.keyboard,
                        color: Theme.of(context).colorScheme.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Manual Entry Mode',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _manualEntryController,
                          focusNode: _manualEntryFocusNode,
                          decoration: const InputDecoration(
                            hintText: 'Enter ticket code manually',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          onSubmitted: (_) => _processManualEntry(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: _processManualEntry,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        ),
                        child: const Text('Submit'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          
          // Main validation display area
          Container(
            width: double.infinity,
            height: 130,
            decoration: BoxDecoration(
              color: const Color.fromRGBO(205, 213, 255, 1),
              borderRadius: manualEntryMode 
                ? null
                : const BorderRadius.only(
                    topLeft: Radius.circular(18),
                    topRight: Radius.circular(18),
                  ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 40),
              child: displayValidationResponse.isNotEmpty
                  ? Column(
                      children: [
                        Text(
                          currentScannedCode,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 18,
                              color: Theme.of(context).colorScheme.surface,
                              fontWeight: FontWeight.bold),
                        ),
                        Expanded(
                          child: AutoSizeText(
                            displayValidationResponse['msg']!,
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: displayTextColor,
                            ),
                            maxLines: 2,
                            minFontSize: 24,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    )
                  : Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            manualEntryMode ? Icons.keyboard : Icons.qr_code_scanner,
                            size: 40,
                            color: Theme.of(context).colorScheme.surface,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            manualEntryMode 
                              ? 'Manual Entry Active'
                              : 'チケットをスキャンして開始',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.surface,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          
            // Log list view with flexible height
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(18),
                    bottomRight: Radius.circular(18),
                  ),
                ),
                child: logListView(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget? logListView() {
    if (logList.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.history,
                size: 48,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'Validation History',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Scanned tickets will appear here',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(20),
      child: ListView.builder(
              controller: scrollController,
              reverse: true,
              itemCount: logList.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
                    ),
                  ),
                  child: logList[index],
                );
              },
      ),
    );
  }
}
