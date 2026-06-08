/// 书籍类型枚举
enum BookFormat {
  pdf,
  word,
  html,
  epub,
  txt,
}

/// 书籍分类
enum BookCategory {
  all,
  recent,
  favorite,
  pdf,
  word,
  html,
}

/// 书籍模型
class Book {
  final String id;
  final String title;
  final String author;
  final String path;
  final BookFormat format;
  final String coverUrl;
  final int readProgress; // 阅读进度百分比 0-100
  final int currentPage;
  final int totalPages;
  final DateTime lastRead;
  final DateTime addedDate;
  final bool isFavorite;
  final int readDuration; // 阅读时长（秒）
  final String description;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.path,
    required this.format,
    this.coverUrl = '',
    this.readProgress = 0,
    this.currentPage = 0,
    this.totalPages = 0,
    DateTime? lastRead,
    DateTime? addedDate,
    this.isFavorite = false,
    this.readDuration = 0,
    this.description = '',
  })  : lastRead = lastRead ?? DateTime.now(),
        addedDate = addedDate ?? DateTime.now();

  /// 从 JSON 创建
  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      author: json['author'] ?? '未知作者',
      path: json['path'] ?? '',
      format: BookFormat.values.firstWhere(
        (e) => e.name == json['format'],
        orElse: () => BookFormat.txt,
      ),
      coverUrl: json['coverUrl'] ?? '',
      readProgress: json['readProgress'] ?? 0,
      currentPage: json['currentPage'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
      lastRead: json['lastRead'] != null
          ? DateTime.parse(json['lastRead'])
          : DateTime.now(),
      addedDate: json['addedDate'] != null
          ? DateTime.parse(json['addedDate'])
          : DateTime.now(),
      isFavorite: json['isFavorite'] ?? false,
      readDuration: json['readDuration'] ?? 0,
      description: json['description'] ?? '',
    );
  }

  /// 转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'path': path,
      'format': format.name,
      'coverUrl': coverUrl,
      'readProgress': readProgress,
      'currentPage': currentPage,
      'totalPages': totalPages,
      'lastRead': lastRead.toIso8601String(),
      'addedDate': addedDate.toIso8601String(),
      'isFavorite': isFavorite,
      'readDuration': readDuration,
      'description': description,
    };
  }

  /// 复制并修改
  Book copyWith({
    String? id,
    String? title,
    String? author,
    String? path,
    BookFormat? format,
    String? coverUrl,
    int? readProgress,
    int? currentPage,
    int? totalPages,
    DateTime? lastRead,
    DateTime? addedDate,
    bool? isFavorite,
    int? readDuration,
    String? description,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      path: path ?? this.path,
      format: format ?? this.format,
      coverUrl: coverUrl ?? this.coverUrl,
      readProgress: readProgress ?? this.readProgress,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      lastRead: lastRead ?? this.lastRead,
      addedDate: addedDate ?? this.addedDate,
      isFavorite: isFavorite ?? this.isFavorite,
      readDuration: readDuration ?? this.readDuration,
      description: description ?? this.description,
    );
  }

  /// 获取格式显示名称
  String get formatName {
    switch (format) {
      case BookFormat.pdf:
        return 'PDF';
      case BookFormat.word:
        return 'Word';
      case BookFormat.html:
        return 'HTML';
      case BookFormat.epub:
        return 'EPUB';
      case BookFormat.txt:
        return 'TXT';
    }
  }

  /// 获取格式图标
  String get formatIcon {
    switch (format) {
      case BookFormat.pdf:
        return 'picture_as_pdf';
      case BookFormat.word:
        return 'description';
      case BookFormat.html:
        return 'language';
      case BookFormat.epub:
        return 'menu_book';
      case BookFormat.txt:
        return 'text_snippet';
    }
  }

  /// 获取阅读进度字符串
  String get progressText {
    if (totalPages == 0) return '未开始';
    return '第 $currentPage/$totalPages 页';
  }

  /// 获取阅读时长字符串
  String get durationText {
    final hours = readDuration ~/ 3600;
    final minutes = (readDuration % 3600) ~/ 60;
    if (hours > 0) {
      return '${hours}小时${minutes}分钟';
    } else if (minutes > 0) {
      return '${minutes}分钟';
    } else {
      return '少于 1 分钟';
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Book && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// 书签模型
class Bookmark {
  final String id;
  final String bookId;
  final int pageNumber;
  final String content;
  final String note;
  final DateTime createdAt;

  Bookmark({
    required this.id,
    required this.bookId,
    required this.pageNumber,
    this.content = '',
    this.note = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Bookmark.fromJson(Map<String, dynamic> json) {
    return Bookmark(
      id: json['id'] ?? '',
      bookId: json['bookId'] ?? '',
      pageNumber: json['pageNumber'] ?? 0,
      content: json['content'] ?? '',
      note: json['note'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookId': bookId,
      'pageNumber': pageNumber,
      'content': content,
      'note': note,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Bookmark copyWith({
    String? id,
    String? bookId,
    int? pageNumber,
    String? content,
    String? note,
    DateTime? createdAt,
  }) {
    return Bookmark(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      pageNumber: pageNumber ?? this.pageNumber,
      content: content ?? this.content,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// 阅读设置模型
class ReadingSettings {
  final double fontSize;
  final String fontFamily;
  final String themeMode; // light, dark, sepia
  final double brightness;
  final double lineSpacing;
  final bool keepScreenOn;
  final double ttsSpeed;
  final String ttsVoice;

  const ReadingSettings({
    this.fontSize = 16.0,
    this.fontFamily = 'System',
    this.themeMode = 'light',
    this.brightness = 1.0,
    this.lineSpacing = 1.5,
    this.keepScreenOn = true,
    this.ttsSpeed = 1.0,
    this.ttsVoice = 'default',
  });

  Map<String, dynamic> toJson() {
    return {
      'fontSize': fontSize,
      'fontFamily': fontFamily,
      'themeMode': themeMode,
      'brightness': brightness,
      'lineSpacing': lineSpacing,
      'keepScreenOn': keepScreenOn,
      'ttsSpeed': ttsSpeed,
      'ttsVoice': ttsVoice,
    };
  }

  factory ReadingSettings.fromJson(Map<String, dynamic> json) {
    return ReadingSettings(
      fontSize: (json['fontSize'] ?? 16.0).toDouble(),
      fontFamily: json['fontFamily'] ?? 'System',
      themeMode: json['themeMode'] ?? 'light',
      brightness: (json['brightness'] ?? 1.0).toDouble(),
      lineSpacing: (json['lineSpacing'] ?? 1.5).toDouble(),
      keepScreenOn: json['keepScreenOn'] ?? true,
      ttsSpeed: (json['ttsSpeed'] ?? 1.0).toDouble(),
      ttsVoice: json['ttsVoice'] ?? 'default',
    );
  }

  ReadingSettings copyWith({
    double? fontSize,
    String? fontFamily,
    String? themeMode,
    double? brightness,
    double? lineSpacing,
    bool? keepScreenOn,
    double? ttsSpeed,
    String? ttsVoice,
  }) {
    return ReadingSettings(
      fontSize: fontSize ?? this.fontSize,
      fontFamily: fontFamily ?? this.fontFamily,
      themeMode: themeMode ?? this.themeMode,
      brightness: brightness ?? this.brightness,
      lineSpacing: lineSpacing ?? this.lineSpacing,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
      ttsSpeed: ttsSpeed ?? this.ttsSpeed,
      ttsVoice: ttsVoice ?? this.ttsVoice,
    );
  }
}
