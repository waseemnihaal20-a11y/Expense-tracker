import 'package:flutter/material.dart';
import 'package:expense_tracker/utils/constants.dart';

/// Standard border radius values for consistent UI
class AppBorderRadius {
  static BorderRadius small = BorderRadius.circular(AppConstants.radiusS);
  static BorderRadius medium = BorderRadius.circular(AppConstants.radiusM);
  static BorderRadius large = BorderRadius.circular(AppConstants.radiusL);
  static BorderRadius extraLarge = BorderRadius.circular(AppConstants.radiusXL);

  // Convenience getters for Radius
  static Radius smallRadius = Radius.circular(AppConstants.radiusS);
  static Radius mediumRadius = Radius.circular(AppConstants.radiusM);
  static Radius largeRadius = Radius.circular(AppConstants.radiusL);
  static Radius extraLargeRadius = Radius.circular(AppConstants.radiusXL);
}
