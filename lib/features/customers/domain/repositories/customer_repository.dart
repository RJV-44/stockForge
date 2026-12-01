import '../entities/customer.dart';

abstract class CustomerRepository {
  Stream<List<Customer>> watchCustomers();
  Future<List<Customer>> getCustomers();
  Future<Customer?> getCustomerById(String id);
  Future<String> createCustomer(Customer customer);
  Future<void> updateCustomer(Customer customer);
  Future<void> deleteCustomer(String id);
}
