import 'package:flutter_tts/flutter_tts.dart';

class AudioUtils {
  static Future<void> speak(FlutterTts tts, String text) async {
    await tts.setLanguage('zh-CN');
    await tts.speak(text);
  }

  static Future<void> pause(FlutterTts tts) async {
    await tts.pause();
  }

  static Future<void> resume(FlutterTts tts) async {
    // FlutterTTS 没有 resume 方法，这里不做任何操作
    // 调用方需要自行处理继续播放逻辑
  }

  static Future<void> stop(FlutterTts tts) async {
    await tts.stop();
  }

  static Future<void> setSpeed(FlutterTts tts, double speed) async {
    await tts.setSpeechRate(speed);
  }

  static Future<void> setVolume(FlutterTts tts, double volume) async {
    await tts.setVolume(volume);
  }

  static Future<void> setPitch(FlutterTts tts, double pitch) async {
    await tts.setPitch(pitch);
  }

  static List<double> getAvailableSpeeds() {
    return [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
  }

  static String formatSpeed(double speed) {
    return '${speed.toStringAsFixed(1)}x';
  }

  static String formatVolume(double volume) {
    return '${(volume * 100).toInt()}%';
  }
}
