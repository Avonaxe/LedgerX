
class AppConstants {
  AppConstants._();

  // App info
  static const String appName = 'LedgerX';
  static const String appVersion = '1.0.0';

  // Default currency
  static const String defaultCurrency = '₹';
  static const String defaultCurrencyCode = 'INR';

  // Default categories - Expense
  static const List<Map<String, dynamic>> defaultExpenseCategories = [
    {'name': 'Food & Dining', 'icon': 0xe533, 'color': 0xFFFF6B6B},
    {'name': 'Rent', 'icon': 0xe318, 'color': 0xFF6C63FF},
    {'name': 'Travel', 'icon': 0xe1d5, 'color': 0xFF03DAC6},
    {'name': 'Entertainment', 'icon': 0xe54d, 'color': 0xFFFFD93D},
    {'name': 'Shopping', 'icon': 0xf37c, 'color': 0xFFE91E63},
    {'name': 'Utilities', 'icon': 0xe0cf, 'color': 0xFF4CAF50},
    {'name': 'Health', 'icon': 0xe3e9, 'color': 0xFFFF9800},
    {'name': 'Education', 'icon': 0xe80c, 'color': 0xFF9C27B0},
    {'name': 'Groceries', 'icon': 0xf37c, 'color': 0xFF00BCD4},
    {'name': 'Other', 'icon': 0xe5d3, 'color': 0xFF607D8B},
  ];

  // Default categories - Income
  static const List<Map<String, dynamic>> defaultIncomeCategories = [
    {'name': 'Salary', 'icon': 0xe850, 'color': 0xFF4CAF50},
    {'name': 'Freelance', 'icon': 0xef3a, 'color': 0xFF6C63FF},
    {'name': 'Investment', 'icon': 0xe906, 'color': 0xFFFF9800},
    {'name': 'Gift', 'icon': 0xe8f6, 'color': 0xFFE91E63},
    {'name': 'Other', 'icon': 0xe5d3, 'color': 0xFF607D8B},
  ];

  // Default wallets
  static const List<Map<String, dynamic>> defaultWallets = [
    {'name': 'Cash', 'icon': 0xe850, 'color': 0xFF4CAF50},
    {'name': 'Bank Account', 'icon': 0xe84f, 'color': 0xFF6C63FF},
    {'name': 'UPI', 'icon': 0xe8f6, 'color': 0xFF03DAC6},
    {'name': 'Credit Card', 'icon': 0xe870, 'color': 0xFFFF6B6B},
  ];

  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Budget thresholds
  static const double budgetWarningThreshold = 0.80;
  static const double budgetDangerThreshold = 1.0;
}
