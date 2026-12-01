import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../models/savings_goal_model.dart';
import '../services/storage_service.dart';

enum TimeFilter { today, thisWeek, thisMonth, thisYear, allTime, custom }

class ExpenseProvider extends ChangeNotifier {
  final StorageService _storageService;

  List<TransactionModel> _transactions = [];
  List<CategoryModel> _categories = [];
  List<SavingsGoalModel> _savingsGoals = [];
  Map<String, List<String>> _paymentSubDetails = {};
  Map<String, List<String>> _categorySubAttributes = {};
  List<String> _paymentModes = [];
  double _monthlyBudget = 25000.0;
  String _currencySymbol = '₹';
  ThemeMode _themeMode = ThemeMode.system;

  TimeFilter _historyTimeFilter = TimeFilter.thisMonth;
  DateTimeRange? _historyCustomDateRange;

  TimeFilter _reportsTimeFilter = TimeFilter.thisMonth;
  DateTimeRange? _reportsCustomDateRange;
  String _searchQuery = '';
  String? _selectedCategoryIdFilter;

  ExpenseProvider(this._storageService) {
    _loadAllData();
  }

  // --- Getters ---
  List<TransactionModel> get allTransactions => List.unmodifiable(_transactions);
  List<CategoryModel> get categories => List.unmodifiable(_categories);
  List<SavingsGoalModel> get savingsGoals => List.unmodifiable(_savingsGoals);
  Map<String, List<String>> get paymentSubDetails => Map.unmodifiable(_paymentSubDetails);
  Map<String, List<String>> get categorySubAttributes => Map.unmodifiable(_categorySubAttributes);
  List<String> get paymentModes => List.unmodifiable(_paymentModes);
  double get monthlyBudget => _monthlyBudget;
  String get currencySymbol => _currencySymbol;
  ThemeMode get themeMode => _themeMode;
  TimeFilter get historyTimeFilter => _historyTimeFilter;
  DateTimeRange? get historyCustomDateRange => _historyCustomDateRange;
  TimeFilter get reportsTimeFilter => _reportsTimeFilter;
  DateTimeRange? get reportsCustomDateRange => _reportsCustomDateRange;
  String get searchQuery => _searchQuery;
  String? get selectedCategoryIdFilter => _selectedCategoryIdFilter;

  List<String> getSubDetailsForMode(String mode) {
    return _paymentSubDetails[mode] ?? [];
  }

  List<String> getSubAttributesForCategory(String categoryKey) {
    final key = categoryKey.trim().toLowerCase();
    if (key.isEmpty) return [];
    for (final entry in _categorySubAttributes.entries) {
      if (entry.key.trim().toLowerCase() == key) {
        return entry.value;
      }
    }
    return [];
  }

  // Initial Load
  void _loadAllData() {
    _transactions = _storageService.loadTransactions();
    _transactions.sort((a, b) => b.date.compareTo(a.date));
    _categories = _storageService.loadCategories();
    _savingsGoals = _storageService.loadSavingsGoals();
    _paymentSubDetails = _storageService.loadPaymentSubDetails();
    _categorySubAttributes = _storageService.loadCategorySubAttributes();
    _paymentModes = _storageService.loadPaymentModes();
    _monthlyBudget = _storageService.loadMonthlyBudget();
    _currencySymbol = _storageService.loadCurrencySymbol();
    
    final modeStr = _storageService.loadThemeMode();
    if (modeStr == 'light') {
      _themeMode = ThemeMode.light;
    } else if (modeStr == 'dark') {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.system;
    }
    notifyListeners();
  }

  // --- Calculations for History and Reports ---
  List<TransactionModel> _getFilteredTransactionsFor(
    TimeFilter timeFilter,
    DateTimeRange? customRange,
    String? query,
    String? categoryIdFilter,
  ) {
    final now = DateTime.now();

    return _transactions.where((tx) {
      // 1. Search Query Filter
      if (query != null && query.isNotEmpty) {
        final q = query.toLowerCase();
        final matchesTitle = tx.title.toLowerCase().contains(q);
        final matchesCategory = tx.category.name.toLowerCase().contains(q);
        final matchesNotes = tx.notes.toLowerCase().contains(q);
        final matchesPaymentMode = tx.paymentMode.toLowerCase().contains(q);
        final matchesPaymentDetail = tx.paymentDetail.toLowerCase().contains(q);
        if (!matchesTitle &&
            !matchesCategory &&
            !matchesNotes &&
            !matchesPaymentMode &&
            !matchesPaymentDetail) {
          return false;
        }
      }

      // 2. Category Filter
      if (categoryIdFilter != null && categoryIdFilter.isNotEmpty) {
        if (tx.category.id != categoryIdFilter) {
          return false;
        }
      }

      // 3. Time Filter
      switch (timeFilter) {
        case TimeFilter.today:
          return tx.date.year == now.year &&
              tx.date.month == now.month &&
              tx.date.day == now.day;
        case TimeFilter.thisWeek:
          final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
          final startOfDay = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
          return tx.date.isAfter(startOfDay.subtract(const Duration(seconds: 1)));
        case TimeFilter.thisMonth:
          return tx.date.year == now.year && tx.date.month == now.month;
        case TimeFilter.thisYear:
          return tx.date.year == now.year;
        case TimeFilter.custom:
          if (customRange != null) {
            final start = customRange.start;
            final end = customRange.end.add(const Duration(days: 1));
            return tx.date.isAfter(start.subtract(const Duration(seconds: 1))) &&
                tx.date.isBefore(end);
          }
          return true;
        case TimeFilter.allTime:
          return true;
      }
    }).toList();
  }

  List<TransactionModel> get filteredTransactions {
    return _getFilteredTransactionsFor(_historyTimeFilter, _historyCustomDateRange, _searchQuery, _selectedCategoryIdFilter);
  }

  List<TransactionModel> get reportsTransactions {
    return _getFilteredTransactionsFor(_reportsTimeFilter, _reportsCustomDateRange, null, null);
  }

  double get currentFilteredIncome {
    return reportsTransactions
        .where((tx) => tx.type == TransactionType.income)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  double get currentFilteredExpense {
    return reportsTransactions
        .where((tx) => tx.type == TransactionType.expense)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  double get currentFilteredSavings {
    return currentFilteredIncome - currentFilteredExpense;
  }

  double get currentSavingsPercentage {
    if (currentFilteredIncome <= 0) return 0.0;
    double percentage = (currentFilteredSavings / currentFilteredIncome) * 100;
    return percentage;
  }

  // Monthly Budget stats
  double get currentMonthExpense {
    final now = DateTime.now();
    return _transactions
        .where((tx) =>
            tx.type == TransactionType.expense &&
            tx.date.year == now.year &&
            tx.date.month == now.month)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  double get currentMonthIncome {
    final now = DateTime.now();
    return _transactions
        .where((tx) =>
            tx.type == TransactionType.income &&
            tx.date.year == now.year &&
            tx.date.month == now.month)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  double get remainingBudget => _monthlyBudget - currentMonthExpense;

  double get budgetProgressRatio {
    if (_monthlyBudget <= 0) return 0.0;
    double ratio = currentMonthExpense / _monthlyBudget;
    return ratio > 1.0 ? 1.0 : ratio;
  }

  // Category Breakdown for Reports
  Map<CategoryModel, double> getExpenseCategoryBreakdown() {
    final Map<String, double> map = {};
    final Map<String, CategoryModel> categoryObjects = {};

    for (var tx in reportsTransactions) {
      if (tx.type == TransactionType.expense) {
        map[tx.category.id] = (map[tx.category.id] ?? 0.0) + tx.amount;
        categoryObjects[tx.category.id] = tx.category;
      }
    }

    final Map<CategoryModel, double> result = {};
    map.forEach((catId, total) {
      if (categoryObjects.containsKey(catId)) {
        result[categoryObjects[catId]!] = total;
      }
    });

    return result;
  }

  // --- Payment Sub-Detail Actions ---
  Future<void> addPaymentSubDetail(String mode, String detail, {bool notify = true}) async {
    final trimmed = detail.trim();
    if (trimmed.isEmpty || mode == 'Cash') return;
    final currentList = _paymentSubDetails[mode] ?? [];
    if (!currentList.contains(trimmed)) {
      final updatedList = List<String>.from(currentList)..add(trimmed);
      _paymentSubDetails[mode] = updatedList;
      await _storageService.savePaymentSubDetails(_paymentSubDetails);
      if (notify) notifyListeners();
    }
  }

  // --- Category Sub-Attribute Actions (e.g. Shopping -> Fashion, Bakery, Grocery) ---
  Future<void> addCategorySubAttribute(String categoryKey, String subAttr, {bool notify = true}) async {
    final key = categoryKey.trim();
    final trimmedSub = subAttr.trim();
    if (key.isEmpty || trimmedSub.isEmpty) return;

    String mapKey = key;
    for (final k in _categorySubAttributes.keys) {
      if (k.toLowerCase() == key.toLowerCase()) {
        mapKey = k;
        break;
      }
    }

    final currentList = _categorySubAttributes[mapKey] ?? [];
    if (!currentList.any((s) => s.toLowerCase() == trimmedSub.toLowerCase())) {
      final updatedList = List<String>.from(currentList)..add(trimmedSub);
      _categorySubAttributes[mapKey] = updatedList;
      await _storageService.saveCategorySubAttributes(_categorySubAttributes);
      if (notify) notifyListeners();
    }
  }

  // --- Payment Mode Actions ---
  Future<void> addPaymentMode(String mode, {bool notify = true}) async {
    final trimmed = mode.trim();
    if (trimmed.isEmpty) return;
    if (!_paymentModes.any((m) => m.toLowerCase() == trimmed.toLowerCase())) {
      _paymentModes.add(trimmed);
      await _storageService.savePaymentModes(_paymentModes);
      if (notify) notifyListeners();
    }
  }

  Map<String, double> getPaymentModeBreakdown() {
    final Map<String, double> map = {};
    for (var tx in reportsTransactions) {
      if (tx.type == TransactionType.expense) {
        final mode = tx.paymentMode.trim().isNotEmpty ? tx.paymentMode.trim() : 'Unknown';
        map[mode] = (map[mode] ?? 0.0) + tx.amount;
      }
    }
    return map;
  }

  // --- Transaction Actions ---
  Future<void> addTransaction(TransactionModel tx) async {
    _transactions.insert(0, tx);
    _transactions.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners(); // Immediate real-time update in UI
    await _storageService.saveTransactions(_transactions);
    if (tx.paymentMode.trim().isNotEmpty) {
      await addPaymentMode(tx.paymentMode, notify: false);
    }
    if (tx.paymentDetail.trim().isNotEmpty) {
      await addPaymentSubDetail(tx.paymentMode, tx.paymentDetail, notify: false);
    }
    if (tx.subCategory.trim().isNotEmpty) {
      await addCategorySubAttribute(tx.category.name, tx.subCategory, notify: false);
    }
    if (!_categories.any((c) => c.name.toLowerCase() == tx.category.name.toLowerCase() && c.type == tx.type)) {
      await addCategory(tx.category);
    }
  }

  Future<void> updateTransaction(TransactionModel tx) async {
    final index = _transactions.indexWhere((t) => t.id == tx.id);
    if (index != -1) {
      _transactions[index] = tx;
      _transactions.sort((a, b) => b.date.compareTo(a.date));
      notifyListeners(); // Immediate real-time update in UI
      await _storageService.saveTransactions(_transactions);
      if (tx.paymentMode.trim().isNotEmpty) {
        await addPaymentMode(tx.paymentMode, notify: false);
      }
      if (tx.paymentDetail.trim().isNotEmpty) {
        await addPaymentSubDetail(tx.paymentMode, tx.paymentDetail, notify: false);
      }
      if (tx.subCategory.trim().isNotEmpty) {
        await addCategorySubAttribute(tx.category.name, tx.subCategory, notify: false);
      }
      if (!_categories.any((c) => c.name.toLowerCase() == tx.category.name.toLowerCase() && c.type == tx.type)) {
        await addCategory(tx.category);
      }
    }
  }

  Future<void> deleteTransaction(String id) async {
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners(); // Immediate real-time update in UI
    await _storageService.saveTransactions(_transactions);
  }

  // --- Category Actions ---
  Future<void> addCategory(CategoryModel category) async {
    _categories.add(category);
    await _storageService.saveCategories(_categories);
    notifyListeners();
  }

  Future<void> deleteCategory(String id) async {
    _categories.removeWhere((c) => c.id == id);
    await _storageService.saveCategories(_categories);
    notifyListeners();
  }

  // --- Savings Goal Actions ---
  Future<void> addSavingsGoal(SavingsGoalModel goal) async {
    _savingsGoals.add(goal);
    await _storageService.saveSavingsGoals(_savingsGoals);
    notifyListeners();
  }

  Future<void> updateSavingsGoal(SavingsGoalModel goal) async {
    final index = _savingsGoals.indexWhere((g) => g.id == goal.id);
    if (index != -1) {
      _savingsGoals[index] = goal;
      await _storageService.saveSavingsGoals(_savingsGoals);
      notifyListeners();
    }
  }

  Future<void> contributeToGoal(String id, double amount) async {
    final index = _savingsGoals.indexWhere((g) => g.id == id);
    if (index != -1) {
      final current = _savingsGoals[index];
      final updated = current.copyWith(savedAmount: current.savedAmount + amount);
      _savingsGoals[index] = updated;

      final savingCat = _categories.firstWhere(
        (c) => c.id == 'cat_other_expense' || c.name.contains('Savings'),
        orElse: () => CategoryModel(
          id: 'cat_savings_transfer',
          name: 'Savings Allocation',
          type: TransactionType.expense,
          iconCodePoint: Icons.savings_rounded.codePoint,
          colorValue: const Color(0xFF10B981).toARGB32(),
        ),
      );

      final tx = TransactionModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: 'Goal Deposit: ${current.title}',
        amount: amount,
        type: TransactionType.expense,
        category: savingCat,
        date: DateTime.now(),
        notes: 'Deposit to goal: ${current.title}',
      );

      _transactions.insert(0, tx);
      await _storageService.saveTransactions(_transactions);
      await _storageService.saveSavingsGoals(_savingsGoals);
      notifyListeners();
    }
  }

  Future<void> withdrawFromGoal(String id, double amount) async {
    final index = _savingsGoals.indexWhere((g) => g.id == id);
    if (index != -1) {
      final current = _savingsGoals[index];
      final actualWithdraw = amount > current.savedAmount ? current.savedAmount : amount;
      if (actualWithdraw <= 0) return;

      final updated = current.copyWith(savedAmount: current.savedAmount - actualWithdraw);
      _savingsGoals[index] = updated;

      final savingCat = _categories.firstWhere(
        (c) => c.id == 'cat_other_income' || c.name.contains('Savings'),
        orElse: () => CategoryModel(
          id: 'cat_savings_withdrawal',
          name: 'Savings Withdrawal',
          type: TransactionType.income,
          iconCodePoint: Icons.savings_rounded.codePoint,
          colorValue: const Color(0xFF10B981).toARGB32(),
        ),
      );

      final tx = TransactionModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: 'Goal Withdrawal: ${current.title}',
        amount: actualWithdraw,
        type: TransactionType.income,
        category: savingCat,
        date: DateTime.now(),
        notes: 'Withdrawal from goal: ${current.title}',
      );

      _transactions.insert(0, tx);
      await _storageService.saveTransactions(_transactions);
      await _storageService.saveSavingsGoals(_savingsGoals);
      notifyListeners();
    }
  }

  Future<void> deleteSavingsGoal(String id) async {
    _savingsGoals.removeWhere((g) => g.id == id);
    await _storageService.saveSavingsGoals(_savingsGoals);
    notifyListeners();
  }

  // --- Settings Actions ---
  Future<void> setMonthlyBudget(double amount) async {
    _monthlyBudget = amount;
    await _storageService.saveMonthlyBudget(amount);
    notifyListeners();
  }

  Future<void> setCurrencySymbol(String symbol) async {
    _currencySymbol = symbol;
    await _storageService.saveCurrencySymbol(symbol);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    String modeStr = 'system';
    if (mode == ThemeMode.light) modeStr = 'light';
    if (mode == ThemeMode.dark) modeStr = 'dark';
    await _storageService.saveThemeMode(modeStr);
    notifyListeners();
  }

  // --- Filters Actions ---
  void setHistoryTimeFilter(TimeFilter filter, {DateTimeRange? customRange}) {
    _historyTimeFilter = filter;
    _historyCustomDateRange = customRange;
    notifyListeners();
  }

  void setReportsTimeFilter(TimeFilter filter, {DateTimeRange? customRange}) {
    _reportsTimeFilter = filter;
    _reportsCustomDateRange = customRange;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategoryFilter(String? categoryId) {
    _selectedCategoryIdFilter = categoryId;
    notifyListeners();
  }

  void resetHistoryFilters() {
    _historyTimeFilter = TimeFilter.thisMonth;
    _historyCustomDateRange = null;
    _searchQuery = '';
    _selectedCategoryIdFilter = null;
    notifyListeners();
  }

  void resetReportsFilters() {
    _reportsTimeFilter = TimeFilter.thisMonth;
    _reportsCustomDateRange = null;
    notifyListeners();
  }

  // Reset / Clear Data
  Future<void> clearAllAppData() async {
    await _storageService.clearAllData();
    _loadAllData();
  }

  // Backup & Restore
  String exportBackupJson() {
    return _storageService.exportAllDataAsJson();
  }

  Future<bool> restoreBackupJson(String jsonStr) async {
    final success = await _storageService.importAllDataFromJson(jsonStr);
    if (success) {
      _loadAllData();
    }
    return success;
  }
}
