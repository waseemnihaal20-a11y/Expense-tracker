import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:expense_tracker/common_widgets/app_icons.dart';
import 'package:expense_tracker/bloc/theme/theme_cubit.dart';
import 'package:expense_tracker/bloc/transactions/transactions_bloc.dart';
import 'package:expense_tracker/bloc/transactions/transactions_state.dart';
import 'package:expense_tracker/services/export_service.dart';
import 'package:expense_tracker/common_widgets/app_toast.dart';
import 'package:expense_tracker/common_widgets/app_border_radius.dart';
import 'package:expense_tracker/common_widgets/spacer.dart';
import 'package:expense_tracker/styles/app_text_styles.dart';
import 'package:expense_tracker/utils/constants.dart';

/// Settings screen
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: AppTextStyles.headline5(context)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Theme Section
          Text('Appearance', style: AppTextStyles.headline6(context)),
          const AppHeightBox.small(),
          _SettingsTile(
            icon: AppIcons.palette,
            title: 'Theme',
            trailing: BlocBuilder<ThemeCubit, ThemeMode>(
              builder: (context, themeMode) {
                return DropdownButton<ThemeMode>(
                  value: themeMode,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(
                      value: ThemeMode.light,
                      child: Text('Light'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.dark,
                      child: Text('Dark'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.system,
                      child: Text('System'),
                    ),
                  ],
                  onChanged: (mode) {
                    if (mode != null) {
                      context.read<ThemeCubit>().setThemeMode(mode);
                    }
                  },
                );
              },
            ),
          ),
          const AppHeightBox.large(),

          // Data Section
          Text('Data', style: AppTextStyles.headline6(context)),
          const AppHeightBox.small(),
          _SettingsTile(
            icon: AppIcons.download,
            title: 'Export Transactions',
            subtitle: 'Download transactions as CSV',
            onTap: () => _exportTransactions(context),
          ),
          const AppHeightBox.large(),

          // About Section
          Text('About', style: AppTextStyles.headline6(context)),
          const AppHeightBox.small(),
          _SettingsTile(
            icon: AppIcons.circleInfo,
            title: 'Version',
            subtitle: AppConstants.appVersion,
          ),
          _SettingsTile(
            icon: AppIcons.home,
            title: 'App Name',
            subtitle: AppConstants.appName,
          ),
        ],
      ),
    );
  }

  Future<void> _exportTransactions(BuildContext context) async {
    try {
      final transactionsState = context.read<TransactionsBloc>().state;
      if (transactionsState is! TransactionsLoaded) {
        AppToast.show(
          context,
          type: ToastType.error,
          message: 'No transactions to export',
        );
        return;
      }

      final exportService = ExportService();

      // Export to CSV
      final filePath = await exportService.exportTransactionsCsv(
        transactionsState.transactions,
      );

      // Show success message
      if (context.mounted) {
        AppToast.show(
          context,
          type: ToastType.success,
          message: 'CSV exported successfully',
        );
        
        // Show file location in a dialog
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('✅ Export Successful'),
            content: Text(
              'Your transactions have been exported.\n\nFile saved to:\n$filePath\n\nYou can find it in your file manager.',
              style: const TextStyle(fontSize: 14),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        AppToast.show(
          context,
          type: ToastType.error,
          message: 'Export failed: $e',
        );
      }
    }
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: AppBorderRadius.medium,
      ),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title, style: AppTextStyles.subtitle1(context)),
        subtitle: subtitle != null
            ? Text(subtitle!, style: AppTextStyles.caption(context))
            : null,
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}
