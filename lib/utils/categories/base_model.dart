class CategoryData {
  final String emoji;
  final String categoryName;
  final int transactionCount;
  final double totalSpent;
  final double monthOverMonthChange; // e.g. 12.0 means +12% vs last month
  final List<double> monthlyTrend;   // e.g. [120, 180, 342] — last 3 months oldest to newest

  const CategoryData({
    required this.emoji,
    required this.categoryName,
    required this.transactionCount,
    required this.totalSpent,
    required this.monthOverMonthChange,
    required this.monthlyTrend,
  });
}