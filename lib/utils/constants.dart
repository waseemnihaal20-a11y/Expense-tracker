/// Application-wide constants

class AppConstants {
  // App Info
  static const String appName = 'Kuvaka ET';
  static const String appVersion = '1.0.0';

  // Spacing
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;

  // Border Radius
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;

  // Dashboard
  static const int recentTransactionsLimit = 5;

  // Budget Thresholds
  static const double budgetSafeThreshold = 0.7; // 70%
  static const double budgetWarningThreshold = 1.0; // 100%

  // Currency
  static const String currencySymbol = '₹';
  static const String currencyCode = 'INR';

  // Date Formats
  static const String dateFormatShort = 'MMM dd';
  static const String dateFormatLong = 'MMMM dd, yyyy';
  static const String dateFormatMonthYear = 'MMMM yyyy';

  // Animation Durations
  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);

  // SharedPreferences Keys
  static const String prefKeyThemeMode = 'theme_mode';
  static const String prefKeyFirstLaunch = 'first_launch';
}
