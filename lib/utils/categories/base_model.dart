class CategoryData {
  final String emoji;
  final String categoryName;
  final int transactionCount;
  final double totalSpent;
  final double monthOverMonthChange; // e.g. 12.0 means +12% vs last month

  const CategoryData({
    required this.emoji,
    required this.categoryName,
    required this.transactionCount,
    required this.totalSpent,
    required this.monthOverMonthChange,
  });
}