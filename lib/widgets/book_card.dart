import 'package:flutter/material.dart';
import '../models/book.dart';
import '../styles/app_styles.dart';

/// 书籍卡片组件
class BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const BookCard({
    super.key,
    required this.book,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppStyles.radiusLG),
          boxShadow: AppStyles.shadowLight,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 封面区域
            Expanded(
              child: _buildCover(),
            ),
            // 书籍信息
            _buildInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildCover() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppStyles.primaryGradient,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppStyles.radiusLG),
        ),
      ),
      child: Stack(
        children: [
          Center(
            child: Icon(
              _getFormatIcon(),
              size: 48,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          // 进度条
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: book.readProgress / 100,
                  backgroundColor: Colors.white.withOpacity(0.3),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  minHeight: 3,
                ),
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(
                    '${book.readProgress}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // 收藏标记
          if (book.isFavorite)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.favorite,
                  size: 14,
                  color: Colors.red,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfo() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 书名
          Text(
            book.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppStyles.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          // 作者
          Text(
            book.author,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: AppStyles.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getFormatIcon() {
    switch (book.format) {
      case BookFormat.pdf:
        return Icons.picture_as_pdf;
      case BookFormat.word:
        return Icons.description;
      case BookFormat.html:
        return Icons.language;
      case BookFormat.epub:
        return Icons.menu_book;
      case BookFormat.txt:
        return Icons.text_snippet;
    }
  }
}
