import 'package:expense_tracker/common_widgets/spacer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/utils/currency_formatter.dart';
import 'package:expense_tracker/common_widgets/app_icons.dart';
import 'package:expense_tracker/common_widgets/app_border_radius.dart';
import 'package:expense_tracker/styles/app_text_styles.dart';
import 'package:expense_tracker/pages/accounts/account_form_screen/account_form_screen.dart';
import 'package:expense_tracker/data/repositories/accounts_repository.dart';

/// Screen to list and manage accounts
class AccountsListScreen extends StatefulWidget {
  const AccountsListScreen({super.key});

  @override
  State<AccountsListScreen> createState() => _AccountsListScreenState();
}

class _AccountsListScreenState extends State<AccountsListScreen> {
  late Future<List<Account>> _accountsFuture;

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  void _loadAccounts() {
    final repository = context.read<AccountsRepository>();
    setState(() {
      _accountsFuture = repository.getAllAccounts();
    });
  }

  Future<void> _navigateToAddAccount() async {
    final result = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AccountFormScreen()));

    if (result != null) {
      _loadAccounts();
    }
  }

  Future<void> _navigateToEditAccount(Account account) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AccountFormScreen(account: account)),
    );

    if (result != null) {
      _loadAccounts();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Accounts', style: AppTextStyles.headline5(context)),
      ),
      body: FutureBuilder<List<Account>>(
        future: _accountsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    AppIcons.circleExclamation,
                    size: 48,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading accounts',
                    style: AppTextStyles.bodyText1(context),
                  ),
                ],
              ),
            );
          }

          final accounts = snapshot.data ?? [];

          if (accounts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(AppIcons.wallet, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No accounts yet',
                    style: AppTextStyles.headline6(
                      context,
                    ).copyWith(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap + to add your first account',
                    style: AppTextStyles.bodyText2(
                      context,
                    ).copyWith(color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: accounts.length,
            itemBuilder: (context, index) {
              final account = accounts[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _AccountCard(
                  account: account,
                  onTap: () => _navigateToEditAccount(account),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddAccount,
        child: const Icon(AppIcons.plus),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final Account account;
  final VoidCallback onTap;

  const _AccountCard({required this.account, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppBorderRadius.medium,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: AppBorderRadius.medium,
          border: account.isPrimary
              ? Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2,
                )
              : null,
        ),
        child: Row(
          children: [
            // Account Icon
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                account.type.icon,
                color: Theme.of(context).colorScheme.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),

            // Account Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Text(
                              account.name,
                              style: AppTextStyles.subtitle1(context),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),

                            if (account.isPrimary) ...[
                              AppWidthBox(8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'PRIMARY',
                                  style: AppTextStyles.caption(context)
                                      .copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 10,
                                      ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    account.type.label,
                    style: AppTextStyles.caption(context),
                  ),
                ],
              ),
            ),

            // Balance
            Text(
              CurrencyFormatter.format(account.currentBalance),
              style: AppTextStyles.subtitle1(context).copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
