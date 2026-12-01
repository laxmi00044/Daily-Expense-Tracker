import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../providers/expense_provider.dart';
import '../widgets/gradient_summary_card.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/add_transaction_sheet.dart';

class HomeTab extends StatelessWidget {
  final Function(int) onNavigateToTab;

  const HomeTab({super.key, required this.onNavigateToTab});

  void _openAddTransactionSheet(BuildContext context, {TransactionModel? tx, TransactionType initialType = TransactionType.expense}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddTransactionSheet(
        initialTransaction: tx,
        initialType: tx?.type ?? initialType,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<ExpenseProvider>(context);

    final recentList = provider.allTransactions.take(6).toList();
    final todayDate = DateFormat('EEE, MMM dd').format(DateTime.now());

    final monthIncome = provider.currentMonthIncome;
    final monthExpense = provider.currentMonthExpense;
    final monthSavings = monthIncome - monthExpense;
    final monthSavingsPct = monthIncome > 0 ? ((monthSavings / monthIncome) * 100).clamp(-100.0, 100.0) : 0.0;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Compact Fixed Header: Left = App Name, Right = Current Date
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Smart Expense Tracker',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest.withAlpha(100),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        todayDate,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface.withAlpha(180),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 6),

                    // Balance Card (Real-time Monthly Overview)
                    GradientSummaryCard(
                      income: monthIncome,
                      expense: monthExpense,
                      savings: monthSavings,
                      savingsPercentage: monthSavingsPct,
                      currencySymbol: provider.currencySymbol,
                      monthlyBudget: provider.monthlyBudget,
                      monthlyExpense: monthExpense,
                      onTapBudget: () => onNavigateToTab(3),
                    ),

                    const SizedBox(height: 16),

                    // Quick Action Buttons (+ Expense opens Expense, + Income opens Income)
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _openAddTransactionSheet(
                              context,
                              initialType: TransactionType.expense,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFEF4444),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 1,
                            ),
                            icon: const Icon(Icons.remove_circle_outline_rounded, size: 18),
                            label: const Text(
                              '+ Expense',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _openAddTransactionSheet(
                              context,
                              initialType: TransactionType.income,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF10B981),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 1,
                            ),
                            icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                            label: const Text(
                              '+ Income',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Recent Transactions Header & See All Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Transactions',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        TextButton(
                          onPressed: () => onNavigateToTab(1),
                          child: const Text('See All', style: TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    if (recentList.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest.withAlpha(40),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.receipt_long_rounded,
                              size: 36,
                              color: theme.colorScheme.onSurface.withAlpha(100),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'No transactions recorded yet',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurface.withAlpha(180),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Tap "+ Expense" or "+ Income" to add your first transaction.',
                              style: TextStyle(
                                fontSize: 11,
                                color: theme.colorScheme.onSurface.withAlpha(140),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: recentList.length,
                        itemBuilder: (context, index) {
                          final tx = recentList[index];
                          return TransactionTile(
                            transaction: tx,
                            currencySymbol: provider.currencySymbol,
                            onTap: () => _openAddTransactionSheet(context, tx: tx),
                            onDelete: () => provider.deleteTransaction(tx.id),
                          );
                        },
                      ),

                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
