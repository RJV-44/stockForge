import '../../domain/entities/supplier.dart';

class SupplierModel extends Supplier {
  const SupplierModel({
    required super.id,
    required super.name,
    required super.contactPerson,
    required super.phone,
    required super.email,
    super.website,
    super.gstNumber,
    super.panNumber,
    super.paymentTerms,
    super.deliveryTime,
    super.preferredPayment,
    required super.address,
    required super.city,
    required super.state,
    required super.pincode,
    super.isPreferred,
  });

  factory SupplierModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return SupplierModel(
      id: id ?? (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      contactPerson: (map['contactPerson'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      website: (map['website'] ?? '').toString(),
      gstNumber: (map['gstNumber'] ?? '').toString(),
      panNumber: (map['panNumber'] ?? '').toString(),
      paymentTerms: (map['paymentTerms'] ?? '').toString(),
      deliveryTime: (map['deliveryTime'] ?? '').toString(),
      preferredPayment: (map['preferredPayment'] ?? '').toString(),
      address: (map['address'] ?? '').toString(),
      city: (map['city'] ?? '').toString(),
      state: (map['state'] ?? '').toString(),
      pincode: (map['pincode'] ?? '').toString(),
      isPreferred: map['isPreferred'] as bool? ?? false,
    );
  }

  factory SupplierModel.fromEntity(Supplier supplier) {
    return SupplierModel(
      id: supplier.id,
      name: supplier.name,
      contactPerson: supplier.contactPerson,
      phone: supplier.phone,
      email: supplier.email,
      website: supplier.website,
      gstNumber: supplier.gstNumber,
      panNumber: supplier.panNumber,
      paymentTerms: supplier.paymentTerms,
      deliveryTime: supplier.deliveryTime,
      preferredPayment: supplier.preferredPayment,
      address: supplier.address,
      city: supplier.city,
      state: supplier.state,
      pincode: supplier.pincode,
      isPreferred: supplier.isPreferred,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id.isNotEmpty) 'id': id,
      'name': name,
      'nameLower': name.toLowerCase(),
      'contactPerson': contactPerson,
      'phone': phone,
      'email': email,
      'website': website,
      'gstNumber': gstNumber,
      'panNumber': panNumber,
      'paymentTerms': paymentTerms,
      'deliveryTime': deliveryTime,
      'preferredPayment': preferredPayment,
      'address': address,
      'city': city,
      'state': state,
      'pincode': pincode,
      'isPreferred': isPreferred,
    };
  }
}
