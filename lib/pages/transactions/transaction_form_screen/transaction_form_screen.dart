import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:expense_tracker/bloc/transactions/transactions_bloc.dart';
import 'package:expense_tracker/bloc/transactions/transactions_event.dart';
import 'package:expense_tracker/common_widgets/app_icons.dart';
import 'package:expense_tracker/models/transaction.dart' as model;
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/transaction_type.dart';
import 'package:expense_tracker/common_widgets/app_text_field.dart';
import 'package:expense_tracker/common_widgets/buttons/primary_button.dart';
import 'package:expense_tracker/common_widgets/spacer.dart';
import 'package:expense_tracker/common_widgets/app_toast.dart';
import 'package:expense_tracker/common_widgets/dialogs/confirm_dialog.dart';
import 'package:expense_tracker/common_widgets/app_border_radius.dart';
import 'package:expense_tracker/utils/date_helpers.dart';
import 'package:expense_tracker/styles/app_text_styles.dart';
import 'package:uuid/uuid.dart';
import 'package:expense_tracker/utils/constants.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/models/account_type.dart';
import 'package:expense_tracker/data/repositories/accounts_repository.dart';
import 'package:provider/provider.dart';

/// Screen for adding/editing transactions
class TransactionFormScreen extends StatefulWidget {
  final model.Transaction? transaction;

  const TransactionFormScreen({super.key, this.transaction});

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _uuid = const Uuid();

  late Category _selectedCategory;
  late TransactionType _selectedType;
  late DateTime _selectedDate;
  String? _selectedAccountId;
  List<Account> _accounts = [];

  bool get isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final transaction = widget.transaction!;
      _amountController.text = transaction.amount.toString();
      _descriptionController.text = transaction.description;
      _selectedCategory = transaction.category;
      _selectedType = transaction.type;
      _selectedDate = transaction.date;
      _selectedAccountId = transaction.fromAccountId;
    } else {
      _selectedCategory = Category.food;
      _selectedType = TransactionType.expense;
      _selectedDate = DateTime.now();
    }
    _loadAccounts();
  }

  Future<void> _loadAccounts() async {
    try {
      final repository = context.read<AccountsRepository>();
      final accounts = await repository.getAllAccounts();

      setState(() {
        _accounts = accounts;

        // If not editing, set primary account as default
        if (!isEditing && _selectedAccountId == null) {
          final primaryAccount = _accounts.firstWhere(
            (a) => a.isPrimary,
            orElse: () => _accounts.isNotEmpty
                ? _accounts.first
                : Account(
                    id: '',
                    name: '',
                    type: AccountType.cash,
                    initialBalance: 0,
                    isPrimary: false,
                    createdAt: DateTime.now(),
                  ),
          );
          _selectedAccountId = primaryAccount.id.isNotEmpty
              ? primaryAccount.id
              : null;
        }
      });
    } catch (e) {
      // Handle error silently
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveTransaction() {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_amountController.text);
    final description = _descriptionController.text.trim();

    final transaction = model.Transaction(
      id: isEditing ? widget.transaction!.id : _uuid.v4(),
      amount: amount,
      description: description,
      category: _selectedCategory,
      date: _selectedDate,
      type: _selectedType,
      fromAccountId: _selectedAccountId ?? '',
      toAccountId: isEditing ? widget.transaction!.toAccountId : null,
    );

    if (isEditing) {
      context.read<TransactionsBloc>().add(UpdateTransaction(transaction));
    } else {
      context.read<TransactionsBloc>().add(AddTransaction(transaction));
    }

    AppToast.show(
      context,
      type: ToastType.success,
      message: isEditing
          ? 'Transaction updated'
          : 'Transaction added successfully',
    );

    Navigator.of(context).pop();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _deleteTransaction() async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Transaction',
      message: 'Are you sure you want to delete this transaction?',
      confirmText: 'Delete',
      isDangerous: true,
    );

    if (confirmed && mounted) {
      context.read<TransactionsBloc>().add(
        DeleteTransaction(widget.transaction!.id),
      );
      AppToast.show(
        context,
        type: ToastType.success,
        message: 'Transaction deleted',
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Transaction' : 'Add Transaction',
          style: AppTextStyles.headline5(context),
        ),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(AppIcons.trash),
              onPressed: _deleteTransaction,
            ),
        ],
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                16,
                16,
                16,
                80,
              ), // Bottom padding for button
              children: [
                // Amount
                AppTextField(
                  controller: _amountController,
                  label: 'Amount',
                  hint: 'Enter amount',
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 16, top: 12),
                    child: Text(
                      AppConstants.currencySymbol,
                      style: AppTextStyles.subtitle1(context),
                    ),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d+\.?\d{0,2}'),
                    ),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter an amount';
                    }
                    final amount = double.tryParse(value) ?? 0;
                    if (amount <= 0) {
                      return 'Amount must be greater than zero';
                    }
                    return null;
                  },
                ),
                const AppHeightBox.medium(),

                // Description
                AppTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  hint: 'Enter description',
                  maxLines: 3,
                  minLines: 1,
                ),
                const AppHeightBox.medium(),

                // Type Selection
                Text('Type', style: AppTextStyles.subtitle1(context)),
                const AppHeightBox.small(),
                Row(
                  children: [
                    Expanded(
                      child: _TypeOption(
                        label: 'Expense',
                        color: Colors.red,
                        isSelected: _selectedType == TransactionType.expense,
                        onTap: () => setState(
                          () => _selectedType = TransactionType.expense,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TypeOption(
                        label: 'Income',
                        color: Colors.green,
                        isSelected: _selectedType == TransactionType.income,
                        onTap: () => setState(
                          () => _selectedType = TransactionType.income,
                        ),
                      ),
                    ),
                  ],
                ),
                const AppHeightBox.medium(),

                // From Account Selection
                Text('From Account', style: AppTextStyles.subtitle1(context)),
                const AppHeightBox.small(),
                _AccountDropdown(
                  accounts: _accounts,
                  selectedAccountId: _selectedAccountId,
                  onChanged: isEditing
                      ? null
                      : (accountId) =>
                            setState(() => _selectedAccountId = accountId),
                  isEnabled: !isEditing,
                ),
                const AppHeightBox.medium(),

                // Category Selection
                Text('Category', style: AppTextStyles.subtitle1(context)),
                const AppHeightBox.small(),
                _CategoryDropdown(
                  value: _selectedCategory,
                  onChanged: (category) =>
                      setState(() => _selectedCategory = category!),
                ),
                const AppHeightBox.medium(),

                // Date Selection
                Text('Date', style: AppTextStyles.subtitle1(context)),
                const AppHeightBox.small(),
                InkWell(
                  onTap: _selectDate,
                  borderRadius: AppBorderRadius.medium,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Theme.of(
                          context,
                        ).colorScheme.outline.withOpacity(0.3),
                      ),
                      borderRadius: AppBorderRadius.medium,
                    ),
                    child: Row(
                      children: [
                        const Icon(AppIcons.calendar, size: 20),
                        const AppWidthBox.medium(),
                        Text(
                          DateHelpers.formatLong(_selectedDate),
                          style: AppTextStyles.bodyText1(context),
                        ),
                      ],
                    ),
                  ),
                ),
                const AppHeightBox.extraLarge(),
              ],
            ),
          ),
          // Sticky Button at Bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: PrimaryButton(
                text: isEditing ? 'Update Transaction' : 'Add Transaction',
                onPressed: _saveTransaction,
                icon: AppIcons.floppyDisk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeOption extends StatelessWidget {
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeOption({
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        height: 50, // Fixed height to prevent jiggling
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withOpacity(0.15)
              : Colors.grey.withOpacity(0.05),
          border: Border.all(
            color: isSelected ? color : Colors.grey.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: AppBorderRadius.medium,
        ),
        child: Center(
          child: Text(
            label,
            style: AppTextStyles.subtitle2(context).copyWith(
              color: isSelected ? color : Colors.grey[600],
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryDropdown extends StatelessWidget {
  final Category value;
  final ValueChanged<Category?> onChanged;

  const _CategoryDropdown({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
        ),
        borderRadius: AppBorderRadius.medium,
      ),
      child: DropdownButton<Category>(
        value: value,
        isExpanded: true,
        underline: const SizedBox.shrink(),
        items: Category.values.map((category) {
          return DropdownMenuItem(
            value: category,
            child: Row(
              children: [
                Icon(category.icon, color: category.color, size: 20),
                const AppWidthBox.medium(),
                Text(category.label),
              ],
            ),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }
}

class _AccountDropdown extends StatelessWidget {
  final List<Account> accounts;
  final String? selectedAccountId;
  final ValueChanged<String?>? onChanged;
  final bool isEnabled;

  const _AccountDropdown({
    required this.accounts,
    required this.selectedAccountId,
    required this.onChanged,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isEnabled ? 1.0 : 0.5,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
          ),
          borderRadius: AppBorderRadius.medium,
          color: isEnabled ? null : Colors.grey.withOpacity(0.1),
        ),
        child: DropdownButton<String>(
          value: selectedAccountId,
          isExpanded: true,
          underline: const SizedBox.shrink(),
          items: accounts.map((account) {
            return DropdownMenuItem(
              value: account.id,
              child: Row(
                children: [
                  Icon(AppIcons.wallet, size: 20, color: Colors.blue[700]),
                  const AppWidthBox.medium(),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Text(
                              account.name,
                              style: AppTextStyles.subtitle2(context),
                            ),
                            if (account.isPrimary) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                                child: Text(
                                  'PRIMARY',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          '${AppConstants.currencySymbol}${account.currentBalance.toStringAsFixed(2)}',
                          style: AppTextStyles.caption(
                            context,
                          ).copyWith(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: isEnabled ? onChanged : null,
        ),
      ),
    );
  }
}
