import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../providers/expense_provider.dart';

class AddTransactionSheet extends StatefulWidget {
  final TransactionModel? initialTransaction;
  final TransactionType initialType;

  const AddTransactionSheet({
    super.key,
    this.initialTransaction,
    this.initialType = TransactionType.expense,
  });

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  final _formKey = GlobalKey<FormState>();

  late TransactionType _type;
  late TextEditingController _amountController;
  late TextEditingController _attributeController;
  late TextEditingController _subCategoryController;
  late TextEditingController _notesController;
  late TextEditingController _paymentModeController;
  late TextEditingController _paymentDetailController;
  late DateTime _selectedDate;

  CategoryModel? _selectedCategory;
  bool _isDropdownOpen = false;
  String _attributeSearchQuery = '';

  @override
  void initState() {
    super.initState();
    final tx = widget.initialTransaction;
    if (tx != null) {
      _type = tx.type;
      _amountController = TextEditingController(text: tx.amount.toString());
      _attributeController = TextEditingController(text: tx.category.name);
      _subCategoryController = TextEditingController(text: tx.subCategory);
      _notesController = TextEditingController(text: tx.notes);
      _selectedDate = tx.date;
      _selectedCategory = tx.category;
      _paymentModeController = TextEditingController(text: tx.paymentMode);
      _paymentDetailController = TextEditingController(text: tx.paymentDetail);
    } else {
      _type = widget.initialType;
      _amountController = TextEditingController();
      _attributeController = TextEditingController();
      _subCategoryController = TextEditingController();
      _notesController = TextEditingController();
      _selectedDate = DateTime.now();
      _paymentModeController = TextEditingController();
      _paymentDetailController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _attributeController.dispose();
    _subCategoryController.dispose();
    _notesController.dispose();
    _paymentModeController.dispose();
    _paymentDetailController.dispose();
    super.dispose();
  }

  void _addNewPaymentMode(String modeName) {
    if (modeName.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    final provider = Provider.of<ExpenseProvider>(context, listen: false);
    provider.addPaymentMode(modeName.trim());
    setState(() {
      _paymentModeController.text = modeName.trim();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Payment Mode "${modeName.trim()}" added'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _addNewPaymentDetail(String detailName) {
    if (detailName.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    final provider = Provider.of<ExpenseProvider>(context, listen: false);
    final mode = _paymentModeController.text.trim();
    if (mode.isNotEmpty) {
      provider.addPaymentSubDetail(mode, detailName.trim());
    }
    setState(() {
      _paymentDetailController.text = detailName.trim();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Account/Detail "${detailName.trim()}" added'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _addNewSubCategory(String subName) {
    if (subName.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    final provider = Provider.of<ExpenseProvider>(context, listen: false);
    final mainAttr = _attributeController.text.trim();
    if (mainAttr.isNotEmpty) {
      provider.addCategorySubAttribute(mainAttr, subName.trim());
    }
    setState(() {
      _subCategoryController.text = subName.trim();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sub-category "${subName.trim()}" added'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _addNewAttribute(String name) {
    if (name.trim().isEmpty) return;
    FocusScope.of(context).unfocus(); // Dismiss keyboard on attribute selection
    final provider = Provider.of<ExpenseProvider>(context, listen: false);

    final existing = provider.categories.firstWhere(
      (c) => c.name.toLowerCase() == name.trim().toLowerCase() && c.type == _type,
      orElse: () {
        final newCat = CategoryModel(
          id: 'cat_${DateTime.now().millisecondsSinceEpoch}',
          name: name.trim(),
          type: _type,
          iconCodePoint: Icons.category_rounded.codePoint,
          colorValue: _type == TransactionType.expense
              ? const Color(0xFFEF4444).toARGB32()
              : const Color(0xFF10B981).toARGB32(),
          isCustom: true,
        );
        provider.addCategory(newCat);
        return newCat;
      },
    );

    setState(() {
      _selectedCategory = existing;
      _attributeController.text = existing.name;
      _isDropdownOpen = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Attribute "${existing.name}" selected'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _pickDate() async {
    FocusScope.of(context).unfocus(); // Dismiss keyboard when date picker opens
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      if (!mounted) return;
      final timePicked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDate),
      );
      if (!mounted) return;
      setState(() {
        if (timePicked != null) {
          _selectedDate = DateTime(
            picked.year,
            picked.month,
            picked.day,
            timePicked.hour,
            timePicked.minute,
          );
        } else {
          _selectedDate = picked;
        }
      });
    }
  }

  void _saveForm() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final provider = Provider.of<ExpenseProvider>(context, listen: false);

    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    final attrText = _attributeController.text.trim();

    if (attrText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or add an attribute/category')),
      );
      return;
    }

    CategoryModel? matchedCategory = _selectedCategory;
    if (matchedCategory == null || matchedCategory.name.toLowerCase() != attrText.toLowerCase()) {
      matchedCategory = provider.categories.firstWhere(
        (c) => c.name.toLowerCase() == attrText.toLowerCase() && c.type == _type,
        orElse: () {
          final newCat = CategoryModel(
            id: 'cat_${DateTime.now().millisecondsSinceEpoch}',
            name: attrText,
            type: _type,
            iconCodePoint: Icons.category_rounded.codePoint,
            colorValue: _type == TransactionType.expense
                ? const Color(0xFFEF4444).toARGB32()
                : const Color(0xFF10B981).toARGB32(),
            isCustom: true,
          );
          provider.addCategory(newCat);
          return newCat;
        },
      );
    }

    final paymentModeText = _paymentModeController.text.trim();
    final paymentDetailText = _paymentDetailController.text.trim();

    final tx = TransactionModel(
      id: widget.initialTransaction?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: attrText,
      amount: amount,
      type: _type,
      category: matchedCategory,
      subCategory: _subCategoryController.text.trim(),
      date: _selectedDate,
      paymentMode: paymentModeText.isNotEmpty ? paymentModeText : 'Cash',
      paymentDetail: paymentDetailText,
      notes: _notesController.text.trim(),
    );

    if (widget.initialTransaction != null) {
      provider.updateTransaction(tx);
    } else {
      provider.addTransaction(tx);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final provider = Provider.of<ExpenseProvider>(context);

    final availableCategories = provider.categories
        .where((c) => c.type == _type)
        .toList();

    final String query = _attributeSearchQuery.toLowerCase();
    final matchingCategories = availableCategories.where((c) {
      if (query.isEmpty) return true;
      return c.name.toLowerCase().contains(query);
    }).take(5).toList();

    final bool isExactMatchExists = availableCategories.any(
      (c) => c.name.toLowerCase() == _attributeController.text.trim().toLowerCase(),
    );

    final mediaQuery = MediaQuery.of(context);
    final keyboardHeight = mediaQuery.viewInsets.bottom;
    final screenHeight = mediaQuery.size.height;
    final availableHeight = screenHeight - keyboardHeight - mediaQuery.padding.top;
    final sheetMaxHeight = (availableHeight * 0.95).clamp(320.0, screenHeight * 0.9);

    return AnimatedPadding(
      padding: EdgeInsets.only(bottom: keyboardHeight),
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus(); // Tap anywhere on sheet dismisses keyboard
        },
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: BoxConstraints(
            maxHeight: sheetMaxHeight,
          ),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            bottom: keyboardHeight == 0,
            child: Column(
            children: [
              // Handle Bar
              const SizedBox(height: 10),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withAlpha(40),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 14),

              // Header Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.initialTransaction == null
                          ? (_type == TransactionType.expense ? 'Add Expense' : 'Add Income')
                          : 'Edit Transaction',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        FocusScope.of(context).unfocus();
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // Form Body
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, // Dismiss on drag/scroll
                  padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 36.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Type Segmented Switcher
                        Container(
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.all(4),
                          child: Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    FocusScope.of(context).unfocus();
                                    setState(() {
                                      _type = TransactionType.expense;
                                      _selectedCategory = null;
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    decoration: BoxDecoration(
                                      color: _type == TransactionType.expense
                                          ? const Color(0xFFEF4444)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Center(
                                      child: Text(
                                        'Expense',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: _type == TransactionType.expense
                                              ? Colors.white
                                              : theme.colorScheme.onSurface.withAlpha(160),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    FocusScope.of(context).unfocus();
                                    setState(() {
                                      _type = TransactionType.income;
                                      _selectedCategory = null;
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    decoration: BoxDecoration(
                                      color: _type == TransactionType.income
                                          ? const Color(0xFF10B981)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Center(
                                      child: Text(
                                        'Income',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: _type == TransactionType.income
                                              ? Colors.white
                                              : theme.colorScheme.onSurface.withAlpha(160),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Amount Field
                        TextFormField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          decoration: InputDecoration(
                            labelText: 'Amount',
                            prefixText: '${provider.currencySymbol} ',
                            prefixStyle: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            filled: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Enter amount';
                            if (double.tryParse(val.trim()) == null) return 'Enter valid number';
                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        // Attribute / Category Input
                        Text(
                          'Attribute (e.g. Petrol, Home Loan, EMI)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface.withAlpha(180),
                          ),
                        ),
                        const SizedBox(height: 6),

                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _attributeController,
                                decoration: InputDecoration(
                                  hintText: 'Type or select attribute',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  filled: true,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _isDropdownOpen
                                          ? Icons.arrow_drop_up_rounded
                                          : Icons.arrow_drop_down_rounded,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _isDropdownOpen = !_isDropdownOpen;
                                      });
                                    },
                                  ),
                                ),
                                onTap: () {
                                  setState(() {
                                    _isDropdownOpen = true;
                                  });
                                },
                                onChanged: (val) {
                                  setState(() {
                                    _attributeSearchQuery = val;
                                    _isDropdownOpen = true;
                                    _selectedCategory = null;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Right side '+' button
                            InkWell(
                              onTap: () {
                                _addNewAttribute(_attributeController.text);
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.add_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            ),
                          ],
                        ),

                        if (_attributeController.text.trim().isNotEmpty && !isExactMatchExists)
                          Padding(
                            padding: const EdgeInsets.only(top: 6.0, left: 4.0),
                            child: Text(
                              '⚠️ Attribute not registered. Click "+" on the right to register.',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),

                        if (_isDropdownOpen)
                          Container(
                            margin: const EdgeInsets.only(top: 6),
                            decoration: BoxDecoration(
                              color: theme.cardTheme.color,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: theme.colorScheme.outline.withAlpha(60),
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: matchingCategories.isEmpty
                                ? Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.info_outline, size: 16, color: Colors.orange),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Attribute not found. Tap "+" button on right to register it.',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: theme.colorScheme.onSurface.withAlpha(180),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : ListView.separated(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: matchingCategories.length,
                                    separatorBuilder: (context, index) => const Divider(height: 1),
                                    itemBuilder: (context, index) {
                                      final cat = matchingCategories[index];
                                      return ListTile(
                                        dense: true,
                                        leading: Icon(cat.icon, size: 18, color: cat.color),
                                        title: Text(
                                          cat.name,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                        ),
                                        onTap: () {
                                          FocusScope.of(context).unfocus(); // Unfocus keyboard on item select
                                          setState(() {
                                            _selectedCategory = cat;
                                            _attributeController.text = cat.name;
                                            _isDropdownOpen = false;
                                          });
                                        },
                                      );
                                    },
                                  ),
                          ),

                        // Sub-category Section (Hierarchy: e.g. Shopping -> Fashion, Bakery, Grocery, Festival)
                        const SizedBox(height: 14),
                        Text(
                          'Sub-section / Sub-category (Optional)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface.withAlpha(180),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Quick selection chips from user's previously added sub-attributes for this category
                        Builder(
                          builder: (context) {
                            final currentMainAttr = _attributeController.text.trim();
                            final savedSubAttrs = provider.getSubAttributesForCategory(currentMainAttr);
                            if (savedSubAttrs.isEmpty) return const SizedBox.shrink();

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: savedSubAttrs.map((subAttr) {
                                    final bool isSelected =
                                        _subCategoryController.text.trim().toLowerCase() ==
                                            subAttr.toLowerCase();
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 6.0),
                                      child: ChoiceChip(
                                        label: Text(subAttr),
                                        selected: isSelected,
                                        onSelected: (selected) {
                                          FocusScope.of(context).unfocus();
                                          setState(() {
                                            _subCategoryController.text = selected ? subAttr : '';
                                          });
                                        },
                                        selectedColor: theme.colorScheme.primary.withAlpha(40),
                                        labelStyle: TextStyle(
                                          fontSize: 11,
                                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                          color: isSelected
                                              ? theme.colorScheme.primary
                                              : theme.colorScheme.onSurface,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            );
                          },
                        ),

                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _subCategoryController,
                                decoration: InputDecoration(
                                  hintText: 'e.g. Fashion, Bakery, Grocery, Festival...',
                                  labelText: 'Sub-category Name (e.g. Bakery, Fashion)',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  filled: true,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  prefixIcon: const Icon(Icons.subdirectory_arrow_right_rounded, size: 18),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: () {
                                _addNewSubCategory(_subCategoryController.text);
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.add_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Payment Mode Section (Initially zero attributes / empty)
                        const SizedBox(height: 16),
                        Text(
                          _type == TransactionType.expense
                              ? 'Payment Mode (e.g. Cash, UPI, Card)'
                              : 'Received Mode (e.g. Cash, Bank, UPI)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface.withAlpha(180),
                          ),
                        ),
                        const SizedBox(height: 6),

                        Builder(
                          builder: (context) {
                            final savedModes = provider.paymentModes;
                            if (savedModes.isEmpty) return const SizedBox.shrink();

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: savedModes.map((mode) {
                                    final bool isSelected =
                                        _paymentModeController.text.trim().toLowerCase() ==
                                            mode.toLowerCase();
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 6.0),
                                      child: ChoiceChip(
                                        label: Text(mode),
                                        selected: isSelected,
                                        onSelected: (selected) {
                                          FocusScope.of(context).unfocus();
                                          setState(() {
                                            _paymentModeController.text = selected ? mode : '';
                                          });
                                        },
                                        selectedColor: theme.colorScheme.primary.withAlpha(40),
                                        labelStyle: TextStyle(
                                          fontSize: 11,
                                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                          color: isSelected
                                              ? theme.colorScheme.primary
                                              : theme.colorScheme.onSurface,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            );
                          },
                        ),

                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _paymentModeController,
                                onChanged: (val) {
                                  setState(() {});
                                },
                                decoration: InputDecoration(
                                  hintText: 'Type payment mode (e.g. Cash, UPI)...',
                                  labelText: 'Payment Mode Name',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  filled: true,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  prefixIcon: const Icon(Icons.payment_rounded, size: 18),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: () {
                                _addNewPaymentMode(_paymentModeController.text);
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.add_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Account Used / Payment Detail (Optional, can be blank)
                        const SizedBox(height: 16),
                        Text(
                          'Account Used (Optional - e.g. HDFC, GPay, SBI, or leave blank)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface.withAlpha(180),
                          ),
                        ),
                        const SizedBox(height: 6),

                        Builder(
                          builder: (context) {
                            final currentMode = _paymentModeController.text.trim();
                            final savedSubDetails = provider.getSubDetailsForMode(currentMode);
                            if (savedSubDetails.isEmpty) return const SizedBox.shrink();

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: savedSubDetails.map((subDetail) {
                                    final bool isSelected =
                                        _paymentDetailController.text.trim().toLowerCase() ==
                                            subDetail.toLowerCase();
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 6.0),
                                      child: ChoiceChip(
                                        label: Text(subDetail),
                                        selected: isSelected,
                                        onSelected: (selected) {
                                          FocusScope.of(context).unfocus();
                                          setState(() {
                                            _paymentDetailController.text = selected ? subDetail : '';
                                          });
                                        },
                                        selectedColor: theme.colorScheme.primary.withAlpha(40),
                                        labelStyle: TextStyle(
                                          fontSize: 11,
                                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                          color: isSelected
                                              ? theme.colorScheme.primary
                                              : theme.colorScheme.onSurface,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            );
                          },
                        ),

                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _paymentDetailController,
                                decoration: InputDecoration(
                                  hintText: 'e.g. HDFC Bank, GPay, SBI, or leave blank...',
                                  labelText: 'Account Used (Optional)',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  filled: true,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  prefixIcon: const Icon(Icons.account_balance_wallet_outlined, size: 18),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: () {
                                _addNewPaymentDetail(_paymentDetailController.text);
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.add_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Date Selection Button
                        InkWell(
                          onTap: _pickDate,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest.withAlpha(80),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: theme.colorScheme.outline.withAlpha(50),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_rounded,
                                  size: 18,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Date: ',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: theme.colorScheme.onSurface.withAlpha(160),
                                  ),
                                ),
                                Text(
                                  DateFormat('EEE, MMM dd, yyyy - HH:mm').format(_selectedDate),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Description Input (Renamed from Notes)
                        TextFormField(
                          controller: _notesController,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: 'Description (Optional)',
                            hintText: 'Enter transaction description...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            filled: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _saveForm,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _type == TransactionType.expense
                                  ? const Color(0xFFEF4444)
                                  : const Color(0xFF10B981),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 2,
                            ),
                            child: Text(
                              widget.initialTransaction == null
                                  ? (_type == TransactionType.expense ? 'Save Expense' : 'Save Income')
                                  : 'Update Transaction',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

  // Removed obsolete payment mode chip helpers
}
