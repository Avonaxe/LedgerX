import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../providers/app_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/extensions/number_extensions.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../database/collections/category.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(selectedMonthProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LedgerX',
                          style: Theme.of(context)
                              .textTheme
                              .headlineLarge
                              ?.copyWith(
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Your financial overview',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    _buildMonthSelector(context, ref, selectedMonth),
                  ],
                ),
              ),
            ),

            // Balance Card
            SliverToBoxAdapter(child: _buildBalanceCard(context, ref)),

            // Income / Expense row
            SliverToBoxAdapter(child: _buildIncomeExpenseRow(context, ref)),

            // Budget Progress
            SliverToBoxAdapter(child: _buildBudgetProgress(context, ref)),

            // Spending Pie Chart
            SliverToBoxAdapter(child: _buildCategoryPieChart(context, ref)),

            // Daily Spending Trend
            SliverToBoxAdapter(child: _buildDailySpendingChart(context, ref)),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthSelector(
      BuildContext context, WidgetRef ref, DateTime selected) {
    return GestureDetector(
      onTap: () => _showMonthPicker(context, ref, selected),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.darkCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: AppTheme.primaryColor.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.calendar_month,
                size: 18, color: AppTheme.primaryColor),
            const SizedBox(width: 6),
            Text(
              selected.monthShort,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(width: 4),
            Icon(Icons.keyboard_arrow_down,
                size: 18, color: Colors.white54),
          ],
        ),
      ),
    );
  }

  void _showMonthPicker(
      BuildContext context, WidgetRef ref, DateTime current) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 300,
          child: Column(
            children: [
              Text('Select Month',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 2.5,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: 12,
                  itemBuilder: (context, index) {
                    final month = DateTime(current.year, index + 1);
                    final isSelected = month.month == current.month;
                    return GestureDetector(
                      onTap: () {
                        ref.read(selectedMonthProvider.notifier).state =
                            DateTime(current.year, index + 1);
                        Navigator.pop(context);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryColor
                              : AppTheme.darkCardAlt,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          month.monthShort.split(' ').first,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white70,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBalanceCard(BuildContext context, WidgetRef ref) {
    final totalBalance = ref.watch(totalBalanceProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.primaryColor,
              AppTheme.primaryColor.withValues(alpha: 0.7),
              const Color(0xFF8B5CF6),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.account_balance_wallet,
                      color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                Text(
                  'Total Balance',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            totalBalance.when(
              data: (balance) => Text(
                balance.toCurrency(),
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              loading: () => const SizedBox(
                height: 40,
                child: Center(
                    child:
                        CircularProgressIndicator(color: Colors.white)),
              ),
              error: (e, _) => Text('Error: $e',
                  style: const TextStyle(color: Colors.white70)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIncomeExpenseRow(BuildContext context, WidgetRef ref) {
    final income = ref.watch(monthlyIncomeProvider);
    final expense = ref.watch(monthlyExpenseProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              context,
              'Income',
              income,
              Icons.arrow_downward_rounded,
              AppTheme.incomeColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              context,
              'Expense',
              expense,
              Icons.arrow_upward_rounded,
              AppTheme.expenseColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String label,
      AsyncValue<double> value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 12),
          value.when(
            data: (amount) => Text(
              amount.toCurrency(),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
            ),
            loading: () =>
                const SizedBox(height: 24, child: CircularProgressIndicator()),
            error: (e, _) =>
                Text('Error', style: TextStyle(color: color)),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetProgress(BuildContext context, WidgetRef ref) {
    final budget = ref.watch(budgetProvider);
    final expense = ref.watch(monthlyExpenseProvider);

    return budget.when(
      data: (budgetData) {
        if (budgetData == null || budgetData.totalBudget <= 0) {
          return const SizedBox.shrink();
        }

        return expense.when(
          data: (spent) {
            final progress = spent / budgetData.totalBudget;
            final remaining = budgetData.totalBudget - spent;
            final isWarning = progress >= 0.8;
            final isExceeded = progress >= 1.0;

            return Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isExceeded
                        ? AppTheme.expenseColor.withValues(alpha: 0.3)
                        : isWarning
                            ? AppTheme.warningColor.withValues(alpha: 0.3)
                            : Colors.transparent,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Monthly Budget',
                            style: Theme.of(context).textTheme.titleMedium),
                        if (isExceeded)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppTheme.expenseColor
                                  .withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text('Exceeded!',
                                style: TextStyle(
                                    color: AppTheme.expenseColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600)),
                          )
                        else if (isWarning)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppTheme.warningColor
                                  .withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text('Warning',
                                style: TextStyle(
                                    color: AppTheme.warningColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress.clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: Colors.white.withValues(alpha: 0.08),
                        valueColor: AlwaysStoppedAnimation(
                          isExceeded
                              ? AppTheme.expenseColor
                              : isWarning
                                  ? AppTheme.warningColor
                                  : AppTheme.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Spent: ${spent.toCurrency()}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          remaining >= 0
                              ? 'Left: ${remaining.toCurrency()}'
                              : 'Over: ${(-remaining).toCurrency()}',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                color: isExceeded
                                    ? AppTheme.expenseColor
                                    : AppTheme.incomeColor,
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildCategoryPieChart(BuildContext context, WidgetRef ref) {
    final expensesByCategory = ref.watch(expensesByCategoryProvider);
    final categories = ref.watch(categoriesProvider);

    return expensesByCategory.when(
      data: (data) {
        if (data.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.pie_chart_outline,
                        size: 48,
                        color: Colors.white.withValues(alpha: 0.2)),
                    const SizedBox(height: 8),
                    Text(
                      'No expenses this month',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final total = data.values.fold(0.0, (s, v) => s + v);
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
                Text('Spending by Category',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 20),
                SizedBox(
                  height: 200,
                  child: Row(
                    children: [
                      Expanded(
                        child: PieChart(
                          PieChartData(
                            pieTouchData: PieTouchData(enabled: true),
                            borderData: FlBorderData(show: false),
                            sectionsSpace: 2,
                            centerSpaceRadius: 40,
                            sections: sortedEntries
                                .asMap()
                                .entries
                                .map((entry) {
                              final colorIndex =
                                  entry.key % AppTheme.chartColors.length;
                              final percentage =
                                  (entry.value.value / total * 100);
                              return PieChartSectionData(
                                color: AppTheme.chartColors[colorIndex],
                                value: entry.value.value,
                                title:
                                    '${percentage.toStringAsFixed(0)}%',
                                radius: 55,
                                titleStyle: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      categories.when(
                        data: (cats) {
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: sortedEntries
                                .take(5)
                                .toList()
                                .asMap()
                                .entries
                                .map((entry) {
                              final cat = cats.firstWhere(
                                (c) => c.id == entry.value.key,
                                orElse: () => Category()..name = 'Unknown',
                              );
                              final colorIndex =
                                  entry.key % AppTheme.chartColors.length;
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 3),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color:
                                            AppTheme.chartColors[colorIndex],
                                        borderRadius:
                                            BorderRadius.circular(3),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      cat.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          );
                        },
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Padding(
        padding: EdgeInsets.all(40),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Text('Error: $e'),
    );
  }

  Widget _buildDailySpendingChart(BuildContext context, WidgetRef ref) {
    final dailySpending = ref.watch(dailySpendingProvider);
    final selectedMonth = ref.watch(selectedMonthProvider);

    return dailySpending.when(
      data: (data) {
        if (data.isEmpty) return const SizedBox.shrink();

        final daysInMonth = selectedMonth.daysInMonth;
        final maxSpending =
            data.values.isEmpty ? 1.0 : data.values.reduce((a, b) => a > b ? a : b);

        final spots = List.generate(daysInMonth, (i) {
          final day = i + 1;
          return FlSpot(day.toDouble(), data[day] ?? 0);
        });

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
                Text('Daily Spending',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 20),
                SizedBox(
                  height: 180,
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: maxSpending / 4,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: Colors.white.withValues(alpha: 0.05),
                          strokeWidth: 1,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 50,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                value.toCompactCurrency(),
                                style: const TextStyle(
                                    color: Colors.white38, fontSize: 10),
                              );
                            },
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 7,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                '${value.toInt()}',
                                style: const TextStyle(
                                    color: Colors.white38, fontSize: 10),
                              );
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          color: AppTheme.primaryColor,
                          barWidth: 2.5,
                          isStrokeCapRound: true,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppTheme.primaryColor
                                    .withValues(alpha: 0.3),
                                AppTheme.primaryColor
                                    .withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                      ],
                      lineTouchData: LineTouchData(
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipItems: (spots) {
                            return spots.map((spot) {
                              return LineTooltipItem(
                                'Day ${spot.x.toInt()}\n${spot.y.toCurrency()}',
                                const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              );
                            }).toList();
                          },
                        ),
                      ),
                    ),
                  ),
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
}
