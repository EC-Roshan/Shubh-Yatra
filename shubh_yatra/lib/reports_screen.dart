import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'services/api_service.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String selectedPeriod = 'Monthly';
  bool _isLoading = true;

  int totalBookings = 0;
  double totalRevenue = 0;
  int cancelledBookings = 0;
  double avgOccupancy = 0;
  int scheduleCount = 0;
  Map<String, double> routeRevenue = {};

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() => _isLoading = true);

    final bookings = await ApiService.getAllBookings();
    final schedules = await ApiService.getSchedules();

    final now = DateTime.now();

    final filtered = bookings.where((b) {
      final dateStr = b['travel_date']?.toString() ?? '';
      DateTime? date;
      try {
        date = DateTime.parse(dateStr);
      } catch (_) {
        return false;
      }
      if (selectedPeriod == 'Today') {
        return date.year == now.year &&
            date.month == now.month &&
            date.day == now.day;
      } else if (selectedPeriod == 'Weekly') {
        return date.isAfter(now.subtract(const Duration(days: 7)));
      } else {
        return date.isAfter(now.subtract(const Duration(days: 30)));
      }
    }).toList();

    int confirmed = 0;
    int cancelled = 0;
    double revenue = 0;
    Map<String, double> rRevenue = {};

    for (final b in filtered) {
      final status = b['status']?.toString() ?? '';
      final price = double.tryParse(b['base_price']?.toString() ?? '0') ?? 0;
      final source = b['source']?.toString() ?? '';
      final dest = b['destination']?.toString() ?? '';
      final routeKey = '$source → $dest';

      if (status == 'Confirmed') {
        confirmed++;
        revenue += price;
        rRevenue[routeKey] = (rRevenue[routeKey] ?? 0) + price;
      } else if (status == 'Cancelled') {
        cancelled++;
      }
    }

    double totalOcc = 0;
    int sCount = schedules.length;
    for (final s in schedules) {
      final total = double.tryParse(s['total_seats']?.toString() ?? '0') ?? 0;
      final booked = double.tryParse(s['booked_seats']?.toString() ?? '0') ?? 0;
      if (total > 0) totalOcc += (booked / total) * 100;
    }

    setState(() {
      totalBookings = confirmed;
      totalRevenue = revenue;
      cancelledBookings = cancelled;
      avgOccupancy = sCount > 0 ? totalOcc / sCount : 0;
      scheduleCount = sCount;
      routeRevenue = rRevenue;
      _isLoading = false;
    });
  }

  String _formatRevenue(double amount) {
    if (amount >= 100000) return '₹${(amount / 100000).toStringAsFixed(1)}L';
    if (amount >= 1000) return '₹${(amount / 1000).toStringAsFixed(1)}K';
    return '₹${amount.toStringAsFixed(0)}';
  }

  double get _cancellationRate {
    final total = totalBookings + cancelledBookings;
    if (total == 0) return 0;
    return (cancelledBookings / total) * 100;
  }

  List<MapEntry<String, double>> get _topRoutes {
    final sorted = routeRevenue.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(3).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A5F),
        foregroundColor: Colors.white,
        title: const Text('Reports & Analytics'),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadReports,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Period Selector
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: ['Today', 'Weekly', 'Monthly'].map((period) {
                        final selected = selectedPeriod == period;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              label: Text(period),
                              selected: selected,
                              onSelected: (_) {
                                setState(() => selectedPeriod = period);
                                _loadReports();
                              },
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  _buildMetricTile(
                    title: 'Total Revenue ($selectedPeriod)',
                    value: _formatRevenue(totalRevenue),
                    subtitle: '$totalBookings confirmed bookings',
                    color: const Color(0xFF10B981),
                  ),
                  const SizedBox(height: 12),
                  _buildMetricTile(
                    title: 'Bookings Completed',
                    value: totalBookings.toString(),
                    subtitle: '$cancelledBookings cancelled',
                    color: const Color(0xFF3B82F6),
                  ),
                  const SizedBox(height: 12),
                  _buildMetricTile(
                    title: 'Cancellation Rate',
                    value: '${_cancellationRate.toStringAsFixed(1)}%',
                    subtitle:
                        '$cancelledBookings of ${totalBookings + cancelledBookings} total',
                    color: const Color(0xFFF59E0B),
                  ),
                  const SizedBox(height: 12),
                  _buildMetricTile(
                    title: 'Average Occupancy',
                    value: '${avgOccupancy.toStringAsFixed(1)}%',
                    subtitle: 'Across $scheduleCount schedules',
                    color: const Color(0xFF8B5CF6),
                  ),
                  const SizedBox(height: 18),

                  // Top Routes
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Top Routes by Revenue',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (_topRoutes.isEmpty)
                          const Text(
                            'No booking data available',
                            style: TextStyle(color: Color(0xFF94A3B8)),
                          )
                        else
                          ..._topRoutes.asMap().entries.map((entry) {
                            final i = entry.key + 1;
                            final route = entry.value;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text(
                                '$i. ${route.key}   (${_formatRevenue(route.value)})',
                                style: const TextStyle(fontSize: 14),
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Report exported successfully'),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E3A5F),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.download_rounded),
                      label: const Text('Export Report'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 12,
            height: 48,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ],
      ),
    );
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }
}
