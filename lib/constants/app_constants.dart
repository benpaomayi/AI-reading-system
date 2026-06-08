class AppConstants {
  static const String appName = '智能阅读器';
  static const String appVersion = '1.0.0';
  
  static const String emptyBookshelfTitle = '暂无书籍';
  static const String emptyBookshelfSubtitle = '点击下方按钮添加书籍';
  
  static const String emptyFavoritesTitle = '暂无收藏';
  static const String emptyFavoritesSubtitle = '收藏喜欢的书籍以便快速访问';
  
  static const String emptyRecentTitle = '暂无阅读记录';
  static const String emptyRecentSubtitle = '开始阅读以记录您的阅读历史';
  
  static const double audioSpeedMin = 0.5;
  static const double audioSpeedMax = 2.0;
  static const double audioSpeedDefault = 1.0;
  
  static const int maxBookTitleLength = 50;
  static const int maxAuthorNameLength = 20;
  
  static const String defaultCoverUrl = '';
  
  static const String sharedPrefBooksKey = 'books';
  static const String sharedPrefCurrentBookKey = 'current_book';
  static const String sharedPrefCurrentPageKey = 'current_page';
}
