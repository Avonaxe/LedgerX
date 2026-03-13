import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:csv/csv.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../../../providers/app_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/extensions/number_extensions.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../database/collections/transaction_record.dart';
import '../../../../database/collections/category.dart';
import '../../../../database/collections/wallet.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  'Analytics',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
              ),
            ),

            // Monthly Summary Card
            SliverToBoxAdapter(child: _buildMonthlySummary(context, ref)),

            // Category Breakdown
            SliverToBoxAdapter(child: _buildCategoryBreakdown(context, ref)),

            // Spending Comparison (last 2 months)
            SliverToBoxAdapter(child: _buildSpendingComparison(context, ref)),

            // Export Button
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton.icon(
                  onPressed: () => _exportToCsv(context, ref),
                  icon: const Icon(Icons.download),
                  label: const Text('Export to CSV'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.darkCard,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlySummary(BuildContext context, WidgetRef ref) {
    final income = ref.watch(monthlyIncomeProvider);
    final expense = ref.watch(monthlyExpenseProvider);
    final selectedMonth = ref.watch(selectedMonthProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.darkCard,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Monthly Summary',
                    style: Theme.of(context).textTheme.titleLarge),
                Text(selectedMonth.monthShort,
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 20),
            income.when(
              data: (incomeVal) => expense.when(
                data: (expenseVal) {
                  final savings = incomeVal - expenseVal;
                  final savingsRate =
                      incomeVal > 0 ? (savings / incomeVal * 100) : 0.0;

                  return Column(
                    children: [
                      _summaryRow(context, 'Total Income', incomeVal,
                          AppTheme.incomeColor),
                      const SizedBox(height: 10),
                      _summaryRow(context, 'Total Expense', expenseVal,
                          AppTheme.expenseColor),
                      const Divider(height: 24),
                      _summaryRow(
                        context,
                        'Net Savings',
                        savings,
                        savings >= 0
                            ? AppTheme.incomeColor
                            : AppTheme.expenseColor,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Savings Rate',
                              style:
                                  Theme.of(context).textTheme.bodyMedium),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: savingsRate >= 20
                                  ? AppTheme.incomeColor
                                      .withValues(alpha: 0.15)
                                  : AppTheme.warningColor
                                      .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              savingsRate.toPercentage(),
                              style: TextStyle(
                                color: savingsRate >= 20
                                    ? AppTheme.incomeColor
                                    : AppTheme.warningColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error: $e'),
              ),
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(
      BuildContext context, String label, double value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        Text(
          value.toCurrency(),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }

  Widget _buildCategoryBreakdown(BuildContext context, WidgetRef ref) {
    final expensesByCategory = ref.watch(expensesByCategoryProvider);
    final categories = ref.watch(categoriesProvider);
    final expense = ref.watch(monthlyExpenseProvider);

    return expensesByCategory.when(
      data: (data) {
        if (data.isEmpty) return const SizedBox.shrink();

        final sortedEntries = data.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.darkCard,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Category Breakdown',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                ...categories.when(
                  data: (cats) => expense.when(
                    data: (totalExpense) => sortedEntries.map((entry) {
                      final cat = cats.firstWhere(
                        (c) => c.id == entry.key,
                        orElse: () => Category()..name = 'Unknown',
                      );
                      final percentage = totalExpense > 0
                          ? entry.value / totalExpense
                          : 0.0;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: Color(cat.color)
                                        .withValues(alpha: 0.15),
                                    borderRadius:
                                        BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    IconData(cat.icon,
                                        fontFamily: 'MaterialIcons'),
                                    color: Color(cat.color),
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    cat.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium,
                                  ),
                                ),
                                Text(
                                  entry.value.toCurrency(),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: percentage,
                                minHeight: 4,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.06),
                                valueColor: AlwaysStoppedAnimation(
                                    Color(cat.color)),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    loading: () => [const SizedBox.shrink()],
                    error: (_, __) => [const SizedBox.shrink()],
                  ),
                  loading: () => [const SizedBox.shrink()],
                  error: (_, __) => [const SizedBox.shrink()],
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildSpendingComparison(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(selectedMonthProvider);
    final repo = ref.read(repositoryProvider);

    return FutureBuilder(
      future: Future.wait([
        repo.getTotalExpense(selectedMonth.month, selectedMonth.year),
        repo.getTotalExpense(
          selectedMonth.month == 1 ? 12 : selectedMonth.month - 1,
          selectedMonth.month == 1
              ? selectedMonth.year - 1
              : selectedMonth.year,
        ),
      ]),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final currentMonth = snapshot.data![0];
        final lastMonth = snapshot.data![1];

        if (currentMonth == 0 && lastMonth == 0) {
          return const SizedBox.shrink();
        }

        final maxVal = currentMonth > lastMonth ? currentMonth : lastMonth;
        if (maxVal == 0) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.darkCard,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Month Comparison',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 20),
                SizedBox(
                  height: 160,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      barTouchData: BarTouchData(
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            return BarTooltipItem(
                              rod.toY.toCurrency(),
                              const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600),
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final labels = ['Last Month', 'This Month'];
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  labels[value.toInt()],
                                  style: const TextStyle(
                                      color: Colors.white54, fontSize: 11),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      barGroups: [
                        BarChartGroupData(x: 0, barRods: [
                          BarChartRodData(
                            toY: lastMonth,
                            color: Colors.white24,
                            width: 32,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ]),
                        BarChartGroupData(x: 1, barRods: [
                          BarChartRodData(
                            toY: currentMonth,
                            color: AppTheme.primaryColor,
                            width: 32,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ]),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _exportToCsv(BuildContext context, WidgetRef ref) async {
    try {
      final repo = ref.read(repositoryProvider);
      final transactions = await repo.getAllTransactions();
      final categories = await repo.getAllCategories();
      final wallets = await repo.getAllWallets();

      final rows = <List<String>>[
        ['Date', 'Type', 'Category', 'Wallet', 'Amount', 'Note'],
        ...transactions.map((t) {
          final cat = categories.firstWhere(
            (c) => c.id == t.categoryId,
            orElse: () => Category()..name = 'Unknown',
          );
          final wallet = wallets.firstWhere(
            (w) => w.id == t.walletId,
            orElse: () => Wallet()..name = 'Unknown',
          );
          return [
            t.date.formatted,
            t.type == TransactionType.income ? 'Income' : 'Expense',
            cat.name,
            wallet.name,
            t.amount.toString(),
            t.note ?? '',
          ];
        }),
      ];

      final csv = const ListToCsvConverter().convert(rows);
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/ledgerx_export.csv');
      await file.writeAsString(csv);

      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'LedgerX Transactions Export',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }
}
