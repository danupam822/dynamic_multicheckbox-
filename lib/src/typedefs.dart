/// Callback for receiving the full data with all items
typedef OnDataChanged =
    void Function({
      required List<Map<String, dynamic>> allItems,
      required double currentHeight,
    });

/// Callback for receiving only checked items
typedef OnCheckedItemsChanged =
    void Function({
      required List<Map<String, dynamic>> checkedItems,
      required double currentHeight,
    });
