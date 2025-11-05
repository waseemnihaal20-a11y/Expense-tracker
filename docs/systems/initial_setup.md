# Initial Account Setup System

## Overview

The Initial Account Setup is the onboarding flow that runs when a user opens the expense tracker app for the very first time. It ensures every user creates at least one account before they can use the app, since accounts are required for tracking transactions.

## Why This System Exists

### The Problem
Without at least one account, users cannot:
- Add transactions (transactions must belong to an account)
- Track their money (nowhere to track it)
- Use the app effectively (core feature requires accounts)

### The Solution
Force users to create their first account immediately:
- Cannot skip or dismiss
- Simple, quick process
- Optional sample data to help them learn
- One-time setup, never shown again

## Key Features

### 1. **First Launch Detection**
The app detects if it's the user's first time:

- **How**: Uses SharedPreferences to save a flag
- **Key**: `isFirstLaunch`
- **Default**: `true` (first launch)
- **After Setup**: Set to `false` (never show again)

### 2. **Mandatory Account Creation**
Users must create an account to proceed:

- No back button
- No skip option
- No dismiss gesture
- Simple form with clear purpose

### 3. **Account Type Selection**
Four options to choose from:

- 💰 **Cash**: For wallet money
- 🏦 **Bank Account**: For checking/debit
- 💳 **Credit Card**: For credit card tracking
- 💎 **Savings**: For savings accounts

### 4. **Initial Balance Input**
Set starting amount:

- Can be any number
- Positive for assets (cash, bank, savings)
- Negative for liabilities (credit card debt)
- Must be greater than zero for first account

### 5. **Optional Sample Data**
Help new users learn:

- Checkbox to enable
- Loads demo transactions and budgets
- Shows how the app works
- Can be deleted later

### 6. **Automatic Primary Status**
First account becomes primary:

- No user input needed
- Logical default
- Can be changed later in settings

## User Flow

### Complete First Launch Experience

```
1. User opens app for first time
   ↓
2. App checks SharedPreferences
   ↓
3. isFirstLaunch == true?
   ↓ YES
4. Show Account Setup Screen
   ↓
5. User fills account form:
   - Select type (Cash/Bank/CC/Savings)
   - Enter name
   - Enter initial balance
   - Optional: Enable sample data
   ↓
6. User taps "Create Account"
   ↓
7. Account is created (set as primary)
   ↓
8. If sample data enabled:
   - Load demo transactions
   - Load demo budgets
   ↓
9. Set isFirstLaunch = false
   ↓
10. Navigate to Home Screen (Dashboard)
    ↓
11. User can now use the app normally
```

### Detailed Steps

**Step 1: App Launch**
```
┌─────────────────────────────────────┐
│    💰 EXPENSE TRACKER 💰            │
│                                     │
│    [App Logo/Icon]                  │
│                                     │
│    Loading...                       │
└─────────────────────────────────────┘
```

**Step 2: Account Setup Screen**
```
┌─────────────────────────────────────┐
│    Welcome! Let's Get Started       │
│                                     │
│    To track your expenses, we need  │
│    to set up your first account.    │
│                                     │
│    Account Type:                    │
│    [💰] [🏦] [💳] [💎]              │
│                                     │
│    Account Name:                    │
│    [________________]               │
│                                     │
│    Initial Balance:                 │
│    $ [________________]             │
│                                     │
│    ☑ Load sample data               │
│                                     │
│    [Create Account]                 │
│                                     │
└─────────────────────────────────────┘
```

**Step 3: Sample Data Loads** (if enabled)
```
┌─────────────────────────────────────┐
│    Setting up your account...       │
│                                     │
│    ✓ Account created                │
│    ✓ Loading sample transactions    │
│    ✓ Loading sample budgets         │
│                                     │
│    [Progress Indicator]             │
│                                     │
└─────────────────────────────────────┘
```

**Step 4: Home Screen**
```
┌─────────────────────────────────────┐
│         DASHBOARD                   │
│                                     │
│    💰 Total Balance                 │
│       $1,000.00                     │
│                                     │
│    [Chart and widgets...]           │
│                                     │
└─────────────────────────────────────┘
```

## Technical Implementation

### Architecture

```
┌─────────────────────────────────────────┐
│           UI Layer                      │
│   (account_setup_screen.dart)           │
│  - Welcome message                      │
│  - Account form                         │
│  - Sample data checkbox                 │
│  - Create button                        │
└─────────────────────────────────────────┘
                  ↓ Calls ↑ Returns
┌─────────────────────────────────────────┐
│       Main App Entry                    │
│         (main.dart)                     │
│  - First launch check                   │
│  - Route to setup or home               │
│  - Save first launch flag               │
└─────────────────────────────────────────┘
                  ↓ Calls ↑ Returns
┌─────────────────────────────────────────┐
│       Repositories & Services           │
│  AccountsRepository                     │
│  - createAccount()                      │
│                                         │
│  (Optional) SampleDataService           │
│  - loadSampleTransactions()             │
│  - loadSampleBudgets()                  │
└─────────────────────────────────────────┘
                  ↓ ↑
┌─────────────────────────────────────────┐
│    Database & Preferences               │
│  - SQLite (accounts, transactions)      │
│  - SharedPreferences (first launch)     │
└─────────────────────────────────────────┘
```

### First Launch Detection

**In main.dart**:
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database
  final database = constructDb();
  
  // Create repositories
  final accountsRepository = AccountsRepository(database);
  final transactionsRepository = TransactionsRepository(database, accountsRepository);
  final budgetsRepository = BudgetsRepository(database);
  
  // Check if first launch
  final prefs = await SharedPreferences.getInstance();
  final isFirstLaunch = prefs.getBool('isFirstLaunch') ?? true;
  
  runApp(
    ExpenseTrackerApp(
      transactionsRepository: transactionsRepository,
      budgetsRepository: budgetsRepository,
      accountsRepository: accountsRepository,
      isFirstLaunch: isFirstLaunch,
    ),
  );
}
```

### Routing Logic

**In ExpenseTrackerApp**:
```dart
class ExpenseTrackerApp extends StatelessWidget {
  final bool isFirstLaunch;
  final AccountsRepository accountsRepository;
  final TransactionsRepository transactionsRepository;
  final BudgetsRepository budgetsRepository;
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: isFirstLaunch
          ? _FirstLaunchWrapper(
              accountsRepository: accountsRepository,
              transactionsRepository: transactionsRepository,
              budgetsRepository: budgetsRepository,
            )
          : const HomeScreen(),
    );
  }
}
```

### First Launch Wrapper

**Purpose**: Manages the setup flow and navigation

```dart
class _FirstLaunchWrapper extends StatefulWidget {
  final AccountsRepository accountsRepository;
  final TransactionsRepository transactionsRepository;
  final BudgetsRepository budgetsRepository;
  
  @override
  State<_FirstLaunchWrapper> createState() => _FirstLaunchWrapperState();
}

class _FirstLaunchWrapperState extends State<_FirstLaunchWrapper> {
  bool _setupComplete = false;
  
  @override
  void initState() {
    super.initState();
    _showSetup();
  }
  
  Future<void> _showSetup() async {
    // Show account setup screen
    final account = await Navigator.of(context).push<Account>(
      MaterialPageRoute(
        builder: (_) => const AccountSetupScreen(),
      ),
    );
    
    if (account != null && mounted) {
      // Save account
      await widget.accountsRepository.addAccount(account);
      
      // Mark setup complete
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isFirstLaunch', false);
      
      setState(() {
        _setupComplete = true;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return _setupComplete
        ? const HomeScreen()
        : const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
  }
}
```

### Account Setup Screen

**Main component**:
```dart
class AccountSetupScreen extends StatefulWidget {
  @override
  State<AccountSetupScreen> createState() => _AccountSetupScreenState();
}

class _AccountSetupScreenState extends State<AccountSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _balanceController = TextEditingController();
  
  AccountType _selectedType = AccountType.cash;
  bool _loadSampleData = false;
  
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,  // Prevent back button
      child: Scaffold(
        appBar: AppBar(
          title: Text('Set Up Your Account'),
          automaticallyImplyLeading: false,  // No back button
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.all(16),
            children: [
              // Welcome message
              Text(
                'Welcome to Expense Tracker!',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              SizedBox(height: 8),
              Text(
                'To get started, let\'s create your first account. '
                'This is where your transactions will be tracked.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              SizedBox(height: 32),
              
              // Account form fields
              AccountFormFields(
                accountNameController: _nameController,
                initialBalanceController: _balanceController,
                selectedAccountType: _selectedType,
                onAccountTypeChanged: (type) {
                  setState(() => _selectedType = type);
                },
              ),
              
              SizedBox(height: 16),
              
              // Sample data checkbox
              CheckboxListTile(
                title: Text('Load sample data'),
                subtitle: Text(
                  'Add demo transactions and budgets to explore the app',
                ),
                value: _loadSampleData,
                onChanged: (value) {
                  setState(() => _loadSampleData = value ?? false);
                },
              ),
              
              SizedBox(height: 32),
              
              // Create button
              ElevatedButton(
                onPressed: _createAccount,
                child: Text('Create Account'),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 48),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Future<void> _createAccount() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    final account = Account(
      id: uuid.v4(),
      name: _nameController.text.trim(),
      type: _selectedType,
      initialBalance: double.parse(_balanceController.text),
      currentBalance: double.parse(_balanceController.text),
      isPrimary: true,  // First account is always primary
      createdAt: DateTime.now(),
    );
    
    // Return account to wrapper
    Navigator.pop(context, account);
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }
}
```

### Sample Data Loading

**Optional**: If user enables sample data

```dart
class SampleDataService {
  final TransactionsRepository _transactionsRepo;
  final BudgetsRepository _budgetsRepo;
  final String _accountId;
  
  Future<void> loadSampleData() async {
    await _loadSampleTransactions();
    await _loadSampleBudgets();
  }
  
  Future<void> _loadSampleTransactions() async {
    final sampleTransactions = [
      Transaction(
        id: uuid.v4(),
        amount: 50.00,
        description: 'Grocery shopping',
        category: Category.food,
        date: DateTime.now().subtract(Duration(days: 2)),
        type: TransactionType.expense,
        fromAccountId: _accountId,
      ),
      Transaction(
        id: uuid.v4(),
        amount: 2000.00,
        description: 'Monthly salary',
        category: Category.salary,
        date: DateTime.now().subtract(Duration(days: 5)),
        type: TransactionType.income,
        fromAccountId: _accountId,
      ),
      // Add more sample transactions...
    ];
    
    for (final transaction in sampleTransactions) {
      await _transactionsRepo.addTransaction(transaction);
    }
  }
  
  Future<void> _loadSampleBudgets() async {
    final now = DateTime.now();
    final sampleBudgets = [
      Budget(
        id: uuid.v4(),
        category: Category.food,
        monthlyLimit: 500.00,
        month: now.month,
        year: now.year,
      ),
      Budget(
        id: uuid.v4(),
        category: Category.transport,
        monthlyLimit: 300.00,
        month: now.month,
        year: now.year,
      ),
      // Add more sample budgets...
    ];
    
    for (final budget in sampleBudgets) {
      await _budgetsRepo.addBudget(budget);
    }
  }
}
```

## Design Decisions

### Why Force Account Creation?

**Alternative Considered**: Allow app usage without account, then prompt later

**Why We Chose Forced Setup**:
1. **Data Integrity**: Transactions need accounts. Creating transactions without accounts causes errors.
2. **Better UX**: Get setup done upfront, then enjoy uninterrupted experience.
3. **Prevents Confusion**: Users understand the account concept immediately.
4. **One-Time Pain**: Only happens once, never again.

### Why No Skip Button?

**Prevents**:
- Users skipping and getting stuck
- Error states from missing accounts
- Confusion about why they can't add transactions

**Benefits**:
- Clear, linear flow
- Everyone has same starting experience
- No special cases to handle

### Why Offer Sample Data?

**Helps New Users**:
- See how app works immediately
- Understand transactions and budgets
- Explore features without manual input
- Learn by example

**Optional Because**:
- Some users want clean slate
- Power users don't need examples
- Easy to delete if unwanted

## Best Practices

### For Users

1. **Take Your Time**
   - Read the instructions
   - Choose appropriate account type
   - Enter accurate initial balance

2. **Try Sample Data**
   - Great way to learn
   - Explore without commitment
   - Can delete anytime

3. **Honest Initial Balance**
   - Check your actual balance
   - Include all money (cash, bank, etc.)
   - Be accurate for future tracking

### For Developers

1. **Clear Instructions**
   - Explain why account is needed
   - Simple, jargon-free language
   - Helpful tooltips

2. **Validation**
   - Ensure required fields filled
   - Validate balance format
   - Clear error messages

3. **Cannot Bypass**
   - No back button
   - No dismiss gesture
   - No "Skip" option
   - Must complete to proceed

4. **One-Time Only**
   - Save flag immediately after completion
   - Never show again
   - Persistent across reinstalls (if using cloud)

## Common Questions

### Q: What if I make a mistake during setup?
**A**: You can edit the account later in the Accounts screen. Change name, primary status, etc.

### Q: Can I delete the first account?
**A**: Yes, but only after you have no transactions linked to it. You'll need to create another account first.

### Q: What if I close the app during setup?
**A**: Setup will appear again next time you open the app. You must complete it to use the app.

### Q: Should I enable sample data?
**A**: Recommended for first-time users! It helps you understand how the app works. You can delete the sample data later.

### Q: Can I add more accounts later?
**A**: Absolutely! Go to Accounts screen and tap the "+" button anytime.

### Q: What account type should I choose?
**A**: Choose based on what you'll track:
- Cash: If tracking wallet/physical money
- Bank: If tracking checking account
- Credit Card: If tracking credit card
- Savings: If tracking savings account

Most users start with Cash or Bank.

## Future Enhancements

Potential improvements:

1. **Skip with Warning**
   - Allow skip for advanced users
   - Show prominent warning
   - Require confirmation

2. **Multi-Account Setup**
   - Set up multiple accounts at once
   - "Add another account" button
   - Bulk setup for power users

3. **Guided Tour**
   - After setup, show app tour
   - Highlight key features
   - Interactive tutorial

4. **Import from Other Apps**
   - Import data during setup
   - Connect to bank (Plaid integration)
   - Migration tools

5. **Account Templates**
   - Pre-configured account types
   - Suggested initial balances
   - Common account names

6. **Personality Questions**
   - Understand user's financial goals
   - Suggest appropriate budget limits
   - Customize experience

7. **Video Tutorial**
   - Quick video explaining the app
   - Show real usage examples
   - Build confidence

8. **Progressive Setup**
   - Minimal initial setup
   - Add features as user explores
   - Learn by doing

---

**Related Documentation:**
- [Accounts System](./accounts.md)
- [Transactions System](./transactions.md)
- [Dashboard](./dashboard.md)
