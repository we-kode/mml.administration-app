import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const animations = [
    'assets/animations/check.json',
    'assets/animations/error.json',
    'assets/animations/Loading.json',
  ];

  for (final asset in animations) {
    test('$asset names all shapes, so colors can be replaced', () async {
      final json = jsonDecode(await rootBundle.loadString(asset));
      final unnamed = <String>[];
      void walk(Object? node) {
        if (node is Map) {
          if (node['ty'] is String && node['nm'] == null) {
            unnamed.add(node['ty'] as String);
          }
          node.values.forEach(walk);
        } else if (node is List) {
          node.forEach(walk);
        }
      }

      walk(json);
      expect(unnamed, isEmpty);
    });
  }
}
