import 'package:flutter/material.dart';
import 'package:expense_tracker/common_widgets/app_border_radius.dart';
import 'package:expense_tracker/common_widgets/buttons/primary_button.dart';
import 'package:expense_tracker/common_widgets/spacer.dart';
import 'package:expense_tracker/styles/app_text_styles.dart';

/// Confirmation dialog widget
class ConfirmDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final VoidCallback? onConfirm;
  final bool isDangerous;

  const ConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = 'Confirm',
    this.cancelText = 'Cancel',
    this.onConfirm,
    this.isDangerous = false,
  });

  /// Show confirmation dialog
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    bool isDangerous = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmDialog(
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        isDangerous: isDangerous,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: AppBorderRadius.large,
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTextStyles.headline5(context),
            ),
            const AppHeightBox.medium(),
            Text(
              message,
              style: AppTextStyles.bodyText2(context),
            ),
            const AppHeightBox.large(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(
                    cancelText,
                    style: AppTextStyles.button(context).copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                const AppWidthBox.medium(),
                PrimaryButton(
                  text: confirmText,
                  onPressed: () {
                    if (onConfirm != null) onConfirm!();
                    Navigator.of(context).pop(true);
                  },
                  backgroundColor: isDangerous
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
