import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/transaction_model.dart';
import 'models/category_model.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  // Register adapters
  Hive.registerAdapter(TransactionModelAdapter());
  Hive.registerAdapter(CategoryModelAdapter());

  // Open boxes
  await Hive.openBox<TransactionModel>('transactionsBox');
  await Hive.openBox<CategoryModel>('categoriesBox');

  // If categories empty, add a few defaults
  final catBox = Hive.box<CategoryModel>('categoriesBox');
  if (catBox.isEmpty) {
    catBox.add(CategoryModel(id: 'c_income', name: 'Salary', icon: 'work'));
    catBox.add(CategoryModel(id: 'c_food', name: 'Food', icon: 'restaurant'));
    catBox.add(
      CategoryModel(id: 'c_transport', name: 'Transport', icon: 'train'),
    );
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offline Expense Tracker',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const HomeScreen(),
    );
  }
}
