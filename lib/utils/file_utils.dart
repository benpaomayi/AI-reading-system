import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../models/book.dart';

/// 文件工具类
class FileUtils {
  /// 获取应用文档目录
  static Future<String> getAppDocumentsDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  /// 获取应用缓存目录
  static Future<String> getAppCacheDirectory() async {
    final directory = await getTemporaryDirectory();
    return directory.path;
  }

  /// 检查文件是否存在
  static Future<bool> fileExists(String path) async {
    return await File(path).exists();
  }

  /// 删除文件
  static Future<void> deleteFile(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// 从文件路径提取标题
  static String extractTitle(String path) {
    final file = File(path);
    final name = file.path.split(Platform.pathSeparator).last;
    // 移除扩展名
    return name.replaceAll(RegExp(r'\.[^.]+$'), '');
  }

  /// 从扩展名获取书籍格式
  static BookFormat getFormatFromExtension(String? extension) {
    if (extension == null) return BookFormat.txt;
    
    switch (extension.toLowerCase()) {
      case 'pdf':
        return BookFormat.pdf;
      case 'doc':
      case 'docx':
        return BookFormat.word;
      case 'html':
      case 'htm':
        return BookFormat.html;
      case 'epub':
        return BookFormat.epub;
      case 'txt':
      default:
        return BookFormat.txt;
    }
  }

  /// 生成唯一 ID
  static String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() + 
           DateTime.now().microsecond.toString();
  }

  /// 获取文件大小（格式化）
  static String getFileSize(String path) {
    try {
      final file = File(path);
      final bytes = file.lengthSync();
      
      if (bytes < 1024) {
        return '$bytes B';
      } else if (bytes < 1024 * 1024) {
        return '${(bytes / 1024).toStringAsFixed(1)} KB';
      } else if (bytes < 1024 * 1024) {
        return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
      } else {
        return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
      }
    } catch (e) {
      return '未知';
    }
  }

  /// 读取文件内容
  static Future<String?> readFileContent(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        return await file.readAsString();
      }
      return null;
    } catch (e) {
      debugPrint('读取文件失败：$e');
      return null;
    }
  }

  /// 获取文件扩展名
  static String? getFileExtension(String path) {
    final file = File(path);
    final name = file.path.split(Platform.pathSeparator).last;
    final parts = name.split('.');
    if (parts.length > 1) {
      return parts.last;
    }
    return null;
  }

  /// 清理 HTML 标签，提取纯文本
  static String stripHtmlTags(String html) {
    return html
        .replaceAll(RegExp(r'<script[^>]*>[\s\S]*?</script>'), ' ')
        .replaceAll(RegExp(r'<style[^>]*>[\s\S]*?</style>'), ' ')
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// 从 HTML 提取正文内容
  static String extractHtmlBody(String html) {
    final bodyMatch = RegExp(r'<body[^>]*>([\s\S]*?)</body>', caseSensitive: false).firstMatch(html);
    if (bodyMatch != null && bodyMatch.groupCount >= 1) {
      return bodyMatch.group(1) ?? html;
    }
    return html;
  }

  /// 分割文本为段落
  static List<String> splitIntoParagraphs(String text) {
    return text
        .split(RegExp(r'\n\s*\n'))
        .where((p) => p.trim().isNotEmpty)
        .toList();
  }

  /// 提取适合朗读的文本
  static String extractReadableText(String content, BookFormat format) {
    switch (format) {
      case BookFormat.html:
        final body = extractHtmlBody(content);
        return stripHtmlTags(body);
      case BookFormat.pdf:
      case BookFormat.word:
      case BookFormat.txt:
      case BookFormat.epub:
        return content;
    }
  }
}
