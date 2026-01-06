// keyboard_service.dart
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'dart:async';

class KeyboardService {
  // Stream controller for keyboard input
  final _inputController = StreamController<String>.broadcast();
  Stream<String> get inputStream => _inputController.stream;

  // Buffer to store incoming characters
  String _buffer = '';
  Timer? _bufferTimer;
  bool _isEnabled = true;

  KeyboardService() {
    // Set up hardware keyboard listener
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  void enable() {
    _isEnabled = true;
  }

  void disable() {
    _isEnabled = false;
    _buffer = '';
    _bufferTimer?.cancel();
  }

  bool _handleKeyEvent(KeyEvent event) {
    // Only process key down events
    if (event is! KeyDownEvent) return false;

    // Don't capture keyboard events when service is disabled
    if (!_isEnabled) {
      return false;
    }

    // Don't capture keyboard events when a text input field is focused
    // This allows normal typing in TextField widgets
    if (_isTextFieldFocused()) {
      return false;
    }

    // Convert the key to character
    String? char = event.character;
    if (char == null) {
      // Handle special keys if needed
      if (event.logicalKey == LogicalKeyboardKey.enter) {
        if (_buffer.isNotEmpty) {
          _inputController.add(_buffer);
          _buffer = '';
        }
        return true;
      }
      return false;
    }

    // Add character to buffer
    _buffer += char;

    // Reset buffer timer
    _bufferTimer?.cancel();
    _bufferTimer = Timer(const Duration(milliseconds: 100), () {
      if (_buffer.isNotEmpty) {
        _inputController.add(_buffer);
        _buffer = '';
      }
    });

    // Return true to indicate we've handled the event
    return true;
  }

  bool _isTextFieldFocused() {
    final focusNode = FocusManager.instance.primaryFocus;
    if (focusNode == null || focusNode.context == null) {
      return false;
    }
    
    // Check if the focused widget is actually a text input widget
    final widget = focusNode.context!.widget;
    return widget is TextField || widget is TextFormField;
  }

  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    _inputController.close();
    _bufferTimer?.cancel();
  }
}



// For web platform, add this to index.html
/*
<script>
  // Prevent default keyboard behavior
  document.addEventListener('keydown', function(e) {
    if (document.activeElement.tagName !== 'INPUT' && 
        document.activeElement.tagName !== 'TEXTAREA') {
      e.preventDefault();
    }
  });
</script>
*/