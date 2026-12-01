import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> collection(String name) =>
      _firestore.collection(name);

  Stream<List<Map<String, dynamic>>> watch(
    String collectionName, {
    String? orderBy,
  }) {
    Query<Map<String, dynamic>> query = _firestore.collection(collectionName);
    if (orderBy != null) {
      query = query.orderBy(orderBy, descending: true);
    }
    return query.snapshots().map(
      (snapshot) =>
          snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList(),
    );
  }

  Future<List<Map<String, dynamic>>> list(
    String collectionName, {
    int limit = 100,
  }) async {
    final snapshot = await _firestore
        .collection(collectionName)
        .limit(limit)
        .get();
    return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
  }

  Future<Map<String, dynamic>?> getById(String collectionName, String id) async {
    final doc = await _firestore.collection(collectionName).doc(id).get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return {'id': doc.id, ...data};
  }

  Stream<Map<String, dynamic>?> watchDoc(String collectionName, String id) {
    return _firestore.collection(collectionName).doc(id).snapshots().map((doc) {
      final data = doc.data();
      if (!doc.exists || data == null) return null;
      return {'id': doc.id, ...data};
    });
  }

  Future<String> create(
    String collectionName,
    Map<String, dynamic> data, {
    String? id,
  }) async {
    final collection = _firestore.collection(collectionName);
    final document = id == null ? collection.doc() : collection.doc(id);
    await document.set({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return document.id;
  }

  Future<void> update(
    String collectionName,
    String id,
    Map<String, dynamic> data,
  ) {
    return _firestore.collection(collectionName).doc(id).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> delete(String collectionName, String id) {
    return _firestore.collection(collectionName).doc(id).delete();
  }

  Future<void> adjustStock({
    required String productId,
    required String warehouseId,
    required int quantity,
    required String adjustmentType,
    required String reason,
  }) {
    final productRef = _firestore.collection('products').doc(productId);
    final inventoryId = '${productId}_$warehouseId';
    final inventoryRef = _firestore.collection('inventory').doc(inventoryId);
    final adjustmentRef = _firestore.collection('stock_adjustments').doc();

    return _firestore.runTransaction((transaction) async {
      final productSnapshot = await transaction.get(productRef);
      final inventorySnapshot = await transaction.get(inventoryRef);
      if (!productSnapshot.exists || !inventorySnapshot.exists) {
        throw StateError('Product or inventory record was not found.');
      }

      final productData = productSnapshot.data()!;
      final inventoryData = inventorySnapshot.data()!;
      final currentProductStock =
          (productData['stockQuantity'] as num?)?.toInt() ?? 0;
      final currentInventory =
          (inventoryData['availableQty'] as num?)?.toInt() ?? 0;

      int productDelta;
      int inventoryDelta;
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

      transaction.update(productRef, {
        'stockQuantity': newProductStock,
        'status': newProductStock == 0
            ? 'Out of Stock'
            : newProductStock <=
                  ((productData['minStockLevel'] as num?)?.toInt() ?? 0)
            ? 'Low Stock'
            : 'In Stock',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.update(inventoryRef, {
        'availableQty': newInventory,
        'status': newInventory == 0
            ? 'OUT OF STOCK'
            : newInventory <=
                  ((inventoryData['minimumQty'] as num?)?.toInt() ?? 0)
            ? 'LOW STOCK'
            : 'IN STOCK',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.set(adjustmentRef, {
        'id': adjustmentRef.id,
        'productId': productId,
        'warehouseId': warehouseId,
        'adjustmentType': adjustmentType,
        'quantity': quantity,
        'reason': reason,
        'previousProductStock': currentProductStock,
        'newProductStock': newProductStock,
        'previousInventoryQty': currentInventory,
        'newInventoryQty': newInventory,
        'performedBy': FirebaseAuth.instance.currentUser?.uid ?? '',
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
