# 智能阅读器

一个类似微信读书的阅读APP，支持PDF、Word、HTML阅读和语音朗读功能。

## 功能特点

- 📚 **多格式支持**: 支持PDF、Word、HTML等多种文档格式
- 🔊 **语音朗读**: 支持文本转语音功能，可调节朗读速度和音量
- 📖 **翻页效果**: 流畅的翻页阅读体验
- ❤️ **收藏功能**: 收藏喜欢的书籍，方便快速访问
- 📊 **阅读进度**: 自动记录阅读进度
- 🎨 **精美界面**: 现代化的UI设计

## 技术栈

- **框架**: Flutter 3.0+
- **语言**: Dart
- **状态管理**: Provider
- **PDF阅读**: pdfx
- **HTML渲染**: flutter_html
- **语音合成**: flutter_tts
- **文件选择**: file_picker

## 安装步骤

### 1. 安装Flutter SDK

请参考官方文档安装Flutter: https://docs.flutter.dev/get-started/install

### 2. 克隆项目

```bash
git clone <repository-url>
cd voice_reader_app
```

### 3. 安装依赖

```bash
flutter pub get
```

### 4. 运行项目

```bash
# 运行Android
flutter run

# 运行iOS
flutter run -d ios
```

## 项目结构

```
lib/
├── main.dart                 # 入口文件
├── models/                   # 数据模型
│   └── book.dart             # 书籍模型
├── providers/                # 状态管理
│   ├── reading_provider.dart # 阅读状态管理
│   └── audio_provider.dart   # 音频状态管理
├── screens/                  # 页面
│   ├── home_screen.dart      # 首页/书架
│   └── reading_screen.dart   # 阅读页面
├── widgets/                  # 组件
│   ├── book_card.dart        # 书籍卡片
│   ├── audio_control_panel.dart  # 音频控制面板
│   ├── reading_progress_bar.dart # 阅读进度条
│   ├── empty_state.dart      # 空状态组件
│   └── custom_app_bar.dart   # 自定义AppBar
├── utils/                    # 工具类
│   ├── file_utils.dart       # 文件工具
│   ├── audio_utils.dart      # 音频工具
│   └── storage_utils.dart    # 存储工具
├── styles/                   # 样式
│   └── app_styles.dart       # 应用样式
└── constants/                # 常量
    └── app_constants.dart    # 应用常量
```

## 支持的文件格式

- PDF (.pdf)
- Word (.doc, .docx)
- HTML (.html, .htm)

## 权限说明

- **读取存储**: 用于打开本地文档
- **麦克风**: 用于语音识别功能
- **网络访问**: 用于加载在线内容

## 许可证

MIT License

## 开发说明

本项目支持Android和iOS平台，已针对Android和iOS进行适配优化。
