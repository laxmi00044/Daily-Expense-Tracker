import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../models/savings_goal_model.dart';

class StorageService {
  static const String _keyTransactions = 'daily_expense_transactions_v1';
  static const String _keyCategories = 'daily_expense_categories_v1';
  static const String _keySavingsGoals = 'daily_expense_savings_goals_v1';
  static const String _keyMonthlyBudget = 'daily_expense_monthly_budget_v1';
  static const String _keyCurrency = 'daily_expense_currency_v1';
  static const String _keyThemeMode = 'daily_expense_theme_mode_v1';
  static const String _keyPaymentSubDetails = 'daily_expense_payment_sub_details_v1';
  static const String _keyCategorySubAttributes = 'daily_expense_category_sub_attrs_v1';
  static const String _keyPaymentModes = 'daily_expense_payment_modes_v1';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // --- Transactions (Initial state is completely EMPTY) ---
  List<TransactionModel> loadTransactions() {
    final String? jsonStr = _prefs.getString(_keyTransactions);
    if (jsonStr == null || jsonStr.isEmpty) {
      return []; // Clean empty initial state
    }
    try {
      final List<dynamic> jsonList = jsonDecode(jsonStr);
      return jsonList.map((e) => TransactionModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> saveTransactions(List<TransactionModel> list) async {
    final jsonList = list.map((e) => e.toJson()).toList();
    return await _prefs.setString(_keyTransactions, jsonEncode(jsonList));
  }

  // --- Categories (Initial state is completely EMPTY - user created only) ---
  List<CategoryModel> loadCategories() {
    final String? jsonStr = _prefs.getString(_keyCategories);
    if (jsonStr == null || jsonStr.isEmpty) {
      return [];
    }
    try {
      final List<dynamic> jsonList = jsonDecode(jsonStr);
      return jsonList.map((e) => CategoryModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> saveCategories(List<CategoryModel> list) async {
    final jsonList = list.map((e) => e.toJson()).toList();
    return await _prefs.setString(_keyCategories, jsonEncode(jsonList));
  }

  // --- Savings Goals (Initial state is completely EMPTY) ---
  List<SavingsGoalModel> loadSavingsGoals() {
    final String? jsonStr = _prefs.getString(_keySavingsGoals);
    if (jsonStr == null || jsonStr.isEmpty) {
      return []; // Clean empty initial state
    }
    try {
      final List<dynamic> jsonList = jsonDecode(jsonStr);
      return jsonList.map((e) => SavingsGoalModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> saveSavingsGoals(List<SavingsGoalModel> list) async {
    final jsonList = list.map((e) => e.toJson()).toList();
    return await _prefs.setString(_keySavingsGoals, jsonEncode(jsonList));
  }

  // --- Monthly Budget ---
  double loadMonthlyBudget() {
    return _prefs.getDouble(_keyMonthlyBudget) ?? 25000.0;
  }

  Future<bool> saveMonthlyBudget(double amount) async {
    return await _prefs.setDouble(_keyMonthlyBudget, amount);
  }

  // --- Currency Symbol ---
  String loadCurrencySymbol() {
    return _prefs.getString(_keyCurrency) ?? '₹';
  }

  Future<bool> saveCurrencySymbol(String symbol) async {
    return await _prefs.setString(_keyCurrency, symbol);
  }

  // --- Theme Mode ---
  String loadThemeMode() {
    return _prefs.getString(_keyThemeMode) ?? 'system';
  }

  Future<bool> saveThemeMode(String mode) async {
    return await _prefs.setString(_keyThemeMode, mode);
  }

  // --- Payment Sub-Details / Custom Attributes (Clean initial state - zero predefined attributes) ---
  Map<String, List<String>> loadPaymentSubDetails() {
    final String? jsonStr = _prefs.getString(_keyPaymentSubDetails);
    if (jsonStr == null || jsonStr.isEmpty) {
      return {};
    }
    try {
      final Map<String, dynamic> decoded = jsonDecode(jsonStr);
      final Map<String, List<String>> result = {};
      decoded.forEach((key, value) {
        if (value is List) {
          result[key] = value.map((e) => e.toString()).toList();
        }
      });
      return result;
    } catch (e) {
      return {};
    }
  }

  Future<bool> savePaymentSubDetails(Map<String, List<String>> subDetails) async {
    return await _prefs.setString(_keyPaymentSubDetails, jsonEncode(subDetails));
  }

  // --- Category Sub-Attributes (e.g. Shopping -> Fashion, Grocery, Bakery, Festival) ---
  Map<String, List<String>> loadCategorySubAttributes() {
    final String? jsonStr = _prefs.getString(_keyCategorySubAttributes);
    if (jsonStr == null || jsonStr.isEmpty) {
      return {};
    }
    try {
      final Map<String, dynamic> decoded = jsonDecode(jsonStr);
      final Map<String, List<String>> result = {};
      decoded.forEach((key, value) {
        if (value is List) {
          result[key] = value.map((e) => e.toString()).toList();
        }
      });
      return result;
    } catch (e) {
      return {};
    }
  }

  Future<bool> saveCategorySubAttributes(Map<String, List<String>> subAttrs) async {
    return await _prefs.setString(_keyCategorySubAttributes, jsonEncode(subAttrs));
  }

  // --- Payment Modes (Clean initial state - zero predefined payment modes) ---
  List<String> loadPaymentModes() {
    final String? jsonStr = _prefs.getString(_keyPaymentModes);
    if (jsonStr == null || jsonStr.isEmpty) {
      return [];
    }
    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list.map((e) => e.toString()).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> savePaymentModes(List<String> modes) async {
    return await _prefs.setString(_keyPaymentModes, jsonEncode(modes));
  }

  // --- Backup & Restore (Export / Import) ---
  String exportAllDataAsJson() {
    final Map<String, dynamic> data = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      _keyTransactions: _prefs.getString(_keyTransactions) ?? '[]',
      _keyCategories: _prefs.getString(_keyCategories) ?? '[]',
      _keySavingsGoals: _prefs.getString(_keySavingsGoals) ?? '[]',
      _keyMonthlyBudget: _prefs.getDouble(_keyMonthlyBudget) ?? 25000.0,
      _keyCurrency: _prefs.getString(_keyCurrency) ?? '₹',
      _keyThemeMode: _prefs.getString(_keyThemeMode) ?? 'system',
      _keyPaymentSubDetails: _prefs.getString(_keyPaymentSubDetails) ?? '{}',
      _keyCategorySubAttributes: _prefs.getString(_keyCategorySubAttributes) ?? '{}',
      _keyPaymentModes: _prefs.getString(_keyPaymentModes) ?? '[]',
    };
    return jsonEncode(data);
  }

  Future<bool> importAllDataFromJson(String jsonStr) async {
    try {
      final Map<String, dynamic> data = jsonDecode(jsonStr);
      if (data.containsKey(_keyTransactions)) {
        final txVal = data[_keyTransactions];
        await _prefs.setString(_keyTransactions, txVal is String ? txVal : jsonEncode(txVal));
      }
      if (data.containsKey(_keyCategories)) {
        final catVal = data[_keyCategories];
        await _prefs.setString(_keyCategories, catVal is String ? catVal : jsonEncode(catVal));
      }
      if (data.containsKey(_keySavingsGoals)) {
        final goalVal = data[_keySavingsGoals];
        await _prefs.setString(_keySavingsGoals, goalVal is String ? goalVal : jsonEncode(goalVal));
      }
      if (data.containsKey(_keyMonthlyBudget)) {
        final budget = (data[_keyMonthlyBudget] as num).toDouble();
        await _prefs.setDouble(_keyMonthlyBudget, budget);
      }
      if (data.containsKey(_keyCurrency)) {
        await _prefs.setString(_keyCurrency, data[_keyCurrency] as String);
      }
      if (data.containsKey(_keyThemeMode)) {
        await _prefs.setString(_keyThemeMode, data[_keyThemeMode] as String);
      }
      if (data.containsKey(_keyPaymentSubDetails)) {
        final subVal = data[_keyPaymentSubDetails];
        await _prefs.setString(_keyPaymentSubDetails, subVal is String ? subVal : jsonEncode(subVal));
      }
      if (data.containsKey(_keyCategorySubAttributes)) {
        final catSubVal = data[_keyCategorySubAttributes];
        await _prefs.setString(_keyCategorySubAttributes, catSubVal is String ? catSubVal : jsonEncode(catSubVal));
      }
      if (data.containsKey(_keyPaymentModes)) {
        final modeVal = data[_keyPaymentModes];
        await _prefs.setString(_keyPaymentModes, modeVal is String ? modeVal : jsonEncode(modeVal));
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  // --- Clear All Data ---
  Future<bool> clearAllData() async {
    return await _prefs.clear();
  }
}
