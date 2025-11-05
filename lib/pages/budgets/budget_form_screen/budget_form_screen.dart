import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:expense_tracker/common_widgets/app_icons.dart';
import 'package:expense_tracker/bloc/budgets/budgets_bloc.dart';
import 'package:expense_tracker/bloc/budgets/budgets_event.dart';
import 'package:expense_tracker/models/budget.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/common_widgets/app_text_field.dart';
import 'package:expense_tracker/common_widgets/buttons/primary_button.dart';
import 'package:expense_tracker/common_widgets/spacer.dart';
import 'package:expense_tracker/utils/constants.dart';
import 'package:expense_tracker/common_widgets/app_toast.dart';
import 'package:expense_tracker/common_widgets/app_border_radius.dart';
import 'package:expense_tracker/common_widgets/dialogs/confirm_dialog.dart';
import 'package:expense_tracker/styles/app_text_styles.dart';
import 'package:uuid/uuid.dart';

/// Screen for adding/editing budgets
class BudgetFormScreen extends StatefulWidget {
  final Budget? budget;

  const BudgetFormScreen({super.key, this.budget});

  @override
  State<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends State<BudgetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _limitController = TextEditingController();
  final _uuid = const Uuid();

  late Category _selectedCategory;
  late int _selectedMonth;
  late int _selectedYear;

  bool get isEditing => widget.budget != null;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    if (isEditing) {
      final budget = widget.budget!;
      _limitController.text = budget.monthlyLimit.toString();
      _selectedCategory = budget.category;
      _selectedMonth = budget.month;
      _selectedYear = budget.year;
    } else {
      _selectedCategory = Category.food;
      _selectedMonth = now.month;
      _selectedYear = now.year;
    }
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  void _saveBudget() {
    if (!_formKey.currentState!.validate()) return;

    final limit = double.parse(_limitController.text);

    final budget = Budget(
      id: isEditing ? widget.budget!.id : _uuid.v4(),
      category: _selectedCategory,
      monthlyLimit: limit,
      month: _selectedMonth,
      year: _selectedYear,
    );

    if (isEditing) {
      context.read<BudgetsBloc>().add(UpdateBudget(budget));
    } else {
      context.read<BudgetsBloc>().add(AddBudget(budget));
    }

    AppToast.show(
      context,
      type: ToastType.success,
      message: isEditing ? 'Budget updated' : 'Budget added successfully',
    );

    Navigator.of(context).pop();
  }

  Future<void> _deleteBudget() async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Budget',
      message: 'Are you sure you want to delete this budget?',
      confirmText: 'Delete',
      isDangerous: true,
    );

    if (confirmed && mounted) {
      context.read<BudgetsBloc>().add(DeleteBudget(widget.budget!.id));
      AppToast.show(
        context,
        type: ToastType.success,
        message: 'Budget deleted',
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Budget' : 'Add Budget',
          style: AppTextStyles.headline5(context),
        ),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(AppIcons.trash),
              onPressed: _deleteBudget,
            ),
        ],
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              children: [
                // Monthly Limit
                AppTextField(
                  controller: _limitController,
                  label: 'Monthly Limit',
                  hint: 'Enter limit',
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 16, top: 12),
                    child: Text(
                      AppConstants.currencySymbol,
                      style: AppTextStyles.subtitle1(context),
                    ),
                  ),
                  keyboardType: TextInputType.number,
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

                // Category Selection
                Text('Category', style: AppTextStyles.subtitle1(context)),
                const AppHeightBox.small(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(
                        context,
                      ).colorScheme.outline.withOpacity(0.3),
                    ),
                    borderRadius: AppBorderRadius.medium,
                  ),
                  child: DropdownButton<Category>(
                    value: _selectedCategory,
                    isExpanded: true,
                    underline: const SizedBox.shrink(),
                    items: Category.values.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Row(
                          children: [
                            Icon(
                              category.icon,
                              color: category.color,
                              size: 20,
                            ),
                            const AppWidthBox.medium(),
                            Text(category.label),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (category) =>
                        setState(() => _selectedCategory = category!),
                  ),
                ),
                const AppHeightBox.medium(),

                // Month & Year Selection
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Month',
                            style: AppTextStyles.subtitle1(context),
                          ),
                          const AppHeightBox.small(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Theme.of(
                                  context,
                                ).colorScheme.outline.withOpacity(0.3),
                              ),
                              borderRadius: AppBorderRadius.medium,
                            ),
                            child: DropdownButton<int>(
                              value: _selectedMonth,
                              isExpanded: true,
                              underline: const SizedBox.shrink(),
                              items: List.generate(12, (i) => i + 1).map((
                                month,
                              ) {
                                return DropdownMenuItem(
                                  value: month,
                                  child: Text(
                                    DateTime(2024, month).month.toString(),
                                  ),
                                );
                              }).toList(),
                              onChanged: (month) =>
                                  setState(() => _selectedMonth = month!),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const AppWidthBox.medium(),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Year', style: AppTextStyles.subtitle1(context)),
                          const AppHeightBox.small(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Theme.of(
                                  context,
                                ).colorScheme.outline.withOpacity(0.3),
                              ),
                              borderRadius: AppBorderRadius.medium,
                            ),
                            child: DropdownButton<int>(
                              value: _selectedYear,
                              isExpanded: true,
                              underline: const SizedBox.shrink(),
                              items:
                                  List.generate(
                                    5,
                                    (i) => DateTime.now().year + i,
                                  ).map((year) {
                                    return DropdownMenuItem(
                                      value: year,
                                      child: Text(year.toString()),
                                    );
                                  }).toList(),
                              onChanged: (year) =>
                                  setState(() => _selectedYear = year!),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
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
                text: isEditing ? 'Update Budget' : 'Add Budget',
                onPressed: _saveBudget,
                icon: AppIcons.floppyDisk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
