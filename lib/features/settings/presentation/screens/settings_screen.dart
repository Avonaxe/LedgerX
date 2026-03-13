import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/app_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/extensions/number_extensions.dart';
import '../../../../database/collections/wallet.dart';
import '../../../../database/collections/category.dart';
import '../../../../database/collections/budget.dart';
import '../../../../database/database_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallets = ref.watch(walletsProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  'More',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
              ),
            ),

            // Wallets Section
            SliverToBoxAdapter(
              child: _buildSectionHeader(context, 'Wallets'),
            ),
            SliverToBoxAdapter(
              child: wallets.when(
                data: (wals) => _buildWalletsList(context, ref, wals),
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
              ),
            ),

            // Budget Section
            SliverToBoxAdapter(
              child: _buildSectionHeader(context, 'Budget'),
            ),
            SliverToBoxAdapter(
              child: _buildBudgetSection(context, ref),
            ),

            // Categories Section
            SliverToBoxAdapter(
              child: _buildSectionHeader(context, 'Categories'),
            ),
            SliverToBoxAdapter(
              child: _buildCategoriesSection(context, ref),
            ),

            // Settings Section
            SliverToBoxAdapter(
              child: _buildSectionHeader(context, 'Settings'),
            ),
            SliverToBoxAdapter(
              child: _buildSettingsSection(context, ref),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppTheme.primaryColor,
            ),
      ),
    );
  }

  Widget _buildWalletsList(
      BuildContext context, WidgetRef ref, List<Wallet> wallets) {
    return Column(
      children: [
        ...wallets.map((w) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Color(w.color).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      IconData(w.icon, fontFamily: 'MaterialIcons'),
                      color: Color(w.color),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      w.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    w.balance.toCurrency(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: w.balance >= 0
                              ? AppTheme.incomeColor
                              : AppTheme.expenseColor,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            )),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: OutlinedButton.icon(
            onPressed: () => _showTransferDialog(context, ref, wallets),
            icon: const Icon(Icons.swap_horiz),
            label: const Text('Transfer Between Wallets'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primaryColor,
              minimumSize: const Size(double.infinity, 46),
              side: BorderSide(
                  color: AppTheme.primaryColor.withValues(alpha: 0.4)),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: OutlinedButton.icon(
            onPressed: () => _showAddWalletDialog(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('Add Wallet'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white54,
              minimumSize: const Size(double.infinity, 46),
              side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBudgetSection(BuildContext context, WidgetRef ref) {
    final budget = ref.watch(budgetProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.darkCard,
          borderRadius: BorderRadius.circular(14),
        ),
        child: budget.when(
          data: (b) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  b != null
                      ? 'Monthly: ${b.totalBudget.toCurrency()}'
                      : 'No budget set',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                TextButton.icon(
                  onPressed: () =>
                      _showSetBudgetDialog(context, ref, b?.totalBudget),
                  icon: const Icon(Icons.edit, size: 16),
                  label: Text(b != null ? 'Edit' : 'Set Budget'),
                ),
              ],
            );
          },
          loading: () => const CircularProgressIndicator(),
          error: (e, _) => Text('Error: $e'),
        ),
      ),
    );
  }

  Widget _buildCategoriesSection(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);

    return categories.when(
      data: (cats) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.darkCard,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${cats.length} categories',
                        style: Theme.of(context).textTheme.bodyLarge),
                    TextButton.icon(
                      onPressed: () =>
                          _showAddCategoryDialog(context, ref),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: cats.map((c) {
                    return Chip(
                      avatar: Icon(
                        IconData(c.icon, fontFamily: 'MaterialIcons'),
                        color: Color(c.color),
                        size: 16,
                      ),
                      label: Text(c.name,
                          style: const TextStyle(fontSize: 12)),
                      deleteIcon: const Icon(Icons.close, size: 14),
                      onDeleted: () =>
                          _confirmDeleteCategory(context, ref, c.id, c.name),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildSettingsSection(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _settingsTile(context, Icons.color_lens_outlined, 'Theme', 'Dark', () {}),
          const SizedBox(height: 6),
          _settingsTile(context, Icons.currency_exchange, 'Currency', '₹ INR', () {}),
          const SizedBox(height: 6),
          _settingsTile(context, Icons.backup_outlined, 'Backup & Restore', null, () {}),
          const SizedBox(height: 6),
          _settingsTile(
            context,
            Icons.delete_forever_outlined,
            'Reset All Data',
            null,
            () => _confirmResetData(context, ref),
            isDestructive: true,
          ),
        ],
      ),
    );
  }

  Widget _settingsTile(BuildContext context, IconData icon, String title,
      String? subtitle, VoidCallback onTap,
      {bool isDestructive = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.darkCard,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon,
                color: isDestructive ? AppTheme.expenseColor : AppTheme.primaryColor,
                size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: isDestructive ? AppTheme.expenseColor : null,
                    ),
              ),
            ),
            if (subtitle != null)
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: Colors.white24, size: 20),
          ],
        ),
      ),
    );
  }

  void _showTransferDialog(BuildContext context, WidgetRef ref, List<Wallet> wallets) {
    int? fromId;
    int? toId;
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Transfer'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'From'),
                items: wallets.map((w) => DropdownMenuItem(value: w.id, child: Text(w.name))).toList(),
                onChanged: (v) => setState(() => fromId = v),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'To'),
                items: wallets.map((w) => DropdownMenuItem(value: w.id, child: Text(w.name))).toList(),
                onChanged: (v) => setState(() => toId = v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountController,
                decoration: const InputDecoration(labelText: 'Amount', prefixText: '₹ '),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                final amount = double.tryParse(amountController.text);
                if (fromId != null && toId != null && fromId != toId && amount != null && amount > 0) {
                  final repo = ref.read(repositoryProvider);
                  await repo.transferBetweenWallets(fromId!, toId!, amount);
                  refreshAllData(ref);
                  if (ctx.mounted) Navigator.pop(ctx);
                }
              },
              child: const Text('Transfer'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddWalletDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Wallet'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(hintText: 'Wallet name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                final repo = ref.read(repositoryProvider);
                final wallet = Wallet()
                  ..name = nameController.text
                  ..icon = 0xe850
                  ..color = 0xFF6C63FF
                  ..balance = 0;
                await repo.addWallet(wallet);
                refreshAllData(ref);
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showSetBudgetDialog(BuildContext context, WidgetRef ref, double? current) {
    final controller = TextEditingController(text: current?.toString() ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Monthly Budget'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Budget amount', prefixText: '₹ '),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final amount = double.tryParse(controller.text);
              if (amount != null && amount > 0) {
                final repo = ref.read(repositoryProvider);
                final month = ref.read(selectedMonthProvider);
                var budget = await repo.getBudget(month.month, month.year);
                if (budget == null) {
                  budget = Budget()
                    ..month = month.month
                    ..year = month.year;
                }
                budget.totalBudget = amount;
                await repo.saveBudget(budget);
                refreshAllData(ref);
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAddCategoryDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    var selectedType = CategoryType.expense;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Category'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(hintText: 'Category name'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('Expense'),
                    selected: selectedType == CategoryType.expense,
                    selectedColor: AppTheme.expenseColor.withValues(alpha: 0.3),
                    onSelected: (_) => setState(() => selectedType = CategoryType.expense),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Income'),
                    selected: selectedType == CategoryType.income,
                    selectedColor: AppTheme.incomeColor.withValues(alpha: 0.3),
                    onSelected: (_) => setState(() => selectedType = CategoryType.income),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                if (nameController.text.isNotEmpty) {
                  final repo = ref.read(repositoryProvider);
                  final category = Category()
                    ..name = nameController.text
                    ..type = selectedType
                    ..icon = 0xe5d3
                    ..color = 0xFF6C63FF;
                  await repo.addCategory(category);
                  refreshAllData(ref);
                  if (ctx.mounted) Navigator.pop(ctx);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteCategory(BuildContext context, WidgetRef ref, int id, String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Delete "$name"? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final repo = ref.read(repositoryProvider);
              await repo.deleteCategory(id);
              refreshAllData(ref);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Delete', style: TextStyle(color: AppTheme.expenseColor)),
          ),
        ],
      ),
    );
  }

  void _confirmResetData(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset All Data'),
        content: const Text(
            'This will delete all transactions, wallets, categories, and budgets. This action cannot be undone!'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              await DatabaseService.clearAll();
              refreshAllData(ref);
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('All data has been reset')),
                );
              }
            },
            child: const Text('Reset', style: TextStyle(color: AppTheme.expenseColor)),
          ),
        ],
      ),
    );
  }
}
