# Setup Instructions

## Quick Start

Follow these steps to get the expense tracker app running:

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Generate Drift Database Code
This step is **critical** and must be done before running the app:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

This will generate the necessary `.g.dart` files for the Drift database layer.

### 3. Verify Code Quality
```bash
flutter analyze
```

Expected output: No issues found!

### 4. Run Tests
```bash
flutter test
```

Expected output: All tests passing.

### 5. Run the App

**For Android/iOS:**
```bash
flutter run
```

**For Web:**
```bash
flutter run -d chrome
```

**For specific device:**
```bash
flutter devices  # List available devices
flutter run -d <device-id>
```

## Development Workflow

### Continuous Code Generation
When actively developing and modifying Drift tables:
```bash
flutter pub run build_runner watch --delete-conflicting-outputs
```

This will automatically regenerate code when you save changes to Drift files.

### Hot Reload
While the app is running, press `r` in the terminal for hot reload or `R` for hot restart.

### Debugging
1. Enable debug mode in your IDE
2. Set breakpoints in the code
3. Run in debug mode from your IDE

## Troubleshooting

### Issue: Build fails with "Target of URI hasn't been generated"
**Solution**: Run the code generator:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Issue: "Undefined name 'transactionsTable'"
**Solution**: Same as above - generated code is missing.

### Issue: Tests fail
**Solution**: Ensure all dependencies are installed and code is generated:
```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter test
```

### Issue: App crashes on launch
**Solution**: Check the console for errors. Most common issues:
- Missing code generation
- Database migration errors (delete and reinstall app)
- Missing permissions (especially on iOS)

## Platform-Specific Setup

### Android
- No additional setup required
- Minimum SDK: 21 (Android 5.0)

### iOS
- Requires Xcode 12.0 or later
- Run `pod install` in the `ios/` directory if needed

### Web
- No additional setup required
- Note: CSV export uses browser download API on web

## First Launch

On first launch, the app will:
1. Initialize the Drift database
2. Seed sample transactions and budgets for demonstration
3. Set default theme (system preference)

To reset the app data:
- Android: Clear app data in Settings
- iOS: Delete and reinstall
- Web: Clear browser storage

## CI/CD

The project includes GitHub Actions workflow at `.github/workflows/ci.yml`.

To run locally what CI runs:
```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test --coverage
```

## Code Generation Details

### What Gets Generated?
- `lib/data/app_database.g.dart` - Main database class
- `lib/data/dao/transactions_dao.g.dart` - Transactions DAO mixins
- `lib/data/dao/budgets_dao.g.dart` - Budgets DAO mixins

### When to Regenerate?
- After modifying Drift tables
- After modifying DAO classes
- After adding new database classes
- After pulling changes that affect database

### Clean Build
If you encounter persistent issues:
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

## Development Tips

1. **Use Hot Reload**: Save time by using hot reload (`r`) instead of full restart
2. **Watch Mode**: Use `build_runner watch` during active database development
3. **Format Code**: Run `flutter format .` before committing
4. **Analyze Often**: Run `flutter analyze` to catch issues early
5. **Test Regularly**: Run tests frequently with `flutter test`

## Next Steps

After setup:
1. Explore the sample data in the app
2. Read the documentation in `docs/`
3. Check system READMEs in `docs/systems/`
4. Review the architecture in `README.md`
5. Start building new features!

## Support

For issues or questions:
1. Check this setup guide
2. Review `docs/task_log.md` for known issues
3. Check the GitHub issues (if available)
4. Review Flutter and Drift documentation
