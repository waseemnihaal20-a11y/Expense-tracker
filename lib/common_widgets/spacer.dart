import 'package:flutter/material.dart';
import 'package:expense_tracker/utils/constants.dart';

/// Vertical spacing widget
class AppHeightBox extends StatelessWidget {
  final double height;

  const AppHeightBox(this.height, {super.key});

  const AppHeightBox.extraSmall({super.key}) : height = AppConstants.spacingXS;
  const AppHeightBox.small({super.key}) : height = AppConstants.spacingS;
  const AppHeightBox.medium({super.key}) : height = AppConstants.spacingM;
  const AppHeightBox.large({super.key}) : height = AppConstants.spacingL;
  const AppHeightBox.extraLarge({super.key}) : height = AppConstants.spacingXL;

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: height);
  }
}

/// Horizontal spacing widget
class AppWidthBox extends StatelessWidget {
  final double width;

  const AppWidthBox(this.width, {super.key});

  const AppWidthBox.extraSmall({super.key}) : width = AppConstants.spacingXS;
  const AppWidthBox.small({super.key}) : width = AppConstants.spacingS;
  const AppWidthBox.medium({super.key}) : width = AppConstants.spacingM;
  const AppWidthBox.large({super.key}) : width = AppConstants.spacingL;
  const AppWidthBox.extraLarge({super.key}) : width = AppConstants.spacingXL;

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: width);
  }
}
