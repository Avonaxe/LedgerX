import 'package:isar/isar.dart';
import '../../database/database_service.dart';
import '../../database/collections/transaction_record.dart';
import '../../database/collections/wallet.dart';
import '../../database/collections/category.dart';
import '../../database/collections/budget.dart';
import '../../database/collections/user_profile.dart';

class TransactionRepository {
  Isar get _isar => DatabaseService.instance;

  // ─── Transactions ──────────────────────────────────────────────

  Future<List<TransactionRecord>> getAllTransactions() async {
    return _isar.transactionRecords.where().sortByDateDesc().findAll();
  }

  Future<List<TransactionRecord>> getTransactionsByMonth(
      int month, int year) async {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59);
    return _isar.transactionRecords
        .where()
        .dateBetween(start, end)
        .sortByDateDesc()
        .findAll();
  }

  Future<List<TransactionRecord>> getTransactionsByDateRange(
      DateTime start, DateTime end) async {
    return _isar.transactionRecords
        .where()
        .dateBetween(start, end)
        .sortByDateDesc()
        .findAll();
  }

  Future<List<TransactionRecord>> getTransactionsByCategory(
      int categoryId) async {
    return _isar.transactionRecords
        .filter()
        .categoryIdEqualTo(categoryId)
        .sortByDateDesc()
        .findAll();
  }

  Future<List<TransactionRecord>> getTransactionsByWallet(
      int walletId) async {
    return _isar.transactionRecords
        .filter()
        .walletIdEqualTo(walletId)
        .sortByDateDesc()
        .findAll();
  }

  Future<List<TransactionRecord>> getTransactionsByType(
      TransactionType type) async {
    return _isar.transactionRecords
        .filter()
        .typeEqualTo(type)
        .sortByDateDesc()
        .findAll();
  }

  Future<List<TransactionRecord>> searchTransactions(String query) async {
    return _isar.transactionRecords
        .filter()
        .noteContains(query, caseSensitive: false)
        .sortByDateDesc()
        .findAll();
  }

  Future<int> addTransaction(TransactionRecord transaction) async {
    int id = 0;
    await _isar.writeTxn(() async {
      id = await _isar.transactionRecords.put(transaction);

      // Update wallet balance
      final wallet =
          await _isar.wallets.get(transaction.walletId);
      if (wallet != null) {
        if (transaction.type == TransactionType.income) {
          wallet.balance += transaction.amount;
        } else {
          wallet.balance -= transaction.amount;
        }
        await _isar.wallets.put(wallet);
      }
    });
    return id;
  }

  Future<void> updateTransaction(
      TransactionRecord updated, TransactionRecord? old) async {
    await _isar.writeTxn(() async {
      // Reverse old wallet impact
      if (old != null) {
        final oldWallet = await _isar.wallets.get(old.walletId);
        if (oldWallet != null) {
          if (old.type == TransactionType.income) {
            oldWallet.balance -= old.amount;
          } else {
            oldWallet.balance += old.amount;
          }
          await _isar.wallets.put(oldWallet);
        }
      }

      // Apply new wallet impact
      final newWallet = await _isar.wallets.get(updated.walletId);
      if (newWallet != null) {
        if (updated.type == TransactionType.income) {
          newWallet.balance += updated.amount;
        } else {
          newWallet.balance -= updated.amount;
        }
        await _isar.wallets.put(newWallet);
      }

      await _isar.transactionRecords.put(updated);
    });
  }

  Future<void> deleteTransaction(TransactionRecord transaction) async {
    await _isar.writeTxn(() async {
      // Reverse wallet impact
      final wallet = await _isar.wallets.get(transaction.walletId);
      if (wallet != null) {
        if (transaction.type == TransactionType.income) {
          wallet.balance -= transaction.amount;
        } else {
          wallet.balance += transaction.amount;
        }
        await _isar.wallets.put(wallet);
      }

      await _isar.transactionRecords.delete(transaction.id);
    });
  }

  // ─── Aggregation ──────────────────────────────────────────────

  Future<double> getTotalIncome(int month, int year) async {
    final transactions = await getTransactionsByMonth(month, year);
    return transactions
        .where((t) => t.type == TransactionType.income)
        .fold<double>(0.0, (sum, t) => sum + t.amount);
  }

  Future<double> getTotalExpense(int month, int year) async {
    final transactions = await getTransactionsByMonth(month, year);
    return transactions
        .where((t) => t.type == TransactionType.expense)
        .fold<double>(0.0, (sum, t) => sum + t.amount);
  }

  Future<Map<int, double>> getExpensesByCategory(int month, int year) async {
    final transactions = await getTransactionsByMonth(month, year);
    final Map<int, double> result = {};
    for (final t in transactions) {
      if (t.type == TransactionType.expense) {
        result[t.categoryId] = (result[t.categoryId] ?? 0) + t.amount;
      }
    }
    return result;
  }

  Future<Map<int, double>> getDailySpending(int month, int year) async {
    final transactions = await getTransactionsByMonth(month, year);
    final Map<int, double> result = {};
    for (final t in transactions) {
      if (t.type == TransactionType.expense) {
        final day = t.date.day;
        result[day] = (result[day] ?? 0) + t.amount;
      }
    }
    return result;
  }

  // ─── Categories ──────────────────────────────────────────────

  Future<List<Category>> getAllCategories() async {
    return _isar.categorys.where().findAll();
  }

  Future<List<Category>> getCategoriesByType(CategoryType type) async {
    return _isar.categorys.filter().typeEqualTo(type).findAll();
  }

  Future<Category?> getCategoryById(int id) async {
    return _isar.categorys.get(id);
  }

  Future<int> addCategory(Category category) async {
    int id = 0;
    await _isar.writeTxn(() async {
      id = await _isar.categorys.put(category);
    });
    return id;
  }

  Future<void> updateCategory(Category category) async {
    await _isar.writeTxn(() async {
      await _isar.categorys.put(category);
    });
  }

  Future<void> deleteCategory(int id) async {
    await _isar.writeTxn(() async {
      await _isar.categorys.delete(id);
    });
  }

  // ─── Wallets ──────────────────────────────────────────────

  Future<List<Wallet>> getAllWallets() async {
    return _isar.wallets.where().findAll();
  }

  Future<Wallet?> getWalletById(int id) async {
    return _isar.wallets.get(id);
  }

  Future<int> addWallet(Wallet wallet) async {
    int id = 0;
    await _isar.writeTxn(() async {
      id = await _isar.wallets.put(wallet);
    });
    return id;
  }

  Future<void> updateWallet(Wallet wallet) async {
    await _isar.writeTxn(() async {
      await _isar.wallets.put(wallet);
    });
  }

  Future<void> deleteWallet(int id) async {
    await _isar.writeTxn(() async {
      await _isar.wallets.delete(id);
    });
  }

  Future<double> getTotalBalance() async {
    final wallets = await getAllWallets();
    return wallets.fold<double>(0.0, (sum, w) => sum + w.balance);
  }

  Future<void> transferBetweenWallets(
      int fromId, int toId, double amount) async {
    await _isar.writeTxn(() async {
      final from = await _isar.wallets.get(fromId);
      final to = await _isar.wallets.get(toId);
      if (from != null && to != null) {
        from.balance -= amount;
        to.balance += amount;
        await _isar.wallets.put(from);
        await _isar.wallets.put(to);
      }
    });
  }

  // ─── Budget ──────────────────────────────────────────────

  Future<Budget?> getBudget(int month, int year) async {
    return _isar.budgets
        .filter()
        .monthEqualTo(month)
        .yearEqualTo(year)
        .findFirst();
  }

  Future<int> saveBudget(Budget budget) async {
    int id = 0;
    await _isar.writeTxn(() async {
      id = await _isar.budgets.put(budget);
    });
    return id;
  }

  // ─── User Profile ──────────────────────────────────────────────

  Future<UserProfile?> getUserProfile() async {
    return _isar.userProfiles.where().findFirst();
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    await _isar.writeTxn(() async {
      await _isar.userProfiles.put(profile);
    });
  }

  // ─── Recurring ──────────────────────────────────────────────

  Future<List<TransactionRecord>> getRecurringTransactions() async {
    return _isar.transactionRecords
        .filter()
        .isRecurringEqualTo(true)
        .recurrenceTypeGreaterThan(RecurrenceType.none)
        .findAll();
  }
}
