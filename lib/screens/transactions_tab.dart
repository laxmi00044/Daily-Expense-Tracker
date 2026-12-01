import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../providers/expense_provider.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/add_transaction_sheet.dart';

class TransactionsTab extends StatefulWidget {
  const TransactionsTab({super.key});

  @override
  State<TransactionsTab> createState() => _TransactionsTabState();
}

class _TransactionsTabState extends State<TransactionsTab> {
  final TextEditingController _searchController = TextEditingController();
  TransactionType? _typeFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAddTransactionSheet(BuildContext context, {TransactionModel? tx}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddTransactionSheet(initialTransaction: tx),
    );
  }

  Future<void> _selectCustomDateRange(BuildContext context, ExpenseProvider provider) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: provider.historyCustomDateRange ??
          DateTimeRange(
            start: DateTime.now().subtract(const Duration(days: 30)),
            end: DateTime.now(),
          ),
    );

    if (picked != null) {
      provider.setHistoryTimeFilter(TimeFilter.custom, customRange: picked);
    }
  }

  Map<String, List<TransactionModel>> _groupTransactionsByDate(
      List<TransactionModel> transactions) {
    final Map<String, List<TransactionModel>> grouped = {};
    final dateFormat = DateFormat('dd MM yyyy'); // DD MM YYYY format

    for (var tx in transactions) {
      final dateKey = dateFormat.format(tx.date);
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(tx);
    }

    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<ExpenseProvider>(context);
    final formatter = NumberFormat('#,##,##0.00');

    List<TransactionModel> list = provider.filteredTransactions;
    if (_typeFilter != null) {
      list = list.where((t) => t.type == _typeFilter).toList();
    }

    // Group transactions by date DD MM YYYY
    final groupedTransactions = _groupTransactionsByDate(list);
    final dateKeys = groupedTransactions.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statement History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range_rounded),
            tooltip: 'Filter by Custom Date Range',
            onPressed: () => _selectCustomDateRange(context, provider),
          ),
          if (provider.searchQuery.isNotEmpty ||
              provider.selectedCategoryIdFilter != null ||
              provider.historyTimeFilter != TimeFilter.thisMonth ||
              provider.historyCustomDateRange != null ||
              _typeFilter != null)
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _searchController.clear();
                  _typeFilter = null;
                });
                provider.resetHistoryFilters();
              },
              icon: const Icon(Icons.clear_all_rounded, size: 16),
              label: const Text('Reset', style: TextStyle(fontSize: 12)),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            // History Time Filter Pills
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: TimeFilter.values.where((f) => f != TimeFilter.custom).map((filter) {
                  final isSelected = provider.historyTimeFilter == filter;
                  String label = '';
                  switch (filter) {
                    case TimeFilter.today: label = 'Today'; break;
                    case TimeFilter.thisWeek: label = 'This Week'; break;
                    case TimeFilter.thisMonth: label = 'This Month'; break;
                    case TimeFilter.thisYear: label = 'This Year'; break;
                    case TimeFilter.allTime: label = 'All Time'; break;
                    default: label = '';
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
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      onSelected: (selected) {
                        if (selected) {
                          provider.setHistoryTimeFilter(filter);
                        }
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 10),

            // Search Input Field
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search petrol, loan, salary, notes...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          provider.setSearchQuery('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                filled: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              ),
              onChanged: (val) {
                provider.setSearchQuery(val.trim());
              },
            ),

            const SizedBox(height: 10),

            // Dropdown Filter Row for Registered Attributes (Replaced horizontal scrolling chips)
            Row(
              children: [
                // Attribute Dropdown
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest.withAlpha(90),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.colorScheme.outline.withAlpha(50),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String?>(
                        value: provider.selectedCategoryIdFilter,
                        isExpanded: true,
                        hint: const Row(
                          children: [
                            Icon(Icons.category_rounded, size: 16),
                            SizedBox(width: 8),
                            Text('All Attributes / Categories', style: TextStyle(fontSize: 12)),
                          ],
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Row(
                              children: [
                                Icon(Icons.apps_rounded, size: 16),
                                SizedBox(width: 8),
                                Text('All Attributes', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                          ...provider.categories.map((cat) {
                            return DropdownMenuItem<String?>(
                              value: cat.id,
                              child: Row(
                                children: [
                                  Icon(cat.icon, size: 16, color: cat.color),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      cat.name,
                                      style: const TextStyle(fontSize: 12),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                        onChanged: (val) {
                          provider.setCategoryFilter(val);
                        },
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // Custom Date Chip
                InkWell(
                  onTap: () => _selectCustomDateRange(context, provider),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                    decoration: BoxDecoration(
                      color: provider.historyTimeFilter == TimeFilter.custom
                          ? theme.colorScheme.primary.withAlpha(30)
                          : theme.colorScheme.surfaceContainerHighest.withAlpha(90),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: provider.historyTimeFilter == TimeFilter.custom
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outline.withAlpha(50),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_month_rounded,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          provider.historyTimeFilter == TimeFilter.custom && provider.historyCustomDateRange != null
                              ? '${DateFormat('dd/MM').format(provider.historyCustomDateRange!.start)}-${DateFormat('dd/MM').format(provider.historyCustomDateRange!.end)}'
                              : 'Date',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Statement History Grouped List by Date (DD MM YYYY)
            Expanded(
              child: list.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.receipt_long_rounded,
                            size: 40,
                            color: theme.colorScheme.onSurface.withAlpha(100),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No statement records found',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onSurface.withAlpha(180),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Try selecting another attribute from the dropdown or date range.',
                            style: TextStyle(
                              fontSize: 11,
                              color: theme.colorScheme.onSurface.withAlpha(140),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount: dateKeys.length,
                      padding: const EdgeInsets.only(bottom: 80),
                      itemBuilder: (context, dateIndex) {
                        final dateKey = dateKeys[dateIndex];
                        final dayTransactions = groupedTransactions[dateKey]!;

                        double dayIncome = dayTransactions
                            .where((t) => t.type == TransactionType.income)
                            .fold(0.0, (s, t) => s + t.amount);
                        double dayExpense = dayTransactions
                            .where((t) => t.type == TransactionType.expense)
                            .fold(0.0, (s, t) => s + t.amount);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Date Block Header: DD MM YYYY & Day Totals
                            Container(
                              margin: const EdgeInsets.only(top: 12, bottom: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerHighest.withAlpha(80),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.event_note_rounded,
                                        size: 16,
                                        color: theme.colorScheme.primary,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Date: $dateKey', // DD MM YYYY
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      if (dayIncome > 0) ...[
                                        Text(
                                          '+${provider.currencySymbol}${formatter.format(dayIncome)}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF10B981),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                      ],
                                      if (dayExpense > 0)
                                        Text(
                                          '-${provider.currencySymbol}${formatter.format(dayExpense)}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFFEF4444),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // Items for this Date
                            ...dayTransactions.map((tx) {
                              return TransactionTile(
                                transaction: tx,
                                currencySymbol: provider.currencySymbol,
                                onTap: () => _openAddTransactionSheet(context, tx: tx),
                                onDelete: () => provider.deleteTransaction(tx.id),
                              );
                            }),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddTransactionSheet(context),
        backgroundColor: theme.colorScheme.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }
}
