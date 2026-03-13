import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/app_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../database/collections/transaction_record.dart';
import '../../../../database/collections/category.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  final TransactionRecord? transaction;

  const AddTransactionScreen({super.key, this.transaction});

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  int? _selectedCategoryId;
  int? _selectedWalletId;
  bool _isRecurring = false;
  RecurrenceType _recurrenceType = RecurrenceType.none;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    if (widget.transaction != null) {
      _isEditing = true;
      final t = widget.transaction!;
      _amountController.text = t.amount.toString();
      _noteController.text = t.note ?? '';
      _selectedDate = t.date;
      _selectedCategoryId = t.categoryId;
      _selectedWalletId = t.walletId;
      _isRecurring = t.isRecurring;
      _recurrenceType = t.recurrenceType;
      _tabController.index =
          t.type == TransactionType.expense ? 0 : 1;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final wallets = ref.watch(walletsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Transaction' : 'Add Transaction'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Type Tabs
            Container(
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(14),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white54,
                tabs: const [
                  Tab(text: 'Expense'),
                  Tab(text: 'Income'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Amount Input
            Text('Amount',
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            TextField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                    RegExp(r'^\d+\.?\d{0,2}')),
              ],
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
              decoration: InputDecoration(
                prefixText: '₹ ',
                prefixStyle:
                    Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryColor,
                        ),
                hintText: '0.00',
              ),
            ),
            const SizedBox(height: 24),

            // Category Selection
            Text('Category',
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            categories.when(
              data: (cats) {
                return AnimatedBuilder(
                  animation: _tabController,
                  builder: (context, _) {
                    final type = _tabController.index == 0
                        ? CategoryType.expense
                        : CategoryType.income;
                    final filtered =
                        cats.where((c) => c.type == type).toList();
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: filtered.map((cat) {
                        final isSelected = _selectedCategoryId == cat.id;
                        return GestureDetector(
                          onTap: () {
                            setState(() => _selectedCategoryId = cat.id);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Color(cat.color)
                                      .withValues(alpha: 0.3)
                                  : AppTheme.darkCardAlt,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? Color(cat.color)
                                    : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  IconData(cat.icon,
                                      fontFamily: 'MaterialIcons'),
                                  color: Color(cat.color),
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  cat.name,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.white70,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),
            const SizedBox(height: 24),

            // Wallet Selection
            Text('Wallet',
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            wallets.when(
              data: (wals) {
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: wals.map((w) {
                    final isSelected = _selectedWalletId == w.id;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedWalletId = w.id);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Color(w.color)
                                  .withValues(alpha: 0.3)
                              : AppTheme.darkCardAlt,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? Color(w.color)
                                : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              IconData(w.icon,
                                  fontFamily: 'MaterialIcons'),
                              color: Color(w.color),
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              w.name,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.white70,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),
            const SizedBox(height: 24),

            // Date Picker
            Text('Date',
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) {
                  setState(() => _selectedDate = date);
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: AppTheme.darkCardAlt,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        color: AppTheme.primaryColor, size: 18),
                    const SizedBox(width: 10),
                    Text(
                      _selectedDate.formatted,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Note
            Text('Note (Optional)',
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'Add a note...',
              ),
            ),
            const SizedBox(height: 24),

            // Recurring toggle
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.repeat,
                              color: AppTheme.primaryColor, size: 20),
                          const SizedBox(width: 10),
                          Text('Recurring',
                              style:
                                  Theme.of(context).textTheme.titleMedium),
                        ],
                      ),
                      Switch(
                        value: _isRecurring,
                        activeThumbColor: AppTheme.primaryColor,
                        onChanged: (val) {
                          setState(() {
                            _isRecurring = val;
                            if (!val) {
                              _recurrenceType = RecurrenceType.none;
                            }
                          });
                        },
                      ),
                    ],
                  ),
                  if (_isRecurring) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _recurrenceChip('Daily', RecurrenceType.daily),
                        const SizedBox(width: 8),
                        _recurrenceChip('Weekly', RecurrenceType.weekly),
                        const SizedBox(width: 8),
                        _recurrenceChip('Monthly', RecurrenceType.monthly),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Save button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _saveTransaction,
                child: Text(_isEditing ? 'Update' : 'Save Transaction'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _recurrenceChip(String label, RecurrenceType type) {
    final isSelected = _recurrenceType == type;
    return GestureDetector(
      onTap: () => setState(() => _recurrenceType = type),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryColor.withValues(alpha: 0.3)
              : AppTheme.darkCardAlt,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color:
                isSelected ? AppTheme.primaryColor : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white54,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Future<void> _saveTransaction() async {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }
    if (_selectedWalletId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a wallet')),
      );
      return;
    }

    final type = _tabController.index == 0
        ? TransactionType.expense
        : TransactionType.income;

    final repo = ref.read(repositoryProvider);

    if (_isEditing) {
      final old = widget.transaction!;
      final updated = TransactionRecord()
        ..id = old.id
        ..amount = amount
        ..type = type
        ..categoryId = _selectedCategoryId!
        ..walletId = _selectedWalletId!
        ..date = _selectedDate
        ..note = _noteController.text.isNotEmpty
            ? _noteController.text
            : null
        ..isRecurring = _isRecurring
        ..recurrenceType = _isRecurring ? _recurrenceType : RecurrenceType.none
        ..createdAt = old.createdAt;
      await repo.updateTransaction(updated, old);
    } else {
      final transaction = TransactionRecord()
        ..amount = amount
        ..type = type
        ..categoryId = _selectedCategoryId!
        ..walletId = _selectedWalletId!
        ..date = _selectedDate
        ..note = _noteController.text.isNotEmpty
            ? _noteController.text
            : null
        ..isRecurring = _isRecurring
        ..recurrenceType =
            _isRecurring ? _recurrenceType : RecurrenceType.none;
      await repo.addTransaction(transaction);
    }

    refreshAllData(ref);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing
              ? 'Transaction updated'
              : 'Transaction added'),
        ),
      );
    }
  }
}
