import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pdfx/pdfx.dart';
import '../models/book.dart';

class ReadingProvider with ChangeNotifier {
  Book? _currentBook;
  int _currentPage = 0;
  String _currentContent = '';
  String _pdfCurrentPageText = '';
  ReadingSettings _settings = const ReadingSettings();
  List<Bookmark> _bookmarks = [];
  bool _isLoading = false;

  Book? get currentBook => _currentBook;
  int get currentPage => _currentPage;
  String get currentContent => _currentContent;
  ReadingSettings get settings => _settings;
  List<Bookmark> get bookmarks => _bookmarks;
  bool get isLoading => _isLoading;
  String get pdfCurrentPageText => _pdfCurrentPageText;

  String get speechContent =>
      _pdfCurrentPageText.isNotEmpty ? _pdfCurrentPageText : _currentContent;

  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settingsJson = prefs.getString('reading_settings');
      if (settingsJson != null) {
        _settings = ReadingSettings.fromJson(jsonDecode(settingsJson));
      }
      notifyListeners();
    } catch (e) {
      debugPrint('加载阅读设置失败：$e');
    }
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('reading_settings', jsonEncode(_settings.toJson()));
    } catch (e) {
      debugPrint('保存阅读设置失败：$e');
    }
  }

  Future<void> updateSettings(ReadingSettings newSettings) async {
    _settings = newSettings;
    await _saveSettings();
    notifyListeners();
  }

  void setCurrentBook(Book book) {
    _currentBook = book;
    _currentPage = book.currentPage;
    notifyListeners();
  }

  void setCurrentPage(int page) {
    if (_currentBook != null) {
      _currentPage = page;
      final progress =
          ((page / _currentBook!.totalPages) * 100).clamp(0, 100).toInt();
      _currentBook = _currentBook!.copyWith(
        currentPage: page,
        readProgress: progress,
        lastRead: DateTime.now(),
      );
      notifyListeners();
    }
  }

  void setCurrentContent(String content) {
    _currentContent = content;
    notifyListeners();
  }

  Future<void> setPdfPageText(PdfDocument? document, int pageNumber) async {
    if (document == null ||
        pageNumber < 1 ||
        pageNumber > document.pagesCount) {
      _pdfCurrentPageText = '';
      notifyListeners();
      return;
    }

    // 直接设置朗读内容，不调用 getPage() 以避免阻塞
    _pdfCurrentPageText =
        '${_currentBook?.title ?? 'PDF文档'}，第 $pageNumber 页，共 ${document.pagesCount} 页。';

    debugPrint('PDF 页面 $pageNumber: 设置朗读内容');
    notifyListeners();
  }

  Future<void> addBookmark(
      String bookId, int pageNumber, String content, String note) async {
    final bookmark = Bookmark(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      bookId: bookId,
      pageNumber: pageNumber,
      content: content,
      note: note,
    );
    _bookmarks.add(bookmark);
    await _saveBookmarks();
    notifyListeners();
  }

  Future<void> removeBookmark(String bookmarkId) async {
    _bookmarks.removeWhere((b) => b.id == bookmarkId);
    await _saveBookmarks();
    notifyListeners();
  }

  List<Bookmark> getBookmarks(String bookId) {
    return _bookmarks.where((b) => b.bookId == bookId).toList();
  }

  Future<void> loadBookmarks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final bookmarksJson = prefs.getStringList('bookmarks') ?? [];
      _bookmarks = bookmarksJson
          .map((json) => Bookmark.fromJson(jsonDecode(json)))
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('加载书签失败：$e');
    }
  }

  Future<void> _saveBookmarks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final bookmarksJson =
          _bookmarks.map((b) => jsonEncode(b.toJson())).toList();
      await prefs.setStringList('bookmarks', bookmarksJson);
    } catch (e) {
      debugPrint('保存书签失败：$e');
    }
  }

  String getProgressText() {
    if (_currentBook == null || _currentBook!.totalPages == 0) {
      return '未开始';
    }
    final progress = _currentBook!.readProgress;
    return '已读 $progress% | 第 ${_currentPage}/${_currentBook!.totalPages} 页';
  }

  int getEstimatedRemainingMinutes() {
    if (_currentBook == null || _currentBook!.totalPages == 0) {
      return 0;
    }
    final remainingPages = _currentBook!.totalPages - _currentPage;
    return (remainingPages * 0.5).ceil();
  }
}
