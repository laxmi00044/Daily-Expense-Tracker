import 'category_model.dart';

class TransactionModel {
  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final CategoryModel category;
  final String subCategory; // e.g., Fashion, Grocery, Bakery under Shopping
  final DateTime date;
  final String paymentMode; // Cash, UPI, Bank Transfer, ATM / Card, Other
  final String paymentDetail; // e.g. GPay, HDFC Bank, SBI Card, ABCD
  final String notes; // Description
  final Map<String, String> customAttributes; // e.g., Petrol bill: Liters, Odometer

  TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    this.subCategory = '',
    required this.date,
    this.paymentMode = 'Cash',
    this.paymentDetail = '',
    this.notes = '',
    this.customAttributes = const {},
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': type.name,
      'category': category.toJson(),
      'subCategory': subCategory,
      'date': date.toIso8601String(),
      'paymentMode': paymentMode,
      'paymentDetail': paymentDetail,
      'notes': notes,
      'customAttributes': customAttributes,
    };
  }

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      type: TransactionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TransactionType.expense,
      ),
      category: CategoryModel.fromJson(
        json['category'] as Map<String, dynamic>,
      ),
      subCategory: json['subCategory'] as String? ?? '',
      date: DateTime.parse(json['date'] as String),
      paymentMode: json['paymentMode'] as String? ?? 'Cash',
      paymentDetail: json['paymentDetail'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      customAttributes: (json['customAttributes'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, v.toString()),
          ) ??
          {},
    );
  }

  TransactionModel copyWith({
    String? id,
    String? title,
    double? amount,
    TransactionType? type,
    CategoryModel? category,
    String? subCategory,
    DateTime? date,
    String? paymentMode,
    String? paymentDetail,
    String? notes,
    Map<String, String>? customAttributes,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      subCategory: subCategory ?? this.subCategory,
      date: date ?? this.date,
      paymentMode: paymentMode ?? this.paymentMode,
      paymentDetail: paymentDetail ?? this.paymentDetail,
      notes: notes ?? this.notes,
      customAttributes: customAttributes ?? Map.from(this.customAttributes),
    );
  }

  String get paymentDisplayString {
    if (paymentMode == 'Cash' || paymentDetail.trim().isEmpty) {
      return paymentMode;
    }
    return '$paymentMode ($paymentDetail)';
  }

  /// Full category display (e.g. "Shopping • Fashion" or "Shopping")
  String get categoryFullDisplay {
    final sub = subCategory.trim();
    if (sub.isEmpty) {
      return category.name;
    }
    return '${category.name} • $sub';
  }
}
