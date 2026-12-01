import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hardware_management_system/core/services/firestore_service.dart';

/// In-memory fake of [FirestoreService] for offline unit and widget tests.
class FakeFirestoreService implements FirestoreService {
  final Map<String, Map<String, Map<String, dynamic>>> _db = {};
  final Map<String, StreamController<List<Map<String, dynamic>>>> _controllers =
      {};
  int _autoId = 1;

  void seed(String collectionName, String id, Map<String, dynamic> data) {
    _db.putIfAbsent(collectionName, () => {})[id] = {
      'id': id,
      ...Map<String, dynamic>.from(data),
    };
    _emit(collectionName);
  }

  StreamController<List<Map<String, dynamic>>> _controllerFor(
    String collectionName,
  ) {
    return _controllers.putIfAbsent(
      collectionName,
      () => StreamController<List<Map<String, dynamic>>>.broadcast(),
    );
  }

  List<Map<String, dynamic>> _snapshot(String collectionName) {
    final map = _db[collectionName] ?? const {};
    return map.values.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  void _emit(String collectionName) {
    final ctrl = _controllers[collectionName];
    if (ctrl != null && !ctrl.isClosed) {
      ctrl.add(_snapshot(collectionName));
    }
  }

  @override
  CollectionReference<Map<String, dynamic>> collection(String name) {
    throw UnimplementedError(
      'Direct CollectionReference access is not mocked in FakeFirestoreService.',
    );
  }

  @override
  Stream<List<Map<String, dynamic>>> watch(
    String collectionName, {
    String? orderBy,
  }) async* {
    yield _snapshot(collectionName);
    yield* _controllerFor(collectionName).stream;
  }

  @override
  Future<List<Map<String, dynamic>>> list(
    String collectionName, {
    int limit = 100,
  }) async {
    return _snapshot(collectionName).take(limit).toList();
  }

  @override
  Future<Map<String, dynamic>?> getById(String collectionName, String id) async {
    final doc = _db[collectionName]?[id];
    return doc == null ? null : Map<String, dynamic>.from(doc);
  }

  @override
  Stream<Map<String, dynamic>?> watchDoc(
    String collectionName,
    String id,
  ) async* {
    yield await getById(collectionName, id);
    await for (final list in _controllerFor(collectionName).stream) {
      final match = list.cast<Map<String, dynamic>?>().firstWhere(
        (d) => d?['id'] == id,
        orElse: () => null,
      );
      yield match;
    }
  }

  @override
  Future<String> create(
    String collectionName,
    Map<String, dynamic> data, {
    String? id,
  }) async {
    final docId = id ?? 'doc_${_autoId++}';
    _db.putIfAbsent(collectionName, () => {})[docId] = {
      ...Map<String, dynamic>.from(data),
      'id': docId,
    };
    _emit(collectionName);
    return docId;
  }

  @override
  Future<void> update(
    String collectionName,
    String id,
    Map<String, dynamic> data,
  ) async {
    final col = _db[collectionName];
    if (col == null || !col.containsKey(id)) {
      throw StateError('Document $collectionName/$id not found');
    }
    col[id] = {...col[id]!, ...data};
    _emit(collectionName);
  }

  @override
  Future<void> delete(String collectionName, String id) async {
    _db[collectionName]?.remove(id);
    _emit(collectionName);
  }

  @override
  Future<void> adjustStock({
    required String productId,
    required String warehouseId,
    required int quantity,
    required String adjustmentType,
    required String reason,
  }) async {
    final product = _db['products']?[productId];
    final invId = '${productId}_$warehouseId';
    final inv = _db['inventory']?[invId];
    if (product == null || inv == null) {
      throw StateError('Product or inventory record was not found.');
    }

    final currentProductStock =
        (product['stockQuantity'] as num?)?.toInt() ?? 0;
    final currentInventory = (inv['availableQty'] as num?)?.toInt() ?? 0;

    final int productDelta;
    final int inventoryDelta;
    if (adjustmentType == 'add') {
      productDelta = quantity;
      inventoryDelta = quantity;
    } else if (adjustmentType == 'audit') {
      productDelta = quantity - currentProductStock;
      inventoryDelta = quantity - currentInventory;
    } else {
      productDelta = -quantity;
      inventoryDelta = -quantity;
    }

    final newProductStock = currentProductStock + productDelta;
    final newInventory = currentInventory + inventoryDelta;
    if (newProductStock < 0 || newInventory < 0) {
      throw StateError('Adjustment would make stock quantity negative.');
    }

    await update('products', productId, {'stockQuantity': newProductStock});
    await update('inventory', invId, {'availableQty': newInventory});
    await create('stock_adjustments', {
      'productId': productId,
      'warehouseId': warehouseId,
      'adjustmentType': adjustmentType,
      'quantity': quantity,
      'reason': reason,
      'previousQty': currentInventory,
      'newQty': newInventory,
    });
  }
}
