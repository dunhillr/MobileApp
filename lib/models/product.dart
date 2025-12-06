class Product {
  final int id;
  final String name;
  final double price;
  final double netWeight;
  final String? unitName;    // From 'net_weight_unit' in your Controller
  final String? categoryName;// From 'category_name' in your Controller
  final bool isActive;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.netWeight,
    this.unitName,
    this.categoryName,
    required this.isActive,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      // Handle potential string/number mismatch from API
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      netWeight: double.tryParse(json['net_weight'].toString()) ?? 0.0,
      unitName: json['unit']?['name'] ?? json['net_weight_unit'] ?? '', 
      categoryName: json['category']?['name'] ?? json['category_name'] ?? 'N/A',
      isActive: json['is_active'] == 1 || json['is_active'] == true,
    );
  }
}