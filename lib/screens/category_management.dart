import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/category_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // Register the adapter
  Hive.registerAdapter(CategoryModelAdapter());

  // Open the Hive box
  await Hive.openBox<CategoryModel>('categoriesBox');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Category Management',
      home: const CategoryManagementScreen(),
    );
  }
}

class CategoryManagementScreen extends StatelessWidget {
  const CategoryManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<CategoryModel>('categoriesBox');

    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: ValueListenableBuilder<Box<CategoryModel>>(
        valueListenable: box.listenable(),
        builder: (context, box, _) {
          final cats = box.values.toList();
          if (cats.isEmpty) {
            return const Center(child: Text('No categories added yet.'));
          }
          return ListView.builder(
            itemCount: cats.length,
            itemBuilder: (_, i) {
              final c = cats[i];
              return ListTile(
                title: Text(c.name),
                subtitle: Text('icon: ${c.icon}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => showDialog(
                        context: context,
                        builder: (_) => _CategoryDialog(editing: c),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () async {
                        await c.delete();
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => showDialog(
          context: context,
          builder: (_) => const _CategoryDialog(),
        ),
      ),
    );
  }
}

class _CategoryDialog extends StatefulWidget {
  final CategoryModel? editing;
  const _CategoryDialog({this.editing});

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  final _name = TextEditingController();
  final _icon = TextEditingController();

  Box<CategoryModel> get box => Hive.box<CategoryModel>('categoriesBox');

  @override
  void initState() {
    super.initState();
    if (widget.editing != null) {
      _name.text = widget.editing!.name;
      _icon.text = widget.editing!.icon;
    }
  }

  void _save() {
    final name = _name.text.trim();
    final icon = _icon.text.trim().isEmpty ? 'label' : _icon.text.trim();
    if (name.isEmpty) return;

    if (widget.editing != null) {
      final e = widget.editing!;
      e.name = name;
      e.icon = icon;
      e.save();
    } else {
      final id = const Uuid().v4();
      box.add(CategoryModel(id: id, name: name, icon: icon));
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.editing == null ? 'Add Category' : 'Edit Category'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          TextField(
            controller: _icon,
            decoration: const InputDecoration(labelText: 'Icon (text)'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
