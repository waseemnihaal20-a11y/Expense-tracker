# Theming System

## Overview
iOS-style adaptive theming with Light/Dark mode support and Lexend typography.

## Structure

### Theme Definition
**Location**: `lib/styles/app_theme.dart`

Provides `AppTheme.lightTheme()` and `AppTheme.darkTheme()` with:
- Lexend font family (via google_fonts)
- iOS-style component themes
- Adaptive color schemes
- Consistent spacing and sizing

### Color System
**Location**: `lib/styles/app_colors.dart`

**Light Theme Colors**:
- Primary: Blue gradient
- Background: Light grays
- Surface: White
- Error: Red

**Dark Theme Colors**:
- Primary: Lighter blue
- Background: Dark grays
- Surface: Dark surface
- Error: Light red

**Category Colors** (same for both themes):
- Food: Orange
- Transport: Blue
- Shopping: Purple
- Entertainment: Pink
- Health: Green
- Bills: Red
- Salary: Teal
- Other: Gray

**Budget Alert Colors**:
- Under 70%: Green (safe)
- 70-100%: Amber (warning)
- Over 100%: Red (exceeded)

### Typography
**Location**: `lib/styles/app_text_styles.dart`

All text styles use Lexend font family with iOS-appropriate weights:
- `headline1` through `headline6`
- `bodyText1`, `bodyText2`
- `subtitle1`, `subtitle2`
- `caption`, `button`

## Theme Management

### ThemeCubit
**Location**: `lib/bloc/theme/theme_cubit.dart`

Manages theme mode selection:
```dart
enum ThemeMode { light, dark, system }
```

### Persistence
Theme preference saved to SharedPreferences:
- Key: `theme_mode`
- Values: 'light', 'dark', 'system'

### Usage

**App Level**:
```dart
BlocBuilder<ThemeCubit, ThemeMode>(
  builder: (context, themeMode) {
    return MaterialApp(
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: themeMode,
      // ...
    );
  },
)
```

**Settings Toggle**:
```dart
context.read<ThemeCubit>().toggleTheme();
```

## Shared Widgets Theme
All shared widgets automatically adapt to current theme:
- AppTextField: Theme-aware borders and text colors
- PrimaryButton: Uses theme primary color
- AppToast: Theme-aware backgrounds
- Cards: Theme surface colors

## iOS Design Principles
- Minimal shadows (subtle elevations)
- Smooth corner radii (AppBorderRadius)
- Clean spacing (8px grid system)
- Subtle animations (implicit only)
- Native-feeling interactions

## Dependencies
- google_fonts: ^6.2.1
- shared_preferences: ^2.3.2
