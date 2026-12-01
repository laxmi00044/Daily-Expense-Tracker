import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class GradientSummaryCard extends StatelessWidget {
  final double income;
  final double expense;
  final double savings;
  final double savingsPercentage;
  final String currencySymbol;
  final double monthlyBudget;
  final double monthlyExpense;
  final VoidCallback? onTapBudget;

  const GradientSummaryCard({
    super.key,
    required this.income,
    required this.expense,
    required this.savings,
    required this.savingsPercentage,
    required this.currencySymbol,
    required this.monthlyBudget,
    required this.monthlyExpense,
    this.onTapBudget,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,##,##0.00');
    final budgetRatio = monthlyBudget > 0 ? (monthlyExpense / monthlyBudget).clamp(0.0, 1.0) : 0.0;
    final isBudgetExceeded = monthlyExpense > monthlyBudget;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1E1B4B),
            Color(0xFF312E81),
            Color(0xFF3730A3),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF312E81).withAlpha(60),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Net Savings Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Net Savings',
                      style: TextStyle(
                        color: Colors.white.withAlpha(180),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$currencySymbol${formatter.format(savings)}',
                        style: TextStyle(
                          color: savings >= 0 ? Colors.white : const Color(0xFFFCA5A5),
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                // Health Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: savingsPercentage >= 30
                        ? const Color(0xFF10B981).withAlpha(40)
                        : savingsPercentage >= 10
                            ? const Color(0xFFF59E0B).withAlpha(40)
                            : const Color(0xFFEF4444).withAlpha(40),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        savingsPercentage >= 30
                            ? Icons.trending_up_rounded
                            : savingsPercentage >= 10
                                ? Icons.remove_rounded
                                : Icons.trending_down_rounded,
                        color: savingsPercentage >= 30
                            ? const Color(0xFF34D399)
                            : savingsPercentage >= 10
                                ? const Color(0xFFFBBF24)
                                : const Color(0xFFF87171),
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${savingsPercentage.toStringAsFixed(1)}%',
                        style: TextStyle(
                          color: savingsPercentage >= 30
                              ? const Color(0xFF34D399)
                              : savingsPercentage >= 10
                                  ? const Color(0xFFFBBF24)
                                  : const Color(0xFFF87171),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),
            const Divider(color: Colors.white12, height: 1),
            const SizedBox(height: 12),

            // Income and Expense Row
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withAlpha(30),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_downward_rounded,
                          color: Color(0xFF34D399),
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Income',
                              style: TextStyle(
                                color: Colors.white.withAlpha(160),
                                fontSize: 11,
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '$currencySymbol${formatter.format(income)}',
                                style: const TextStyle(
                                  color: Color(0xFF34D399),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                Container(
                  height: 28,
                  width: 1,
                  color: Colors.white12,
                ),
                const SizedBox(width: 12),

                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444).withAlpha(30),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_upward_rounded,
                          color: Color(0xFFF87171),
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Expenses',
                              style: TextStyle(
                                color: Colors.white.withAlpha(160),
                                fontSize: 11,
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '$currencySymbol${formatter.format(expense)}',
                                style: const TextStyle(
                                  color: Color(0xFFF87171),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Monthly Budget Bar
            GestureDetector(
              onTap: onTapBudget,
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Monthly Budget',
                        style: TextStyle(
                          color: Colors.white.withAlpha(180),
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        '$currencySymbol${formatter.format(monthlyExpense)} / $currencySymbol${formatter.format(monthlyBudget)}',
                        style: TextStyle(
                          color: isBudgetExceeded ? const Color(0xFFFCA5A5) : Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: budgetRatio,
                      minHeight: 5,
                      backgroundColor: Colors.white12,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isBudgetExceeded
                            ? const Color(0xFFEF4444)
                            : budgetRatio > 0.8
                                ? const Color(0xFFF59E0B)
                                : const Color(0xFF38BDF8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
