# Accounts System

## Overview

The Accounts System manages your financial accounts - the places where your money is stored. This could be your wallet (cash), bank account, credit card, or savings account. Every transaction in the app is linked to an account, and the system automatically tracks how much money is in each account.

## Key Features

### 1. **Multiple Account Types**
The app supports four types of accounts:

- **💰 Cash**
  - Physical money in your wallet or at home
  - Immediate availability
  - No transaction fees
  - Example: Your wallet, petty cash box

- **🏦 Bank Account**
  - Checking or current account
  - For everyday transactions
  - Often linked to debit card
  - Example: Your primary checking account

- **💳 Credit Card**
  - Borrowed money that must be repaid
  - Can have negative balance (you owe money)
  - Tracks credit card debt
  - Example: Visa, Mastercard, Amex

- **💎 Savings**
  - Money set aside for future use
  - Usually not for daily expenses
  - Helps track long-term goals
  - Example: Emergency fund, vacation savings

### 2. **Balance Tracking**
Each account maintains two balance values:

- **Initial Balance**
  - The amount you started with
  - Set when you create the account
  - Never changes automatically
  - Serves as a baseline

- **Current Balance**
  - The amount you have right now
  - Updates automatically with transactions
  - Can be positive or negative (for credit cards)
  - Always accurate

### 3. **Primary Account**
One account can be marked as primary:
- Automatically selected when adding transactions
- Your default account for expenses
- Usually your most-used account
- Can be changed anytime

### 4. **Automatic Balance Updates**
The system automatically updates account balances when you:
- Add a transaction (balance changes)
- Edit a transaction (balance recalculates)
- Delete a transaction (balance adjusts back)
- Transfer between accounts (both balances update)

### 5. **Account Management**
Full CRUD operations:
- **Create**: Add new accounts
- **Read**: View account list and details
- **Update**: Edit account name and settings
- **Delete**: Remove accounts (with safeguards)

## Data Model

### Account Object
```dart
class Account {
  final String id;                // Unique identifier
  final String name;              // User-friendly name
  final AccountType type;         // Cash, Bank, CreditCard, Savings
  final double initialBalance;    // Starting amount
  final double currentBalance;    // Current amount (auto-updated)
  final bool isPrimary;           // Is this the default account?
  final DateTime createdAt;       // When account was created
}
```

### Account Rules
1. **Name must be unique** - Can't have two accounts with same name
2. **Initial balance can be any number** - Negative for credit cards
3. **Current balance updates automatically** - Don't manually change it
4. **Only one primary account** - Setting one as primary removes primary status from others
5. **Cannot delete account with transactions** - Must delete transactions first

## User Flow

### Setting Up First Account (Initial Launch)

1. **App Opens**
   - Detects first launch
   - No accounts exist yet
   - Shows account setup screen

2. **Account Setup Form**
   - Cannot skip or go back
   - Required to use the app
   - Simple, friendly interface

3. **Fill Account Details**
   - Choose account type (Cash/Bank/Credit Card/Savings)
   - Enter account name (e.g., "My Wallet", "Chase Checking")
   - Enter initial balance (how much money is currently in it)
   - Automatically set as primary account

4. **Optional Sample Data**
   - Option to load sample transactions
   - Helps understand how the app works
   - Can be skipped

5. **Complete Setup**
   - Account is created
   - Taken to home screen
   - Ready to track expenses

### Adding Additional Accounts

1. **Navigate to Accounts**
   - Tap "Accounts" in bottom navigation
   - See list of all accounts

2. **Add New Account**
   - Tap floating "+" button
   - Account form opens

3. **Enter Details**
   - Select account type
   - Enter name (must be unique)
   - Enter initial balance
   - Choose if this should be primary

4. **Validation**
   - Name cannot be empty
   - Name must be unique
   - Balance can be any number (including negative)

5. **Save Account**
   - Tap "Save"
   - Account is created
   - Returns to accounts list
   - Success message appears

### Viewing Account Details

1. **Accounts List**
   Each account card shows:
   - Account type icon
   - Account name
   - Current balance (large, prominent)
   - Primary badge (if applicable)
   - Tap to view details or edit

2. **Account Balance**
   - Formatted with currency symbol
   - Color coded:
     - Green for positive balance
     - Red for negative balance (debt)
   - Updates in real-time

### Editing an Account

1. **Open Account**
   - Tap on account card
   - Edit form opens

2. **Modify Details**
   - Change name
   - Change primary status
   - **Cannot change**: Type, initial balance, current balance

3. **Why Some Fields Are Read-Only**
   - **Type**: Changing would affect transaction history
   - **Initial Balance**: Historical baseline, shouldn't change
   - **Current Balance**: Calculated from transactions

4. **Save Changes**
   - Tap "Save"
   - Account updates
   - Returns to list

### Deleting an Account

1. **Open for Editing**
   - Tap on account card

2. **Delete Button**
   - Tap "Delete Account"
   - Confirmation dialog appears

3. **Safety Checks**
   - If account has transactions: Cannot delete
   - Must delete or reassign transactions first
   - Prevents data loss

4. **Confirm Deletion**
   - If no transactions, can proceed
   - Tap "Delete"
   - Account removed permanently

### Transferring Money Between Accounts

1. **Create Transfer Transaction**
   - Go to Transactions screen
   - Add new transaction
   - Select "Transfer" type

2. **Select Accounts**
   - From Account: Where money is leaving
   - To Account: Where money is going

3. **Enter Amount**
   - How much to transfer
   - Same amount leaves one, enters the other

4. **Save Transfer**
   - Both account balances update
   - From account decreases
   - To account increases

## Technical Implementation

### Architecture Layers

```
┌─────────────────────────────────────────┐
│           UI Layer                      │
│  (accounts_list_screen.dart)            │
│  (account_form_screen.dart)             │
│  (account_setup_screen.dart)            │
└─────────────────────────────────────────┘
                  ↓ Direct calls ↑ Returns
┌─────────────────────────────────────────┐
│       Repository Layer                  │
│    (AccountsRepository)                 │
│  - getAllAccounts()                     │
│  - addAccount()                         │
│  - updateAccount()                      │
│  - deleteAccount()                      │
│  - updateAccountBalance()               │
│  - setPrimaryAccount()                  │
└─────────────────────────────────────────┘
                  ↓ Calls ↑ Returns
┌─────────────────────────────────────────┐
│       Data Access Layer                 │
│       (AccountsDao)                     │
│  - SQL queries via Drift                │
└─────────────────────────────────────────┘
                  ↓ ↑
┌─────────────────────────────────────────┐
│         SQLite Database                 │
└─────────────────────────────────────────┘
```

### State Management

**Note**: Unlike Transactions and Budgets, Accounts does NOT use BLoC. It uses direct repository calls with `setState()`. This is because:
- Account operations are simple CRUD
- No complex state management needed
- Direct calls are more straightforward
- Less boilerplate code

### Balance Update Logic

When a transaction occurs, the system updates account balances:

```dart
Future<void> updateAccountBalance(Transaction transaction) async {
  // Get the account
  final account = await getAccountById(transaction.fromAccountId);
  
  // Calculate new balance
  double newBalance = account.currentBalance;
  
  if (transaction.type == TransactionType.expense) {
    newBalance -= transaction.amount;  // Subtract for expense
  } else if (transaction.type == TransactionType.income) {
    newBalance += transaction.amount;  // Add for income
  } else if (transaction.type == TransactionType.transfer) {
    // For transfers, update both accounts
    newBalance -= transaction.amount;  // Subtract from source
    
    final toAccount = await getAccountById(transaction.toAccountId!);
    final toNewBalance = toAccount.currentBalance + transaction.amount;
    await updateAccountCurrentBalance(toAccount.id, toNewBalance);
  }
  
  // Save new balance
  await updateAccountCurrentBalance(account.id, newBalance);
}
```

### Primary Account Management

When setting an account as primary:

```dart
Future<void> setPrimaryAccount(String accountId) async {
  // Remove primary status from all accounts
  await dao.clearPrimaryStatus();
  
  // Set this account as primary
  await dao.setPrimaryAccount(accountId);
}
```

This ensures only one account is primary at a time.

### Database Schema

```sql
CREATE TABLE accounts (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  type TEXT NOT NULL,
  initial_balance REAL NOT NULL,
  current_balance REAL NOT NULL DEFAULT 0,
  is_primary INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL
);

-- Index for faster primary account lookup
CREATE INDEX idx_accounts_primary ON accounts(is_primary);
```

## UI Components

### Account Setup Screen
**File**: `lib/pages/accounts/account_setup_screen/account_setup_screen.dart`

**Purpose**: First-time user onboarding

Features:
- Welcoming message
- Account type selector
- Name input field
- Initial balance input
- Sample data option
- Cannot be dismissed or skipped

**Flow**:
1. User sees welcome message
2. Fills in account details
3. Optionally enables sample data
4. Taps "Create Account"
5. Account is created
6. Navigates to home screen

### Accounts List Screen
**File**: `lib/pages/accounts/accounts_list_screen/accounts_list_screen.dart`

Features:
- Scrollable list of all accounts
- Each card displays:
  - Account type icon
  - Account name
  - Current balance (prominent)
  - "Primary" badge if applicable
- Empty state if no accounts
- Floating action button to add account
- Tap card to edit

### Account Form Screen
**File**: `lib/pages/accounts/account_form_screen/account_form_screen.dart`

**Two modes**: Create or Edit

**Create Mode**:
- All fields editable
- Type, name, initial balance, primary toggle
- Save button

**Edit Mode**:
- Name editable
- Primary toggle editable
- Type, initial balance, current balance read-only
- Save and Delete buttons

### Account Form Fields
**File**: `lib/pages/accounts/account_setup_screen/account_form_fields.dart`

Reusable component containing:
- Name text field
- Initial balance input
- Account type selector (icon buttons)
- Validation logic

### Account Type Selector

Visual selector with icons:
```
┌───────┬───────┬───────┬───────┐
│  💰   │  🏦   │  💳   │  💎   │
│ Cash  │ Bank  │Credit │Savings│
└───────┴───────┴───────┴───────┘
```

- Tap to select
- Selected item highlighted
- Icon and label displayed

## Code Examples

### Creating an Account
```dart
final account = Account(
  id: uuid.v4(),
  name: 'My Wallet',
  type: AccountType.cash,
  initialBalance: 100.00,
  currentBalance: 100.00,  // Initially same as initial
  isPrimary: true,
  createdAt: DateTime.now(),
);

final repository = context.read<AccountsRepository>();
await repository.addAccount(account);
```

### Getting All Accounts
```dart
final repository = context.read<AccountsRepository>();
final accounts = await repository.getAllAccounts();

setState(() {
  _accounts = accounts;
});
```

### Setting Primary Account
```dart
await repository.setPrimaryAccount(accountId);

// Refresh UI
await _loadAccounts();
```

### Checking Account Balance
```dart
String getBalanceColor(double balance) {
  return balance >= 0 
    ? Colors.green 
    : Colors.red;  // Negative = debt
}

String getBalanceText(double balance) {
  final formatted = formatCurrency(balance.abs());
  return balance >= 0 
    ? formatted 
    : '-$formatted';  // Show negative sign
}
```

### Preventing Account Deletion
```dart
Future<bool> canDeleteAccount(String accountId) async {
  final transactions = await transactionsRepository
    .getTransactionsByAccount(accountId);
  
  return transactions.isEmpty;
}

Future<void> deleteAccount(String accountId) async {
  if (!await canDeleteAccount(accountId)) {
    showErrorDialog(
      'Cannot delete account with transactions. '
      'Delete transactions first.'
    );
    return;
  }
  
  await repository.deleteAccount(accountId);
}
```

## Best Practices

1. **Start with One Account**
   - Don't create too many at once
   - Add accounts as you need them
   - Keep it simple initially

2. **Use Descriptive Names**
   - "Chase Checking" better than "Account 1"
   - Helps you quickly identify accounts
   - Consider including last 4 digits: "Visa ****1234"

3. **Set Accurate Initial Balance**
   - Check your actual balance
   - Be honest about starting point
   - Helps ensure accuracy going forward

4. **Choose Primary Wisely**
   - Usually your most-used account
   - Where you spend from daily
   - Can be changed anytime

5. **Regular Balance Checks**
   - Verify app balance matches real balance
   - Helps catch missing transactions
   - Ensures data accuracy

6. **One Account for Each Real Account**
   - Don't combine multiple accounts into one
   - Keep separate for accurate tracking
   - Example: Don't merge checking and savings

## Common Issues and Solutions

### Issue: Balance doesn't match real balance
**Solution**: 
1. Check for missing transactions
2. Verify transaction amounts are correct
3. Look for duplicate entries
4. Ensure initial balance was set correctly

### Issue: Can't delete account
**Solution**: 
- Account has transactions linked to it
- Delete transactions first
- Or keep account and mark it inactive (future feature)

### Issue: Want to merge two accounts
**Solution**:
1. Transfer all money to one account (using transfer transaction)
2. Stop using the old account
3. Once no transactions remain, delete old account

### Issue: Credit card showing wrong balance
**Solution**:
- Remember credit card balances are often negative (you owe money)
- Negative = debt
- Positive = credit (they owe you, unusual)
- Check if you entered expenses as income by mistake

### Issue: Can't set multiple primary accounts
**Solution**:
- By design, only one account can be primary
- Primary is just a convenience for quick selection
- Can easily switch primary anytime

## Account Types Explained

### When to Use Each Type

**💰 Cash**
- Physical money you carry
- Petty cash at home
- When: Daily small purchases, when cards aren't accepted

**🏦 Bank Account**
- Checking or current account
- Debit card purchases
- When: Bills, regular shopping, salary deposits

**💳 Credit Card**
- Money you borrow and repay
- Can track multiple cards separately
- When: Building credit, rewards, large purchases

**💎 Savings**
- Money set aside for future
- Emergency fund
- When: Long-term goals, not daily expenses

## Future Enhancements

Potential improvements to the accounts system:

1. **Account Categories/Groups**
   - Group related accounts
   - Example: All credit cards in one group
   - Collapsed/expanded view

2. **Account Goals**
   - Set savings targets
   - Track progress
   - Visual indicators

3. **Account History/Audit Trail**
   - See balance over time
   - View all transactions for account
   - Export account statement

4. **Account Reconciliation**
   - Mark transactions as cleared
   - Match with bank statement
   - Find discrepancies

5. **Multiple Currencies**
   - Accounts in different currencies
   - Automatic exchange rate conversion
   - Multi-currency support

6. **Account Sharing**
   - Joint accounts
   - Multiple users
   - Shared family accounts

7. **Account Notes**
   - Add description or notes
   - Account number
   - Bank details

8. **Inactive Accounts**
   - Mark as inactive instead of delete
   - Hide from lists but keep data
   - Can reactivate later

9. **Account Icons/Colors**
   - Custom icons for accounts
   - Color coding
   - Better visual distinction

10. **Balance Alerts**
    - Low balance notifications
    - Threshold warnings
    - Overdraft alerts

---

**Related Documentation:**
- [Transactions System](./transactions.md)
- [Initial Setup](./initial_setup.md)
- [Dashboard](./dashboard.md)
