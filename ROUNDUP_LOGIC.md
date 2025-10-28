# Round-Up Logic - Multiples of 5

## 🎯 Implementation

The round-up feature now rounds transactions to the **nearest multiple of 5**.

### **Location**
**File:** `lib/providers/user_data_provider.dart`

### **Core Logic**

```dart
// Round-up logic: rounds to nearest multiple of 5
double calculateRoundUp(double amount) {
  // Round up to nearest multiple of 5
  final roundedAmount = (amount / 5).ceil() * 5.0;
  return roundedAmount - amount;
}
```

### **How It Works**

1. **Divide by 5** - `amount / 5`
2. **Round up** - `.ceil()` rounds up to next integer
3. **Multiply by 5** - Get the rounded amount
4. **Calculate difference** - This is the round-up amount

---

## 📊 Examples

| Transaction Amount | Rounded To | Round-Up Amount | Saved |
|-------------------|------------|-----------------|-------|
| ₹47.30 | ₹50.00 | ₹2.70 | ✅ |
| ₹123.50 | ₹125.00 | ₹1.50 | ✅ |
| ₹98.75 | ₹100.00 | ₹1.25 | ✅ |
| ₹50.00 | ₹50.00 | ₹0.00 | - |
| ₹199.99 | ₹200.00 | ₹0.01 | ✅ |
| ₹1.23 | ₹5.00 | ₹3.77 | ✅ |
| ₹15.00 | ₹15.00 | ₹0.00 | - |
| ₹87.89 | ₹90.00 | ₹2.11 | ✅ |

---

## 🔧 Usage

### **Method 1: Apply Round-Up to Transaction**

```dart
// When user makes a purchase
final provider = Provider.of<UserDataProvider>(context, listen: false);

// Transaction amount
double purchaseAmount = 47.30;

// Apply round-up (if enabled)
await provider.applyRoundUp(purchaseAmount);

// This will:
// 1. Calculate round-up: ₹47.30 → ₹50.00 (₹2.70 saved)
// 2. Add ₹2.70 to totalRoundedUp
// 3. Increment transactionCount
// 4. Save to storage
```

### **Method 2: Calculate Round-Up Amount**

```dart
final provider = Provider.of<UserDataProvider>(context, listen: false);

// Just calculate, don't apply
double roundUpAmount = provider.calculateRoundUp(47.30);
// Returns: 2.70
```

---

## 💡 Integration Example

### **In Transaction Screen**

```dart
// When user completes a purchase
Future<void> _completePurchase(double amount) async {
  final provider = Provider.of<UserDataProvider>(context, listen: false);
  
  // 1. Process the transaction
  final transaction = Transaction(
    id: DateTime.now().toString(),
    category: 'Shopping',
    amount: amount,
    date: DateTime.now(),
    description: 'Purchase',
    type: TransactionType.expense,
  );
  
  await provider.addTransaction(transaction);
  
  // 2. Apply round-up if enabled
  await provider.applyRoundUp(amount);
  
  // 3. Show confirmation
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        'Transaction completed! Rounded up ${provider.calculateRoundUp(amount).toStringAsFixed(2)} to savings'
      ),
    ),
  );
}
```

---

## 📈 Statistics Tracking

The `RoundUpSettings` model tracks:

```dart
class RoundUpSettings {
  final bool isEnabled;           // Is round-up active?
  final double totalRoundedUp;    // Total amount saved
  final int transactionCount;     // Number of round-ups
}
```

### **Display Statistics**

```dart
Consumer<UserDataProvider>(
  builder: (context, provider, _) {
    final settings = provider.roundUpSettings;
    
    return Column(
      children: [
        Text('Total Saved: ₹${settings.totalRoundedUp.toStringAsFixed(2)}'),
        Text('Transactions: ${settings.transactionCount}'),
        Text('Average: ₹${(settings.totalRoundedUp / settings.transactionCount).toStringAsFixed(2)}'),
      ],
    );
  },
)
```

---

## 🎮 Enable/Disable Round-Up

```dart
// Enable round-up
await provider.updateRoundUpSettings(
  RoundUpSettings(
    isEnabled: true,
    totalRoundedUp: provider.roundUpSettings.totalRoundedUp,
    transactionCount: provider.roundUpSettings.transactionCount,
  ),
);

// Disable round-up
await provider.updateRoundUpSettings(
  RoundUpSettings(
    isEnabled: false,
    totalRoundedUp: provider.roundUpSettings.totalRoundedUp,
    transactionCount: provider.roundUpSettings.transactionCount,
  ),
);
```

---

## 🧪 Test Cases

### **Test 1: Basic Round-Up**
```dart
test('Round up to nearest multiple of 5', () {
  final provider = UserDataProvider();
  
  expect(provider.calculateRoundUp(47.30), 2.70);
  expect(provider.calculateRoundUp(123.50), 1.50);
  expect(provider.calculateRoundUp(98.75), 1.25);
});
```

### **Test 2: Already Multiple of 5**
```dart
test('No round-up needed for multiples of 5', () {
  final provider = UserDataProvider();
  
  expect(provider.calculateRoundUp(50.00), 0.00);
  expect(provider.calculateRoundUp(15.00), 0.00);
  expect(provider.calculateRoundUp(100.00), 0.00);
});
```

### **Test 3: Small Amounts**
```dart
test('Round up small amounts', () {
  final provider = UserDataProvider();
  
  expect(provider.calculateRoundUp(1.23), 3.77);  // → ₹5.00
  expect(provider.calculateRoundUp(2.50), 2.50);  // → ₹5.00
  expect(provider.calculateRoundUp(4.99), 0.01);  // → ₹5.00
});
```

---

## 🎯 Benefits

### **For Users:**
- ✅ **Automatic savings** - Save without thinking
- ✅ **Small amounts** - Max ₹4.99 per transaction
- ✅ **Predictable** - Always rounds to 5, 10, 15, 20, etc.
- ✅ **Trackable** - See total saved and transaction count

### **For App:**
- ✅ **Simple logic** - Easy to understand and maintain
- ✅ **Efficient** - Fast calculation
- ✅ **Flexible** - Can be enabled/disabled anytime
- ✅ **Persistent** - Settings saved locally

---

## 📱 UI Integration

The Round-Up tab in Savings screen shows:

1. **Toggle Switch** - Enable/disable round-up
2. **Statistics Card**
   - Total amount rounded up
   - Number of transactions
   - Average round-up per transaction
3. **Recent Round-Ups** - List of recent round-up transactions
4. **Insights** - How much saved this month/year

---

## 🔮 Future Enhancements

### **Optional Features:**
1. **Custom multiples** - Let users choose (5, 10, or 20)
2. **Round-up limits** - Max round-up per transaction
3. **Target pot** - Direct round-ups to specific savings pot
4. **Round-up goals** - "Save ₹1000 through round-ups"
5. **Analytics** - Charts showing round-up trends

---

## ✅ Summary

**Round-Up Logic Implemented:**
- ✅ Rounds to nearest multiple of 5
- ✅ Tracks total saved and transaction count
- ✅ Can be enabled/disabled
- ✅ Persists to local storage
- ✅ Integrated with provider
- ✅ Ready to use in UI

**Example:**
- Purchase: ₹47.30
- Rounded: ₹50.00
- Saved: ₹2.70 ✨

---

*Last Updated: October 28, 2025*  
*Version: 1.0.0 - Round-Up Feature*
