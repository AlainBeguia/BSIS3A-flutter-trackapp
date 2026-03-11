import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ─────────────────────────────────────────
// MODEL
// ─────────────────────────────────────────
class Expense {
  final String id;
  String title;
  double amount;
  String category;
  DateTime date;

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });
}

// ─────────────────────────────────────────
// PROVIDER (Global State Management)
// ─────────────────────────────────────────
class ExpensesProvider extends ChangeNotifier {
  final List<Expense> _expenses = [
    Expense(id: '1', title: 'Grocery Shopping', amount: 1250.00, category: 'Food', date: DateTime(2026, 3, 1)),
    Expense(id: '2', title: 'Electric Bill', amount: 890.50, category: 'Utilities', date: DateTime(2026, 3, 3)),
    Expense(id: '3', title: 'Netflix Subscription', amount: 299.00, category: 'Entertainment', date: DateTime(2026, 3, 5)),
    Expense(id: '4', title: 'Grab Ride', amount: 175.00, category: 'Transport', date: DateTime(2026, 3, 7)),
    Expense(id: '5', title: 'Gym Membership', amount: 1500.00, category: 'Health', date: DateTime(2026, 3, 9)),
  ];

  // READ
  List<Expense> get expenses => List.unmodifiable(_expenses);

  double get totalAmount => _expenses.fold(0.0, (sum, e) => sum + e.amount);

  // WRITE
  void addExpense(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  // EDIT
  void updateExpense(String id, String newTitle, double newAmount, String newCategory) {
    final index = _expenses.indexWhere((e) => e.id == id);
    if (index != -1) {
      _expenses[index].title = newTitle;
      _expenses[index].amount = newAmount;
      _expenses[index].category = newCategory;
      notifyListeners();
    }
  }

  // DELETE
  void deleteExpense(String id) {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}

// ─────────────────────────────────────────
// MAIN
// ─────────────────────────────────────────
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ExpensesProvider()),
      ],
      child: MaterialApp(
        title: 'Expense Tracker',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2D6A4F),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}

// ─────────────────────────────────────────
// HOME SCREEN
// ─────────────────────────────────────────
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F4),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D6A4F),
        foregroundColor: Colors.white,
        title: const Text('💸 Expense Tracker',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
        elevation: 0,
      ),
      body: Consumer<ExpensesProvider>(
        builder: (context, expensesProvider, child) {
          final expenses = expensesProvider.expenses;
          final total = expensesProvider.totalAmount;

          return Column(
            children: [
              // Summary Card
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2D6A4F), Color(0xFF52B788)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2D6A4F).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total Expenses',
                        style: TextStyle(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 8),
                    Text('₱${total.toStringAsFixed(2)}',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('${expenses.length} expense(s) recorded',
                        style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                ),
              ),

              // Expense List
              Expanded(
                child: expenses.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.receipt_long, size: 64, color: Colors.grey),
                            SizedBox(height: 12),
                            Text('No expenses yet.\nTap + to add one!',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey, fontSize: 16)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: expenses.length,
                        itemBuilder: (context, index) {
                          final expense = expenses[index];
                          return ExpenseCard(
                            expense: expense,
                            onEdit: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddEditExpenseScreen(expense: expense),
                              ),
                            ),
                            onDelete: () {
                              Provider.of<ExpensesProvider>(context, listen: false)
                                  .deleteExpense(expense.id);
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text('${expense.title} deleted'),
                                backgroundColor: Colors.redAccent,
                                behavior: SnackBarBehavior.floating,
                              ));
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditExpenseScreen()),
        ),
        backgroundColor: const Color(0xFF2D6A4F),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Expense'),
      ),
    );
  }
}

// ─────────────────────────────────────────
// ADD / EDIT SCREEN
// ─────────────────────────────────────────
class AddEditExpenseScreen extends StatefulWidget {
  final Expense? expense;
  const AddEditExpenseScreen({super.key, this.expense});

  @override
  State<AddEditExpenseScreen> createState() => _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends State<AddEditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  String _selectedCategory = 'Food';

  final List<String> _categories = [
    'Food', 'Utilities', 'Entertainment', 'Transport', 'Health', 'Shopping', 'Others',
  ];

  bool get _isEditing => widget.expense != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.expense?.title ?? '');
    _amountController = TextEditingController(
        text: widget.expense != null ? widget.expense!.amount.toString() : '');
    if (widget.expense != null) _selectedCategory = widget.expense!.category;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _saveExpense() {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<ExpensesProvider>(context, listen: false);
      final title = _titleController.text.trim();
      final amount = double.parse(_amountController.text.trim());

      if (_isEditing) {
        provider.updateExpense(widget.expense!.id, title, amount, _selectedCategory);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Expense updated successfully!'),
          backgroundColor: Color(0xFF2D6A4F),
          behavior: SnackBarBehavior.floating,
        ));
      } else {
        provider.addExpense(Expense(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: title,
          amount: amount,
          category: _selectedCategory,
          date: DateTime.now(),
        ));
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Expense added successfully!'),
          backgroundColor: Color(0xFF2D6A4F),
          behavior: SnackBarBehavior.floating,
        ));
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F4),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D6A4F),
        foregroundColor: Colors.white,
        title: Text(_isEditing ? 'Edit Expense' : 'Add Expense',
            style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  prefixIcon: const Icon(Icons.label_outline),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Please enter a title' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Amount (₱)',
                  prefixIcon: const Icon(Icons.attach_money),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Please enter an amount';
                  if (double.tryParse(v.trim()) == null) return 'Invalid amount';
                  if (double.parse(v.trim()) <= 0) return 'Amount must be greater than 0';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: InputDecoration(
                  labelText: 'Category',
                  prefixIcon: const Icon(Icons.category_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: _categories
                    .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCategory = v!),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _saveExpense,
                  icon: Icon(_isEditing ? Icons.save : Icons.add),
                  label: Text(
                    _isEditing ? 'Update Expense' : 'Add Expense',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2D6A4F),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// EXPENSE CARD WIDGET
// ─────────────────────────────────────────
class ExpenseCard extends StatelessWidget {
  final Expense expense;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ExpenseCard({
    super.key,
    required this.expense,
    required this.onEdit,
    required this.onDelete,
  });

  (IconData, Color) _getCategoryStyle(String category) {
    switch (category) {
      case 'Food':          return (Icons.restaurant, const Color(0xFFE76F51));
      case 'Utilities':     return (Icons.bolt, const Color(0xFFE9C46A));
      case 'Entertainment': return (Icons.movie, const Color(0xFF9B5DE5));
      case 'Transport':     return (Icons.directions_car, const Color(0xFF4CC9F0));
      case 'Health':        return (Icons.favorite, const Color(0xFFEF233C));
      case 'Shopping':      return (Icons.shopping_bag, const Color(0xFFFF9F1C));
      default:              return (Icons.category, const Color(0xFF52B788));
    }
  }

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _getCategoryStyle(expense.category);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 3))
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(expense.title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        subtitle: Text(
          '${expense.category} • ${expense.date.day}/${expense.date.month}/${expense.date.year}',
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('₱${expense.amount.toStringAsFixed(2)}',
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFF2D6A4F))),
            const SizedBox(width: 8),
            GestureDetector(
                onTap: onEdit,
                child: const Icon(Icons.edit_outlined, size: 20, color: Colors.blueGrey)),
            const SizedBox(width: 8),
            GestureDetector(
                onTap: onDelete,
                child: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent)),
          ],
        ),
      ),
    );
  }
}