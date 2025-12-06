import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/dashboard_data.dart';
import '../services/dashboard_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DashboardService _service = DashboardService();
  DashboardData? _data;
  bool _isLoading = true;
  String? _errorMessage;
  bool _isAiLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final data = await _service.getDashboardSummary();
    setState(() {
      _data = data;
      _isLoading = false;
      if (data == null) _errorMessage = "Failed to load dashboard data.";
    });
  }

  void _showAiDialog() async {
    setState(() => _isAiLoading = true);
    
    // Initial loading snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Asking AI for advice... (This may take a moment)")),
    );

    final advice = await _service.askAi();
    
    setState(() => _isAiLoading = false);

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: Colors.amber),
            SizedBox(width: 10),
            Text("AI Consultant"),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(advice ?? "No response from AI."),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_data == null) {
      return Scaffold(
        body: Center(child: Text(_errorMessage ?? "Error loading data")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isAiLoading ? null : _showAiDialog,
        icon: _isAiLoading 
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
            : const Icon(Icons.auto_awesome),
        label: const Text("Ask AI"),
        backgroundColor: Colors.deepPurple,
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. SUMMARY CARDS
              Row(
                children: [
                  _buildSummaryCard("Revenue", "₱${_data!.totalRevenue.toStringAsFixed(2)}", Colors.green),
                  const SizedBox(width: 10),
                  _buildSummaryCard("Sales", "${_data!.totalSales}", Colors.blue),
                  const SizedBox(width: 10),
                  _buildSummaryCard("Products", "${_data!.totalQuantity}", Colors.orange),
                ],
              ),
              const SizedBox(height: 24),

              // 2. CHART TITLE
              const Text(
                "Daily Sales (This Month vs Last)",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // 3. CHART
              SizedBox(
                height: 250,
                child: LineChart(
                  LineChartData(
                    gridData: const FlGridData(show: false),
                    titlesData: const FlTitlesData(show: false),
                    borderData: FlBorderData(show: true, border: Border.all(color: Colors.grey.shade300)),
                    lineBarsData: [
                      // Current Month (Blue)
                      LineChartBarData(
                        spots: _generateSpots(_data!.currentMonthDailySales),
                        isCurved: true,
                        color: Colors.blue,
                        barWidth: 3,
                        dotData: const FlDotData(show: false),
                      ),
                      // Previous Month (Red/Dashed look)
                      LineChartBarData(
                        spots: _generateSpots(_data!.prevMonthDailySales),
                        isCurved: true,
                        color: Colors.red.withOpacity(0.5),
                        barWidth: 2,
                        dashArray: [5, 5],
                        dotData: const FlDotData(show: false),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // 4. RECOMMENDATIONS
              Text(
                "AI Prediction: ${_data!.nextMonthName}",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurple.shade700),
              ),
              const Text("Stock up on these items for next month:"),
              const SizedBox(height: 10),
              
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _data!.nextRecs.length,
                itemBuilder: (context, index) {
                  final rec = _data!.nextRecs[index];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.deepPurple.shade100,
                        child: Text("${index + 1}"),
                      ),
                      title: Text(rec.productName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("Target: ${rec.targetSales} units (Avg: ${rec.avgSales})"),
                      trailing: const Icon(Icons.trending_up, color: Colors.green),
                    ),
                  );
                },
              ),
              const SizedBox(height: 80), // Space for FAB
            ],
          ),
        ),
      ),
    );
  }

  // Helper to build cards
  Widget _buildSummaryCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
          ],
        ),
      ),
    );
  }

  // Helper to convert List<double> to List<FlSpot>
  List<FlSpot> _generateSpots(List<double> data) {
    List<FlSpot> spots = [];
    for (int i = 0; i < data.length; i++) {
      spots.add(FlSpot(i.toDouble(), data[i]));
    }
    return spots;
  }
}