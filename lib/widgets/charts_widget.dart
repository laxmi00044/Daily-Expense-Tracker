import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';

class CategoryPieChart extends StatefulWidget {
  final Map<CategoryModel, double> breakdown;
  final String currencySymbol;
  final List<TransactionModel> transactions;

  const CategoryPieChart({
    super.key,
    required this.breakdown,
    required this.currencySymbol,
    required this.transactions,
  });

  @override
  State<CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<CategoryPieChart> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (widget.breakdown.isEmpty) {
      return const SizedBox(
        height: 160,
        child: Center(
          child: Text(
            'No expense data for selected period',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ),
      );
    }

    final totalAmount = widget.breakdown.values.fold(0.0, (s, a) => s + a);
    final entries = widget.breakdown.entries.toList();

    CategoryModel? selectedCategory;
    double selectedAmount = 0.0;
    int selectedCount = 0;

    if (_touchedIndex >= 0 && _touchedIndex < entries.length) {
      selectedCategory = entries[_touchedIndex].key;
      selectedAmount = entries[_touchedIndex].value;
      selectedCount = widget.transactions
          .where((t) => t.category.id == selectedCategory!.id)
          .length;
    }

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (FlTouchEvent event, pieTouchResponse) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        pieTouchResponse == null ||
                        pieTouchResponse.touchedSection == null) {
                      return;
                    }
                    _touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                  });
                },
              ),
              borderData: FlBorderData(show: false),
              sectionsSpace: 3,
              centerSpaceRadius: 40,
              sections: List.generate(entries.length, (i) {
                final isTouched = i == _touchedIndex;
                final radius = isTouched ? 58.0 : 48.0;
                final entry = entries[i];
                final percentage = (entry.value / totalAmount) * 100;

                return PieChartSectionData(
                  color: entry.key.color,
                  value: entry.value,
                  title: '${percentage.toStringAsFixed(0)}%',
                  radius: radius,
                  titleStyle: TextStyle(
                    fontSize: isTouched ? 14.0 : 11.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                );
              }),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Selected Slice Detail Card (When clicked on Pie Chart)
        if (selectedCategory != null)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: selectedCategory.color.withAlpha(25),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: selectedCategory.color.withAlpha(80)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: selectedCategory.color,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(selectedCategory.icon, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedCategory.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      Text(
                        '${widget.currencySymbol}${NumberFormat('#,##0.00').format(selectedAmount)} • ${((selectedAmount / totalAmount) * 100).toStringAsFixed(1)}% of total ($selectedCount transactions)',
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.colorScheme.onSurface.withAlpha(180),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          Text(
            'Tap any slice on the chart to inspect category details',
            style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurface.withAlpha(140)),
          ),

        const SizedBox(height: 14),

        // Category Legend List
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: entries.map((e) {
            final percentage = (e.value / totalAmount) * 100;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withAlpha(80),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: e.key.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${e.key.name}: ',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${widget.currencySymbol}${NumberFormat('#,##0').format(e.value)} (${percentage.toStringAsFixed(0)}%)',
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class IncomeExpenseBarChart extends StatelessWidget {
  final List<TransactionModel> transactions;
  final String currencySymbol;

  const IncomeExpenseBarChart({
    super.key,
    required this.transactions,
    required this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Group expenses & income by last 7 days
    final now = DateTime.now();
    final List<DateTime> last7Days = List.generate(7, (i) {
      return DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - i));
    });

    final Map<int, double> incomeByDay = {};
    final Map<int, double> expenseByDay = {};

    for (var i = 0; i < 7; i++) {
      final day = last7Days[i];
      double inc = 0.0;
      double exp = 0.0;

      for (var tx in transactions) {
        if (tx.date.year == day.year &&
            tx.date.month == day.month &&
            tx.date.day == day.day) {
          if (tx.type == TransactionType.income) {
            inc += tx.amount;
          } else {
            exp += tx.amount;
          }
        }
      }

      incomeByDay[i] = inc;
      expenseByDay[i] = exp;
    }

    double maxVal = 100.0;
    for (var i = 0; i < 7; i++) {
      if ((incomeByDay[i] ?? 0) > maxVal) maxVal = incomeByDay[i]!;
      if ((expenseByDay[i] ?? 0) > maxVal) maxVal = expenseByDay[i]!;
    }

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxVal * 1.15,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final isIncome = rodIndex == 0;
                final typeStr = isIncome ? 'Income' : 'Expense';
                return BarTooltipItem(
                  '$typeStr\n$currencySymbol${NumberFormat('#,##0').format(rod.toY)}',
                  TextStyle(
                    color: isIncome ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= 7) return const SizedBox.shrink();
                  final day = last7Days[idx];
                  return Padding(
                    padding: const EdgeInsets.only(top: 6.0),
                    child: Text(
                      DateFormat('E').format(day),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface.withAlpha(160),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(7, (i) {
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: incomeByDay[i] ?? 0,
                  color: const Color(0xFF10B981),
                  width: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                BarChartRodData(
                  toY: expenseByDay[i] ?? 0,
                  color: const Color(0xFFEF4444),
                  width: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
