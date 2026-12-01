import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../widgets/charts_widget.dart';

class ReportsTab extends StatelessWidget {
  const ReportsTab({super.key});

  Future<void> _selectCustomDateRange(BuildContext context, ExpenseProvider provider) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: provider.reportsCustomDateRange ??
          DateTimeRange(
            start: DateTime.now().subtract(const Duration(days: 30)),
            end: DateTime.now(),
          ),
    );

    if (picked != null) {
      provider.setReportsTimeFilter(TimeFilter.custom, customRange: picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<ExpenseProvider>(context);

    final formatter = NumberFormat('#,##,##0.00');
    final categoryBreakdown = provider.getExpenseCategoryBreakdown();
    final income = provider.currentFilteredIncome;
    final expense = provider.currentFilteredExpense;
    final savings = provider.currentFilteredSavings;

    String dateRangeLabel = 'This Month';
    if (provider.reportsTimeFilter == TimeFilter.today) dateRangeLabel = 'Today';
    if (provider.reportsTimeFilter == TimeFilter.thisWeek) dateRangeLabel = 'This Week';
    if (provider.reportsTimeFilter == TimeFilter.thisYear) dateRangeLabel = 'This Year';
    if (provider.reportsTimeFilter == TimeFilter.allTime) dateRangeLabel = 'All Time';
    if (provider.reportsTimeFilter == TimeFilter.custom && provider.reportsCustomDateRange != null) {
      dateRangeLabel =
          '${DateFormat('MMM dd').format(provider.reportsCustomDateRange!.start)} - ${DateFormat('MMM dd').format(provider.reportsCustomDateRange!.end)}';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range_rounded),
            tooltip: 'Pick Date Range',
            onPressed: () => _selectCustomDateRange(context, provider),
          ),
          if (provider.reportsTimeFilter != TimeFilter.thisMonth ||
              provider.reportsCustomDateRange != null)
            TextButton.icon(
              onPressed: () => provider.resetReportsFilters(),
              icon: const Icon(Icons.clear_all_rounded, size: 16),
              label: const Text('Reset', style: TextStyle(fontSize: 12)),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Period Selector Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Period: $dateRangeLabel',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _selectCustomDateRange(context, provider),
                  icon: const Icon(Icons.calendar_today_rounded, size: 14),
                  label: const Text('Custom Date', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Time Filter Pills
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: TimeFilter.values.where((f) => f != TimeFilter.custom).map((filter) {
                  final isSelected = provider.reportsTimeFilter == filter;
                  String label = '';
                  switch (filter) {
                    case TimeFilter.today:
                      label = 'Today';
                      break;
                    case TimeFilter.thisWeek:
                      label = 'This Week';
                      break;
                    case TimeFilter.thisMonth:
                      label = 'This Month';
                      break;
                    case TimeFilter.thisYear:
                      label = 'This Year';
                      break;
                    case TimeFilter.allTime:
                      label = 'All Time';
                      break;
                    default:
                      label = '';
                  }

                  return Padding(
                    padding: const EdgeInsets.only(right: 6.0),
                    child: FilterChip(
                      label: Text(label),
                      selected: isSelected,
                      selectedColor: theme.colorScheme.primary,
                      backgroundColor: theme.colorScheme.surfaceContainerHighest.withAlpha(80),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 11,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          provider.setReportsTimeFilter(filter);
                        }
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 16),

            // Financial Metrics Summary (Income, Expense, Net Saved)
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withAlpha(15),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF10B981).withAlpha(40)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Income',
                          style: TextStyle(fontSize: 11, color: Color(0xFF10B981), fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          child: Text(
                            '${provider.currencySymbol}${formatter.format(income)}',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444).withAlpha(15),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFEF4444).withAlpha(40)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Expense',
                          style: TextStyle(fontSize: 11, color: Color(0xFFEF4444), fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          child: Text(
                            '${provider.currencySymbol}${formatter.format(expense)}',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withAlpha(15),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: theme.colorScheme.primary.withAlpha(40)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Net Saved',
                          style: TextStyle(fontSize: 11, color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          child: Text(
                            '${provider.currencySymbol}${formatter.format(savings)}',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: savings >= 0 ? theme.colorScheme.onSurface : Colors.red,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Expense Breakdown Pie Chart
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Category Breakdown',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        Icon(Icons.pie_chart_outline_rounded, color: theme.colorScheme.primary, size: 18),
                      ],
                    ),
                    const SizedBox(height: 14),
                    CategoryPieChart(
                      breakdown: categoryBreakdown,
                      currencySymbol: provider.currencySymbol,
                      transactions: provider.filteredTransactions,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Payment Mode Breakdown Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Payment Mode Breakdown',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        Icon(Icons.payment_rounded, color: theme.colorScheme.primary, size: 18),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Builder(
                      builder: (context) {
                        final modeBreakdown = provider.getPaymentModeBreakdown();
                        if (modeBreakdown.isEmpty) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Text('No payment mode data for selected period', style: TextStyle(color: Colors.grey, fontSize: 13)),
                            ),
                          );
                        }
                        final totalExp = modeBreakdown.values.fold(0.0, (s, a) => s + a);
                        return Column(
                          children: modeBreakdown.entries.map((e) {
                            final pct = totalExp > 0 ? (e.value / totalExp) * 100 : 0.0;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        e.key,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                      ),
                                      Text(
                                        '${provider.currencySymbol}${formatter.format(e.value)} (${pct.toStringAsFixed(1)}%)',
                                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  LinearProgressIndicator(
                                    value: totalExp > 0 ? e.value / totalExp : 0.0,
                                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                    color: theme.colorScheme.primary,
                                    borderRadius: BorderRadius.circular(4),
                                    minHeight: 6,
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Weekly Trend Bar Chart
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Income vs Expense Trend',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        Icon(Icons.bar_chart_rounded, color: theme.colorScheme.primary, size: 18),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(width: 8, height: 8, color: const Color(0xFF10B981)),
                        const SizedBox(width: 4),
                        const Text('Income', style: TextStyle(fontSize: 11)),
                        const SizedBox(width: 12),
                        Container(width: 8, height: 8, color: const Color(0xFFEF4444)),
                        const SizedBox(width: 4),
                        const Text('Expense', style: TextStyle(fontSize: 11)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    IncomeExpenseBarChart(
                      transactions: provider.filteredTransactions,
                      currencySymbol: provider.currencySymbol,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}
