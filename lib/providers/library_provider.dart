import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import '../models/book.dart';
import '../utils/file_utils.dart';

/// 书籍库状态管理
class LibraryProvider with ChangeNotifier {
  List<Book> _books = [];
  BookCategory _currentCategory = BookCategory.all;
  bool _isLoading = false;
  String _searchQuery = '';

  List<Book> get books => _filteredBooks;
  BookCategory get currentCategory => _currentCategory;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;

  /// 获取过滤后的书籍列表
  List<Book> get _filteredBooks {
    var result = _books;

    // 按分类过滤
    switch (_currentCategory) {
      case BookCategory.recent:
        result = result
            .where((book) =>
                DateTime.now().difference(book.lastRead).inDays <= 7)
            .toList();
        break;
      case BookCategory.favorite:
        result = result.where((book) => book.isFavorite).toList();
        break;
      case BookCategory.pdf:
        result = result.where((book) => book.format == BookFormat.pdf).toList();
        break;
      case BookCategory.word:
        result =
            result.where((book) => book.format == BookFormat.word).toList();
        break;
      case BookCategory.html:
        result =
            result.where((book) => book.format == BookFormat.html).toList();
        break;
      case BookCategory.all:
        break;
    }

    // 按搜索查询过滤
    if (_searchQuery.isNotEmpty) {
      result = result
          .where((book) =>
              book.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              book.author.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    // 按最近阅读时间排序
    result.sort((a, b) => b.lastRead.compareTo(a.lastRead));
    return result;
  }

  /// 加载书籍列表
  Future<void> loadBooks() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final booksJson = prefs.getStringList('library_books') ?? [];
      _books = booksJson.map((json) => Book.fromJson(jsonDecode(json))).toList();
    } catch (e) {
      debugPrint('加载书籍列表失败：$e');
      _books = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  /// 保存书籍列表
  Future<void> _saveBooks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final booksJson = _books.map((book) => jsonEncode(book.toJson())).toList();
      await prefs.setStringList('library_books', booksJson);
    } catch (e) {
      debugPrint('保存书籍列表失败：$e');
    }
  }

  /// 添加书籍
  Future<void> addBook(Book book) async {
    _books.add(book);
    await _saveBooks();
    notifyListeners();
  }

  /// 添加多本书籍
  Future<void> addBooks(List<Book> books) async {
    _books.addAll(books);
    await _saveBooks();
    notifyListeners();
  }

  /// 更新书籍
  Future<void> updateBook(Book book) async {
    final index = _books.indexWhere((b) => b.id == book.id);
    if (index != -1) {
      _books[index] = book;
      await _saveBooks();
      notifyListeners();
    }
  }

  /// 删除书籍
  Future<void> removeBook(String bookId) async {
    _books.removeWhere((book) => book.id == bookId);
    await _saveBooks();
    notifyListeners();
  }

  /// 切换收藏状态
  Future<void> toggleFavorite(String bookId) async {
    final index = _books.indexWhere((book) => book.id == bookId);
    if (index != -1) {
      _books[index] = _books[index].copyWith(isFavorite: !_books[index].isFavorite);
      await _saveBooks();
      notifyListeners();
    }
  }

  /// 设置分类
  void setCategory(BookCategory category) {
    _currentCategory = category;
    notifyListeners();
  }

  /// 设置搜索查询
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// 从文件选择器导入书籍
  Future<void> importBooks() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'html', 'htm', 'txt'],
      );

      if (result != null && result.files.isNotEmpty) {
        for (var file in result.files) {
          if (file.path != null) {
            final book = await _createBookFromFile(file);
            if (book != null) {
              // 检查是否已存在
              final exists = _books.any((b) => b.path == book.path);
              if (!exists) {
                await addBook(book);
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint('导入书籍失败：$e');
    }
  }

  /// 从文件创建书籍对象
  Future<Book?> _createBookFromFile(PlatformFile file) async {
    final path = file.path;
    if (path == null) return null;

    final format = FileUtils.getFormatFromExtension(file.extension);
    final title = FileUtils.extractTitle(path);
    final id = FileUtils.generateId();

    return Book(
      id: id,
      title: title,
      author: '未知作者',
      path: path,
      format: format,
      addedDate: DateTime.now(),
    );
  }

  /// 获取书籍数量
  int get bookCount => _books.length;

  /// 获取收藏书籍数量
  int get favoriteCount => _books.where((b) => b.isFavorite).length;

  /// 获取最近阅读书籍数量
  int get recentCount =>
      _books.where((b) => DateTime.now().difference(b.lastRead).inDays <= 7).length;
}
