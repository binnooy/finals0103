import 'package:hive/hive.dart';

part 'transaction_model.g.dart'; // optional if you later generate, but not required here

@HiveType(typeId: 0)
class TransactionModel extends HiveObject {
  @HiveField(0)
  String id; // string id (we'll use uuid or timestamp)

  @HiveField(1)
  String type; // 'income' or 'expense'

  @HiveField(2)
  double amount;

  @HiveField(3)
  String categoryId; // reference to CategoryModel.id

  @HiveField(4)
  DateTime date;

  @HiveField(5)
  String? notes;

  TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.date,
    this.notes,
  });
}