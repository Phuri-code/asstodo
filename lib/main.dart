import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'update.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ToDo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late BoxCollection collection;
  late dynamic box;

  List<dynamic> data = [];

  @override
  void initState() {
    super.initState();
    onRead();
  }

  // READ: Load todo data from Hive
  Future<void> onRead() async {
    collection = await BoxCollection.open('db', {'box'});

    box = await collection.openBox('box');

    data = await box.get('data') ?? [];

    if (mounted) {
      setState(() {});
    }
  }

  // CREATE: Add a new todo
  Future<void> onCreate() async {
    final now = DateTime.now().millisecondsSinceEpoch;

    data.add({'id': '$now', 'title': 'New Todo $now'});

    await box.put('data', data);

    setState(() {});
  }

  // DELETE: Remove a todo
  Future<void> onDelete(String id) async {
    data.removeWhere((item) => item['id'] == id);

    await box.put('data', data);

    setState(() {});
  }

  // UPDATE: Open the update page
  Future<void> onUpdate(String id) async {
    final changed = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => UpdatePage(id: id)),
    );

    if (changed == true) {
      await onRead();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ToDo'), centerTitle: true),

      body: ListView.builder(
        itemCount: data.length,
        itemBuilder: (context, index) {
          final todo = data[index];

          return ListTile(
            title: Text(
              '${todo['title']}',
              style: const TextStyle(fontSize: 20),
            ),

            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () => onUpdate(todo['id']),
                  icon: const Icon(Icons.edit),
                ),
                IconButton(
                  onPressed: () => onDelete(todo['id']),
                  icon: const Icon(Icons.delete),
                ),
              ],
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: onCreate,
        child: const Icon(Icons.add),
      ),
    );
  }
}
