# 智能阅读器 - 项目说明

一个类似微信读书的精美阅读 APP，支持 PDF、Word、HTML 等多种格式阅读和语音朗读功能。

## 功能特点

### 📚 多格式支持
- **PDF** - 完整 PDF 阅读支持，支持缩放、翻页
- **Word** - 支持 .doc、.docx 格式
- **HTML** - 支持 .html、.htm 网页文件
- **TXT** - 纯文本文件支持
- **EPUB** - 电子书格式支持

### 🔊 语音朗读
- 支持文本转语音（TTS）
- 可调节语速（0.5x - 2.0x）
- 播放/暂停控制
- 支持中文语音

### 🎨 精美界面
- 紫色渐变主题设计
- 流畅动画效果
- 卡片式布局
- 响应式设计

### 📖 阅读功能
- 阅读进度自动保存
- 书签功能
- 字体大小调节（12-24）
- 行间距调节
- 主题切换（明亮/深色/护眼）

### 📊 书架管理
- 书籍分类（全部/最近/收藏/PDF/Word/HTML）
- 搜索功能
- 收藏功能
- 阅读统计

## 技术栈

- **框架**: Flutter 3.19.6
- **语言**: Dart
- **状态管理**: Provider
- **本地存储**: SharedPreferences
- **PDF 阅读**: pdfx
- **HTML 渲染**: flutter_html
- **语音合成**: flutter_tts
- **文件选择**: file_picker
- **权限管理**: permission_handler

## 项目结构

```
lib/
├── main.dart                 # 应用入口
├── models/                   # 数据模型
│   └── book.dart            # 书籍、书签、设置模型
├── providers/               # 状态管理
│   ├── library_provider.dart  # 书架管理
│   ├── reading_provider.dart  # 阅读状态
│   └── audio_provider.dart    # 语音朗读
├── screens/                 # 页面
│   ├── home_screen.dart      # 书架首页
│   └── reading_screen.dart   # 阅读页面
├── widgets/                 # 组件
│   ├── book_card.dart           # 书籍卡片
│   ├── category_tabs.dart       # 分类标签
│   ├── empty_state.dart         # 空状态
│   ├── audio_control_panel.dart # 朗读控制面板
│   └── reading_settings_panel.dart # 阅读设置
├── utils/                   # 工具类
│   └── file_utils.dart       # 文件工具
└── styles/                  # 样式
    └── app_styles.dart       # 应用样式
```

## 安装步骤

### 1. 环境要求
- Flutter SDK 3.0+
- Android SDK 21+
- Java 11+

### 2. 获取依赖
```bash
flutter pub get
```

### 3. 运行应用
```bash
flutter run
```

### 4. 构建 APK
```bash
flutter build apk --release
```

构建后的 APK 位置：
```
build/app/outputs/flutter-apk/app-release.apk
```

## 权限说明

应用需要以下权限：
- **存储访问** - 读取和保存书籍文件
- **网络访问** - 加载在线内容
- **录音** - 语音功能（可选）

## 使用说明

### 添加书籍
1. 点击右上角的"+"按钮
2. 选择要添加的书籍文件（PDF/Word/HTML/TXT）
3. 书籍会自动添加到书架

### 开始阅读
1. 在书架上点击书籍卡片
2. 进入阅读页面
3. 滑动翻页或点击屏幕控制

### 语音朗读
1. 阅读页面点击顶部工具栏的 TTS 图标
2. 使用控制面板调节语速
3. 点击播放按钮开始朗读

### 添加书签
1. 阅读页面点击顶部工具栏的书签图标
2. 书签会自动保存当前页码

### 调节设置
1. 阅读页面点击顶部工具栏的设置图标
2. 调节字体大小、行间距、主题等

## 常见问题

### Q: 如何导入书籍？
A: 点击书架首页右上角的"+"按钮，选择书籍文件即可。

### Q: 阅读进度会保存吗？
A: 是的，阅读进度会自动保存，下次打开书籍会从上次离开的位置继续。

### Q: 支持哪些语音？
A: 默认支持系统自带的中文语音引擎，具体可用语音取决于设备。

## 开发说明

### 添加新的书籍格式
1. 在 `lib/models/book.dart` 的 `BookFormat` 枚举中添加新格式
2. 在 `lib/utils/file_utils.dart` 中添加格式解析逻辑
3. 在 `lib/screens/reading_screen.dart` 中添加对应的阅读器

### 修改主题颜色
编辑 `lib/styles/app_styles.dart` 中的颜色定义。

## 许可证

MIT License

## 版本历史

### v1.0.0 (2024-05)
- 初始版本
- 支持 PDF/Word/HTML/TXT 阅读
- 语音朗读功能
- 书架管理
- 阅读设置
