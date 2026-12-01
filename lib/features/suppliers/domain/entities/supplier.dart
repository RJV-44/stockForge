class Supplier {
  final String id;
  final String name;
  final String contactPerson;
  final String phone;
  final String email;
  final String website;
  final String gstNumber;
  final String panNumber;
  final String paymentTerms;
  final String deliveryTime;
  final String preferredPayment;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final bool isPreferred;

  const Supplier({
    required this.id,
    required this.name,
    required this.contactPerson,
    required this.phone,
    required this.email,
    this.website = '',
    this.gstNumber = '',
    this.panNumber = '',
    this.paymentTerms = '',
    this.deliveryTime = '',
    this.preferredPayment = '',
    required this.address,
    required this.city,
    required this.state,
    required this.pincode,
    this.isPreferred = false,
  });
}
