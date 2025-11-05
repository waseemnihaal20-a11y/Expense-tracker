# Expense Tracker - Project Context

## Overview
A production-ready cross-platform Flutter expense tracker app with comprehensive budget management, analytics, and data export capabilities.

## Current Status
Building complete application from scratch following clean architecture principles.

## Tech Stack
- **Framework**: Flutter 3.8.1+ (Android, iOS, Web)
- **State Management**: flutter_bloc (BLoC pattern)
- **Local Database**: Drift (SQLite with type-safe queries)
- **Charts**: fl_chart (pie/bar charts for expense analytics)
- **Typography**: Google Fonts (Lexend family)
- **Testing**: bloc_test, mocktail, flutter_test
- **CI/CD**: GitHub Actions

## Architecture
```
lib/
├── data/           # Database layer (Drift tables, DAOs, repositories)
├── models/         # Domain models (Transaction, Budget)
├── bloc/           # State management (BLoCs for each feature)
├── services/       # Business services (Export, Theme, SampleData)
├── widgets/        # Shared UI components
├── pages/          # Screen-level widgets
├── styles/         # Theme, colors, typography
└── utils/          # Constants, helpers
```

## Key Features
1. **Dashboard**: Balance overview, recent transactions, expense charts, budget alerts
2. **Transactions**: CRUD operations with categories, swipe-to-delete, undo functionality
3. **Budgets**: Monthly category budgets with color-coded progress (green/amber/red)
4. **Theming**: Light/Dark mode toggle with persistence
5. **Export**: CSV export functionality for transactions
6. **Animations**: Smooth implicit animations (AnimatedList, AnimatedContainer, Hero)

## Design Principles
- iOS-style UI/UX with clean, minimalist design
- Shared widget system (no raw TextField/Button usage)
- Toast notifications (no SnackBars)
- Composition-first screen structure
- Type-safe database queries with Drift
- Comprehensive test coverage

## Active Constraints
- All models must have fromJson/toJson factories
- Drift companions via extension methods (.toDrift())
- No setState in screens (BLoC-only state management)
- Use shared widgets from lib/widgets/
- Maintain READMEs for each system/service
