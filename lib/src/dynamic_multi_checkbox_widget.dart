import 'package:flutter/material.dart';
import 'typedefs.dart';

/// A highly customizable widget for creating dynamic multi-select checklists.
///
/// Features:
/// - Drag-to-resize container height
/// - Add, edit, and delete items dynamically
/// - Checkbox selection with real-time callbacks
/// - Scrollable or fixed content layout
/// - Customizable colors and styling
/// - Auto-generated or custom item IDs
///
/// Example:
/// ```dart
/// DynamicMultiCheckWidget(
///   config: {
///     "title": "Survey Items",
///     "color": "#eb5234",
///     "scrollable": "yes",
///     "height": "300",
///     "allowAdd": "true",
///     "allowEdit": "true",
///     "data": [
///       {"id": 1, "key": "Item 1", "value": "Description", "checked": false}
///     ]
///   },
///   onDataChanged: ({required allItems, required currentHeight}) {
///     print('All items: $allItems');
///   },
///   onCheckedItemsChanged: ({required checkedItems, required currentHeight}) {
///     print('Checked: $checkedItems');
///   },
/// )
/// ```
class DynamicMultiCheckWidget extends StatefulWidget {
  /// Configuration map containing widget settings
  ///
  /// Required keys:
  /// - `title` (String): Widget title displayed in header
  /// - `color` (String): Hex color code (e.g., "#2196F3")
  /// - `scrollable` (String): "yes" or "no" for content scrolling
  /// - `height` (String): Initial height in pixels (e.g., "300")
  /// - `allowAdd` (String): "true" or "false" to enable/disable adding items
  /// - `allowEdit` (String): "true" or "false" to enable/disable editing items
  /// - `data` (List): Array of items with structure:
  ///   - `id` (int, optional): Unique identifier (auto-generated if not provided)
  ///   - `key` (String): Item title
  ///   - `value` (String): Item description
  ///   - `checked` (bool): Selection state
  final Map<String, dynamic> config;

  /// Callback triggered when any data changes (check/uncheck, add, edit, delete, height change)
  ///
  /// Returns:
  /// - `allItems`: Complete list of all items
  /// - `currentHeight`: Current widget height
  final OnDataChanged? onDataChanged;

  /// Callback triggered when checked items change
  ///
  /// Returns:
  /// - `checkedItems`: Filtered list of only checked items
  /// - `currentHeight`: Current widget height
  final OnCheckedItemsChanged? onCheckedItemsChanged;

  const DynamicMultiCheckWidget({
    Key? key,
    required this.config,
    this.onDataChanged,
    this.onCheckedItemsChanged,
  }) : super(key: key);

  @override
  State<DynamicMultiCheckWidget> createState() =>
      _DynamicMultiCheckWidgetState();
}

class _DynamicMultiCheckWidgetState extends State<DynamicMultiCheckWidget> {
  late List<Map<String, dynamic>> items;
  late Color containerColor;
  late bool isScrollable;
  late double containerHeight;
  late String title;
  late bool allowAdd;
  late bool allowEdit;
  double minHeight = 150;
  double maxHeight = 600;
  int _nextId = 1;

  @override
  void initState() {
    super.initState();
    _initializeConfig();
  }

  void _initializeConfig() {
    final c = widget.config;

    title = c['title'] ?? 'Items';
    containerColor = Color(
      int.parse((c['color'] ?? '#2196F3').replaceFirst('#', '0xFF')),
    );
    isScrollable = c['scrollable']?.toString().toLowerCase() == 'yes';
    containerHeight = double.tryParse(c['height']?.toString() ?? '400') ?? 400;
    allowAdd = c['allowAdd']?.toString().toLowerCase() == 'true';
    allowEdit = c['allowEdit']?.toString().toLowerCase() != 'false';

    if (c['data'] is List) {
      items = List<Map<String, dynamic>>.from(
        (c['data'] as List).map((item) {
          final newItem = Map<String, dynamic>.from(item);
          if (!newItem.containsKey('id')) {
            newItem['id'] = _nextId++;
          } else {
            if (newItem['id'] >= _nextId) {
              _nextId = newItem['id'] + 1;
            }
          }
          return newItem;
        }),
      );
    } else {
      items = [];
    }
  }

  void _notifyCallbacks() {
    if (widget.onDataChanged != null) {
      widget.onDataChanged!(
        allItems: List<Map<String, dynamic>>.from(items),
        currentHeight: containerHeight,
      );
    }

    if (widget.onCheckedItemsChanged != null) {
      final checkedItems = items
          .where((item) => item['checked'] == true)
          .toList();
      widget.onCheckedItemsChanged!(
        checkedItems: List<Map<String, dynamic>>.from(checkedItems),
        currentHeight: containerHeight,
      );
    }
  }

  void _showAddDialog() {
    final keyController = TextEditingController();
    final valueController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: keyController,
              decoration: const InputDecoration(
                labelText: 'Key',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: valueController,
              decoration: const InputDecoration(
                labelText: 'Value',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (keyController.text.isNotEmpty &&
                  valueController.text.isNotEmpty) {
                setState(() {
                  items.add({
                    'id': _nextId++,
                    'key': keyController.text,
                    'value': valueController.text,
                    'checked': false,
                  });
                });
                _notifyCallbacks();
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(int index) {
    final keyController = TextEditingController(text: items[index]['key']);
    final valueController = TextEditingController(text: items[index]['value']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: keyController,
              decoration: const InputDecoration(
                labelText: 'Key',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: valueController,
              decoration: const InputDecoration(
                labelText: 'Value',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                items.removeAt(index);
              });
              _notifyCallbacks();
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
          ElevatedButton(
            onPressed: () {
              if (keyController.text.isNotEmpty &&
                  valueController.text.isNotEmpty) {
                setState(() {
                  items[index]['key'] = keyController.text;
                  items[index]['value'] = valueController.text;
                });
                _notifyCallbacks();
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.centerRight,
      children: [
        Container(
          height: containerHeight,
          decoration: BoxDecoration(
            color: containerColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: containerColor, width: 2),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: containerColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(10),
                    topRight: Radius.circular(10),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (allowAdd)
                      IconButton(
                        onPressed: _showAddDialog,
                        icon: const Icon(Icons.add_circle, color: Colors.white),
                        tooltip: 'Add Item',
                      ),
                  ],
                ),
              ),
              Expanded(
                child: isScrollable
                    ? ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: items.length,
                        itemBuilder: (context, index) => _buildListItem(index),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: List.generate(
                            items.length,
                            (index) => _buildListItem(index),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
        Positioned(
          right: -2,
          top: 0,
          bottom: 0,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onVerticalDragUpdate: (details) {
              setState(() {
                containerHeight += details.delta.dy;
                if (containerHeight < minHeight) containerHeight = minHeight;
                if (containerHeight > maxHeight) containerHeight = maxHeight;
              });
            },
            onVerticalDragEnd: (details) {
              _notifyCallbacks();
            },
            child: Container(
              width: 24,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    containerColor.withOpacity(0.1),
                    containerColor.withOpacity(0.3),
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (index) => Container(
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    height: 2,
                    width: 12,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildListItem(int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8, right: 24),
      child: ListTile(
        leading: Checkbox(
          value: items[index]['checked'] ?? false,
          onChanged: (value) {
            setState(() {
              items[index]['checked'] = value ?? false;
            });
            _notifyCallbacks();
          },
          activeColor: containerColor,
        ),
        title: Text(
          items[index]['key'] ?? '',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(items[index]['value'] ?? ''),
        trailing: allowEdit
            ? IconButton(
                icon: const Icon(Icons.edit, size: 20),
                onPressed: () => _showEditDialog(index),
              )
            : null,
      ),
    );
  }
}
