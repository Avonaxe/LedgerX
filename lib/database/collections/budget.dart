import 'package:isar/isar.dart';

part 'budget.g.dart';

@collection
class Budget {
  Id id = Isar.autoIncrement;

  late int month; // 1-12
  late int year;

  double totalBudget = 0.0;

  // Category budgets stored as parallel lists (Isar doesn't support maps)
  List<int> categoryIds = [];
  List<double> categoryBudgets = [];

  DateTime createdAt = DateTime.now();

  // Helper to get budget for a specific category
  double? getBudgetForCategory(int categoryId) {
    final index = categoryIds.indexOf(categoryId);
    if (index == -1) return null;
    return categoryBudgets[index];
  }

  // Helper to set budget for a specific category
  void setCategoryBudget(int categoryId, double amount) {
    final index = categoryIds.indexOf(categoryId);
    if (index == -1) {
      categoryIds.add(categoryId);
      categoryBudgets.add(amount);
    } else {
      categoryBudgets[index] = amount;
    }
  }

  @override
  String toString() =>
      'Budget(id: $id, month: $month/$year, total: $totalBudget)';
}
