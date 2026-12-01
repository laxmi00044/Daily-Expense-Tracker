import 'package:flutter/material.dart';

enum TransactionType { expense, income }

class CategoryModel {
  final String id;
  final String name;
  final TransactionType type;
  final int iconCodePoint;
  final String? iconFontFamily;
  final String? iconFontPackage;
  final int colorValue;
  final bool isCustom;

  CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    required this.iconCodePoint,
    this.iconFontFamily,
    this.iconFontPackage,
    required this.colorValue,
    this.isCustom = false,
  });

  static const List<IconData> availableIcons = [
    Icons.local_gas_station_rounded,
    Icons.home_rounded,
    Icons.account_balance_rounded,
    Icons.shopping_bag_rounded,
    Icons.restaurant_rounded,
    Icons.receipt_long_rounded,
    Icons.shopping_cart_rounded,
    Icons.directions_car_rounded,
    Icons.movie_rounded,
    Icons.medical_services_rounded,
    Icons.school_rounded,
    Icons.flight_rounded,
    Icons.sports_esports_rounded,
    Icons.fitness_center_rounded,
    Icons.pets_rounded,
    Icons.build_rounded,
    Icons.phone_android_rounded,
    Icons.account_balance_wallet_rounded,
    Icons.work_rounded,
    Icons.trending_up_rounded,
    Icons.card_giftcard_rounded,
    Icons.more_horiz_rounded,
    Icons.payments_rounded,
    Icons.savings_rounded,
    Icons.category_rounded,
  ];

  IconData get icon {
    for (final ic in availableIcons) {
      if (ic.codePoint == iconCodePoint) {
        return ic;
      }
    }
    return Icons.category_rounded;
  }

  Color get color => Color(colorValue);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'iconCodePoint': iconCodePoint,
      'iconFontFamily': iconFontFamily,
      'iconFontPackage': iconFontPackage,
      'colorValue': colorValue,
      'isCustom': isCustom,
    };
  }

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      type: TransactionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TransactionType.expense,
      ),
      iconCodePoint: json['iconCodePoint'] as int,
      iconFontFamily: json['iconFontFamily'] as String?,
      iconFontPackage: json['iconFontPackage'] as String?,
      colorValue: json['colorValue'] as int,
      isCustom: json['isCustom'] as bool? ?? false,
    );
  }

  // Clean slate: No default attributes/categories; users create their own main attributes and sub-attributes.
  static List<CategoryModel> get defaultCategories => [];
}
