import '../../domain/entities/customer.dart';

class CustomerModel extends Customer {
  const CustomerModel({
    required super.id,
    required super.name,
    required super.phone,
    required super.email,
    super.gstNumber,
    required super.address,
    required super.city,
    required super.state,
    required super.pincode,
  });

  factory CustomerModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return CustomerModel(
      id: id ?? (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      gstNumber: (map['gstNumber'] ?? '').toString(),
      address: (map['address'] ?? '').toString(),
      city: (map['city'] ?? '').toString(),
      state: (map['state'] ?? '').toString(),
      pincode: (map['pincode'] ?? '').toString(),
    );
  }

  factory CustomerModel.fromEntity(Customer customer) {
    return CustomerModel(
      id: customer.id,
      name: customer.name,
      phone: customer.phone,
      email: customer.email,
      gstNumber: customer.gstNumber,
      address: customer.address,
      city: customer.city,
      state: customer.state,
      pincode: customer.pincode,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id.isNotEmpty) 'id': id,
      'name': name,
      'nameLower': name.toLowerCase(),
      'phone': phone,
      'email': email,
      'gstNumber': gstNumber,
      'address': address,
      'city': city,
      'state': state,
      'pincode': pincode,
    };
  }
}
