import 'package:fintrack_flutter/state_object/transaction_state.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BarChartCard extends StatefulWidget {
  const BarChartCard({super.key});
  @override
  State<BarChartCard> createState() => _BarChartCardState();
}

class _BarChartCardState extends State<BarChartCard> {
  String _selectedPeriod = 'weekly';
  final Map<String, List<String>> _periodLabels = {
    'daily': ['6am', '9am', '12pm', '3pm', '6pm', '9pm', '12am'],
    'weekly': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
    'monthly': ['W1', 'W2', 'W3', 'W4'],
  };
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

  List<String> get _activeLabels => _periodLabels[_selectedPeriod]!;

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
    return Consumer<TransactionState>(builder: (context,provider,child){
                if(provider.isLoading){
                  return Center(child:CircularProgressIndicator());
                }
                else{
                  List<double> _activeData = _getActiveData(provider.spendingData,_selectedPeriod);
                  double _maxY = _getMaxY(_activeData);
                  double _minY = _getMinY(_activeData);
                  return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.05),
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
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                GestureDetector(
                  onTap: () => _showPeriodPicker(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha:0.08),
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
              child:  BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: _maxY,
                  minY: _minY,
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
                          if (idx >= 0 && idx < _activeLabels.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _statItem('Highest', _highestLabel(_activeData, _activeLabels)),
                _statItem('Average', _averageLabel(_activeData, _activeLabels)),
                _statItem('Lowest', _lowestLabel(_activeData, _activeLabels)),
              ],
            ),
          ),
        ],
      ),
    );
  }});
  }

  String _highestLabel(List<double> activeData, List<String> activeLabels) {
    final idx = activeData.indexOf(
      activeData.reduce((a, b) => a > b ? a : b),
    );
    return '${activeLabels[idx]} \$${activeData[idx].toStringAsFixed(0)}';
  }

  String _lowestLabel(List<double> activeData,List<String> activeLabels) {
    final idx = activeData.indexOf(
      activeData.reduce((a, b) => a < b ? a : b),
    );
    return '${activeLabels[idx]} \$${activeData[idx].toStringAsFixed(0)}';
  }

  String _averageLabel(List<double> activeData,List<String> activeLabels) {
    final avg = activeData.reduce((a, b) => a + b) / activeData.length;
    final unit = _selectedPeriod == 'monthly'
        ? '/ week'
        : _selectedPeriod == 'daily'
        ? '/ hr'
        : '/ day';
    return '\$${avg.toStringAsFixed(0)} $unit';
  }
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
List<double> _getActiveData(Map<String,List<double>> spendingData,String selectedPeriod){
  return spendingData[selectedPeriod]!;
}
double _getMaxY(List<double> activeData){
  final maxVal = activeData.reduce((a, b) => a > b ? a : b);
  return maxVal > 0 ? maxVal * 1.25 : 10.0;
}
double _getMinY(List<double> activeData){
  final minVal = activeData.reduce((a, b) => a < b ? a : b);
  return minVal < 0 ? minVal * 1.25 : 0.0;
}