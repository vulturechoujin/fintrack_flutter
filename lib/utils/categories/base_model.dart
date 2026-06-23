class CategoryData {
  final String categoryName;
  final int transactionCount;
  final double totalSpent;
  final double monthOverMonthChange;
  final List<double> monthlyTrend;

  const CategoryData({
    required this.categoryName,
    required this.transactionCount,
    required this.totalSpent,
    required this.monthOverMonthChange,
    required this.monthlyTrend,
  });
}