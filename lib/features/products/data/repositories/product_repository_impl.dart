import '../../../../core/services/firestore_service.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../models/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl({required FirestoreService firestoreService})
    : this._(firestoreService);

  ProductRepositoryImpl._(this._firestoreService);

  final FirestoreService _firestoreService;

  @override
  Stream<List<Product>> watchProducts() {
    return _firestoreService
        .watch('products', orderBy: 'createdAt')
        .map((docs) => docs.map((d) => ProductModel.fromMap(d)).toList());
  }

  @override
  Future<List<Product>> getProducts() async {
    final docs = await _firestoreService.list('products');
    return docs.map((d) => ProductModel.fromMap(d)).toList();
  }

  @override
  Future<Product?> getProductById(String id) async {
    final doc = await _firestoreService.collection('products').doc(id).get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return ProductModel.fromMap(data, id: doc.id);
  }

  @override
  Future<String> createProduct(Product product) {
    return _firestoreService.create(
      'products',
      ProductModel.fromEntity(product).toMap(),
      id: product.id.isEmpty ? null : product.id,
    );
  }

  @override
  Future<void> updateProduct(Product product) {
    return _firestoreService.update(
      'products',
      product.id,
      ProductModel.fromEntity(product).toMap(),
    );
  }

  @override
  Future<void> deleteProduct(String id) {
    return _firestoreService.delete('products', id);
  }
}
