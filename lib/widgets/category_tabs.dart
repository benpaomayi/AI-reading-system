import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../models/book.dart';
import '../styles/app_styles.dart';

/// 分类标签组件
class CategoryTabs extends StatelessWidget {
  const CategoryTabs({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LibraryProvider>(
      builder: (context, provider, _) {
        return SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppStyles.spacingMD),
            children: [
              _buildTab(
                context,
                icon: Icons.library_books,
                label: '全部',
                category: BookCategory.all,
                count: provider.bookCount,
              ),
              _buildTab(
                context,
                icon: Icons.access_time,
                label: '最近',
                category: BookCategory.recent,
                count: provider.recentCount,
              ),
              _buildTab(
                context,
                icon: Icons.favorite,
                label: '收藏',
                category: BookCategory.favorite,
                count: provider.favoriteCount,
              ),
              _buildTab(
                context,
                icon: Icons.picture_as_pdf,
                label: 'PDF',
                category: BookCategory.pdf,
                count: provider.books.where((b) => b.format == BookFormat.pdf).length,
              ),
              _buildTab(
                context,
                icon: Icons.description,
                label: 'Word',
                category: BookCategory.word,
                count: provider.books.where((b) => b.format == BookFormat.word).length,
              ),
              _buildTab(
                context,
                icon: Icons.language,
                label: 'HTML',
                category: BookCategory.html,
                count: provider.books.where((b) => b.format == BookFormat.html).length,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTab(
    BuildContext context, {
    required IconData icon,
    required String label,
    required BookCategory category,
    required int count,
  }) {
    final isSelected = context.watch<LibraryProvider>().currentCategory == category;
    
    return Padding(
      padding: const EdgeInsets.only(right: AppStyles.spacingSM),
      child: FilterChip(
        selected: isSelected,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: isSelected ? Colors.white : AppStyles.textSecondary),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? Colors.white : AppStyles.textSecondary,
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white.withOpacity(0.2) : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count.toString(),
                  style: TextStyle(
                    fontSize: 11,
                    color: isSelected ? Colors.white : AppStyles.textSecondary,
                  ),
                ),
              ),
            ],
          ],
        ),
        onSelected: (selected) {
          context.read<LibraryProvider>().setCategory(category);
        },
        selectedColor: AppStyles.primaryColor,
        checkmarkColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }
}
