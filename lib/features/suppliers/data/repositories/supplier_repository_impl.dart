import '../../../../core/services/firestore_service.dart';
import '../../domain/entities/supplier.dart';
import '../../domain/repositories/supplier_repository.dart';
import '../models/supplier_model.dart';

class SupplierRepositoryImpl implements SupplierRepository {
  SupplierRepositoryImpl({required FirestoreService firestoreService})
    : this._(firestoreService);

  SupplierRepositoryImpl._(this._firestoreService);

  final FirestoreService _firestoreService;

  @override
  Stream<List<Supplier>> watchSuppliers() {
    return _firestoreService
        .watch('suppliers', orderBy: 'createdAt')
        .map((docs) => docs.map((d) => SupplierModel.fromMap(d)).toList());
  }

  @override
  Future<List<Supplier>> getSuppliers() async {
    final docs = await _firestoreService.list('suppliers');
    return docs.map((d) => SupplierModel.fromMap(d)).toList();
  }

  @override
  Future<Supplier?> getSupplierById(String id) async {
    final doc = await _firestoreService.collection('suppliers').doc(id).get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return SupplierModel.fromMap(data, id: doc.id);
  }

  @override
  Future<String> createSupplier(Supplier supplier) {
    return _firestoreService.create(
      'suppliers',
      SupplierModel.fromEntity(supplier).toMap(),
      id: supplier.id.isEmpty ? null : supplier.id,
    );
  }

  @override
  Future<void> updateSupplier(Supplier supplier) {
    return _firestoreService.update(
      'suppliers',
      supplier.id,
      SupplierModel.fromEntity(supplier).toMap(),
    );
  }

  @override
  Future<void> deleteSupplier(String id) {
    return _firestoreService.delete('suppliers', id);
  }
}
