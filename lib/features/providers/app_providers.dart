import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repository.dart';
import '../../database/collections/transaction_record.dart';
import '../../database/collections/category.dart';
import '../../database/collections/wallet.dart';
import '../../database/collections/budget.dart';
import '../../database/collections/user_profile.dart';

// ─── Repository Provider ──────────────────────────────────────────────

final repositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository();
});

// ─── Selected Month ──────────────────────────────────────────────

final selectedMonthProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

// ─── Transactions ──────────────────────────────────────────────

final transactionsProvider =
    FutureProvider.autoDispose<List<TransactionRecord>>((ref) async {
  final repo = ref.read(repositoryProvider);
  final month = ref.watch(selectedMonthProvider);
  return repo.getTransactionsByMonth(month.month, month.year);
});

final allTransactionsProvider =
    FutureProvider.autoDispose<List<TransactionRecord>>((ref) async {
  final repo = ref.read(repositoryProvider);
  return repo.getAllTransactions();
});

// ─── Categories ──────────────────────────────────────────────

final categoriesProvider =
    FutureProvider.autoDispose<List<Category>>((ref) async {
  final repo = ref.read(repositoryProvider);
  return repo.getAllCategories();
});

final expenseCategoriesProvider =
    FutureProvider.autoDispose<List<Category>>((ref) async {
  final repo = ref.read(repositoryProvider);
  return repo.getCategoriesByType(CategoryType.expense);
});

final incomeCategoriesProvider =
    FutureProvider.autoDispose<List<Category>>((ref) async {
  final repo = ref.read(repositoryProvider);
  return repo.getCategoriesByType(CategoryType.income);
});

// ─── Wallets ──────────────────────────────────────────────

final walletsProvider =
    FutureProvider.autoDispose<List<Wallet>>((ref) async {
  final repo = ref.read(repositoryProvider);
  return repo.getAllWallets();
});

final totalBalanceProvider = FutureProvider.autoDispose<double>((ref) async {
  final repo = ref.read(repositoryProvider);
  return repo.getTotalBalance();
});

// ─── Dashboard Aggregation ──────────────────────────────────────────────

final monthlyIncomeProvider = FutureProvider.autoDispose<double>((ref) async {
  final repo = ref.read(repositoryProvider);
  final month = ref.watch(selectedMonthProvider);
  return repo.getTotalIncome(month.month, month.year);
});

final monthlyExpenseProvider =
    FutureProvider.autoDispose<double>((ref) async {
  final repo = ref.read(repositoryProvider);
  final month = ref.watch(selectedMonthProvider);
  return repo.getTotalExpense(month.month, month.year);
});

final expensesByCategoryProvider =
    FutureProvider.autoDispose<Map<int, double>>((ref) async {
  final repo = ref.read(repositoryProvider);
  final month = ref.watch(selectedMonthProvider);
  return repo.getExpensesByCategory(month.month, month.year);
});

final dailySpendingProvider =
    FutureProvider.autoDispose<Map<int, double>>((ref) async {
  final repo = ref.read(repositoryProvider);
  final month = ref.watch(selectedMonthProvider);
  return repo.getDailySpending(month.month, month.year);
});

// ─── Budget ──────────────────────────────────────────────

final budgetProvider = FutureProvider.autoDispose<Budget?>((ref) async {
  final repo = ref.read(repositoryProvider);
  final month = ref.watch(selectedMonthProvider);
  return repo.getBudget(month.month, month.year);
});

// ─── User Profile ──────────────────────────────────────────────

final userProfileProvider =
    FutureProvider.autoDispose<UserProfile?>((ref) async {
  final repo = ref.read(repositoryProvider);
  return repo.getUserProfile();
});

// ─── Transaction Filter State ──────────────────────────────────────────────

enum TransactionFilter { all, income, expense }

final transactionFilterProvider = StateProvider<TransactionFilter>((ref) {
  return TransactionFilter.all;
});

final searchQueryProvider = StateProvider<String>((ref) => '');

final filteredTransactionsProvider =
    FutureProvider.autoDispose<List<TransactionRecord>>((ref) async {
  final transactions = await ref.watch(transactionsProvider.future);
  final filter = ref.watch(transactionFilterProvider);
  final query = ref.watch(searchQueryProvider);

  var filtered = transactions;

  // Apply type filter
  if (filter == TransactionFilter.income) {
    filtered =
        filtered.where((t) => t.type == TransactionType.income).toList();
  } else if (filter == TransactionFilter.expense) {
    filtered =
        filtered.where((t) => t.type == TransactionType.expense).toList();
  }

  // Apply search filter
  if (query.isNotEmpty) {
    filtered = filtered
        .where((t) =>
            (t.note?.toLowerCase().contains(query.toLowerCase()) ?? false) ||
            t.amount.toString().contains(query))
        .toList();
  }

  return filtered;
});

// ─── Refresh Trigger ──────────────────────────────────────────────

// Increment to force all data to re-fetch
final refreshTriggerProvider = StateProvider<int>((ref) => 0);

void refreshAllData(WidgetRef ref) {
  ref.invalidate(transactionsProvider);
  ref.invalidate(allTransactionsProvider);
  ref.invalidate(walletsProvider);
  ref.invalidate(totalBalanceProvider);
  ref.invalidate(monthlyIncomeProvider);
  ref.invalidate(monthlyExpenseProvider);
  ref.invalidate(expensesByCategoryProvider);
  ref.invalidate(dailySpendingProvider);
  ref.invalidate(budgetProvider);
  ref.invalidate(categoriesProvider);
  ref.invalidate(expenseCategoriesProvider);
  ref.invalidate(incomeCategoriesProvider);
}
