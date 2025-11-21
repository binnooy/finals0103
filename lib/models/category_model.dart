import 'package:hive/hive.dart';

part 'category_model.g.dart'; // optional

@HiveType(typeId: 1)
class CategoryModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String icon; // keep as string name for simplicity

  CategoryModel({required this.id, required this.name, required this.icon});
}
