# Budgets System

## Overview

The Budgets System helps you control your spending by setting monthly limits for different expense categories. It tracks how much you've spent against your budget and alerts you when you're approaching or exceeding your limits.

## Key Features

### 1. **Category-Based Budgets**
Set spending limits for specific categories:
- 🍕 Food
- 🚗 Transportation  
- 💊 Healthcare
- 🎬 Entertainment
- 🛒 Shopping
- 🏠 Housing
- 📚 Education
- 🔧 Other

Each category can have its own monthly budget limit.

### 2. **Monthly Tracking**
Budgets are tracked month by month:
- Set a budget for "Food" in January
- Set a different budget for "Food" in February
- Each month is independent
- Perfect for seasonal spending variations

### 3. **Real-Time Spending Calculation**
The system automatically:
- Counts all expense transactions in a category
- Calculates total spent for the current month
- Compares against your budget limit
- Updates instantly when you add/edit/delete transactions

### 4. **Color-Coded Progress Indicators**
Visual feedback makes it easy to see your budget status:

- **Green (Safe)** 🟢
  - Spent 0-79% of budget
  - You're doing great!
  - Plenty of room left

- **Amber (Warning)** 🟡
  - Spent 80-99% of budget
  - Getting close to limit
  - Time to be careful

- **Red (Exceeded)** 🔴
  - Spent 100%+ of budget
  - Over budget!
  - Need to cut back

### 5. **Budget Alerts**
Get notified when budgets need attention:
- Dashboard shows budgets in warning or exceeded state
- Sorted by percentage (worst first)
- Quick overview of problem areas
- Helps you take action before overspending

## Data Model

### Budget Object
```dart
class Budget {
  final String id;              // Unique identifier
  final Category category;      // Which category this budget is for
  final double monthlyLimit;    // Maximum to spend this month
  final int month;              // 1-12 (January-December)
  final int year;               // 2024, 2025, etc.
}
```

### Budget with Spending Data
When displaying budgets, we combine budget data with actual spending:

```dart
class BudgetWithSpent {
  final Budget budget;          // The budget details
  final double spent;           // How much has been spent
  
  // Calculated properties
  double get percentage;        // spent / monthlyLimit * 100
  double get remaining;         // monthlyLimit - spent
  bool get isWarning;          // 80-99% spent
  bool get isExceeded;         // 100%+ spent
}
```

## User Flow

### Creating a Budget

1. **Navigate to Budgets**
   - Tap "Budgets" in the bottom navigation
   - See list of all current budgets

2. **Open Budget Form**
   - Tap the floating "+" button
   - Form opens

3. **Fill in Details**
   - Select category (e.g., "Food")
   - Enter monthly limit (e.g., "500")
   - Month and year are automatically set to current month

4. **Validation**
   - Amount must be greater than zero
   - Cannot create duplicate (same category + month + year)

5. **Save Budget**
   - Tap "Save"
   - Budget is created
   - Spending is calculated immediately
   - List updates with new budget

### Viewing Budget Progress

1. **Budget List Screen**
   Each budget card shows:
   - Category icon and name
   - Monthly limit
   - Amount spent so far
   - Amount remaining
   - Progress bar with color coding
   - Percentage (e.g., "65% used")

2. **Progress Calculation**
   ```
   Percentage = (Spent / Limit) × 100
   Remaining = Limit - Spent
   ```

3. **Color Updates**
   - As you add expenses, the progress bar fills up
   - Color changes automatically:
     - 0-79%: Green
     - 80-99%: Amber
     - 100%+: Red

### Editing a Budget

1. **Tap on Budget Card**
   - Opens budget form
   - Shows current details

2. **Modify Limit**
   - Change the monthly limit amount
   - Cannot change category or month/year

3. **Save Changes**
   - Tap "Save"
   - Percentage recalculates
   - Progress bar updates

### Deleting a Budget

1. **Open Budget for Editing**
   - Tap on budget card

2. **Delete Button**
   - Tap "Delete Budget"
   - Confirmation dialog appears

3. **Confirm Deletion**
   - Tap "Delete" to confirm
   - Budget is removed
   - Returns to budget list

## Technical Implementation

### Architecture Layers

```
┌─────────────────────────────────────────┐
│           UI Layer                      │
│  (budget_form_screen.dart)              │
│  (budgets_screen.dart)                  │
└─────────────────────────────────────────┘
                  ↓ Events ↑ States
┌─────────────────────────────────────────┐
│       State Management Layer            │
│        (BudgetsBloc)                    │
│  - LoadBudgets                          │
│  - AddBudget                            │
│  - UpdateBudget                         │
│  - DeleteBudget                         │
└─────────────────────────────────────────┘
                  ↓ Calls ↑ Returns
┌─────────────────────────────────────────┐
│       Repository Layer                  │
│    (BudgetsRepository)                  │
│  - getBudgetsByMonth()                  │
│  - addBudget()                          │
│  - updateBudget()                       │
│  - deleteBudget()                       │
└─────────────────────────────────────────┘
                  ↓ Calls ↑ Returns
┌─────────────────────────────────────────┐
│    Data Access Layer                    │
│      (BudgetsDao)                       │
│  + TransactionsDao (for spending)       │
└─────────────────────────────────────────┘
                  ↓ ↑
┌─────────────────────────────────────────┐
│         SQLite Database                 │
└─────────────────────────────────────────┘
```

### State Management with BLoC

**Events** (User Actions):
```dart
// Load all budgets for current month
LoadBudgets()

// Add a new budget
AddBudget(budget)

// Update existing budget
UpdateBudget(budget)

// Delete a budget
DeleteBudget(budgetId)
```

**States** (UI Updates):
```dart
// Initial state
BudgetsInitial()

// Loading budgets from database
BudgetsLoading()

// Budgets loaded with spending data
BudgetsLoaded(budgets: List<BudgetWithSpent>)

// Error occurred
BudgetsError(message: String)
```

### Spending Calculation

The system calculates spending by:

1. **Query Transactions**
   ```dart
   final spent = await transactionsRepository.getCategorySpent(
     category: 'Food',
     month: 12,
     year: 2024,
   );
   ```

2. **Sum Expense Transactions**
   - Only count transactions where `type == expense`
   - Only count transactions in the specified month/year
   - Only count transactions in the specified category
   - Sum all matching transaction amounts

3. **Return Total**
   ```dart
   double spent = transactions
     .where((t) => 
       t.type == TransactionType.expense &&
       t.category == category &&
       t.date.month == month &&
       t.date.year == year
     )
     .fold(0.0, (sum, t) => sum + t.amount);
   ```

### Budget Alerts Logic

Dashboard shows only budgets that need attention:

```dart
// Filter budgets
final alerts = budgets.where((budget) {
  final percentage = (budget.spent / budget.monthlyLimit) * 100;
  return percentage >= 80; // Warning or exceeded
}).toList();

// Sort by severity (worst first)
alerts.sort((a, b) => b.percentage.compareTo(a.percentage));
```

### Database Schema

```sql
CREATE TABLE budgets (
  id TEXT PRIMARY KEY,
  category TEXT NOT NULL,
  monthly_limit REAL NOT NULL,
  month INTEGER NOT NULL,
  year INTEGER NOT NULL,
  UNIQUE(category, month, year)  -- Prevent duplicates
);
```

**Key Constraint**: The UNIQUE constraint ensures you can't create multiple budgets for the same category in the same month/year.

## UI Components

### Budget Form
**File**: `lib/pages/budgets/budget_form_screen/budget_form_screen.dart`

Features:
- Category dropdown selector
- Monthly limit input with currency prefix
- Amount validation (must be > 0)
- Current month/year display (read-only)
- Save button
- Delete button (when editing)

### Budgets List
**File**: `lib/pages/budgets/budgets_screen/budgets_screen.dart`

Features:
- Scrollable list of current month's budgets
- Each card displays:
  - Category icon and name
  - Limit and spent amounts
  - Progress bar
  - Percentage indicator
  - Color coding
- Empty state when no budgets
- Floating action button to add budget
- Automatic refresh when transactions change

### Budget Card
Displays:
- **Category Icon**: Visual category representation
- **Category Name**: "Food", "Transport", etc.
- **Budget Info**: "$450.00 of $500.00"
- **Progress Bar**: Visual representation of spending
  - Filled portion shows spent percentage
  - Color: Green/Amber/Red
- **Percentage Badge**: "90% used"
- **Remaining Amount**: "$50.00 left"

## Code Examples

### Creating a Budget
```dart
context.read<BudgetsBloc>().add(
  AddBudget(
    Budget(
      id: uuid.v4(),
      category: Category.food,
      monthlyLimit: 500.00,
      month: DateTime.now().month,
      year: DateTime.now().year,
    ),
  ),
);
```

### Displaying Budget with Progress
```dart
BlocBuilder<BudgetsBloc, BudgetsState>(
  builder: (context, state) {
    if (state is BudgetsLoaded) {
      return ListView.builder(
        itemCount: state.budgets.length,
        itemBuilder: (context, index) {
          final budgetWithSpent = state.budgets[index];
          
          return BudgetCard(
            category: budgetWithSpent.budget.category,
            limit: budgetWithSpent.budget.monthlyLimit,
            spent: budgetWithSpent.spent,
            percentage: budgetWithSpent.percentage,
            isWarning: budgetWithSpent.isWarning,
            isExceeded: budgetWithSpent.isExceeded,
          );
        },
      );
    }
    
    return CircularProgressIndicator();
  },
)
```

### Progress Bar Color
```dart
Color getProgressColor(double percentage) {
  if (percentage >= 100) {
    return Colors.red;        // Exceeded
  } else if (percentage >= 80) {
    return Colors.amber;      // Warning
  } else {
    return Colors.green;      // Safe
  }
}
```

### Checking Budget Status
```dart
String getBudgetStatusMessage(BudgetWithSpent budget) {
  if (budget.isExceeded) {
    final over = budget.spent - budget.monthlyLimit;
    return 'Over budget by ${formatCurrency(over)}';
  } else if (budget.isWarning) {
    final remaining = budget.remaining;
    return '${formatCurrency(remaining)} remaining';
  } else {
    final remaining = budget.remaining;
    return '${formatCurrency(remaining)} left to spend';
  }
}
```

## Budget Strategies

### 1. **50/30/20 Rule**
Allocate your income:
- 50% for needs (food, housing, transport)
- 30% for wants (entertainment, shopping)
- 20% for savings

### 2. **Zero-Based Budgeting**
Every dollar has a purpose:
- Assign all income to categories
- Total budgets = total income
- Nothing left unassigned

### 3. **Envelope Method**
Digital version of cash envelopes:
- Each category is an "envelope"
- Can't spend more than envelope contains
- When empty, stop spending in that category

### 4. **Seasonal Adjustments**
Adjust budgets by season:
- Higher food budget in December (holidays)
- Lower entertainment budget in January
- Higher transport budget in summer (vacations)

## Best Practices

1. **Review Monthly**
   - Check budgets at month start
   - Adjust based on previous month
   - Plan for upcoming expenses

2. **Be Realistic**
   - Don't set budgets too tight
   - Look at past spending
   - Allow buffer for unexpected expenses

3. **Track Progress Weekly**
   - Check where you are mid-month
   - Adjust spending if needed
   - Don't wait until month end

4. **Prioritize Categories**
   - Set budgets for biggest expenses first
   - Focus on categories you overspend
   - Not every category needs a budget

5. **Update as Needed**
   - Life changes, budgets should too
   - Salary increase? Adjust budgets
   - New expense? Create new budget

## Common Issues and Solutions

### Issue: Budget shows over 100% but I haven't spent that much
**Solution**: Check if expenses are categorized correctly. A transaction in the wrong category affects that budget.

### Issue: Can't create budget for same category
**Solution**: You already have a budget for that category this month. Edit the existing one instead.

### Issue: Budget not updating after adding transaction
**Solution**: Ensure transaction is:
- Type: Expense (not income or transfer)
- Category matches budget category
- Date is in current month
- Successfully saved to database

### Issue: Want to carry over unused budget to next month
**Solution**: This is not currently supported. Each month is independent. Consider creating next month's budget with a higher limit.

## Dashboard Integration

Budgets appear on the dashboard in two ways:

### 1. **Budget Alerts Section**
Shows only budgets with issues:
- Warning (80-99% spent)
- Exceeded (100%+ spent)
- Sorted by severity
- Click to view full budget details

### 2. **Quick Stats**
Dashboard might show:
- Number of budgets set
- Total budgeted amount
- Total spent across all budgets
- Overall budget health indicator

## Auto-Refresh Behavior

The budgets system automatically refreshes when:

1. **Transaction Added**
   - New expense recorded
   - Spending totals recalculate
   - Progress bars update

2. **Transaction Edited**
   - Amount or category changed
   - Affects budget calculation
   - UI reflects new spending

3. **Transaction Deleted**
   - Expense removed
   - Spending decreases
   - Progress bars adjust

4. **Month Changes**
   - App detects new month
   - Loads budgets for new month
   - Resets progress indicators

## Future Enhancements

Potential improvements to the budgets system:

1. **Budget Templates**
   - Save common budget setups
   - Apply template to new month
   - Quick setup

2. **Budget Rollover**
   - Carry unused amount to next month
   - Or reduce next month by overspend
   - Flexible rollover rules

3. **Budget Goals**
   - Set reduction targets
   - "Reduce food spending by 10%"
   - Track progress toward goal

4. **Multi-Month View**
   - See budgets for several months
   - Compare month-to-month
   - Identify trends

5. **Budget Notifications**
   - Push notification at 80% spent
   - Daily spending summary
   - Month-end review reminder

6. **Budget Analytics**
   - Average spending per category
   - Best performing budgets
   - Spending patterns and trends

7. **Collaborative Budgets**
   - Share budgets with family
   - Multiple people contribute
   - Household budget management

---

**Related Documentation:**
- [Transactions System](./transactions.md)
- [Dashboard](./dashboard.md)
- [Accounts System](./accounts.md)
