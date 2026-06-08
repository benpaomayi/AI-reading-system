import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class AIMessage {
  final String id;
  final String content;
  final bool isUser;
  final DateTime timestamp;

  AIMessage({
    required this.id,
    required this.content,
    required this.isUser,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'isUser': isUser,
        'timestamp': timestamp.toIso8601String(),
      };

  factory AIMessage.fromJson(Map<String, dynamic> json) => AIMessage(
        id: json['id'],
        content: json['content'],
        isUser: json['isUser'],
        timestamp: DateTime.parse(json['timestamp']),
      );
}

class ChatSession {
  final String id;
  final String title;
  final List<AIMessage> messages;
  final DateTime createdAt;
  final DateTime updatedAt;

  ChatSession({
    required this.id,
    required this.title,
    required this.messages,
    required this.createdAt,
    required this.updatedAt,
  });

  ChatSession copyWith({
    String? id,
    String? title,
    List<AIMessage>? messages,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ChatSession(
      id: id ?? this.id,
      title: title ?? this.title,
      messages: messages ?? this.messages,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'messages': messages.map((msg) => msg.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ChatSession.fromJson(Map<String, dynamic> json) => ChatSession(
        id: json['id'],
        title: json['title'],
        messages: (json['messages'] as List)
            .map((msg) => AIMessage.fromJson(msg))
            .toList(),
        createdAt: DateTime.parse(json['createdAt']),
        updatedAt: DateTime.parse(json['updatedAt']),
      );
}

class ApiConfig {
  final String id;
  final String name;
  final String apiKey;
  final String baseUrl;
  final String model;
  final String provider;

  ApiConfig({
    required this.id,
    required this.name,
    required this.apiKey,
    required this.baseUrl,
    required this.model,
    required this.provider,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'apiKey': apiKey,
        'baseUrl': baseUrl,
        'model': model,
        'provider': provider,
      };

  factory ApiConfig.fromJson(Map<String, dynamic> json) => ApiConfig(
        id: json['id'],
        name: json['name'],
        apiKey: json['apiKey'],
        baseUrl: json['baseUrl'],
        model: json['model'],
        provider: json['provider'],
      );
}

class AIProvider extends ChangeNotifier {
  List<ApiConfig> _apiConfigs = [];
  String? _selectedApiId;
  List<ChatSession> _sessions = [];
  String? _currentSessionId;
  bool _isLoading = false;

  List<ApiConfig> get apiConfigs => _apiConfigs;
  String? get selectedApiId => _selectedApiId;
  ApiConfig? get selectedApi {
    if (_selectedApiId == null) return null;
    try {
      return _apiConfigs.firstWhere(
        (config) => config.id == _selectedApiId,
      );
    } catch (e) {
      return null;
    }
  }
  List<ChatSession> get sessions => _sessions;
  String? get currentSessionId => _currentSessionId;
  ChatSession? get currentSession {
    if (_currentSessionId == null) return null;
    try {
      return _sessions.firstWhere(
        (session) => session.id == _currentSessionId,
      );
    } catch (e) {
      return null;
    }
  }
  List<AIMessage> get messages => currentSession?.messages ?? [];
  bool get isLoading => _isLoading;

  AIProvider() {
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // 加载 API 配置
      final configsJson = prefs.getStringList('ai_api_configs') ?? [];
      _apiConfigs = configsJson
          .map((json) => ApiConfig.fromJson(jsonDecode(json)))
          .toList();
      _selectedApiId = prefs.getString('ai_selected_api_id');

      // 加载会话列表
      final sessionsJson = prefs.getStringList('ai_sessions') ?? [];
      _sessions = sessionsJson
          .map((json) => ChatSession.fromJson(jsonDecode(json)))
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

      _currentSessionId = prefs.getString('ai_current_session_id');

      // 如果没有会话，创建一个默认会话
      if (_sessions.isEmpty) {
        await createNewSession();
      } else {
        // 如果没有当前会话或当前会话不存在，选择第一个
        if (_currentSessionId == null ||
            !_sessions.any((s) => s.id == _currentSessionId)) {
          _currentSessionId = _sessions.first.id;
        }
      }

      notifyListeners();
    } catch (e) {
      debugPrint('加载数据失败: $e');
    }
  }

  Future<void> _saveData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // 保存 API 配置
      final configsJson =
          _apiConfigs.map((config) => jsonEncode(config.toJson())).toList();
      await prefs.setStringList('ai_api_configs', configsJson);
      if (_selectedApiId != null) {
        await prefs.setString('ai_selected_api_id', _selectedApiId!);
      }

      // 保存会话列表
      final sessionsJson =
          _sessions.map((session) => jsonEncode(session.toJson())).toList();
      await prefs.setStringList('ai_sessions', sessionsJson);
      if (_currentSessionId != null) {
        await prefs.setString('ai_current_session_id', _currentSessionId!);
      }
    } catch (e) {
      debugPrint('保存数据失败: $e');
    }
  }

  Future<void> addApiConfig(ApiConfig config) async {
    _apiConfigs.add(config);
    if (_selectedApiId == null) {
      _selectedApiId = config.id;
    }
    await _saveData();
    notifyListeners();
  }

  Future<void> removeApiConfig(String id) async {
    _apiConfigs.removeWhere((config) => config.id == id);
    if (_selectedApiId == id) {
      _selectedApiId = _apiConfigs.isNotEmpty ? _apiConfigs.first.id : null;
    }
    await _saveData();
    notifyListeners();
  }

  Future<void> selectApi(String id) async {
    _selectedApiId = id;
    await _saveData();
    notifyListeners();
  }

  Future<void> createNewSession() async {
    final newSession = ChatSession(
      id: const Uuid().v4(),
      title: '新会话 ${_sessions.length + 1}',
      messages: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _sessions.insert(0, newSession);
    _currentSessionId = newSession.id;
    await _saveData();
    notifyListeners();
  }

  Future<void> deleteSession(String sessionId) async {
    _sessions.removeWhere((session) => session.id == sessionId);

    if (_currentSessionId == sessionId) {
      _currentSessionId = _sessions.isNotEmpty ? _sessions.first.id : null;
    }

    await _saveData();
    notifyListeners();
  }

  Future<void> switchSession(String sessionId) async {
    _currentSessionId = sessionId;
    await _saveData();
    notifyListeners();
  }

  Future<void> updateSessionTitle(String sessionId, String title) async {
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index != -1) {
      _sessions[index] = _sessions[index].copyWith(title: title);
      await _saveData();
      notifyListeners();
    }
  }

  void addMessage(AIMessage message) {
    if (_currentSessionId != null) {
      final index = _sessions.indexWhere((s) => s.id == _currentSessionId);
      if (index != -1) {
        final updatedMessages = List<AIMessage>.from(_sessions[index].messages)
          ..add(message);
        _sessions[index] = _sessions[index].copyWith(
          messages: updatedMessages,
          updatedAt: DateTime.now(),
        );

        // 如果是第一条用户消息，自动更新会话标题
        if (_sessions[index].messages.length == 1 && message.isUser) {
          final title = message.content.length > 20
              ? '${message.content.substring(0, 20)}...'
              : message.content;
          _sessions[index] = _sessions[index].copyWith(title: title);
        }

        _saveData();
        notifyListeners();
      }
    }
  }

  void clearMessages() {
    if (_currentSessionId != null) {
      final index = _sessions.indexWhere((s) => s.id == _currentSessionId);
      if (index != -1) {
        _sessions[index] = _sessions[index].copyWith(
          messages: [],
          updatedAt: DateTime.now(),
        );
        _saveData();
        notifyListeners();
      }
    }
  }

  Future<void> sendMessage(String content) async {
    if (_apiConfigs.isEmpty || _selectedApiId == null) {
      throw Exception('请先添加 API 配置');
    }

    if (_currentSessionId == null) {
      await createNewSession();
    }

    final userMessage = AIMessage(
      id: const Uuid().v4(),
      content: content,
      isUser: true,
    );
    addMessage(userMessage);

    setState(() => _isLoading = true);

    try {
      final response = await _callAPI(content);
      final aiMessage = AIMessage(
        id: const Uuid().v4(),
        content: response,
        isUser: false,
      );
      addMessage(aiMessage);
    } catch (e) {
      final errorMessage = AIMessage(
        id: const Uuid().v4(),
        content: '请求失败: $e',
        isUser: false,
      );
      addMessage(errorMessage);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<String> _callAPI(String prompt) async {
    final config = selectedApi;
    if (config == null) {
      throw Exception('未选择 API 配置');
    }
    final messages = _buildMessageHistory();
    messages.add({
      'role': 'user',
      'content': prompt,
    });

    final response = await http.post(
      Uri.parse('${config.baseUrl}/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${config.apiKey}',
      },
      body: jsonEncode({
        'model': config.model,
        'messages': messages,
        'temperature': 0.7,
        'max_tokens': 2000,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'] as String;
    } else {
      throw Exception('API 请求失败: ${response.statusCode} - ${response.body}');
    }
  }

  List<Map<String, dynamic>> _buildMessageHistory() {
    final history = <Map<String, dynamic>>[];
    final systemMessage = {
      'role': 'system',
      'content': '你是一个智能助手，帮助用户解答问题。请用中文回答。',
    };
    history.add(systemMessage);

    for (var i = 0; i < messages.length; i++) {
      final msg = messages[i];
      history.add({
        'role': msg.isUser ? 'user' : 'assistant',
        'content': msg.content,
      });
    }

    return history;
  }

  void setState(VoidCallback fn) {
    fn();
    notifyListeners();
  }
}
