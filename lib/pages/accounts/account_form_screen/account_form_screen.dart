import 'package:expense_tracker/pages/accounts/account_setup_screen/account_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/models/account_type.dart';
import 'package:expense_tracker/pages/accounts/account_form_screen/account_edit_fields.dart';
import 'package:expense_tracker/common_widgets/buttons/primary_button.dart';
import 'package:expense_tracker/common_widgets/spacer.dart';
import 'package:expense_tracker/common_widgets/app_icons.dart';
import 'package:expense_tracker/common_widgets/app_toast.dart';
import 'package:expense_tracker/common_widgets/dialogs/confirm_dialog.dart';
import 'package:expense_tracker/styles/app_text_styles.dart';
import 'package:expense_tracker/data/repositories/accounts_repository.dart';
import 'package:uuid/uuid.dart';

/// Screen for adding/editing accounts
class AccountFormScreen extends StatefulWidget {
  final Account? account;

  const AccountFormScreen({super.key, this.account});

  @override
  State<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends State<AccountFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _accountNameController = TextEditingController();
  final _initialBalanceController = TextEditingController();
  final _uuid = const Uuid();

  late AccountType _selectedAccountType;
  bool _isPrimary = false;
  double _currentBalance = 0.0;

  bool get isEditing => widget.account != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final account = widget.account!;
      _accountNameController.text = account.name;
      _initialBalanceController.text = account.initialBalance.toString();
      _selectedAccountType = account.type;
      _isPrimary = account.isPrimary;
      _loadCurrentBalance();
    } else {
      _selectedAccountType = AccountType.cash;
      _isPrimary = false;
    }
  }

  Future<void> _loadCurrentBalance() async {
    if (isEditing) {
      // Account already has currentBalance from database
      setState(() {
        _currentBalance = widget.account!.currentBalance;
      });
    }
  }

  @override
  void dispose() {
    _accountNameController.dispose();
    _initialBalanceController.dispose();
    super.dispose();
  }

  Future<void> _saveAccount() async {
    if (!_formKey.currentState!.validate()) return;

    final accountName = _accountNameController.text.trim();
    final initialBalance =
        double.tryParse(_initialBalanceController.text) ?? 0.0;

    final account = Account(
      id: isEditing ? widget.account!.id : _uuid.v4(),
      name: accountName,
      type: _selectedAccountType,
      initialBalance: initialBalance,
      isPrimary: _isPrimary,
      createdAt: isEditing ? widget.account!.createdAt : DateTime.now(),
    );

    try {
      final repository = context.read<AccountsRepository>();

      if (isEditing) {
        // Update account (repository handles balance adjustment transaction)
        await repository.updateAccount(
          account,
          previousAccount: widget.account,
        );

        if (mounted) {
          AppToast.show(
            context,
            type: ToastType.success,
            message: 'Account updated',
          );
        }
      } else {
        // Add account (repository handles initial balance transaction)
        await repository.addAccount(account);

        if (mounted) {
          AppToast.show(
            context,
            type: ToastType.success,
            message: 'Account added successfully',
          );
        }
      }

      if (mounted) {
        Navigator.of(context).pop(account);
      }
    } catch (e) {
      if (mounted) {
        AppToast.show(
          context,
          type: ToastType.error,
          message: 'Failed to save account: $e',
        );
      }
    }
  }

  Future<void> _deleteAccount() async {
    if (!isEditing) return;

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Account',
      message:
          'Are you sure you want to delete this account? This action cannot be undone.',
      confirmText: 'Delete',
      isDangerous: true,
    );

    if (confirmed && mounted) {
      try {
        final repository = context.read<AccountsRepository>();
        await repository.deleteAccount(widget.account!.id);

        if (mounted) {
          AppToast.show(
            context,
            type: ToastType.success,
            message: 'Account deleted',
          );
          Navigator.of(context).pop(true);
        }
      } catch (e) {
        if (mounted) {
          AppToast.show(
            context,
            type: ToastType.error,
            message: 'Failed to delete account: $e',
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Account' : 'Add Account',
          style: AppTextStyles.headline5(context),
        ),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(AppIcons.trash),
              onPressed: _deleteAccount,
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
                // Show different fields based on mode
                if (isEditing)
                  AccountEditFields(
                    accountNameController: _accountNameController,
                    selectedAccountType: _selectedAccountType,
                    onAccountTypeChanged: (type) {
                      setState(() => _selectedAccountType = type);
                    },
                    currentBalance: _currentBalance,
                  )
                else
                  AccountFormFields(
                    accountNameController: _accountNameController,
                    initialBalanceController: _initialBalanceController,
                    selectedAccountType: _selectedAccountType,
                    onAccountTypeChanged: (type) {
                      setState(() => _selectedAccountType = type);
                    },
                  ),

                // Primary Account Toggle
                // Show for add mode, or edit mode if not already primary
                if (!isEditing ||
                    (isEditing && !widget.account!.isPrimary)) ...[
                  const AppHeightBox.medium(),
                  SwitchListTile(
                    title: Text(
                      'Primary Account',
                      style: AppTextStyles.subtitle1(context),
                    ),
                    subtitle: Text(
                      'Set as your default account',
                      style: AppTextStyles.caption(context),
                    ),
                    value: _isPrimary,
                    onChanged: (value) {
                      setState(() {
                        _isPrimary = value;
                      });
                    },
                    activeColor: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ],
            ),
          ),
          // Save Button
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
                text: isEditing ? 'Update Account' : 'Add Account',
                onPressed: _saveAccount,
                icon: AppIcons.check,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
