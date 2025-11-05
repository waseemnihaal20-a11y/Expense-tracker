# Dashboard System

## Overview

The Dashboard is the home screen of the expense tracker app. It provides a quick overview of your financial situation at a glance. Think of it as your financial control center - showing your current balance, recent activity, spending patterns, and budget warnings all in one place.

## Key Features

### 1. **Balance Overview**
The most prominent feature at the top of the dashboard:

- **Total Balance**: Sum of all your account balances
- **Large Display**: Easy to read at a glance
- **Color Coded**: 
  - Green for positive balance
  - Red for negative balance (debt)
- **Real-Time**: Updates immediately when transactions change

### 2. **Recent Transactions**
Quick view of your latest financial activity:

- Shows last 5 transactions by default
- Each transaction displays:
  - Category icon
  - Description
  - Amount (color coded: green for income, red for expense)
  - Date
- Tap any transaction to view details
- "View All" link to see complete list

### 3. **Expense Breakdown by Category**
Visual representation of where your money goes:

- **Pie Chart**: Shows spending distribution
- **Current Month Only**: Focuses on recent spending
- **Category Colors**: Each category has unique color
- **Percentages**: Shows what portion goes to each category
- **Top Categories**: Usually shows top 5-7 categories

Example:
```
Food: 35% ($350)
Transport: 25% ($250)
Entertainment: 20% ($200)
Shopping: 15% ($150)
Other: 5% ($50)
```

### 4. **Budget Alerts**
Warning system for budgets that need attention:

- **Only Shows Problems**: Warning (80-99%) or Exceeded (100%+)
- **Sorted by Severity**: Worst budget shown first
- **Quick Overview**: Category, spent amount, limit
- **Progress Indicator**: Visual bar showing percentage
- **Tap to Manage**: Opens budget details

### 5. **Auto-Refresh**
Dashboard stays current automatically:

- Updates when you add transactions
- Refreshes when budgets change
- No manual refresh needed
- Always shows latest data

## Dashboard Layout

```
┌─────────────────────────────────────┐
│         DASHBOARD                   │
├─────────────────────────────────────┤
│                                     │
│    💰 Total Balance                 │
│       $2,450.00                     │
│                                     │
├─────────────────────────────────────┤
│                                     │
│    📊 Expense Breakdown             │
│    [  Pie Chart  ]                  │
│                                     │
├─────────────────────────────────────┤
│                                     │
│    ⚠️  Budget Alerts                │
│    Food: $480 / $500 (96%)          │
│    [━━━━━━━━━━━━━━━━━━━━] 🔴      │
│                                     │
├─────────────────────────────────────┤
│                                     │
│    📝 Recent Transactions           │
│    🍕 Lunch          -$15.00        │
│    ⛽ Gas            -$45.00        │
│    💰 Salary       +$2,000.00       │
│    🛒 Groceries     -$120.00        │
│    🎬 Movie         -$30.00         │
│                                     │
│    View All →                       │
│                                     │
└─────────────────────────────────────┘
```

## Data Aggregation

### Balance Calculation
The total balance is calculated by:

```
Total Balance = Sum of all account balances

Example:
  Checking Account:  $1,500
  Savings Account:   $1,200
  Credit Card:        -$250  (debt)
  ─────────────────────────
  Total Balance:     $2,450
```

### Expense Breakdown
The pie chart shows current month expenses:

1. **Query Expenses**
   - Only expense transactions (not income or transfers)
   - Only current month
   - Group by category

2. **Calculate Totals**
   ```
   Food: $350 (35%)
   Transport: $250 (25%)
   Entertainment: $200 (20%)
   Shopping: $150 (15%)
   Other: $50 (5%)
   Total: $1,000
   ```

3. **Generate Chart**
   - Each category gets a slice
   - Size proportional to amount
   - Color coded by category

### Budget Alerts
Alerts are filtered and sorted:

1. **Load All Budgets** (current month)
2. **Calculate Spending** for each budget
3. **Filter** to only show:
   - Warning: 80-99% spent
   - Exceeded: 100%+ spent
4. **Sort** by percentage (highest first)
5. **Display** top 3-5 alerts

## Technical Implementation

### Architecture

```
┌─────────────────────────────────────────┐
│           UI Layer                      │
│     (dashboard_screen.dart)             │
│  - Balance Card                         │
│  - Expense Chart                        │
│  - Budget Alerts                        │
│  - Recent Transactions                  │
└─────────────────────────────────────────┘
                  ↓ Events ↑ States
┌─────────────────────────────────────────┐
│       State Management Layer            │
│       (DashboardBloc)                   │
│  - LoadDashboard                        │
│  - RefreshDashboard                     │
└─────────────────────────────────────────┘
                  ↓ Calls ↑ Returns
┌─────────────────────────────────────────┐
│       Repository Layer                  │
│  TransactionsRepository                 │
│  - calculateBalance()                   │
│  - getRecentTransactions()              │
│  - getExpensesByCategory()              │
│                                         │
│  BudgetsRepository                      │
│  - getBudgetsByMonth()                  │
└─────────────────────────────────────────┘
                  ↓ ↑
┌─────────────────────────────────────────┐
│         SQLite Database                 │
└─────────────────────────────────────────┘
```

### State Management with BLoC

**Events** (User Actions):
```dart
// Initial load
LoadDashboard()

// Refresh after changes
RefreshDashboard()
```

**States** (UI Updates):
```dart
// Initial state
DashboardInitial()

// Loading data
DashboardLoading()

// Data loaded successfully
DashboardLoaded(
  balance: double,
  recentTransactions: List<Transaction>,
  expensesByCategory: List<CategoryExpense>,
  budgetAlerts: List<BudgetWithSpent>,
)

// Error occurred
DashboardError(message: String)
```

### Data Loading Process

When dashboard loads:

1. **Calculate Balance**
   ```dart
   final balance = await transactionsRepository.calculateBalance();
   ```

2. **Load Recent Transactions**
   ```dart
   final recentTransactions = await transactionsRepository
     .getRecentTransactions(limit: 5);
   ```

3. **Load Expense Breakdown**
   ```dart
   final now = DateTime.now();
   final expensesMap = await transactionsRepository
     .getExpensesByCategory(now.month, now.year);
   ```

4. **Load Budget Alerts**
   ```dart
   final budgets = await budgetsRepository
     .getBudgetsByMonth(now.month, now.year);
   
   // Calculate spending for each budget
   final budgetsWithSpent = await Future.wait(
     budgets.map((budget) async {
       final spent = await transactionsRepository
         .getCategorySpent(
           budget.category.label,
           now.month,
           now.year,
         );
       return BudgetWithSpent(budget: budget, spent: spent);
     }),
   );
   
   // Filter to only warnings and exceeded
   final alerts = budgetsWithSpent
     .where((b) => b.isWarning || b.isExceeded)
     .toList()
     ..sort((a, b) => b.percentage.compareTo(a.percentage));
   ```

5. **Emit Loaded State**
   ```dart
   emit(DashboardLoaded(
     balance: balance,
     recentTransactions: recentTransactions,
     expensesByCategory: expensesByCategory,
     budgetAlerts: alerts,
   ));
   ```

### Auto-Refresh Logic

The dashboard automatically refreshes when data changes:

**In HomeScreen**:
```dart
MultiBlocListener(
  listeners: [
    // Listen to transactions changes
    BlocListener<TransactionsBloc, TransactionsState>(
      listener: (context, state) {
        if (state is TransactionsLoaded) {
          // Transactions changed, refresh dashboard
          context.read<DashboardBloc>().add(RefreshDashboard());
        }
      },
    ),
    
    // Listen to budgets changes
    BlocListener<BudgetsBloc, BudgetsState>(
      listener: (context, state) {
        if (state is BudgetsLoaded) {
          // Budgets changed, refresh dashboard
          context.read<DashboardBloc>().add(RefreshDashboard());
        }
      },
    ),
  ],
  child: DashboardScreen(),
)
```

This ensures the dashboard always shows current data without manual refresh.

## UI Components

### Balance Card
**File**: `lib/pages/dashboard/widgets/balance_card.dart`

Displays:
- "Total Balance" label
- Large balance amount
- Currency symbol
- Color: Green (positive) or Red (negative)
- Subtle shadow/elevation
- Prominent position at top

### Expense Chart Section
**File**: `lib/pages/dashboard/widgets/expense_chart_section.dart`

Displays:
- "Expense Breakdown" title
- Pie chart using `fl_chart` package
- Legend showing categories and amounts
- "This Month" indicator
- Empty state if no expenses

**Chart Features**:
- Interactive (tap to highlight)
- Smooth animations
- Responsive sizing
- Clear labels
- Color coded by category

### Budget Alerts Section
**File**: `lib/pages/dashboard/widgets/budget_alerts_section.dart`

Displays:
- "Budget Alerts" title with warning icon
- List of problem budgets
- Each alert shows:
  - Category icon and name
  - Spent / Limit amounts
  - Progress bar (color coded)
  - Percentage
- Empty state if all budgets are healthy
- "Manage Budgets" link

### Recent Transactions Section
**File**: `lib/pages/dashboard/widgets/recent_transactions_section.dart`

Displays:
- "Recent Transactions" title
- Last 5 transactions
- Each transaction shows:
  - Category icon
  - Description
  - Amount (color coded)
  - Date (relative: "Today", "Yesterday")
- "View All" button to see complete list
- Empty state if no transactions

## Code Examples

### Loading Dashboard
```dart
class DashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        if (state is DashboardLoading) {
          return Center(child: CircularProgressIndicator());
        }
        
        if (state is DashboardLoaded) {
          return SingleChildScrollView(
            child: Column(
              children: [
                BalanceCard(balance: state.balance),
                ExpenseChartSection(
                  expenses: state.expensesByCategory,
                ),
                BudgetAlertsSection(
                  alerts: state.budgetAlerts,
                ),
                RecentTransactionsSection(
                  transactions: state.recentTransactions,
                ),
              ],
            ),
          );
        }
        
        if (state is DashboardError) {
          return ErrorView(message: state.message);
        }
        
        return SizedBox();
      },
    );
  }
}
```

### Displaying Balance
```dart
class BalanceCard extends StatelessWidget {
  final double balance;
  
  @override
  Widget build(BuildContext context) {
    final isPositive = balance >= 0;
    final color = isPositive ? Colors.green : Colors.red;
    
    return Card(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              'Total Balance',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 8),
            Text(
              formatCurrency(balance.abs()),
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

### Creating Pie Chart
```dart
PieChart(
  PieChartData(
    sections: expenses.map((expense) {
      return PieChartSectionData(
        value: expense.amount,
        title: '${expense.percentage.toInt()}%',
        color: expense.category.color,
        radius: 100,
        titleStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList(),
    sectionsSpace: 2,
    centerSpaceRadius: 40,
  ),
)
```

### Displaying Budget Alert
```dart
class BudgetAlertCard extends StatelessWidget {
  final BudgetWithSpent budget;
  
  @override
  Widget build(BuildContext context) {
    final color = budget.isExceeded 
      ? Colors.red 
      : Colors.amber;
    
    return ListTile(
      leading: Icon(
        budget.budget.category.icon,
        color: color,
      ),
      title: Text(budget.budget.category.label),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${formatCurrency(budget.spent)} / '
            '${formatCurrency(budget.budget.monthlyLimit)}',
          ),
          SizedBox(height: 4),
          LinearProgressIndicator(
            value: budget.percentage / 100,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ],
      ),
      trailing: Text(
        '${budget.percentage.toInt()}%',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
```

## User Experience Principles

### 1. **Information Hierarchy**
Most important information first:
1. Balance (most critical)
2. Budget alerts (needs attention)
3. Spending breakdown (understanding)
4. Recent transactions (details)

### 2. **Visual Clarity**
- Large fonts for key numbers
- Clear labels
- Generous spacing
- Color coding for meaning
- Icons for quick recognition

### 3. **Minimal Cognitive Load**
- Don't overwhelm with data
- Show summaries, not details
- Use visualizations (chart vs table)
- Limit items in each section

### 4. **Actionable Insights**
- Budget alerts → manage budgets
- Recent transactions → view all
- Chart → understand spending
- Balance → motivates tracking

### 5. **Responsive Design**
- Works on all screen sizes
- Scrollable for long content
- Touch-friendly tap targets
- Smooth animations

## Best Practices

### For Users

1. **Check Daily**
   - Quick glance at balance
   - See recent activity
   - Catch errors early

2. **Act on Alerts**
   - Budget warnings aren't just informational
   - Review spending when alerted
   - Adjust behavior or budget

3. **Understand Breakdown**
   - Pie chart shows patterns
   - Identify major expenses
   - Find areas to optimize

4. **Use as Motivation**
   - Watch balance grow
   - See progress toward goals
   - Celebrate improvements

### For Developers

1. **Optimize Performance**
   - Dashboard loads on every app open
   - Cache data when possible
   - Lazy load heavy components

2. **Handle Errors Gracefully**
   - Show partial data if available
   - Friendly error messages
   - Retry mechanisms

3. **Progressive Loading**
   - Show balance first (fastest)
   - Load other sections progressively
   - Use skeletons/placeholders

4. **Accessibility**
   - Screen reader support
   - Sufficient color contrast
   - Touch targets min 44x44
   - Alternative text for charts

## Common Questions

### Q: Why doesn't my balance include savings?
**A**: It does! Total balance is the sum of ALL accounts, including savings, checking, cash, and credit cards.

### Q: Why do I see budget alerts for categories I rarely use?
**A**: If you set a budget, even small spending can trigger alerts. Consider:
- Removing budgets for categories you don't track
- Increasing the limit if needed
- Only budget categories you want to control

### Q: The pie chart is empty
**A**: This means you haven't recorded any expenses this month yet. Once you add expenses, the chart will populate.

### Q: Recent transactions shows more than 5
**A**: The limit might be configurable in settings, or it adapts based on screen size.

### Q: Balance is negative but I have money
**A**: A negative total balance usually means your total debt (credit cards) exceeds your total assets (cash, bank). This is accurate - you owe more than you have.

## Future Enhancements

Potential dashboard improvements:

1. **Customizable Widgets**
   - Choose what to show
   - Reorder sections
   - Hide sections you don't use

2. **Time Period Selector**
   - View last week, month, year
   - Compare periods
   - Trend analysis

3. **Income vs Expense Chart**
   - Show both on same chart
   - Compare month-to-month
   - Identify profitable months

4. **Spending Trends**
   - Line chart over time
   - Average daily spending
   - Spending velocity

5. **Goals Display**
   - Savings goals progress
   - Debt payoff timeline
   - Custom financial goals

6. **Quick Actions**
   - Add expense from dashboard
   - Quick transfer
   - Shortcuts to common tasks

7. **Insights and Tips**
   - AI-powered suggestions
   - "You spent 20% more on food this month"
   - Personalized recommendations

8. **Widgets**
   - iOS/Android home screen widgets
   - Quick balance check
   - Add transaction from widget

9. **Month Summary Card**
   - Total income this month
   - Total expenses this month
   - Net savings (difference)

10. **Account Breakdown**
    - See balance by account type
    - Bank: $X, Cash: $Y, etc.
    - Quick account switching

---

**Related Documentation:**
- [Transactions System](./transactions.md)
- [Budgets System](./budgets.md)
- [Accounts System](./accounts.md)
