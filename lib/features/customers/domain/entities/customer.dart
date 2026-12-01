class Customer {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String gstNumber;
  final String address;
  final String city;
  final String state;
  final String pincode;

  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    this.gstNumber = '',
    required this.address,
    required this.city,
    required this.state,
    required this.pincode,
  });
}
