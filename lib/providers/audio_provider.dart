import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// TTS 状态枚举
enum TtsState { idle, playing, paused, stopped }

/// 语音朗读状态管理
class AudioProvider with ChangeNotifier {
  final FlutterTts _flutterTts = FlutterTts();

  TtsState _state = TtsState.stopped;
  double _speed = 0.5;
  double _volume = 1.0;
  String _currentText = '';
  int _currentIndex = 0;
  bool _isSpeaking = false;
  String _language = 'zh-CN';

  // 进度跟踪
  double _initProgress = 0.0;
  bool _isInitializing = false;

  // 回调函数
  Function(String)? _onWord;
  Function()? _onComplete;
  Function(String)? _onError;

  TtsState get state => _state;
  double get speed => _speed;
  double get volume => _volume;
  bool get isSpeaking => _isSpeaking;
  bool get isPaused => _state == TtsState.paused;
  bool get isPlaying => _state == TtsState.playing;
  String get language => _language;
  double get initProgress => _initProgress;
  bool get isInitializing => _isInitializing;

  AudioProvider() {
    _initTts();
  }

  /// 初始化 TTS
  Future<void> _initTts() async {
    try {
      debugPrint('=== TTS 初始化开始 ===');
      _isInitializing = true;
      _initProgress = 0.0;
      notifyListeners();

      // 检查 TTS 是否可用
      _initProgress = 0.2;
      notifyListeners();
      final isAvailable = await _flutterTts.isLanguageAvailable(_language);
      debugPrint('TTS 语言可用性 ($_language): $isAvailable');

      // 设置语言
      _initProgress = 0.4;
      notifyListeners();
      final langResult = await _flutterTts.setLanguage(_language);
      debugPrint('设置语言结果: $langResult');

      // 设置监听器
      _initProgress = 0.6;
      notifyListeners();
      _flutterTts.setStartHandler(() {
        debugPrint('TTS 开始朗读');
        _state = TtsState.playing;
        _isSpeaking = true;
        notifyListeners();
      });

      _flutterTts.setCompletionHandler(() {
        debugPrint('TTS 朗读完成');
        _state = TtsState.stopped;
        _isSpeaking = false;
        _onComplete?.call();
        notifyListeners();
      });

      _flutterTts.setProgressHandler((text, start, end, word) {
        debugPrint('TTS 进度: $word');
        _currentIndex = end;
        _onWord?.call(word);
        notifyListeners();
      });

      _flutterTts.setErrorHandler((msg) {
        debugPrint('TTS 错误: $msg');
        _state = TtsState.stopped;
        _isSpeaking = false;
        _onError?.call(msg);
        notifyListeners();
      });

      _flutterTts.setCancelHandler(() {
        debugPrint('TTS 取消');
        _state = TtsState.stopped;
        _isSpeaking = false;
        notifyListeners();
      });

      // 加载保存的设置
      _initProgress = 0.8;
      notifyListeners();
      await _loadSettings();

      _initProgress = 1.0;
      _isInitializing = false;
      notifyListeners();
      debugPrint('=== TTS 初始化完成 ===');
    } catch (e) {
      debugPrint('TTS 初始化失败：$e');
    }
  }

  /// 加载设置
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _speed = prefs.getDouble('tts_speed') ?? 0.5;
      _volume = prefs.getDouble('tts_volume') ?? 1.0;
      _language = prefs.getString('tts_language') ?? 'zh-CN';

      await _flutterTts.setSpeechRate(_speed);
      await _flutterTts.setVolume(_volume);
      await _flutterTts.setLanguage(_language);

      notifyListeners();
    } catch (e) {
      debugPrint('加载 TTS 设置失败：$e');
    }
  }

  /// 保存设置
  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('tts_speed', _speed);
      await prefs.setDouble('tts_volume', _volume);
      await prefs.setString('tts_language', _language);
    } catch (e) {
      debugPrint('保存 TTS 设置失败：$e');
    }
  }

  /// 开始朗读
  Future<bool> speak(
    String text, {
    Function(String)? onWord,
    Function()? onComplete,
    Function(String)? onError,
  }) async {
    if (text.isEmpty) {
      debugPrint('朗读文本为空');
      return false;
    }

    _currentText = text;
    _currentIndex = 0;
    _onWord = onWord;
    _onComplete = onComplete;
    _onError = onError;

    try {
      debugPrint('=== TTS 朗读开始 ===');
      debugPrint('文本长度: ${text.length}');
      debugPrint('文本预览: ${text.length > 100 ? text.substring(0, 100) : text}');
      debugPrint('语速: $_speed');
      debugPrint('音量: $_volume');
      debugPrint('语言: $_language');

      debugPrint('TTS 配置完成，开始 speak...');

      final result = await _flutterTts.speak(_currentText);

      debugPrint('TTS speak 返回值: $result');

      if (result == 0 || result == 1) {
        _state = TtsState.playing;
        _isSpeaking = true;
        notifyListeners();
        debugPrint('TTS 朗读已启动');
        return true;
      } else {
        debugPrint('TTS speak 返回未知值: $result');
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint('TTS 朗读异常: $e');
      debugPrint('堆栈: $stackTrace');
      _onError?.call(e.toString());
      return false;
    }
  }

  /// 暂停朗读
  Future<void> pause() async {
    try {
      await _flutterTts.pause();
      _state = TtsState.paused;
      _isSpeaking = false;
      notifyListeners();
    } catch (e) {
      debugPrint('暂停失败：$e');
    }
  }

  /// 继续朗读
  Future<bool> resume() async {
    if (_state == TtsState.paused) {
      try {
        await _flutterTts.setSpeechRate(_speed);
        final result =
            await _flutterTts.speak(_currentText.substring(_currentIndex));
        if (result == 1) {
          _state = TtsState.playing;
          _isSpeaking = true;
          notifyListeners();
          return true;
        }
        return false;
      } catch (e) {
        debugPrint('继续朗读失败：$e');
        return false;
      }
    }
    return false;
  }

  /// 停止朗读
  Future<void> stop() async {
    try {
      await _flutterTts.stop();
      _state = TtsState.stopped;
      _isSpeaking = false;
      _currentText = '';
      _currentIndex = 0;
      notifyListeners();
    } catch (e) {
      debugPrint('停止失败：$e');
    }
  }

  /// 设置语速
  Future<void> setSpeed(double speed) async {
    _speed = speed;
    await _flutterTts.setSpeechRate(speed);
    await _saveSettings();
    notifyListeners();
  }

  /// 设置音量
  Future<void> setVolume(double volume) async {
    _volume = volume;
    await _flutterTts.setVolume(volume);
    await _saveSettings();
    notifyListeners();
  }

  /// 设置语言
  Future<void> setLanguage(String language) async {
    _language = language;
    await _flutterTts.setLanguage(language);
    await _saveSettings();
    notifyListeners();
  }

  /// 获取可用语音列表
  Future<List<dynamic>> getVoices() async {
    try {
      return await _flutterTts.getVoices;
    } catch (e) {
      debugPrint('获取语音列表失败：$e');
      return [];
    }
  }

  /// 检查 TTS 是否可用
  Future<bool> isAvailable() async {
    try {
      return await _flutterTts.isLanguageAvailable(_language);
    } catch (e) {
      debugPrint('检查 TTS 可用性失败：$e');
      return false;
    }
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
