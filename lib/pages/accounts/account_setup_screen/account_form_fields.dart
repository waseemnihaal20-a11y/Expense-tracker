import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:expense_tracker/models/account_type.dart';
import 'package:expense_tracker/common_widgets/app_text_field.dart';
import 'package:expense_tracker/common_widgets/spacer.dart';
import 'package:expense_tracker/common_widgets/app_border_radius.dart';
import 'package:expense_tracker/common_widgets/app_icons.dart';
import 'package:expense_tracker/utils/constants.dart';
import 'package:expense_tracker/styles/app_text_styles.dart';

/// Reusable account form fields widget
class AccountFormFields extends StatelessWidget {
  final TextEditingController accountNameController;
  final TextEditingController initialBalanceController;
  final AccountType selectedAccountType;
  final ValueChanged<AccountType> onAccountTypeChanged;
  final String? Function(String?)? accountNameValidator;

  const AccountFormFields({
    super.key,
    required this.accountNameController,
    required this.initialBalanceController,
    required this.selectedAccountType,
    required this.onAccountTypeChanged,
    this.accountNameValidator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Account Name
        AppTextField(
          controller: accountNameController,
          label: 'Account Name',
          hint: 'e.g., My Bank Account',
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Icon(
              AppIcons.wallet,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          validator:
              accountNameValidator ??
              (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter an account name';
                }
                return null;
              },
        ),
        const AppHeightBox.medium(),

        // Account Type
        Text('Account Type', style: AppTextStyles.subtitle1(context)),
        const AppHeightBox.small(),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: AccountType.values.map((type) {
            return _AccountTypeChip(
              type: type,
              isSelected: selectedAccountType == type,
              onTap: () => onAccountTypeChanged(type),
            );
          }).toList(),
        ),
        const AppHeightBox.medium(),

        // Initial Balance
        AppTextField(
          controller: initialBalanceController,
          label: 'Initial Balance (Optional)',
          hint: 'Enter balance',
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 16, top: 12),
            child: Text(
              AppConstants.currencySymbol,
              style: AppTextStyles.subtitle1(context),
            ),
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
          ],
        ),
      ],
    );
  }
}

class _AccountTypeChip extends StatelessWidget {
  final AccountType type;
  final bool isSelected;
  final VoidCallback onTap;

  const _AccountTypeChip({
    required this.type,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
              : Colors.grey.withOpacity(0.05),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Colors.grey.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: AppBorderRadius.medium,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              type.icon,
              size: 18,
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey[600],
            ),
            const SizedBox(width: 8),
            Text(
              type.label,
              style: AppTextStyles.bodyText2(context).copyWith(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey[700],
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
