import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/reading_provider.dart';
import '../models/book.dart';
import '../styles/app_styles.dart';

/// 阅读设置面板
class ReadingSettingsPanel extends StatefulWidget {
  const ReadingSettingsPanel({super.key});

  @override
  State<ReadingSettingsPanel> createState() => _ReadingSettingsPanelState();
}

class _ReadingSettingsPanelState extends State<ReadingSettingsPanel> {
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<ReadingProvider>().settings;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppStyles.radiusXL),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '阅读设置',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppStyles.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          
          // 字体大小
          _buildSection(
            title: '字体大小',
            child: _buildFontSizeSlider(settings),
          ),
          
          const SizedBox(height: 16),
          
          // 行间距
          _buildSection(
            title: '行间距',
            child: _buildLineSpacingSlider(settings),
          ),
          
          const SizedBox(height: 16),
          
          // 主题模式
          _buildSection(
            title: '主题模式',
            child: _buildThemeModeSelector(settings),
          ),
          
          const SizedBox(height: 24),
          
          // 关闭按钮
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppStyles.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('完成'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            color: AppStyles.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }

  Widget _buildFontSizeSlider(ReadingSettings settings) {
    return Consumer<ReadingProvider>(
      builder: (context, provider, _) {
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('小', style: TextStyle(fontSize: 12)),
                Text(
                  '${settings.fontSize.toInt()}',
                  style: TextStyle(
                    fontSize: settings.fontSize,
                    fontWeight: FontWeight.bold,
                    color: AppStyles.primaryColor,
                  ),
                ),
                const Text('大', style: TextStyle(fontSize: 20)),
              ],
            ),
            Slider(
              value: settings.fontSize,
              min: 12,
              max: 24,
              divisions: 12,
              onChanged: (value) {
                provider.updateSettings(
                  settings.copyWith(fontSize: value),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildLineSpacingSlider(ReadingSettings settings) {
    return Consumer<ReadingProvider>(
      builder: (context, provider, _) {
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('紧密', style: TextStyle(fontSize: 12)),
                Text(
                  '${settings.lineSpacing.toStringAsFixed(1)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppStyles.primaryColor,
                  ),
                ),
                const Text('宽松', style: TextStyle(fontSize: 12)),
              ],
            ),
            Slider(
              value: settings.lineSpacing,
              min: 1.0,
              max: 2.5,
              divisions: 15,
              onChanged: (value) {
                provider.updateSettings(
                  settings.copyWith(lineSpacing: value),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildThemeModeSelector(ReadingSettings settings) {
    return Consumer<ReadingProvider>(
      builder: (context, provider, _) {
        return Row(
          children: [
            _buildThemeOption(
              context,
              provider,
              icon: Icons.light_mode,
              label: '明亮',
              value: 'light',
              isSelected: settings.themeMode == 'light',
            ),
            const SizedBox(width: 12),
            _buildThemeOption(
              context,
              provider,
              icon: Icons.dark_mode,
              label: '深色',
              value: 'dark',
              isSelected: settings.themeMode == 'dark',
            ),
            const SizedBox(width: 12),
            _buildThemeOption(
              context,
              provider,
              icon: Icons.auto_stories,
              label: '护眼',
              value: 'sepia',
              isSelected: settings.themeMode == 'sepia',
            ),
          ],
        );
      },
    );
  }

  Widget _buildThemeOption(
    BuildContext context,
    ReadingProvider provider, {
    required IconData icon,
    required String label,
    required String value,
    required bool isSelected,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          provider.updateSettings(
            provider.settings.copyWith(themeMode: value),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected 
                ? AppStyles.primaryColor.withOpacity(0.1) 
                : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(AppStyles.radiusMD),
            border: Border.all(
              color: isSelected 
                  ? AppStyles.primaryColor 
                  : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected 
                    ? AppStyles.primaryColor 
                    : AppStyles.textSecondary,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected 
                      ? AppStyles.primaryColor 
                      : AppStyles.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
