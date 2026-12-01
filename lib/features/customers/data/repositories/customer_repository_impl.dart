import '../../../../core/services/firestore_service.dart';
import '../../domain/entities/customer.dart';
import '../../domain/repositories/customer_repository.dart';
import '../models/customer_model.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  CustomerRepositoryImpl({required FirestoreService firestoreService})
    : this._(firestoreService);

  CustomerRepositoryImpl._(this._firestoreService);

  final FirestoreService _firestoreService;

  @override
  Stream<List<Customer>> watchCustomers() {
    return _firestoreService
        .watch('customers', orderBy: 'createdAt')
        .map((docs) => docs.map((d) => CustomerModel.fromMap(d)).toList());
  }

  @override
  Future<List<Customer>> getCustomers() async {
    final docs = await _firestoreService.list('customers');
    return docs.map((d) => CustomerModel.fromMap(d)).toList();
  }

  @override
  Future<Customer?> getCustomerById(String id) async {
    final doc = await _firestoreService.collection('customers').doc(id).get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return CustomerModel.fromMap(data, id: doc.id);
  }

  @override
  Future<String> createCustomer(Customer customer) {
    return _firestoreService.create(
      'customers',
      CustomerModel.fromEntity(customer).toMap(),
      id: customer.id.isEmpty ? null : customer.id,
    );
  }

  @override
  Future<void> updateCustomer(Customer customer) {
    return _firestoreService.update(
      'customers',
      customer.id,
      CustomerModel.fromEntity(customer).toMap(),
    );
  }

  @override
  Future<void> deleteCustomer(String id) {
    return _firestoreService.delete('customers', id);
  }
}
