import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'services/api_service.dart';
import 'add_edit_bus_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// BUS DETAIL SCREEN (Unchanged - UI remains exactly same)
// ─────────────────────────────────────────────────────────────────────────────

class BusDetailScreen extends StatelessWidget {
  final Map<String, dynamic> bus;

  const BusDetailScreen({super.key, required this.bus});

  @override
  Widget build(BuildContext context) {
    final status = bus['status'] as String? ?? 'Active';
    final statusColor = _statusColor(status);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F9),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 210,
            pinned: true,
            backgroundColor: const Color(0xFF1E3A5F),
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1E3A5F), Color(0xFF2A5298)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.directions_bus_filled_rounded,
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    bus['name'] as String,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${bus['id']} • ${bus['vehicleNumber']}',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.75),
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusColor.withOpacity(0.25),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: statusColor.withOpacity(0.6),
                                      ),
                                    ),
                                    child: Text(
                                      status,
                                      style: TextStyle(
                                        color: status == 'Active'
                                            ? const Color(0xFFD1FAE5)
                                            : status == 'Maintenance'
                                            ? const Color(0xFFFEF3C7)
                                            : const Color(0xFFFEE2E2),
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _statTile(
                        icon: Icons.event_seat_outlined,
                        label: 'Seats',
                        value: '${bus['seats']}',
                      ),
                      const SizedBox(width: 10),
                      _statTile(
                        icon: Icons.category_outlined,
                        label: 'Type',
                        value: (bus['type'] as String).replaceAll('AC ', ''),
                      ),
                      const SizedBox(width: 10),
                      _statTile(
                        icon: Icons.circle,
                        label: 'Status',
                        value: status,
                        valueColor: statusColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _sectionLabel('BUS INFORMATION'),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFD8DEE8)),
                    ),
                    child: Column(
                      children: [
                        _infoRow(
                          icon: Icons.badge_outlined,
                          label: 'Bus ID',
                          value: bus['id'].toString(),
                        ),
                        _divider(),
                        _infoRow(
                          icon: Icons.pin_outlined,
                          label: 'Vehicle Number',
                          value: bus['vehicleNumber'] as String,
                        ),
                        _divider(),
                        _infoRow(
                          icon: Icons.airline_seat_recline_extra_rounded,
                          label: 'Bus Type',
                          value: bus['type'] as String,
                        ),
                        _divider(),
                        _infoRow(
                          icon: Icons.event_seat_outlined,
                          label: 'Total Seats',
                          value: '${bus['seats']}',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _sectionLabel('ASSIGNED ROUTE'),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFD8DEE8)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E3A5F).withOpacity(0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.route_rounded,
                            color: Color(0xFF1E3A5F),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Route',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                bus['route'] as String,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _sectionLabel('OPERATIONAL STATUS'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFD8DEE8)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            status == 'Active'
                                ? Icons.check_circle_outline_rounded
                                : Icons.build_circle_outlined,
                            color: statusColor,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                status,
                                style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                status == 'Active'
                                    ? 'This bus is operational and ready for trips.'
                                    : 'Bus is under maintenance, not available for trips.',
                                style: const TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods for BusDetailScreen
  Widget _statTile({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFD8DEE8)),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF1E3A5F), size: 20),
            const SizedBox(height: 6),
            Text(
              value,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: valueColor ?? const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) => Text(
    label,
    style: const TextStyle(
      color: Color(0xFF94A3B8),
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.4,
    ),
  );

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF1E3A5F)),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF0F172A),
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => const Divider(
    height: 1,
    indent: 16,
    endIndent: 16,
    color: Color(0xFFF1F5F9),
  );

  Color _statusColor(String status) {
    switch (status) {
      case 'Active':
        return const Color(0xFF10B981);
      case 'Inactive':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFFF59E0B);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MANAGE BUSES SCREEN - FIXED & IMPROVED
// ─────────────────────────────────────────────────────────────────────────────

class ManageBusesScreen extends StatefulWidget {
  const ManageBusesScreen({super.key});

  @override
  State<ManageBusesScreen> createState() => _ManageBusesScreenState();
}

class _ManageBusesScreenState extends State<ManageBusesScreen> {
  String searchQuery = '';
  String selectedFilter = 'All';
  List<Map<String, dynamic>> buses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBuses();
  }

  Future<void> _loadBuses() async {
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      final rawBuses = await ApiService.getBuses();

      final mapped = rawBuses.map<Map<String, dynamic>>((bus) {
        return {
          'id': bus['id']?.toString() ?? '',
          'name':
              bus['bus_name']?.toString() ??
              bus['name']?.toString() ??
              'Unnamed Bus',
          'type':
              bus['bus_type']?.toString() ??
              bus['type']?.toString() ??
              'AC Seater',
          'seats': bus['total_seats'] ?? bus['seats'] ?? 40,
          'status': bus['status']?.toString() ?? 'Active',
          'route': bus['route']?.toString() ?? 'Not Assigned',
          'vehicleNumber':
              bus['bus_number']?.toString() ??
              bus['vehicleNumber']?.toString() ??
              '',
        };
      }).toList();

      if (mounted) {
        setState(() {
          buses = mapped;
          _isLoading = false;
        });
      }
    } catch (e) {
      print("❌ Error loading buses: $e");
      if (mounted) {
        setState(() => _isLoading = false);
        _showMessage('Failed to load buses');
      }
    }
  }

  // Fixed: Always refresh after Add or Edit
  Future<void> _openAddBus() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddEditBusScreen()),
    );
    if (mounted) await _loadBuses();
  }

  Future<void> _openEditBusFromMap(Map<String, dynamic> bus) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditBusScreen(
          existingBus: {
            'id': bus['id'],
            'bus_name': bus['name'],
            'bus_number': bus['vehicleNumber'],
            'bus_type': bus['type'],
            'total_seats': bus['seats'],
          },
        ),
      ),
    );
    if (mounted) await _loadBuses();
  }

  Future<void> _toggleBusStatusFromMap(Map<String, dynamic> bus) async {
    final currentStatus = bus['status'] as String? ?? 'Active';
    final newStatus = currentStatus == 'Active' ? 'Maintenance' : 'Active';

    final success = await ApiService.updateBus(
      busId: bus['id'].toString(),
      busName: bus['name'] as String,
      busNumber: bus['vehicleNumber'] as String,
      busType: bus['type'] as String,
      totalSeats: (bus['seats'] as num).toInt(),
      busStatus: newStatus,
    );

    if (success && mounted) {
      await _loadBuses();
      _showMessage('Bus status updated to $newStatus');
    } else if (mounted) {
      _showMessage('Failed to update status');
    }
  }

  Future<void> _deleteBusFromMap(Map<String, dynamic> bus) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Bus'),
        content: Text('Delete "${bus['name']}" from fleet?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final success = await ApiService.deleteBus(bus['id'].toString());
      if (success) {
        await _loadBuses();
        _showMessage('Bus deleted successfully');
      } else {
        _showMessage('Failed to delete bus');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredBuses = buses.where((bus) {
      final matchesQuery =
          '${bus['name']} ${bus['route']} ${bus['id']} ${bus['vehicleNumber']}'
              .toLowerCase()
              .contains(searchQuery.toLowerCase());

      final matchesStatus =
          selectedFilter == 'All' || bus['status'] == selectedFilter;

      return matchesQuery && matchesStatus;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A5F),
        foregroundColor: Colors.white,
        title: const Text('Manage Buses'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list_rounded),
            initialValue: selectedFilter,
            onSelected: (value) => setState(() => selectedFilter = value),
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'All', child: Text('All')),
              PopupMenuItem(value: 'Active', child: Text('Active')),
              PopupMenuItem(value: 'Maintenance', child: Text('Maintenance')),
              PopupMenuItem(value: 'Inactive', child: Text('Inactive')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: _logout,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSummaryCard(filteredBuses.length),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              onChanged: (value) => setState(() => searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search by name, id, route, vehicle number',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFD8DEE8)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFD8DEE8)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF1E3A5F)),
                  )
                : filteredBuses.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.directions_bus_outlined,
                          size: 56,
                          color: Color(0xFFCBD5E1),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          buses.isEmpty
                              ? 'No buses in the system yet.\nTap + Add Bus to get started.'
                              : 'No buses match your search.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadBuses,
                    color: const Color(0xFF1E3A5F),
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filteredBuses.length,
                      itemBuilder: (context, index) =>
                          _buildBusCard(filteredBuses[index]),
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddBus,
        backgroundColor: const Color(0xFF1E3A5F),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Bus'),
      ),
    );
  }

  Widget _buildSummaryCard(int filteredCount) {
    final activeCount = buses.where((b) => b['status'] == 'Active').length;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD8DEE8)),
      ),
      child: Row(
        children: [
          const Icon(Icons.directions_bus_rounded, color: Color(0xFF1E3A5F)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$filteredCount shown  •  $activeCount active  •  ${buses.length} total',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
          IconButton(
            onPressed: _loadBuses,
            icon: const Icon(
              Icons.refresh_rounded,
              color: Color(0xFF64748B),
              size: 20,
            ),
            tooltip: 'Refresh',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildBusCard(Map<String, dynamic> bus) {
    final isActive = (bus['status'] as String? ?? '') == 'Active';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD8DEE8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E3A5F).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.directions_bus_filled_rounded,
                    color: Color(0xFF1E3A5F),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bus['name'] as String,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${bus['id']} • ${bus['vehicleNumber']}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                _statusChip(bus['status'] as String),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${bus['route']} • ${bus['type']} • ${bus['seats']} seats',
              style: const TextStyle(fontSize: 13, color: Color(0xFF334155)),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _openEditBusFromMap(bus),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit'),
                ),
                ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BusDetailScreen(bus: bus),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A5F),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.visibility_outlined, size: 16),
                  label: const Text('Details'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _toggleBusStatusFromMap(bus),
                  icon: const Icon(Icons.sync_rounded, size: 16),
                  label: Text(isActive ? 'Set Maintenance' : 'Set Active'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _deleteBusFromMap(bus),
                  icon: const Icon(Icons.delete_outline_rounded, size: 16),
                  label: const Text('Delete'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFEF4444),
                    side: const BorderSide(color: Color(0xFFEF4444)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String status) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Active':
        return const Color(0xFF10B981);
      case 'Inactive':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFFF59E0B);
    }
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}
