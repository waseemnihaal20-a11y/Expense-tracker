# Expense Tracker

A production-ready cross-platform Flutter expense tracker app with comprehensive budget management, analytics, and data export capabilities.

## Features

- **Dashboard**: Balance overview, recent transactions, expense charts, and budget alerts
- **Transactions**: Full CRUD operations with categories, swipe-to-delete, and undo functionality
- **Budgets**: Monthly category budgets with color-coded progress indicators (green/amber/red)
- **Theming**: Light/Dark mode toggle with system preference support
- **Export**: CSV export functionality for transactions
- **Animations**: Smooth implicit animations throughout the app
- **Cross-platform**: Runs on Android, iOS, and Web

## Tech Stack

- **Framework**: Flutter 3.8.1+
- **State Management**: flutter_bloc (BLoC pattern)
- **Local Database**: Drift (type-safe SQLite)
- **Charts**: fl_chart
- **Typography**: Google Fonts (Lexend)
- **Testing**: bloc_test, mocktail

## Architecture

The app follows clean architecture principles:

```
lib/
├── data/              # Database layer (Drift tables, DAOs, repositories)
├── models/            # Domain models (Transaction, Budget, Category)
├── bloc/              # State management (BLoCs for each feature)
├── services/          # Business services (Export, Theme, SampleData)
├── widgets/           # Shared UI components
├── pages/             # Screen-level widgets
├── styles/            # Theme, colors, typography
└── utils/             # Constants, helpers
```

## Getting Started

### Prerequisites

- Flutter SDK 3.8.1 or later
- Dart SDK 3.8.1 or later
- Android Studio / Xcode (for mobile development)
- VS Code or Android Studio with Flutter plugin

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd expense_tracker
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate Drift database code**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**
   
   **For Android/iOS:**
   ```bash
   flutter run
   ```
   
   **For Web:**
   ```bash
   flutter run -d chrome
   ```

### Running Tests

Run all tests:
```bash
flutter test
```

Run tests with coverage:
```bash
flutter test --coverage
```

### Code Generation

When you modify Drift tables or DAOs, regenerate the code:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

For continuous code generation during development:
```bash
flutter pub run build_runner watch --delete-conflicting-outputs
```

## Project Structure

### Key Directories

- **`lib/data/`**: Database layer with Drift tables, DAOs, and repositories
- **`lib/bloc/`**: BLoC state management for Transactions, Budgets, Dashboard, and Theme
- **`lib/pages/`**: Screen implementations following composition-first structure
- **`lib/widgets/`**: Shared widgets (AppTextField, PrimaryButton, AppToast, etc.)
- **`lib/styles/`**: Theme definitions, colors, and text styles
- **`docs/`**: Project documentation and system READMEs
- **`test/`**: Unit and widget tests

### Shared Widgets

The app uses a consistent widget system:
- `AppTextField` - Text input with iOS styling
- `PrimaryButton` - Primary action button
- `AppToast` - Toast notifications (replaces SnackBars)
- `AppHeightBox/AppWidthBox` - Spacing widgets
- `AppBorderRadius` - Standard border radii
- `ConfirmDialog` - Confirmation dialogs

## Features in Detail

### Dashboard
- Current balance display
- Budget alerts for categories approaching or exceeding limits
- Pie chart showing expense breakdown by category
- List of 5 most recent transactions
- Pull-to-refresh functionality

### Transactions
- Add, edit, and delete transactions
- Categorize by predefined categories with icons
- Income vs Expense classification
- Date selection
- Swipe-to-delete with undo
- Animated transaction list

### Budgets
- Set monthly spending limits per category
- Real-time progress tracking
- Color-coded alerts:
  - **Green**: < 70% of limit (safe)
  - **Amber**: 70-100% of limit (warning)
  - **Red**: > 100% of limit (exceeded)
- Edit and delete budgets

### Settings
- Theme mode selection (Light/Dark/System)
- Export transactions to CSV
- App version and information

## Testing

The project includes comprehensive tests:

- **Unit Tests**: Models, BLoCs, repositories
- **Widget Tests**: Dashboard, transaction card, budget card
- **Integration Tests**: End-to-end user flows

Test coverage includes:
- Transaction model JSON serialization
- Budget model JSON serialization
- TransactionsBloc state management
- BudgetsBloc state management
- Dashboard widget rendering

## CI/CD

GitHub Actions workflow runs on every push and pull request:
- Installs Flutter dependencies
- Generates Drift code
- Runs `flutter analyze`
- Executes all tests with coverage
- Uploads coverage to Codecov

## Sample Data

On first launch, the app automatically seeds the database with sample transactions and budgets for demonstration purposes. This can be disabled by modifying the first launch check in `main.dart`.

## License

This project is licensed under the MIT License.

## Support

For issues, questions, or contributions, please open an issue on the repository.
