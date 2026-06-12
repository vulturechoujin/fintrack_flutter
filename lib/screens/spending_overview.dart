import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key});
  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  String _selectedPeriod = 'weekly';
  // ── [BACKEND] Replace these hardcoded maps with data fetched from the API.
  // Expected endpoint: GET /transactions/summary?period=daily|weekly|monthly
  // Expected response shape:
  // {
  //   "daily":   [8, 22, 45, 18, 62, 35, 12],   // 7 values, one per time bucket
  //   "weekly":  [25, 70, 30, 85, 50, 20, 65],  // 7 values, Mon–Sun
  //   "monthly": [210, 340, 180, 290]            // 4 values, one per week
  // }
  // Initialise as empty lists and populate in initState() via an async fetch.
  final Map<String, List<double>> _spendingData = {
    'daily': [8, 22, 45, 18, 62, 35, 12],
    'weekly': [25, 70, 30, 85, 50, 20, 65],
    'monthly': [210, 340, 180, 290],
  };

  final Map<String, List<String>> _periodLabels = {
    'daily': ['6am', '9am', '12pm', '3pm', '6pm', '9pm', '12am'],
    'weekly': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
    'monthly': ['W1', 'W2', 'W3', 'W4'],
  };

  // ── [BACKEND] Replace with data from GET /transactions/income-vs-spending?year=2025
  // Response shape: { "income": [...], "spending": [...] } — 12 values each, Jan–Dec
  final List<double> _incomeData = [
    2400,
    2450,
    2400,
    2500,
    2480,
    2520,
    2500,
    2550,
    2600,
    2580,
    2500,
    2450,
  ];
  final List<double> _lineSpendingData = [
    1900,
    2100,
    1950,
    2050,
    2200,
    2400,
    2100,
    1800,
    2300,
    2600,
    2200,
    1600,
  ];

  static const _monthLabels = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  List<double> get _activeData => _spendingData[_selectedPeriod]!;
  List<String> get _activeLabels => _periodLabels[_selectedPeriod]!;
  double get _maxY => _activeData.reduce((a, b) => a > b ? a : b) * 1.25;

  double get _lineMinY {
    final all = [..._incomeData, ..._lineSpendingData];
    final min = all.reduce((a, b) => a < b ? a : b);
    return (min * 0.9).floorToDouble();
  }

  double get _lineMaxY {
    final all = [..._incomeData, ..._lineSpendingData];
    final max = all.reduce((a, b) => a > b ? a : b);
    return (max * 1.1).ceilToDouble();
  }

  String get _periodLabel {
    switch (_selectedPeriod) {
      case 'daily':
        return 'Today';
      case 'weekly':
        return 'This Week';
      case 'monthly':
        return 'This Month';
      default:
        return 'This Week';
    }
  }

  void _showPeriodPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'View by',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            ...['daily', 'weekly', 'monthly'].map((period) {
              final isSelected = _selectedPeriod == period;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  period[0].toUpperCase() + period.substring(1),
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                    color: isSelected ? AppColors.primary : null,
                  ),
                ),
                trailing: isSelected
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  setState(() => _selectedPeriod = period);
                  Navigator.pop(context);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // ── Blue header ──────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(24, top + 20, 24, 24),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Back button
                    GestureDetector(
                      onTap: () => Navigator.maybePop(context),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),

                    // Title
                    const Text(
                      'Spending Overview',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    // Avatar
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.16),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Balance',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // ── [BACKEND] Replace with: Text('\$${balance.toStringAsFixed(2)}')
                      // Source: GET /accounts/summary → field: "balance"
                      const Text(
                        r'$4,250.00',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.32),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Income',
                                    style: TextStyle(
                                      color: AppColors.income,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  // ── [BACKEND] Replace with: Text('\$${totalIncome.toStringAsFixed(2)}')
                                  // Source: GET /accounts/summary → field: "total_income"
                                  Text(
                                    r'$4,450.00',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.32),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Expenses',
                                    style: TextStyle(
                                      color: AppColors.expense,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  // ── [BACKEND] Replace with: Text('\$${totalExpenses.toStringAsFixed(2)}')
                                  // Source: GET /accounts/summary → field: "total_expenses"
                                  Text(
                                    r'$1,202.40',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── bar chart ───────────────────────────────────────
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Spending Overview',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => _showPeriodPicker(context),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        _periodLabel,
                                        style: const TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.keyboard_arrow_down,
                                        color: AppColors.primary,
                                        size: 16,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 160,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
                            child: BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                maxY: _maxY,
                                barTouchData: BarTouchData(enabled: false),
                                titlesData: FlTitlesData(
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  leftTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 24,
                                      getTitlesWidget: (value, meta) {
                                        final idx = value.toInt();
                                        if (idx >= 0 &&
                                            idx < _activeLabels.length) {
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              top: 6,
                                            ),
                                            child: Text(
                                              _activeLabels[idx],
                                              style: const TextStyle(
                                                color: Colors.grey,
                                                fontSize: 11,
                                              ),
                                            ),
                                          );
                                        }
                                        return const SizedBox.shrink();
                                      },
                                    ),
                                  ),
                                ),
                                gridData: const FlGridData(show: false),
                                borderData: FlBorderData(show: false),
                                barGroups: List.generate(
                                  _activeData.length,
                                  (i) => _makeBarGroup(i, _activeData[i]),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Divider(height: 1),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _statItem('Highest', _highestLabel),
                              _statItem('Average', _averageLabel),
                              _statItem('Lowest', _lowestLabel),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Line chart card ──────────────────────────────────────
                  // ── [BACKEND] Expected endpoint:
                  // GET /transactions/income-vs-spending
                  // Response shape:
                  // { "income": [...], "spending": [...] } — 12 values, Jan–Dec
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 20,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // ── Card header ──────────────────────────────────
                        const Padding(
                          padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                          child: Text(
                            'Income vs Spending',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),

                        // ── Legend ───────────────────────────────────────
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                          child: Row(
                            children: [
                              _legendItem(
                                AppColors.primary,
                                'Income',
                                dashed: false,
                              ),
                              const SizedBox(width: 16),
                              _legendItem(
                                AppColors.expense,
                                'Spending',
                                dashed: true,
                              ),
                            ],
                          ),
                        ),

                        // ── Line chart ───────────────────────────────────
                        SizedBox(
                          height: 180,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(8, 12, 16, 16),
                            child: LineChart(
                              LineChartData(
                                minY: _lineMinY,
                                maxY: _lineMaxY,
                                lineTouchData: LineTouchData(enabled: false),
                                gridData: FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                  horizontalInterval: 500,
                                  getDrawingHorizontalLine: (_) => FlLine(
                                    color: Colors.grey.withOpacity(0.1),
                                    strokeWidth: 1,
                                  ),
                                ),
                                borderData: FlBorderData(show: false),
                                titlesData: FlTitlesData(
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 44,
                                      interval: 500,
                                      getTitlesWidget: (value, meta) => Text(
                                        '\$${(value / 1000).toStringAsFixed(1)}k',
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 24,
                                      interval: 1,
                                      getTitlesWidget: (value, meta) {
                                        final idx = value.toInt();
                                        if (idx >= 0 &&
                                            idx < _monthLabels.length) {
                                          if (idx % 2 != 0) {
                                            return const SizedBox.shrink();
                                          }
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              top: 6,
                                            ),
                                            child: Text(
                                              _monthLabels[idx],
                                              style: const TextStyle(
                                                color: Colors.grey,
                                                fontSize: 10,
                                              ),
                                            ),
                                          );
                                        }
                                        return const SizedBox.shrink();
                                      },
                                    ),
                                  ),
                                ),
                                lineBarsData: [
                                  // Income line — solid blue
                                  LineChartBarData(
                                    spots: List.generate(
                                      _incomeData.length,
                                      (i) =>
                                          FlSpot(i.toDouble(), _incomeData[i]),
                                    ),
                                    isCurved: true,
                                    curveSmoothness: 0.35,
                                    color: AppColors.primary,
                                    barWidth: 2,
                                    dotData: const FlDotData(show: false),
                                  ),
                                  // Spending line — dashed red
                                  LineChartBarData(
                                    spots: List.generate(
                                      _lineSpendingData.length,
                                      (i) => FlSpot(
                                        i.toDouble(),
                                        _lineSpendingData[i],
                                      ),
                                    ),
                                    isCurved: true,
                                    curveSmoothness: 0.35,
                                    color: AppColors.expense,
                                    barWidth: 2,
                                    dotData: const FlDotData(show: false),
                                    dashArray: [5, 4],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _makeBarGroup(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: AppColors.primary,
          width: 18,
          borderRadius: BorderRadius.circular(8),
        ),
      ],
    );
  }

  String get _highestLabel {
    final idx = _activeData.indexOf(
      _activeData.reduce((a, b) => a > b ? a : b),
    );
    return '${_activeLabels[idx]} \$${_activeData[idx].toStringAsFixed(0)}';
  }

  String get _lowestLabel {
    final idx = _activeData.indexOf(
      _activeData.reduce((a, b) => a < b ? a : b),
    );
    return '${_activeLabels[idx]} \$${_activeData[idx].toStringAsFixed(0)}';
  }

  String get _averageLabel {
    final avg = _activeData.reduce((a, b) => a + b) / _activeData.length;
    final unit = _selectedPeriod == 'monthly'
        ? '/ week'
        : _selectedPeriod == 'daily'
        ? '/ hr'
        : '/ day';
    return '\$${avg.toStringAsFixed(0)} $unit';
  }

  Widget _statItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _legendItem(Color color, String label, {required bool dashed}) {
    return Row(
      children: [
        SizedBox(
          width: 20,
          child: CustomPaint(
            painter: _DashLinePainter(color: color, dashed: dashed),
            size: const Size(20, 2),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
      ],
    );
  }
}

class _DashLinePainter extends CustomPainter {
  final Color color;
  final bool dashed;
  const _DashLinePainter({required this.color, required this.dashed});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;

    if (!dashed) {
      canvas.drawLine(
        Offset(0, size.height / 2),
        Offset(size.width, size.height / 2),
        paint,
      );
    } else {
      double x = 0;
      const dashWidth = 4.0;
      const dashGap = 3.0;
      while (x < size.width) {
        canvas.drawLine(
          Offset(x, size.height / 2),
          Offset(x + dashWidth, size.height / 2),
          paint,
        );
        x += dashWidth + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashLinePainter old) =>
      old.color != color || old.dashed != dashed;
}
