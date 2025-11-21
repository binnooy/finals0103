import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction_model.dart';
import 'add_edit_transaction.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final txBox = Hive.box<TransactionModel>('transactionsBox');
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: ValueListenableBuilder(
        valueListenable: txBox.listenable(),
        builder: (context, Box<TransactionModel> box, _) {
          final items = box.values.toList().reversed.toList();
          if (items.isEmpty)
            return const Center(child: Text('No transactions yet'));
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (_, i) {
              final t = items[i];
              return ListTile(
                title: Text(
                  '${t.type.toUpperCase()} ₱${t.amount.toStringAsFixed(2)}',
                ),
                subtitle: Text('${t.date.toLocal()} • ${t.notes ?? ''}'),
                trailing: PopupMenuButton<int>(
                  onSelected: (v) async {
                    if (v == 0) {
                      // edit
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddEditTransactionScreen(editing: t),
                        ),
                      );
                    }
                    if (v == 1) {
                      // delete
                      await t.delete(); // since extends HiveObject
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 0, child: Text('Edit')),
                    PopupMenuItem(value: 1, child: Text('Delete')),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
