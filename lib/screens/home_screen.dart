import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import 'add_edit_transaction.dart';
import 'history_screen.dart';
import 'category_management.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  double _getTotal(Box<TransactionModel> box, String type) {
    double sum = 0;
    for (var t in box.values) {
      if (t.type == type) sum += t.amount;
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    final txBox = Hive.box<TransactionModel>('transactionsBox');
    return Scaffold(
      appBar: AppBar(
        title: const Text('BudgetBuddy'),
        actions: [
          IconButton(
            icon: const Icon(Icons.category),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CategoryManagementScreen(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddEditTransactionScreen()),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: txBox.listenable(),
        builder: (context, Box<TransactionModel> box, _) {
          final income = _getTotal(box, 'income');
          final expenses = _getTotal(box, 'expense');
          final balance = income - expenses;
          final latest = box.values.toList().reversed.take(5).toList();

          return Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Income: ₱${income.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 6),
                Text(
                  'Total Expenses: ₱${expenses.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 6),
                Text(
                  'Balance: ₱${balance.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Divider(height: 20),
                const Text(
                  'Recent transactions:',
                  style: TextStyle(fontSize: 16),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: latest.length,
                    itemBuilder: (_, i) {
                      final t = latest[i];
                      return ListTile(
                        title: Text(
                          '${t.type.toUpperCase()} ₱${t.amount.toStringAsFixed(2)}',
                        ),
                        subtitle: Text(
                          '${t.date.toLocal()} • ${t.notes ?? ''}',
                        ),
                        trailing: Text(t.categoryId),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
