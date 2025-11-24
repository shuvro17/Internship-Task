class Customer {
  final int id;
  final String name;
  final String address;
  final String contact;
  final double balance;
  final String? imagePath;

  Customer({
    required this.id,
    required this.name,
    required this.address,
    required this.contact,
    required this.balance,
    this.imagePath,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['Id'] ?? 0,
      name: json['Name'] ?? 'Unknown',
      address: json['Address'] ?? 'No Address',
      contact: json['Mobile'] ?? 'No Contact',
      balance: double.tryParse(json['Balance'].toString()) ?? 0.0,
      imagePath: json['ImageName'], 
    );
  }
}