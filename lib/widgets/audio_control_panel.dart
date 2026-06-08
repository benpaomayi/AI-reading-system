import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/audio_provider.dart';
import '../providers/reading_provider.dart';
import '../styles/app_styles.dart';

/// 语音朗读控制面板
class AudioControlPanel extends StatelessWidget {
  const AudioControlPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppStyles.radiusXL),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 标题
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '语音朗读',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppStyles.textPrimary,
                ),
              ),
              Consumer<AudioProvider>(
                builder: (context, provider, _) {
                  // 如果正在初始化，显示进度
                  if (provider.isInitializing) {
                    final progressPercent =
                        (provider.initProgress * 100).toInt();
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              value: provider.initProgress,
                              strokeWidth: 2,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '启动中 $progressPercent%',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final statusText = provider.state == TtsState.stopped
                      ? '未开始'
                      : provider.state == TtsState.paused
                          ? '已暂停'
                          : provider.state == TtsState.playing
                              ? '朗读中'
                              : '未开始';
                  final statusColor = provider.state == TtsState.playing
                      ? Colors.green
                      : Colors.grey;

                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: provider.isSpeaking
                          ? Colors.green.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          statusText,
                          style: TextStyle(
                            fontSize: 12,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 控制按钮
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 上一段
              _buildControlButton(
                icon: Icons.skip_previous,
                onPressed: () {
                  // TODO: 实现上一段功能
                },
              ),

              const SizedBox(width: 16),

              // 播放/暂停
              Consumer<AudioProvider>(
                builder: (context, provider, _) {
                  return _buildPlayButton(
                    isPlaying: provider.isPlaying,
                    onPressed: () => _togglePlayPause(context, provider),
                  );
                },
              ),

              const SizedBox(width: 16),

              // 下一段
              _buildControlButton(
                icon: Icons.skip_next,
                onPressed: () {
                  // TODO: 实现下一段功能
                },
              ),

              const SizedBox(width: 16),

              // 停止
              _buildControlButton(
                icon: Icons.stop,
                onPressed: () {
                  context.read<AudioProvider>().stop();
                },
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 语速调节
          _buildSpeedControl(context),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      icon: Icon(icon),
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: AppStyles.primaryColor.withOpacity(0.1),
        foregroundColor: AppStyles.primaryColor,
        padding: const EdgeInsets.all(12),
      ),
    );
  }

  Widget _buildPlayButton({
    required bool isPlaying,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      icon: Icon(
        isPlaying ? Icons.pause : Icons.play_arrow,
        size: 32,
      ),
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: AppStyles.primaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildSpeedControl(BuildContext context) {
    return Consumer<AudioProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '语速',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppStyles.textSecondary,
                  ),
                ),
                Text(
                  '${(provider.speed * 100).toInt()}%',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppStyles.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Slider(
              value: provider.speed,
              min: 0.5,
              max: 2.0,
              divisions: 15,
              onChanged: (value) {
                provider.setSpeed(value);
              },
            ),
          ],
        );
      },
    );
  }

  void _togglePlayPause(BuildContext context, AudioProvider provider) async {
    final readingProvider = context.read<ReadingProvider>();

    // 获取用于语音朗读的内容
    String content = readingProvider.speechContent;

    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('暂无可朗读内容，请确保书籍已加载完成'),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 3),
        ),
      );
      return;
    }

    debugPrint('=== 语音朗读状态 ===');
    debugPrint('当前状态：${provider.state}');
    debugPrint('朗读内容长度：${content.length} 字符');
    debugPrint(
        '内容预览：${content.length > 50 ? content.substring(0, 50) : content}');

    if (provider.isPlaying) {
      debugPrint('暂停朗读');
      await provider.pause();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('已暂停'),
            duration: Duration(seconds: 1),
            backgroundColor: Colors.blue,
          ),
        );
      }
    } else if (provider.isPaused) {
      debugPrint('继续朗读');
      final success = await provider.resume();
      if (!success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('继续朗读失败，请重试'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      debugPrint('开始新的朗读');

      // 显示启动中提示
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('正在启动语音引擎...'),
            duration: Duration(seconds: 2),
            backgroundColor: Colors.blue,
          ),
        );
      }

      bool? hasError = false;
      String? errorMessage;

      final success = await provider.speak(
        content,
        onComplete: () {
          debugPrint('朗读完成');
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('朗读完成'),
                duration: Duration(seconds: 1),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
        onError: (error) {
          debugPrint('朗读错误：$error');
          hasError = true;
          errorMessage = error;
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('朗读失败：$error\n请检查手机TTS设置'),
                backgroundColor: Colors.red,
                duration: Duration(seconds: 5),
              ),
            );
          }
        },
      );

      if (context.mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('开始朗读...'),
              duration: Duration(seconds: 1),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          // 等待一下看是否有错误回调
          await Future.delayed(const Duration(milliseconds: 500));
          if (!hasError!) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  '无法启动语音朗读\n请检查：\n1. TTS语音引擎是否安装\n2. 中文语音包是否已下载\n3. 设备音量是否开启',
                ),
                backgroundColor: Colors.red,
                duration: Duration(seconds: 8),
              ),
            );
          }
        }
      }
    }
  }
}
