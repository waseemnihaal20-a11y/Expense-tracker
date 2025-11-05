# Transactions System

## Overview

The Transactions System is the core feature of the expense tracker app. It allows users to record, edit, and delete their financial transactions. Each transaction represents a movement of money, whether it's spending (expense), receiving (income), or moving money between accounts (transfer).

## Key Features

### 1. **Transaction Types**
The app supports three types of transactions:

- **Income** 💰
  - Money you receive (salary, gifts, returns)
  - Adds to your account balance
  - Example: Monthly salary, freelance payment

- **Expense** 💸
  - Money you spend (purchases, bills, subscriptions)
  - Reduces your account balance
  - Example: Groceries, rent, entertainment

- **Transfer** 🔄
  - Moving money between your own accounts
  - Doesn't affect total balance (money moves from one account to another)
  - Example: Transferring from bank to credit card

### 2. **Categories**
Every transaction must belong to a category for better organization:

- 🍕 Food
- 🚗 Transportation
- 💊 Healthcare
- 🎬 Entertainment
- 🛒 Shopping
- 💰 Salary
- 🏠 Housing
- 📚 Education
- 🔧 Other

Categories help you:
- Understand where your money goes
- Create budgets for specific spending areas
- Generate spending reports and charts

### 3. **Transaction Form**
When adding or editing a transaction, you provide:

- **Amount**: How much money (must be greater than zero)
- **Description**: What the transaction was for
- **Category**: Which category it belongs to
- **Date**: When the transaction occurred
- **Type**: Income, Expense, or Transfer
- **Account**: Which account the money came from
- **To Account**: (Only for transfers) Where the money went

### 4. **Account Integration**
Every transaction is linked to an account:
- When you add an expense, money is deducted from the selected account
- When you add income, money is added to the selected account
- When you transfer, money moves from one account to another
- You cannot edit the account after creating a transaction (to maintain data integrity)

### 5. **Swipe to Delete with Undo**
The transaction list has a user-friendly delete feature:
- Swipe left on any transaction to reveal delete button
- Tap delete to remove the transaction
- An undo snackbar appears for 3 seconds
- If you tap "Undo", the transaction is restored
- If you do nothing, the deletion is permanent after 3 seconds

## Data Model

### Transaction Object
```dart
class Transaction {
  final String id;              // Unique identifier
  final double amount;          // Transaction amount (always positive)
  final String description;     // What it's for
  final Category category;      // Food, Transport, etc.
  final DateTime date;          // When it happened
  final TransactionType type;   // Income, Expense, or Transfer
  final String fromAccountId;   // Source account
  final String? toAccountId;    // Destination (for transfers only)
}
```

### Important Rules
1. **Amount is always positive** - The type (income/expense) determines if it adds or subtracts
2. **Description is required** - Helps you remember what the transaction was for
3. **Date cannot be in the future** - You can only record past or present transactions
4. **Transfers require two accounts** - You must select both source and destination
5. **Account cannot be changed after creation** - Ensures balance integrity

## User Flow

### Adding a New Transaction

1. **Navigate to Transactions**
   - Tap "Transactions" in the bottom navigation bar
   - See list of all your transactions (newest first)

2. **Open Transaction Form**
   - Tap the floating "+" button
   - Form opens with empty fields

3. **Fill in Details**
   - Select transaction type (Income/Expense/Transfer)
   - Enter amount (e.g., "50.00")
   - Write description (e.g., "Grocery shopping")
   - Pick category (e.g., "Food")
   - Choose date (defaults to today)
   - Select account (defaults to primary account)
   - If transfer: select destination account

4. **Validation**
   - Amount must be greater than zero
   - Description cannot be empty
   - All required fields must be filled

5. **Save Transaction**
   - Tap "Save" button
   - Transaction is added to database
   - Account balance is updated automatically
   - You return to the transactions list
   - Success message appears

### Editing an Existing Transaction

1. **Find the Transaction**
   - Scroll through transactions list
   - Or use search/filter (if implemented)

2. **Open for Editing**
   - Tap on the transaction card
   - Form opens with existing details

3. **Modify Details**
   - Change any field except account
   - Account field is disabled (read-only)

4. **Save Changes**
   - Tap "Save"
   - Old balance adjustment is reversed
   - New balance adjustment is applied
   - Transaction list updates

### Deleting a Transaction

1. **Swipe to Delete**
   - Swipe left on transaction card
   - Delete button appears

2. **Confirm Deletion**
   - Tap delete button
   - Transaction is removed
   - Undo snackbar appears

3. **Undo Option**
   - Tap "Undo" within 3 seconds to restore
   - Or wait for permanent deletion

## Technical Implementation

### Architecture Layers

```
┌─────────────────────────────────────────┐
│           UI Layer                      │
│  (transaction_form_screen.dart)         │
│  (transactions_screen.dart)             │
└─────────────────────────────────────────┘
                  ↓ Events ↑ States
┌─────────────────────────────────────────┐
│       State Management Layer            │
│     (TransactionsBloc)                  │
│  - AddTransaction                       │
│  - UpdateTransaction                    │
│  - DeleteTransaction                    │
│  - LoadTransactions                     │
└─────────────────────────────────────────┘
                  ↓ Calls ↑ Returns
┌─────────────────────────────────────────┐
│       Repository Layer                  │
│   (TransactionsRepository)              │
│  - addTransaction()                     │
│  - updateTransaction()                  │
│  - deleteTransaction()                  │
│  - getAllTransactions()                 │
└─────────────────────────────────────────┘
                  ↓ Calls ↑ Returns
┌─────────────────────────────────────────┐
│       Data Access Layer                 │
│     (TransactionsDao)                   │
│  - SQL queries via Drift                │
└─────────────────────────────────────────┘
                  ↓ ↑
┌─────────────────────────────────────────┐
│         SQLite Database                 │
│      (transactions.db)                  │
└─────────────────────────────────────────┘
```

### State Management with BLoC

**Events** (User Actions):
```dart
// Load all transactions
LoadTransactions()

// Add a new transaction
AddTransaction(transaction)

// Update existing transaction
UpdateTransaction(transaction)

// Delete a transaction
DeleteTransaction(transactionId)
```

**States** (UI Updates):
```dart
// Initial state when app starts
TransactionsInitial()

// Loading transactions from database
TransactionsLoading()

// Transactions loaded successfully
TransactionsLoaded(transactions: List<Transaction>)

// Error occurred
TransactionsError(message: String)
```

### Balance Updates

When a transaction is added/updated/deleted, the system automatically:

1. **Calculates Impact**
   - Expense: Subtract from account
   - Income: Add to account
   - Transfer: Subtract from source, add to destination

2. **Updates Account Balance**
   - Fetches current account balance
   - Applies the change
   - Saves updated balance

3. **Maintains Data Integrity**
   - All updates happen in a transaction (database transaction, not financial)
   - If any step fails, all changes are rolled back
   - Ensures balance is always accurate

### Database Schema

```sql
CREATE TABLE transactions (
  id TEXT PRIMARY KEY,
  amount REAL NOT NULL,
  description TEXT NOT NULL,
  category TEXT NOT NULL,
  date TEXT NOT NULL,
  type TEXT NOT NULL,
  from_account_id TEXT NOT NULL,
  to_account_id TEXT,
  FOREIGN KEY (from_account_id) REFERENCES accounts(id),
  FOREIGN KEY (to_account_id) REFERENCES accounts(id)
);
```

## UI Components

### Transaction Form
**File**: `lib/pages/transactions/transaction_form_screen/transaction_form_screen.dart`

Features:
- Type selector (segmented button for Income/Expense/Transfer)
- Amount input with currency symbol prefix
- Description text field
- Category dropdown
- Date picker
- Account selector (disabled when editing)
- Form validation
- Save and delete buttons (delete only when editing)

### Transactions List
**File**: `lib/pages/transactions/transactions_screen/transactions_screen.dart`

Features:
- Scrollable list of all transactions
- Grouped by date (Today, Yesterday, This Week, etc.)
- Each card shows:
  - Icon based on category
  - Description
  - Amount (colored: green for income, red for expense)
  - Date
  - Account name
- Swipe-to-delete gesture
- Empty state when no transactions exist
- Floating action button to add new transaction

### Transaction Card
Displays:
- **Category Icon**: Visual representation of category
- **Description**: What the transaction was for
- **Amount**: Formatted with currency symbol
- **Date**: Relative (Today) or absolute date
- **Account**: Which account was used
- **Type Indicator**: Color coding (green/red/blue)

## Code Examples

### Adding a Transaction
```dart
// In the UI
context.read<TransactionsBloc>().add(
  AddTransaction(
    Transaction(
      id: uuid.v4(),
      amount: 50.00,
      description: 'Grocery shopping',
      category: Category.food,
      date: DateTime.now(),
      type: TransactionType.expense,
      fromAccountId: selectedAccount.id,
    ),
  ),
);
```

### Listening for State Changes
```dart
BlocBuilder<TransactionsBloc, TransactionsState>(
  builder: (context, state) {
    if (state is TransactionsLoading) {
      return CircularProgressIndicator();
    }
    
    if (state is TransactionsLoaded) {
      return ListView.builder(
        itemCount: state.transactions.length,
        itemBuilder: (context, index) {
          return TransactionCard(
            transaction: state.transactions[index],
          );
        },
      );
    }
    
    if (state is TransactionsError) {
      return ErrorMessage(state.message);
    }
    
    return EmptyState();
  },
)
```

### Deleting with Undo
```dart
void _deleteTransaction(String transactionId) {
  // Delete from BLoC
  context.read<TransactionsBloc>().add(
    DeleteTransaction(transactionId),
  );
  
  // Show undo snackbar
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('Transaction deleted'),
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () {
          // Restore the transaction
          context.read<TransactionsBloc>().add(
            AddTransaction(deletedTransaction),
          );
        },
      ),
      duration: Duration(seconds: 3),
    ),
  );
}
```

## Best Practices

1. **Always Validate Input**
   - Check amount is > 0
   - Ensure description is not empty
   - Verify account exists

2. **Update Account Balances**
   - Never manually set account balance
   - Let the system calculate from transactions
   - Ensures data consistency

3. **Use Transactions (Database)**
   - Wrap related operations in database transactions
   - Prevents partial updates if something fails

4. **Provide User Feedback**
   - Show success messages
   - Display error messages clearly
   - Use loading indicators

5. **Handle Edge Cases**
   - What if account is deleted?
   - What if balance becomes negative?
   - What if date is invalid?

## Common Issues and Solutions

### Issue: Balance is incorrect
**Solution**: Recalculate balance from all transactions
```dart
final transactions = await getAllTransactions(accountId);
final balance = transactions.fold(0.0, (sum, transaction) {
  if (transaction.type == TransactionType.income) {
    return sum + transaction.amount;
  } else if (transaction.type == TransactionType.expense) {
    return sum - transaction.amount;
  }
  return sum;
});
```

### Issue: Cannot delete transaction
**Solution**: Check for foreign key constraints, ensure transaction exists

### Issue: Transfer shows in both accounts
**Solution**: This is correct! A transfer affects two accounts - it's removed from source and added to destination

## Future Enhancements

Potential improvements to the transactions system:

1. **Recurring Transactions**
   - Set up automatic monthly bills
   - Schedule future transactions

2. **Search and Filter**
   - Search by description
   - Filter by category, date range, amount
   - Sort options

3. **Bulk Operations**
   - Select multiple transactions
   - Delete or edit in bulk

4. **Attachments**
   - Add receipt images
   - Store invoice PDFs

5. **Tags**
   - Add custom tags beyond categories
   - Multiple tags per transaction

6. **Split Transactions**
   - One transaction, multiple categories
   - Example: Shopping trip with food and clothing

---

**Related Documentation:**
- [Accounts System](./accounts.md)
- [Budgets System](./budgets.md)
- [Dashboard](./dashboard.md)
