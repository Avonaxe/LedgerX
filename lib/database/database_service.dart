import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'collections/category.dart';
import 'collections/wallet.dart';
import 'collections/transaction_record.dart';
import 'collections/budget.dart';
import 'collections/user_profile.dart';
import '../core/constants/app_constants.dart';

class DatabaseService {
  static late Isar _isar;

  static Isar get instance => _isar;

  static Future<void> initialize() async {
    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      [
        CategorySchema,
        WalletSchema,
        TransactionRecordSchema,
        BudgetSchema,
        UserProfileSchema,
      ],
      directory: dir.path,
    );

    // Seed defaults on first launch
    await _seedDefaults();
  }

  static Future<void> _seedDefaults() async {
    // Seed categories if empty
    final categoryCount = await _isar.categorys.count();
    if (categoryCount == 0) {
      await _isar.writeTxn(() async {
        // Expense categories
        for (final cat in AppConstants.defaultExpenseCategories) {
          final category = Category()
            ..name = cat['name'] as String
            ..type = CategoryType.expense
            ..icon = cat['icon'] as int
            ..color = cat['color'] as int;
          await _isar.categorys.put(category);
        }
        // Income categories
        for (final cat in AppConstants.defaultIncomeCategories) {
          final category = Category()
            ..name = cat['name'] as String
            ..type = CategoryType.income
            ..icon = cat['icon'] as int
            ..color = cat['color'] as int;
          await _isar.categorys.put(category);
        }
      });
    }

    // Seed wallets if empty
    final walletCount = await _isar.wallets.count();
    if (walletCount == 0) {
      await _isar.writeTxn(() async {
        for (final w in AppConstants.defaultWallets) {
          final wallet = Wallet()
            ..name = w['name'] as String
            ..icon = w['icon'] as int
            ..color = w['color'] as int
            ..balance = 0.0;
          await _isar.wallets.put(wallet);
        }
      });
    }

    // Create default user profile if empty
    final userCount = await _isar.userProfiles.count();
    if (userCount == 0) {
      await _isar.writeTxn(() async {
        final user = UserProfile()
          ..name = 'User'
          ..currency = '₹'
          ..currencyCode = 'INR';
        await _isar.userProfiles.put(user);
      });
    }
  }

  static Future<void> clearAll() async {
    await _isar.writeTxn(() async {
      await _isar.clear();
    });
    await _seedDefaults();
  }
}
