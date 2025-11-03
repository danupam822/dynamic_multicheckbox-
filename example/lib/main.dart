import 'package:dynamic_multicheckbox/dynamic_multicheckbox.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dynamic Multi-Check Demo',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const DemoScreen(),
    );
  }
}

class DemoScreen extends StatelessWidget {
  const DemoScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final config = {
      "title": "Survey Items",
      "color": "#eb5234",
      "scrollable": "yes",
      "height": "300",
      "allowAdd": "true",
      "allowEdit": "true",
      "data": [
        {"id": 1, "key": "Clean Water", "value": "Available", "checked": true},
        {
          "id": 2,
          "key": "Electricity",
          "value": "Not Available",
          "checked": false,
        },
        {"id": 3, "key": "Internet", "value": "Available", "checked": false},
      ],
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dynamic Multi-Check Widget'),
        elevation: 2,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: DynamicMultiCheckWidget(
          config: config,
          onDataChanged: ({required allItems, required currentHeight}) {
            debugPrint("\n🔔 Full Data Changed:");
            debugPrint("Total Items: ${allItems.length}");
            debugPrint("Height: $currentHeight");
          },
          onCheckedItemsChanged:
              ({required checkedItems, required currentHeight}) {
                debugPrint("\n✅ Checked Items Changed:");
                debugPrint("Checked Count: ${checkedItems.length}");
                debugPrint("Data: $checkedItems");
              },
        ),
      ),
    );
  }
}
