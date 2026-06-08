import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../providers/ai_provider.dart';
import '../styles/app_styles.dart';

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _showSettings = false;
  bool _showSessionList = false;

  @override
  Widget build(BuildContext context) {
    final aiProvider = context.watch<AIProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                setState(() => _showSessionList = !_showSessionList);
              },
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                aiProvider.currentSession?.title ?? 'AI 助手',
                style: const TextStyle(fontSize: 18),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        backgroundColor: AppStyles.primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_comment),
            onPressed: () => _createNewSession(),
            tooltip: '新建会话',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              setState(() => _showSettings = !_showSettings);
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddApiDialog(),
          ),
        ],
      ),
      body: Row(
        children: [
          if (_showSessionList) _buildSessionList(),
          Expanded(
            child: Column(
              children: [
                if (_showSettings) _buildSettingsPanel(),
                Expanded(
                  child: _buildMessageList(aiProvider),
                ),
                _buildInputBar(aiProvider),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionList() {
    final aiProvider = context.watch<AIProvider>();

    return Container(
      width: 280,
      color: Colors.grey.shade50,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: AppStyles.primaryColor,
            child: Row(
              children: [
                const Icon(Icons.chat_bubble_outline, color: Colors.white),
                const SizedBox(width: 8),
                const Text(
                  '历史会话',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 20),
                  onPressed: () => setState(() => _showSessionList = false),
                ),
              ],
            ),
          ),
          Expanded(
            child: aiProvider.sessions.isEmpty
                ? const Center(
                    child: Text(
                      '暂无会话记录',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    itemCount: aiProvider.sessions.length,
                    itemBuilder: (context, index) {
                      final session = aiProvider.sessions[index];
                      final isSelected =
                          aiProvider.currentSessionId == session.id;
                      return _buildSessionItem(session, isSelected);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionItem(ChatSession session, bool isSelected) {
    final dateFormat = DateFormat('MM-dd HH:mm');

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? AppStyles.primaryColor.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? AppStyles.primaryColor : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: Icon(
          Icons.chat_bubble_outline,
          color: isSelected ? AppStyles.primaryColor : Colors.grey,
          size: 20,
        ),
        title: Text(
          session.title,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 14,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${session.messages.length} 条消息 · ${dateFormat.format(session.updatedAt)}',
          style: const TextStyle(fontSize: 11),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, size: 18),
          color: Colors.red.shade300,
          onPressed: () => _confirmDeleteSession(session),
        ),
        onTap: () {
          context.read<AIProvider>().switchSession(session.id);
          setState(() => _showSessionList = false);
        },
      ),
    );
  }

  void _createNewSession() {
    context.read<AIProvider>().createNewSession();
    setState(() => _showSessionList = false);
  }

  void _confirmDeleteSession(ChatSession session) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除会话 "${session.title}" 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AIProvider>().deleteSession(session.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('删除成功')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsPanel() {
    final aiProvider = context.watch<AIProvider>();

    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey.shade100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'API 配置',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (aiProvider.apiConfigs.isEmpty)
            const Text(
              '暂无 API 配置，点击右上角 + 添加',
              style: TextStyle(color: Colors.grey),
            )
          else
            ...aiProvider.apiConfigs.map((config) => _buildApiConfigItem(config)),
        ],
      ),
    );
  }

  Widget _buildApiConfigItem(ApiConfig config) {
    final aiProvider = context.watch<AIProvider>();
    final isSelected = aiProvider.selectedApiId == config.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected ? AppStyles.primaryColor.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? AppStyles.primaryColor : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: ListTile(
        leading: Icon(
          isSelected ? Icons.check_circle : Icons.circle_outlined,
          color: isSelected ? AppStyles.primaryColor : Colors.grey,
        ),
        title: Text(
          config.name,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          '${config.provider} - ${config.model}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () => _confirmDeleteApi(config),
        ),
        onTap: () => aiProvider.selectApi(config.id),
      ),
    );
  }

  void _showAddApiDialog() {
    final nameController = TextEditingController();
    final apiKeyController = TextEditingController();
    String selectedProvider = 'aliyun';
    String selectedModel = 'qwen-plus';

    final models = {
      'aliyun': ['qwen-plus', 'qwen-turbo', 'qwen-max', 'qwen-long'],
      'deepseek': ['deepseek-chat', 'deepseek-reasoner'],
      'openai': ['gpt-3.5-turbo', 'gpt-4', 'gpt-4-turbo'],
    };

    final baseUrls = {
      'aliyun': 'https://dashscope.aliyuncs.com/compatible-mode/v1',
      'deepseek': 'https://api.deepseek.com/v1',
      'openai': 'https://api.openai.com/v1',
    };

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('添加 API 配置'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: '配置名称',
                    hintText: '例如：我的千问',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: apiKeyController,
                  decoration: const InputDecoration(
                    labelText: 'API Key',
                    hintText: '请输入 API Key',
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                const Text('选择服务商', style: TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: ['aliyun', 'deepseek', 'openai'].map((provider) {
                    final labels = {
                      'aliyun': '阿里云百炼',
                      'deepseek': 'DeepSeek',
                      'openai': 'OpenAI',
                    };
                    return ChoiceChip(
                      label: Text(labels[provider]!),
                      selected: selectedProvider == provider,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            selectedProvider = provider;
                            selectedModel = models[provider]!.first;
                          });
                        }
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const Text('选择模型', style: TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: selectedModel,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: models[selectedProvider]!
                      .map((model) => DropdownMenuItem(
                            value: model,
                            child: Text(model),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => selectedModel = value);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isEmpty || apiKeyController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('请填写完整信息')),
                  );
                  return;
                }
                final config = ApiConfig(
                  id: const Uuid().v4(),
                  name: nameController.text,
                  apiKey: apiKeyController.text,
                  baseUrl: baseUrls[selectedProvider]!,
                  model: selectedModel,
                  provider: selectedProvider,
                );
                context.read<AIProvider>().addApiConfig(config);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('添加成功')),
                );
              },
              child: const Text('添加'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteApi(ApiConfig config) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除 "${config.name}" 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AIProvider>().removeApiConfig(config.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('删除成功')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageList(AIProvider provider) {
    return ListView.builder(
      controller: _scrollController,
      itemCount: provider.messages.length,
      itemBuilder: (context, index) {
        final message = provider.messages[index];
        return _buildMessageItem(message);
      },
    );
  }

  Widget _buildMessageItem(AIMessage message) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: message.isUser ? AppStyles.primaryColor : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          message.content,
          style: TextStyle(
            color: message.isUser ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildInputBar(AIProvider provider) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              decoration: const InputDecoration(
                hintText: '输入您的问题...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(24)),
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 16),
              ),
              onSubmitted: (value) => _sendMessage(provider),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: provider.isLoading ? null : () => _sendMessage(provider),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppStyles.primaryColor,
              shape: const CircleBorder(),
              padding: const EdgeInsets.all(12),
            ),
            child: provider.isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Icon(Icons.send),
          ),
        ],
      ),
    );
  }

  void _sendMessage(AIProvider provider) {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    _textController.clear();
    provider.sendMessage(text).then((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }
}
