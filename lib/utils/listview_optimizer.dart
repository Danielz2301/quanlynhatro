import 'package:flutter/material.dart';

/// Helper class để tính toán kích thước phù hợp cho ListView
class ListViewOptimizer {
  static const double _defaultExtent = 120.0;
  static const double _defaultWidth = 150.0;

  static const Map<String, double> _itemExtents = {
    'apartment_building': 160.0, // Apartment building cards
    'apartment': 150.0, // Horizontal scrolling items
    'floor': 150.0,
    'service': 150.0,
    'tenant': 140.0, // Tenant info cards
    'notification': 140.0, // Notification items
    'room': 160.0, // Room cards
    'message': 120.0, // Chat messages
    'debug_log': 60.0, // Debug log items
  };

  static const Map<String, double> _itemWidths = {
    'apartment': 150.0, // Horizontal items
    'floor': 150.0,
    'service': 150.0,
    'room': 180.0, // Room items
    'message_room': 200.0, // Message room items
  };

  /// Tính itemExtent phù hợp dựa trên loại nội dung
  static double calculateItemExtent(String itemType) {
    return _itemExtents[itemType.toLowerCase()] ?? _defaultExtent;
  }

  /// Tính width cho horizontal ListView
  static double calculateItemWidth(String itemType) {
    return _itemWidths[itemType.toLowerCase()] ?? _defaultWidth;
  }

  /// Physics tối ưu cho từng loại ListView
  static const ScrollPhysics optimizedPhysics = BouncingScrollPhysics();

  /// Tạo ListView tối ưu với các tham số đã được điều chỉnh
  static Widget buildOptimizedListView({
    required String itemType,
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
    Axis scrollDirection = Axis.vertical,
  }) {
    if (scrollDirection == Axis.horizontal) {
      // For horizontal ListView, do not use itemExtent. Instead, the itemBuilder
      // should return a widget with a constrained width (e.g., using calculateItemWidth).
      return ListView.builder(
        scrollDirection: scrollDirection,
        itemCount: itemCount,
        physics: optimizedPhysics,
        itemBuilder: itemBuilder,
      );
    } else {
      // For vertical ListView, use itemExtent for performance.
      return ListView.builder(
        scrollDirection: scrollDirection,
        itemCount: itemCount,
        itemExtent: calculateItemExtent(itemType),
        physics: optimizedPhysics,
        itemBuilder: itemBuilder,
      );
    }
  }
}
