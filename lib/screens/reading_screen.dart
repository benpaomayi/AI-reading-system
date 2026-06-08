import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pdfx/pdfx.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:animate_do/animate_do.dart';
import '../models/book.dart';
import '../providers/reading_provider.dart';
import '../providers/audio_provider.dart';
import '../providers/library_provider.dart';
import '../styles/app_styles.dart';
import '../widgets/audio_control_panel.dart';
import '../widgets/reading_settings_panel.dart';
import '../utils/file_utils.dart';

class ReadingScreen extends StatefulWidget {
  const ReadingScreen({super.key});

  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen>
    with SingleTickerProviderStateMixin {
  PdfController? _pdfController;
  PdfDocument? _pdfDocument;
  int _currentPage = 1;
  int _totalPages = 0;
  bool _isLoading = true;
  bool _isPdfReady = false;
  String? _error;
  String? _htmlContent;
  late AnimationController _animationController;

  bool _showControls = false;
  bool _showFloatingMenu = false;
  bool _isButtonPressed = false;

  // 按钮位置管理
  double _buttonLeft = 0.0;
  double _buttonBottom = 80.0;
  bool _isDragging = false;
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _loadBook();
  }

  Future<void> _loadBook() async {
    final readingProvider = context.read<ReadingProvider>();
    final book = readingProvider.currentBook;

    if (book == null) {
      setState(() {
        _error = '未找到书籍';
        _isLoading = false;
      });
      return;
    }

    try {
      switch (book.format) {
        case BookFormat.pdf:
          await _loadPdf(book);
          break;
        case BookFormat.html:
          await _loadHtml(book);
          break;
        case BookFormat.word:
        case BookFormat.txt:
        case BookFormat.epub:
          await _loadText(book);
          break;
      }
    } catch (e) {
      debugPrint('加载书籍错误：$e');
      setState(() {
        _error = '加载失败：$e';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadPdf(Book book) async {
    try {
      debugPrint('=== PDF 加载开始 ===');
      debugPrint('书籍路径：${book.path}');

      final file = File(book.path);
      if (!await file.exists()) {
        debugPrint('文件不存在：${book.path}');
        setState(() {
          _error = '文件不存在：${book.path}';
          _isLoading = false;
        });
        return;
      }

      final fileSize = await file.length();
      debugPrint('文件存在，大小：$fileSize bytes');

      _currentPage = book.currentPage > 0 ? book.currentPage : 1;
      debugPrint('初始页码：$_currentPage');

      debugPrint('正在创建 PdfController...');
      _pdfController = PdfController(
        document: PdfDocument.openFile(book.path),
        initialPage: _currentPage,
      );

      debugPrint('等待 PDF 文档加载...');
      _pdfDocument = await _pdfController!.document;
      debugPrint('PDF 文档加载成功');

      _totalPages = _pdfDocument!.pagesCount;
      _currentPage = _currentPage.clamp(1, _totalPages);
      debugPrint('PDF 总页数：$_totalPages');
      debugPrint('当前页：$_currentPage');

      debugPrint('PDF 加载成功！');

      final readingProvider = context.read<ReadingProvider>();
      final libraryProvider = context.read<LibraryProvider>();
      final updatedBook = book.copyWith(
        totalPages: _totalPages,
        lastRead: DateTime.now(),
      );
      libraryProvider.updateBook(updatedBook);
      readingProvider.setCurrentBook(updatedBook);
      readingProvider.setPdfPageText(_pdfDocument, _currentPage);

      setState(() {
        _isLoading = false;
        _isPdfReady = true;
      });

      debugPrint('=== PDF 加载完成 ===');
      _animationController.forward();
    } catch (e, stackTrace) {
      debugPrint('=== PDF 加载失败 ===');
      debugPrint('错误：$e');
      debugPrint('堆栈跟踪：$stackTrace');
      setState(() {
        _error = 'PDF 加载失败：$e\n路径：${book.path}';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadHtml(Book book) async {
    final content = await FileUtils.readFileContent(book.path);
    setState(() {
      _htmlContent = content ?? '<h1>加载失败</h1>';
      _totalPages = 1;
      _currentPage = 1;
      _isLoading = false;
    });
    if (content != null) {
      context
          .read<ReadingProvider>()
          .setCurrentContent(_extractTextFromHtml(content));
    }
    _animationController.forward();
  }

  Future<void> _loadText(Book book) async {
    final content = await FileUtils.readFileContent(book.path);
    setState(() {
      _htmlContent = content != null
          ? '<div style="font-size: 18px; line-height: 1.8;">${content.replaceAll('\n', '<br>')}</div>'
          : '<h1>加载失败</h1>';
      _totalPages = 1;
      _currentPage = 1;
      _isLoading = false;
    });
    if (content != null) {
      context.read<ReadingProvider>().setCurrentContent(content);
    }
    _animationController.forward();
  }

  String _extractTextFromHtml(String html) {
    final text = html.replaceAll(RegExp(r'<[^>]*>'), '');
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<ReadingProvider>().settings;
    Color backgroundColor;
    Color textColor;

    switch (settings.themeMode) {
      case 'dark':
        backgroundColor = const Color(0xFF1A1A2E);
        textColor = Colors.white;
        break;
      case 'sepia':
        backgroundColor = const Color(0xFFF5E6D3);
        textColor = const Color(0xFF5C4033);
        break;
      default:
        backgroundColor = AppStyles.backgroundColor;
        textColor = AppStyles.textPrimary;
    }

    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) {
        if (!didPop) {
          _onBackPress();
        }
      },
      child: Scaffold(
        body: Container(
          color: backgroundColor,
          child: Stack(
            children: [
              _buildContent(textColor),
              _buildAudioPanel(),
              _buildPageIndicator(),
              _buildDraggableFloatingButton(),
              _buildFloatingMenu(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(Color textColor) {
    if (_isLoading) {
      return _buildLoadingView();
    }

    if (_error != null) {
      return _buildErrorView();
    }

    final book = context.watch<ReadingProvider>().currentBook;

    if (book?.format == BookFormat.pdf &&
        _isPdfReady &&
        _pdfController != null) {
      return FadeIn(
        duration: const Duration(milliseconds: 500),
        child: _buildPdfViewer(),
      );
    } else if (book?.format != BookFormat.pdf) {
      return FadeIn(
        duration: const Duration(milliseconds: 500),
        child: _buildHtmlViewer(textColor),
      );
    } else {
      return _buildLoadingView();
    }
  }

  Widget _buildLoadingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FadeInDown(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppStyles.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppStyles.primaryColor.withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.menu_book,
                size: 64,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 32),
          FadeInUp(
            child: Column(
              children: [
                const Text(
                  '正在加载书籍...',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppStyles.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: 200,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: const LinearProgressIndicator(
                      backgroundColor: Colors.grey,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppStyles.primaryColor,
                      ),
                      minHeight: 6,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '加载中...',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppStyles.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: FadeIn(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red.shade400,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _error!,
              style: const TextStyle(
                fontSize: 16,
                color: AppStyles.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _loadBook(),
              icon: const Icon(Icons.refresh),
              label: const Text('重试'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppStyles.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppStyles.radiusMD),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPdfViewer() {
    final settings = context.watch<ReadingProvider>().settings;
    Color pdfBackgroundColor;

    switch (settings.themeMode) {
      case 'dark':
        pdfBackgroundColor = const Color(0xFF1A1A2E);
        break;
      case 'sepia':
        pdfBackgroundColor = const Color(0xFFF5E6D3);
        break;
      default:
        pdfBackgroundColor = Colors.white;
    }

    return SafeArea(
      child: Container(
        color: pdfBackgroundColor,
        child: PdfView(
          key: ValueKey('pdf_view_$_totalPages'),
          controller: _pdfController!,
          onPageChanged: (page) {
            setState(() {
              _currentPage = page;
            });
            _updateProgress(page);
          },
          onDocumentLoaded: (document) {
            debugPrint('PDF 文档加载完成，共 ${document.pagesCount} 页');
          },
          onDocumentError: (error) {
            debugPrint('PDF 文档加载错误：$error');
            setState(() {
              _error = 'PDF 加载失败：$error';
            });
          },
          scrollDirection: Axis.vertical,
          builders: PdfViewBuilders<DefaultBuilderOptions>(
            options: const DefaultBuilderOptions(),
            documentLoaderBuilder: (_) => const Center(
              child: CircularProgressIndicator(),
            ),
            pageLoaderBuilder: (_) => const Center(
              child: CircularProgressIndicator(),
            ),
            errorBuilder: (_, error) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('PDF 加载失败: $error'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHtmlViewer(Color textColor) {
    final settings = context.watch<ReadingProvider>().settings;

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppStyles.radiusLG),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Html(
            data: _htmlContent ?? '',
            style: {
              "body": Style(
                fontSize: FontSize(settings.fontSize),
                fontFamily: settings.fontFamily,
                lineHeight: LineHeight(settings.lineSpacing),
                color: textColor,
              ),
              "p": Style(
                margin: Margins.all(16),
              ),
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDraggableFloatingButton() {
    final size = MediaQuery.of(context).size;

    // 初始化按钮位置到屏幕中央底部
    if (!_hasInitialized) {
      _hasInitialized = true;
      _buttonLeft = size.width / 2 - 28;
    }

    return RepaintBoundary(
      child: Positioned(
        left: _buttonLeft,
        bottom: _buttonBottom,
        child: GestureDetector(
          onPanStart: (details) {
            _isDragging = true;
          },
          onPanUpdate: (details) {
            if (_isDragging) {
              setState(() {
                final size = MediaQuery.of(context).size;
                _buttonLeft = (_buttonLeft + details.delta.dx)
                    .clamp(0.0, size.width - 56);
                _buttonBottom = (_buttonBottom - details.delta.dy)
                    .clamp(20.0, size.height - 100);
              });
            }
          },
          onPanEnd: (details) {
            _isDragging = false;
          },
          onTap: () {
            if (!_isDragging) {
              setState(() {
                _isButtonPressed = !_isButtonPressed;
                _showFloatingMenu = !_showFloatingMenu;
              });
              Future.delayed(const Duration(seconds: 2), () {
                if (mounted) {
                  setState(() {
                    _isButtonPressed = false;
                  });
                }
              });
            }
          },
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: _isButtonPressed
                  ? AppStyles.primaryGradient
                  : LinearGradient(
                      colors: [
                        AppStyles.primaryColor.withOpacity(0.5),
                        AppStyles.primaryColor.withOpacity(0.3),
                      ],
                    ),
              boxShadow: [
                BoxShadow(
                  color: AppStyles.primaryColor.withOpacity(0.2),
                  blurRadius: 8,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Center(
              child: Icon(
                _showFloatingMenu ? Icons.close : Icons.more_horiz,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPageIndicator() {
    final book = context.watch<ReadingProvider>().currentBook;
    if (book?.format != BookFormat.pdf) {
      return const SizedBox.shrink();
    }

    return Positioned(
      left: 20,
      bottom: 40,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.menu_book,
              color: AppStyles.primaryColor,
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(
              '$_currentPage / $_totalPages',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingMenu() {
    if (!_showFloatingMenu) {
      return const SizedBox.shrink();
    }

    // 确保菜单显示在按钮上方，不超出屏幕
    final menuHeight = 240.0;
    final menuWidth = 200.0;
    final buttonCenterX = _buttonLeft + 28; // 按钮中心X坐标
    final left = buttonCenterX - (menuWidth / 2); // 菜单水平居中对齐按钮
    final bottom = _buttonBottom + 56 + 10; // 菜单在按钮上方

    return Positioned(
      left:
          left.clamp(10.0, MediaQuery.of(context).size.width - menuWidth - 10),
      bottom: bottom,
      child: FadeInUp(
        duration: const Duration(milliseconds: 300),
        child: Container(
          width: menuWidth,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.9),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 25,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildMenuItem(
                icon: Icons.arrow_back_ios_new,
                label: '返回书架',
                onTap: () {
                  _onBackPress();
                },
              ),
              const SizedBox(height: 4),
              _buildMenuItem(
                icon: Icons.bookmark_border,
                label: '添加书签',
                onTap: () {
                  _addBookmark();
                  setState(() {
                    _showFloatingMenu = false;
                  });
                },
              ),
              const SizedBox(height: 4),
              _buildMenuItem(
                icon: Icons.record_voice_over,
                label: '语音朗读',
                onTap: () {
                  _toggleAudioPanel();
                  setState(() {
                    _showFloatingMenu = false;
                  });
                },
              ),
              const SizedBox(height: 4),
              _buildMenuItem(
                icon: Icons.settings,
                label: '阅读设置',
                onTap: () {
                  _showSettings();
                  setState(() {
                    _showFloatingMenu = false;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(
                icon,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAudioPanel() {
    return Positioned(
      bottom: _showControls ? 120 : -250,
      left: 0,
      right: 0,
      child: FadeInUp(
        duration: const Duration(milliseconds: 400),
        child: const AudioControlPanel(),
      ),
    );
  }

  void _updateProgress(int page) {
    final readingProvider = context.read<ReadingProvider>();
    final book = readingProvider.currentBook;
    if (book != null) {
      readingProvider.setCurrentPage(page);

      if (_pdfDocument != null) {
        readingProvider.setPdfPageText(_pdfDocument, page);
      }

      final updatedBook = book.copyWith(
        currentPage: page,
        totalPages: _totalPages,
        readProgress: ((page / _totalPages) * 100).clamp(0, 100).toInt(),
        lastRead: DateTime.now(),
      );
      context.read<LibraryProvider>().updateBook(updatedBook);
    }
  }

  void _goToPage(int page) {
    if (page < 1 || page > _totalPages) return;

    _updateProgress(page);

    if (_pdfController != null) {
      _pdfController!.animateToPage(
        page,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _onBackPress() async {
    final audioProvider = context.read<AudioProvider>();
    if (audioProvider.isSpeaking) {
      await audioProvider.stop();
    }
    if (mounted) {
      Navigator.pop(context);
    }
  }

  void _toggleAudioPanel() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  void _addBookmark() {
    final readingProvider = context.read<ReadingProvider>();
    final book = readingProvider.currentBook;

    if (book == null) return;

    readingProvider.addBookmark(
      book.id,
      _currentPage,
      '第 $_currentPage 页',
      '',
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.bookmark, color: Colors.white),
              const SizedBox(width: 8),
              const Text('已添加书签'),
            ],
          ),
          backgroundColor: AppStyles.primaryColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppStyles.radiusMD),
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void _showSettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ReadingSettingsPanel(),
    );
  }

  @override
  void dispose() {
    _pdfController?.dispose();
    _pdfDocument?.close();
    _animationController.dispose();
    super.dispose();
  }
}
