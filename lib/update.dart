import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class UpdatePage extends StatefulWidget {
  const UpdatePage({super.key, required this.id});

  final String id;

  @override
  State<UpdatePage> createState() => _UpdatePageState();
}

class _UpdatePageState extends State<UpdatePage> {
  var box;
  var data = [];

  final controllerTitle = TextEditingController();

  @override
  void initState() {
    super.initState();
    onRead();
  }

  @override
  void dispose() {
    controllerTitle.dispose();
    super.dispose();
  }

  // Read existing todo data
  Future<void> onRead() async {
    var collection = await BoxCollection.open('db', {'box'});

    box = await collection.openBox('box');

    data = await box.get('data') ?? [];

    controllerTitle.text = data.firstWhere(
      (e) => e['id'] == widget.id,
    )['title'];

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Update')),

      body: Column(
        children: [
          TextField(controller: controllerTitle),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),

              TextButton(onPressed: onUpdate, child: const Text('Update')),
            ],
          ),
        ],
      ),
    );
  }

  // Update existing todo data
  Future<void> onUpdate() async {
    data.firstWhere((e) => e['id'] == widget.id)['title'] =
        controllerTitle.text;

    await box.put('data', data);

    if (mounted) {
      Navigator.pop(context, true);
    }
  }
}
