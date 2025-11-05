import 'package:flutter/material.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/models/account_type.dart';
import 'package:expense_tracker/common_widgets/buttons/primary_button.dart';
import 'package:expense_tracker/common_widgets/spacer.dart';
import 'package:expense_tracker/pages/accounts/account_setup_screen/account_form_fields.dart';
import 'package:expense_tracker/common_widgets/app_border_radius.dart';
import 'package:expense_tracker/styles/app_text_styles.dart';
import 'package:expense_tracker/common_widgets/app_icons.dart';
import 'package:uuid/uuid.dart';

/// Screen for first-time account setup
class AccountSetupScreen extends StatefulWidget {
  const AccountSetupScreen({super.key});

  @override
  State<AccountSetupScreen> createState() => _AccountSetupScreenState();
}

class _AccountSetupScreenState extends State<AccountSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _accountNameController = TextEditingController();
  final _initialBalanceController = TextEditingController();
  final _uuid = const Uuid();

  AccountType _selectedAccountType = AccountType.bank;

  @override
  void dispose() {
    _accountNameController.dispose();
    _initialBalanceController.dispose();
    super.dispose();
  }

  void _completeSetup() {
    if (!_formKey.currentState!.validate()) return;

    final account = Account(
      id: _uuid.v4(),
      name: _accountNameController.text.trim(),
      type: _selectedAccountType,
      initialBalance: double.tryParse(_initialBalanceController.text) ?? 0.0,
      isPrimary: true,
      createdAt: DateTime.now(),
    );

    Navigator.of(context).pop(account);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    const AppHeightBox.extraLarge(),

                    // Welcome Icon
                    Icon(
                      AppIcons.wallet,
                      size: 80,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const AppHeightBox.large(),

                    // Title
                    Text(
                      'Welcome to Expense Tracker',
                      style: AppTextStyles.headline4(context),
                      textAlign: TextAlign.center,
                    ),
                    const AppHeightBox.small(),

                    // Subtitle
                    Text(
                      'Let\'s set up your first account to get started',
                      style: AppTextStyles.bodyText1(
                        context,
                      ).copyWith(color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                    const AppHeightBox.extraLarge(),

                    // Account Form Fields (Common Widget)
                    AccountFormFields(
                      accountNameController: _accountNameController,
                      initialBalanceController: _initialBalanceController,
                      selectedAccountType: _selectedAccountType,
                      onAccountTypeChanged: (type) {
                        setState(() => _selectedAccountType = type);
                      },
                    ),
                    const AppHeightBox.medium(),

                    // Info Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: AppBorderRadius.medium,
                        border: Border.all(color: Colors.blue.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            AppIcons.circleInfo,
                            color: Colors.blue[700],
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'You can add more accounts later from the Accounts tab',
                              style: AppTextStyles.caption(
                                context,
                              ).copyWith(color: Colors.blue[900]),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const AppHeightBox.extraLarge(),
                  ],
                ),
              ),
            ),
            // Buttons at Bottom in Column
            Container(
              padding: const EdgeInsets.all(24),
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
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Get Started Button
                    PrimaryButton(
                      text: 'Get Started',
                      onPressed: _completeSetup,
                      icon: AppIcons.arrowRight,
                    ),
                    const AppHeightBox.small(),
                    // Skip Button
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        'Skip for now',
                        style: TextStyle(
                          decoration: TextDecoration.underline,
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.primary,
                          decorationColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
