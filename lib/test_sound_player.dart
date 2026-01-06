import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class AudioPlayerPage extends StatefulWidget {
  @override
  _AudioPlayerPageState createState() => _AudioPlayerPageState();
}

class _AudioPlayerPageState extends State<AudioPlayerPage> {
  // 変数の宣言
  late AudioCache _audioCache;
  late AudioPlayer _audioPlayer;
  double _playbackRate = 1.0;

  // 以下にメソッドを実装していきます
  @override
  void initState() {
    super.initState();
    _audioCache = AudioCache(prefix: 'assets/SFX/');
    _audioPlayer = AudioPlayer();
  }

  @override
  void dispose() {
  _audioPlayer.dispose();
  super.dispose();
  }

  void _playAudio() async {
    try {
      await _audioPlayer.play(AssetSource('SFX/error.mp3'));
    } catch (e) {
      print('Error playing audio: $e');
    }
  }

  void _stopAudio() async {
    await _audioPlayer.stop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Audio Player Page'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: _playAudio,
              child: Text('Play Audio'),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _stopAudio,
              child: Text('Stop Audio'),
            ),
            SizedBox(height: 16),

          ],
        ),
      ),
    );
  }
}