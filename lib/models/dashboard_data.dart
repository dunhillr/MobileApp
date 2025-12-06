class DashboardData {
  final double totalRevenue;
  final int totalSales;
  final int totalQuantity;
  
  // Charts
  final List<double> currentMonthDailySales; // Matches 'currentMonthRevenue'
  final List<double> prevMonthDailySales;    // Matches 'prevMonthRevenue'
  
  // Recommendations (Nested Objects)
  final String currentMonthName;
  final String nextMonthName;
  final List<ProductRecommendation> currentRecs;
  final List<ProductRecommendation> nextRecs;

  DashboardData({
    required this.totalRevenue,
    required this.totalSales,
    required this.totalQuantity,
    required this.currentMonthDailySales,
    required this.prevMonthDailySales,
    required this.currentMonthName,
    required this.nextMonthName,
    required this.currentRecs,
    required this.nextRecs,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    // Helper for converting dynamic lists to double
    List<double> toDoubleList(dynamic list) {
      if (list == null) return [];
      return (list as List).map((e) => double.tryParse(e.toString()) ?? 0.0).toList();
    }

    // Helper for Recs
    List<ProductRecommendation> toRecList(dynamic list) {
      if (list == null) return [];
      return (list as List).map((e) => ProductRecommendation.fromJson(e)).toList();
    }

    // Safely accessing 'recs' object
    final recs = json['recs'] ?? {};

    return DashboardData(
      totalRevenue: double.tryParse(json['totalRevenue'].toString()) ?? 0.0,
      totalSales: int.tryParse(json['totalSales'].toString()) ?? 0,
      totalQuantity: int.tryParse(json['totalQuantity'].toString()) ?? 0,
      
      // JSON keys from DashboardController::summary()
      currentMonthDailySales: toDoubleList(json['currentMonthRevenue']),
      prevMonthDailySales: toDoubleList(json['prevMonthRevenue']),
      
      currentMonthName: recs['currentMonthName'] ?? '',
      nextMonthName: recs['nextMonthName'] ?? '',
      currentRecs: toRecList(recs['current']),
      nextRecs: toRecList(recs['next']),
    );
  }
}

class ProductRecommendation {
  final String productName;
  final double avgSales;
  final double targetSales;

  ProductRecommendation({
    required this.productName,
    required this.avgSales,
    required this.targetSales,
  });

  factory ProductRecommendation.fromJson(Map<String, dynamic> json) {
    return ProductRecommendation(
      productName: json['product_name'] ?? 'Unknown',
      avgSales: double.tryParse(json['avg_sales'].toString()) ?? 0.0,
      targetSales: double.tryParse(json['target_sales'].toString()) ?? 0.0,
    );
  }
}