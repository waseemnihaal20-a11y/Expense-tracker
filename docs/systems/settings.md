# Settings System

## Overview

The Settings System provides configuration options and utilities for the expense tracker app. It allows users to customize their experience, manage app preferences, export data, and access app information.

## Key Features

### 1. **Theme Management**
Control the app's visual appearance:

- **Light Mode** ☀️
  - Bright, clean interface
  - Best for daytime use
  - Easy on the eyes in well-lit environments

- **Dark Mode** 🌙
  - Dark background, light text
  - Reduces eye strain at night
  - Saves battery on OLED screens

- **System Default** 🔄
  - Follows device settings
  - Automatically switches with system
  - Seamless integration with OS

### 2. **Data Export**
Export your financial data:

- **CSV Format**: Compatible with Excel, Google Sheets
- **All Transactions**: Complete transaction history
- **Structured Data**: Easy to analyze and share
- **One-Tap Export**: Simple, quick process

### 3. **App Information**
View app details:

- App name and version
- Developer information
- Links to documentation
- About the app

## Settings Screen Layout

```
┌─────────────────────────────────────┐
│         SETTINGS                    │
├─────────────────────────────────────┤
│                                     │
│  🎨 APPEARANCE                      │
│  ────────────────                   │
│  Theme                              │
│    ○ Light                          │
│    ● Dark                           │
│    ○ System                         │
│                                     │
├─────────────────────────────────────┤
│                                     │
│  📊 DATA                            │
│  ────────────────                   │
│  Export Data                        │
│    Download transaction history     │
│    [Export to CSV]                  │
│                                     │
├─────────────────────────────────────┤
│                                     │
│  ℹ️  ABOUT                          │
│  ────────────────                   │
│  Version: 1.0.0                     │
│  Expense Tracker                    │
│                                     │
└─────────────────────────────────────┘
```

## Theme System

### How Themes Work

The app uses a theme system based on Flutter's `ThemeMode`:

```dart
enum ThemeMode {
  light,    // Always light theme
  dark,     // Always dark theme
  system,   // Follow device setting
}
```

### Theme Components

**Light Theme**:
- White/light gray backgrounds
- Dark text for readability
- Colorful accents
- Traditional look and feel

**Dark Theme**:
- Dark backgrounds (#121212)
- Light text (#FFFFFF)
- Muted colors
- Modern, sleek appearance

**System Theme**:
- Detects device theme setting
- Changes automatically
- No manual switching needed

### Theme Persistence

Your theme choice is saved locally:
- Survives app restarts
- Uses SharedPreferences
- Loads automatically on startup

## Data Export

### CSV Export Feature

**What Gets Exported**:
- All transactions in your database
- Transaction details:
  - Date
  - Amount
  - Description
  - Category
  - Type (Income/Expense/Transfer)
  - Account

**CSV Format**:
```csv
Date,Description,Amount,Category,Type,Account
2024-01-15,Grocery shopping,50.00,Food,Expense,My Wallet
2024-01-16,Salary,2000.00,Salary,Income,Bank Account
2024-01-17,Gas,45.00,Transport,Expense,Credit Card
```

### Export Process

1. **Tap Export Button**
   - Located in Settings screen
   - Under "Data" section

2. **Data Generation**
   - App queries all transactions
   - Formats into CSV
   - Prepares file for sharing

3. **Share Sheet**
   - Native iOS/Android share dialog
   - Options:
     - Save to Files
     - Share via email
     - Upload to cloud
     - Send to other apps

4. **File Saved**
   - Named: `expense_tracker_export_YYYYMMDD.csv`
   - Contains all transaction data
   - Ready for analysis

### Use Cases for Export

**Personal Analysis**:
- Import to Excel for advanced analysis
- Create custom charts and pivot tables
- Long-term trend analysis

**Tax Preparation**:
- Share with accountant
- Categorize expenses for deductions
- Annual expense summary

**Backup**:
- Keep offline copy
- Archive old data
- Restore if needed

**Sharing**:
- Share expenses with partner
- Split costs with roommates
- Family budget review

## Technical Implementation

### Architecture

```
┌─────────────────────────────────────────┐
│           UI Layer                      │
│      (settings_screen.dart)             │
│  - Theme Selector                       │
│  - Export Button                        │
│  - App Info Display                     │
└─────────────────────────────────────────┘
                  ↓ Actions ↑ Updates
┌─────────────────────────────────────────┐
│       State Management                  │
│        (ThemeCubit)                     │
│  - changeTheme(ThemeMode)               │
│  - getTheme()                           │
└─────────────────────────────────────────┘
                  ↓ Calls ↑ Returns
┌─────────────────────────────────────────┐
│         Services                        │
│  ExportService                          │
│  - exportTransactions()                 │
│                                         │
│  SharedPreferences                      │
│  - Save/load theme preference           │
└─────────────────────────────────────────┘
                  ↓ ↑
┌─────────────────────────────────────────┐
│    Database / File System               │
└─────────────────────────────────────────┘
```

### Theme Management with Cubit

**ThemeCubit** manages theme state:

```dart
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.system) {
    _loadTheme();
  }
  
  // Load saved theme preference
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final themeName = prefs.getString('theme') ?? 'system';
    
    final themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == themeName,
      orElse: () => ThemeMode.system,
    );
    
    emit(themeMode);
  }
  
  // Change theme and save preference
  Future<void> changeTheme(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', mode.name);
    emit(mode);
  }
}
```

**Usage in App**:
```dart
MaterialApp(
  theme: AppTheme.lightTheme(),
  darkTheme: AppTheme.darkTheme(),
  themeMode: context.watch<ThemeCubit>().state,
  // ...
)
```

### Export Service

**ExportService** handles CSV generation:

```dart
class ExportService {
  final TransactionsRepository _repository;
  
  Future<void> exportTransactions() async {
    // Get all transactions
    final transactions = await _repository.getAllTransactions();
    
    // Generate CSV content
    final csvData = _generateCSV(transactions);
    
    // Create temporary file
    final directory = await getTemporaryDirectory();
    final fileName = 'expense_tracker_export_${_getDateStamp()}.csv';
    final file = File('${directory.path}/$fileName');
    
    // Write CSV to file
    await file.writeAsString(csvData);
    
    // Share file
    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'Expense Tracker Export',
    );
  }
  
  String _generateCSV(List<Transaction> transactions) {
    final buffer = StringBuffer();
    
    // Header row
    buffer.writeln('Date,Description,Amount,Category,Type,Account');
    
    // Data rows
    for (final transaction in transactions) {
      buffer.writeln(
        '${_formatDate(transaction.date)},'
        '"${transaction.description}",'
        '${transaction.amount},'
        '${transaction.category.label},'
        '${transaction.type.label},'
        '${transaction.fromAccountId}'
      );
    }
    
    return buffer.toString();
  }
  
  String _getDateStamp() {
    final now = DateTime.now();
    return '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
  }
  
  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
```

### Persistence with SharedPreferences

**Saving Theme**:
```dart
final prefs = await SharedPreferences.getInstance();
await prefs.setString('theme', 'dark');
```

**Loading Theme**:
```dart
final prefs = await SharedPreferences.getInstance();
final theme = prefs.getString('theme') ?? 'system';
```

## UI Components

### Settings Screen
**File**: `lib/pages/settings/settings_screen/settings_screen.dart`

Sections:
1. **Appearance**
   - Theme selector (radio buttons)
   - Preview of theme changes

2. **Data**
   - Export button
   - Export description

3. **About**
   - App name
   - Version number
   - Developer info

### Theme Selector Widget

Three options displayed as radio buttons or segmented control:

```dart
Column(
  children: [
    RadioListTile(
      title: Text('Light'),
      value: ThemeMode.light,
      groupValue: currentTheme,
      onChanged: (value) => _changeTheme(value),
    ),
    RadioListTile(
      title: Text('Dark'),
      value: ThemeMode.dark,
      groupValue: currentTheme,
      onChanged: (value) => _changeTheme(value),
    ),
    RadioListTile(
      title: Text('System'),
      value: ThemeMode.system,
      groupValue: currentTheme,
      onChanged: (value) => _changeTheme(value),
    ),
  ],
)
```

### Export Button

Prominent button with clear action:

```dart
ElevatedButton.icon(
  onPressed: _exportData,
  icon: Icon(Icons.download),
  label: Text('Export to CSV'),
  style: ElevatedButton.styleFrom(
    minimumSize: Size(double.infinity, 48),
  ),
)
```

## Code Examples

### Changing Theme
```dart
void _changeTheme(ThemeMode mode) {
  context.read<ThemeCubit>().changeTheme(mode);
}
```

### Exporting Data
```dart
Future<void> _exportData() async {
  try {
    // Show loading
    showDialog(
      context: context,
      builder: (_) => Center(child: CircularProgressIndicator()),
    );
    
    // Export
    await ExportService().exportTransactions();
    
    // Hide loading
    Navigator.pop(context);
    
    // Show success
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Export successful!')),
    );
  } catch (e) {
    // Hide loading
    Navigator.pop(context);
    
    // Show error
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Export Failed'),
        content: Text('Could not export data: $e'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }
}
```

### Displaying App Version
```dart
FutureBuilder<PackageInfo>(
  future: PackageInfo.fromPlatform(),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      return ListTile(
        title: Text('Version'),
        subtitle: Text(snapshot.data!.version),
      );
    }
    return ListTile(
      title: Text('Version'),
      subtitle: Text('Loading...'),
    );
  },
)
```

## Best Practices

### For Users

1. **Choose Comfortable Theme**
   - Light for daytime
   - Dark for night
   - System for automatic switching

2. **Export Regularly**
   - Monthly backups
   - Before major changes
   - For tax season

3. **Check Version**
   - Know what version you're using
   - Helps with troubleshooting
   - Ensures latest features

### For Developers

1. **Respect System Preferences**
   - Default to system theme
   - Honor user's OS settings
   - Smooth theme transitions

2. **Error Handling in Export**
   - Check file permissions
   - Handle large datasets
   - Provide clear error messages

3. **Secure Data Export**
   - Don't include sensitive IDs
   - Format for readability
   - Consider privacy

4. **Performance**
   - Export large datasets efficiently
   - Don't block UI thread
   - Show progress indicators

## Common Questions

### Q: Will changing theme delete my data?
**A**: No! Theme is purely visual. Your data is completely separate and unaffected.

### Q: Can I import CSV back into the app?
**A**: Not currently. Export is one-way for backup and analysis purposes. Import feature may be added in future.

### Q: Where does the exported file go?
**A**: It depends on what you choose in the share sheet. You can save to Files app, email it, or upload to cloud storage.

### Q: What if export fails?
**A**: Check that you have:
- Permission to write files
- Enough storage space
- At least one transaction to export

### Q: Does dark mode save battery?
**A**: Yes, on OLED/AMOLED screens. Dark pixels use less power. On LCD screens, the difference is minimal.

## Future Enhancements

Potential improvements:

1. **More Export Formats**
   - PDF reports
   - Excel (.xlsx) with formatting
   - JSON for developers

2. **Import Functionality**
   - Restore from backup
   - Import from other apps
   - Bulk transaction upload

3. **More Theme Options**
   - Custom color themes
   - Accent color picker
   - Font size adjustment

4. **Backup & Sync**
   - Cloud backup (Google Drive, iCloud)
   - Cross-device sync
   - Automatic backups

5. **Notification Settings**
   - Budget alerts
   - Daily reminders
   - Monthly summaries

6. **Privacy Settings**
   - Biometric lock
   - Hide balances
   - Private mode

7. **Currency Settings**
   - Change currency symbol
   - Multiple currencies
   - Exchange rates

8. **Language Settings**
   - Multi-language support
   - Localization

9. **Data Management**
   - Clear old data
   - Archive transactions
   - Data size info

10. **Advanced Export Options**
    - Date range selector
    - Category filter
    - Account filter
    - Custom fields

---

**Related Documentation:**
- [Dashboard](./dashboard.md)
- [Transactions System](./transactions.md)
- [Theming Documentation](./theming/README.md)
- [Export System](./export/README.md)
