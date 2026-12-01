import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category_model.dart';
import '../providers/expense_provider.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  TransactionType _selectedType = TransactionType.expense;

  final List<IconData> _availableIcons = CategoryModel.availableIcons;

  final List<Color> _availableColors = [
    Colors.orange,
    Colors.pink,
    Colors.deepOrange,
    Colors.blue,
    Colors.green,
    Colors.indigo,
    Colors.purple,
    Colors.red,
    Colors.teal,
    Colors.cyan,
    Colors.amber,
    Colors.lime,
  ];

  void _showAddCategoryDialog(BuildContext context) {
    final nameController = TextEditingController();
    IconData selectedIcon = _availableIcons.first;
    Color selectedColor = _availableColors.first;
    final provider = Provider.of<ExpenseProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final theme = Theme.of(context);
            final mediaQuery = MediaQuery.of(context);
            final keyboardHeight = mediaQuery.viewInsets.bottom;
            final availableHeight = mediaQuery.size.height - keyboardHeight - mediaQuery.padding.top;
            return AnimatedPadding(
              padding: EdgeInsets.only(bottom: keyboardHeight),
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: (availableHeight * 0.9).clamp(320.0, mediaQuery.size.height * 0.85),
                ),
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Add New Custom Category',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),

                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Category Name',
                        hintText: 'e.g. Petrol Bill, Gym, Subscriptions',
                      ),
                    ),

                    const SizedBox(height: 18),

                    const Text('Select Icon', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),

                    SizedBox(
                      height: 120,
                      child: GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                        ),
                        itemCount: _availableIcons.length,
                        itemBuilder: (context, index) {
                          final icon = _availableIcons[index];
                          final isSelected = selectedIcon == icon;
                          return InkWell(
                            onTap: () => setModalState(() => selectedIcon = icon),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? selectedColor.withAlpha(50)
                                    : theme.colorScheme.surfaceContainerHighest.withAlpha(80),
                                shape: BoxShape.circle,
                                border: isSelected ? Border.all(color: selectedColor, width: 2) : null,
                              ),
                              child: Icon(
                                icon,
                                color: isSelected ? selectedColor : theme.colorScheme.onSurface,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 18),

                    const Text('Select Color', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),

                    Wrap(
                      spacing: 8,
                      children: _availableColors.map((color) {
                        final isSelected = selectedColor == color;
                        return InkWell(
                          onTap: () => setModalState(() => selectedColor = color),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          final name = nameController.text.trim();
                          if (name.isNotEmpty) {
                            final category = CategoryModel(
                              id: 'cat_custom_${DateTime.now().millisecondsSinceEpoch}',
                              name: name,
                              type: _selectedType,
                              iconCodePoint: selectedIcon.codePoint,
                              colorValue: selectedColor.toARGB32(),
                              isCustom: true,
                            );
                            provider.addCategory(category);
                            Navigator.pop(ctx);
                          }
                        },
                        child: const Text('Save Category'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<ExpenseProvider>(context);

    final filteredCategories = provider.categories
        .where((c) => c.type == _selectedType)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Categories'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          children: [
            // Segmented Toggle Button
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withAlpha(100),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Expenses')),
                      selected: _selectedType == TransactionType.expense,
                      selectedColor: const Color(0xFFEF4444),
                      labelStyle: TextStyle(
                        color: _selectedType == TransactionType.expense ? Colors.white : null,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedType = TransactionType.expense);
                      },
                    ),
                  ),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Income')),
                      selected: _selectedType == TransactionType.income,
                      selectedColor: const Color(0xFF10B981),
                      labelStyle: TextStyle(
                        color: _selectedType == TransactionType.income ? Colors.white : null,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedType = TransactionType.income);
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            Expanded(
              child: ListView.builder(
                itemCount: filteredCategories.length,
                itemBuilder: (context, index) {
                  final cat = filteredCategories[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: cat.color.withAlpha(30),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(cat.icon, color: cat.color),
                      ),
                      title: Text(
                        cat.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        cat.isCustom ? 'Custom Category' : 'Default System Category',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onSurface.withAlpha(140),
                        ),
                      ),
                      trailing: cat.isCustom
                          ? IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                              onPressed: () => provider.deleteCategory(cat.id),
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddCategoryDialog(context),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Add Category', style: TextStyle(color: Colors.white)),
        backgroundColor: theme.colorScheme.primary,
      ),
    );
  }
}
