class ExpenseCategory {
  final String id;
  final String name;
  final String icon;
  final bool isDefault;

  const ExpenseCategory({
    required this.id,
    required this.name,
    required this.icon,
    this.isDefault = false,
  });

  static const defaults = <ExpenseCategory>[
    ExpenseCategory(id: 'food', name: '餐飲', icon: '🍜', isDefault: true),
    ExpenseCategory(id: 'transport', name: '交通', icon: '🚗', isDefault: true),
    ExpenseCategory(id: 'daily', name: '日用品', icon: '🧴', isDefault: true),
    ExpenseCategory(id: 'medical', name: '醫療', icon: '💊', isDefault: true),
    ExpenseCategory(id: 'entertainment', name: '娛樂', icon: '🎬', isDefault: true),
    ExpenseCategory(id: 'other', name: '其他', icon: '📦', isDefault: true),
  ];
}
