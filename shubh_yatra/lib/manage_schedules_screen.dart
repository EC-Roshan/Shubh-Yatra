import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'services/api_service.dart';

class ManageSchedulesScreen extends StatefulWidget {
  const ManageSchedulesScreen({super.key});

  @override
  State<ManageSchedulesScreen> createState() => _ManageSchedulesScreenState();
}

class _ManageSchedulesScreenState extends State<ManageSchedulesScreen> {
  List<Map<String, dynamic>> schedules = [];
  List<Map<String, dynamic>> allBuses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (mounted) setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        ApiService.getSchedules(),
        ApiService.getBuses(),
      ]);
      if (mounted) {
        setState(() {
          schedules = List<Map<String, dynamic>>.from(results[0]);
          allBuses = List<Map<String, dynamic>>.from(results[1]);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showMessage('Error loading data: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A5F),
        foregroundColor: Colors.white,
        title: const Text('Manage Schedules'),
        actions: [
          IconButton(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
          ),
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSummaryCard(),
          const SizedBox(height: 12),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF1E3A5F)),
                  )
                : schedules.isEmpty
                ? const Center(
                    child: Text(
                      'No schedules available',
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadData,
                    color: const Color(0xFF1E3A5F),
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: schedules.length,
                      itemBuilder: (context, index) =>
                          _buildScheduleCard(schedules[index], index),
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showScheduleDialog(),
        backgroundColor: const Color(0xFF1E3A5F),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Schedule'),
      ),
    );
  }

  Widget _buildSummaryCard() {
    final onTime = schedules
        .where((s) => (s['status'] ?? '') == 'On Time')
        .length;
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
          const Icon(Icons.schedule_rounded, color: Color(0xFF1E3A5F)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${schedules.length} schedules • $onTime on-time',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(Map<String, dynamic> schedule, int index) {
    final isOnTime = (schedule['status'] ?? '') == 'On Time';

    final rawPrice = schedule['base_price'];
    final double? basePrice = rawPrice != null
        ? double.tryParse(rawPrice.toString())
        : null;
    final String priceDisplay = (basePrice != null && basePrice > 0)
        ? '₹${basePrice.toStringAsFixed(0)}'
        : '—';

    // Driver info
    final driverName = schedule['driver_name']?.toString() ?? '';
    final driverContact = schedule['driver_contact']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD8DEE8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  schedule['bus_name'] ?? schedule['bus'] ?? 'Unknown Bus',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _statusColor(
                    schedule['status'] ?? 'On Time',
                  ).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  schedule['status'] ?? 'On Time',
                  style: TextStyle(
                    color: _statusColor(schedule['status'] ?? 'On Time'),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${schedule['source'] ?? ''} → ${schedule['destination'] ?? ''}',
            style: const TextStyle(color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 6),
          Text(
            '${schedule['departure_time']} - ${schedule['arrival_time']}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          if ((schedule['travel_date'] ?? '').toString().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              schedule['travel_date'].toString(),
              style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E3A5F).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.currency_rupee_rounded,
                      size: 13,
                      color: Color(0xFF1E3A5F),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      'Base price: $priceDisplay',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E3A5F),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Driver info chip
          if (driverName.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A).withOpacity(0.04),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFD8DEE8)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.person_rounded,
                    size: 14,
                    color: Color(0xFF475569),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    driverName,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  if (driverContact.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.phone_rounded,
                      size: 13,
                      color: Color(0xFF475569),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      driverContact,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _showScheduleDialog(index: index),
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Edit'),
              ),
              ElevatedButton.icon(
                onPressed: () => _toggleScheduleStatus(index),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A5F),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.sync_rounded, size: 16),
                label: Text(isOnTime ? 'Mark Delayed' : 'Mark On Time'),
              ),
              OutlinedButton.icon(
                onPressed: () => _deleteSchedule(index),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFEF4444),
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 16),
                label: const Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showScheduleDialog({int? index}) {
    final isEdit = index != null;
    final current = isEdit ? schedules[index] : null;

    final formKey = GlobalKey<FormState>();

    String? selectedBusId = isEdit ? current!['bus_id']?.toString() : null;

    final routeController = TextEditingController(
      text: current?['route'] ?? '',
    );

    if (routeController.text.isEmpty &&
        (current?['source'] ?? '').toString().isNotEmpty) {
      routeController.text =
          '${current!['source']} → ${current['destination']}';
    }

    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    if (isEdit && (current?['travel_date'] ?? '').toString().isNotEmpty) {
      try {
        selectedDate = DateTime.parse(current!['travel_date'].toString());
      } catch (_) {}
    }

    TimeOfDay departureTime = const TimeOfDay(hour: 6, minute: 30);
    TimeOfDay arrivalTime = const TimeOfDay(hour: 10, minute: 45);

    if (isEdit) {
      final dep = _parseTimeOfDay(current?['departure_time']?.toString());
      final arr = _parseTimeOfDay(current?['arrival_time']?.toString());
      if (dep != null) departureTime = dep;
      if (arr != null) arrivalTime = arr;
    }

    final rawPrice = current?['base_price'];
    final initPrice =
        (rawPrice != null &&
            rawPrice.toString() != '0' &&
            rawPrice.toString() != '0.0')
        ? rawPrice.toString()
        : '';
    final basePriceController = TextEditingController(text: initPrice);

    // Driver controllers
    final driverNameController = TextEditingController(
      text: current?['driver_name']?.toString() ?? '',
    );
    final driverContactController = TextEditingController(
      text: current?['driver_contact']?.toString() ?? '',
    );

    String status = current?['status'] ?? 'On Time';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (_, setDialogState) {
            final String dateDisplay =
                '${selectedDate.year}-'
                '${selectedDate.month.toString().padLeft(2, '0')}-'
                '${selectedDate.day.toString().padLeft(2, '0')}';

            final String departureDisplay = _formatTimeOfDay(departureTime);
            final String arrivalDisplay = _formatTimeOfDay(arrivalTime);

            return Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  left: 18,
                  right: 18,
                  top: 16,
                  bottom: MediaQuery.of(dialogContext).viewInsets.bottom + 18,
                ),
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Center(
                          child: Container(
                            width: 44,
                            height: 5,
                            decoration: BoxDecoration(
                              color: const Color(0xFFCBD5E1),
                              borderRadius: BorderRadius.circular(50),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E3A5F).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.schedule_rounded,
                                color: Color(0xFF1E3A5F),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isEdit ? 'Edit Schedule' : 'Add New Schedule',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                const Text(
                                  'Fill trip details to update operations',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        _buildDialogLabel('Bus'),
                        allBuses.isEmpty
                            ? Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFD8DEE8),
                                  ),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      color: Color(0xFFF59E0B),
                                      size: 18,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'No buses available. Add a bus first.',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : DropdownButtonFormField<String>(
                                value: selectedBusId,
                                decoration: _dialogInputDecoration(
                                  'Select Bus',
                                  Icons.directions_bus,
                                ),
                                items: allBuses.map((bus) {
                                  return DropdownMenuItem(
                                    value: bus['id'].toString(),
                                    child: Text(
                                      bus['bus_name'] ??
                                          bus['name'] ??
                                          'Bus ${bus['id']}',
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) =>
                                    setDialogState(() => selectedBusId = value),
                              ),
                        const SizedBox(height: 12),
                        _buildDialogLabel('Route (Source → Destination)'),
                        TextFormField(
                          controller: routeController,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Route is required';
                            }
                            final hasSeparator =
                                v.contains('→') ||
                                v.contains(' - ') ||
                                v.contains('-');
                            if (!hasSeparator) {
                              return 'Use format: Source → Destination';
                            }
                            return null;
                          },
                          decoration: _dialogInputDecoration(
                            'e.g. Prayagraj → Mumbai',
                            Icons.route_rounded,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildDialogLabel('Travel Date'),
                        GestureDetector(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: dialogContext,
                              initialDate: selectedDate,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(
                                const Duration(days: 365),
                              ),
                              builder: (ctx, child) => Theme(
                                data: Theme.of(ctx).copyWith(
                                  colorScheme: const ColorScheme.light(
                                    primary: Color(0xFF1E3A5F),
                                    onPrimary: Colors.white,
                                    surface: Colors.white,
                                    onSurface: Color(0xFF0F172A),
                                  ),
                                ),
                                child: child!,
                              ),
                            );
                            if (picked != null) {
                              setDialogState(() => selectedDate = picked);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFD8DEE8),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_rounded,
                                  color: Color(0xFF64748B),
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    dateDisplay,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_drop_down,
                                  color: Color(0xFF94A3B8),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildDialogLabel('Departure'),
                                  GestureDetector(
                                    onTap: () async {
                                      final picked = await showTimePicker(
                                        context: dialogContext,
                                        initialTime: departureTime,
                                        builder: (ctx, child) => Theme(
                                          data: Theme.of(ctx).copyWith(
                                            colorScheme:
                                                const ColorScheme.light(
                                                  primary: Color(0xFF1E3A5F),
                                                  onPrimary: Colors.white,
                                                  surface: Colors.white,
                                                  onSurface: Color(0xFF0F172A),
                                                ),
                                          ),
                                          child: child!,
                                        ),
                                      );
                                      if (picked != null) {
                                        setDialogState(
                                          () => departureTime = picked,
                                        );
                                      }
                                    },
                                    child: _buildTimeTile(
                                      departureDisplay,
                                      Icons.access_time_rounded,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildDialogLabel('Arrival'),
                                  GestureDetector(
                                    onTap: () async {
                                      final picked = await showTimePicker(
                                        context: dialogContext,
                                        initialTime: arrivalTime,
                                        builder: (ctx, child) => Theme(
                                          data: Theme.of(ctx).copyWith(
                                            colorScheme:
                                                const ColorScheme.light(
                                                  primary: Color(0xFF1E3A5F),
                                                  onPrimary: Colors.white,
                                                  surface: Colors.white,
                                                  onSurface: Color(0xFF0F172A),
                                                ),
                                          ),
                                          child: child!,
                                        ),
                                      );
                                      if (picked != null) {
                                        setDialogState(
                                          () => arrivalTime = picked,
                                        );
                                      }
                                    },
                                    child: _buildTimeTile(
                                      arrivalDisplay,
                                      Icons.alarm_on_rounded,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildDialogLabel('Status'),
                        DropdownButtonFormField<String>(
                          value: status,
                          decoration: _dialogInputDecoration(
                            'Select status',
                            Icons.info_outline,
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'On Time',
                              child: Text('On Time'),
                            ),
                            DropdownMenuItem(
                              value: 'Delayed',
                              child: Text('Delayed'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() => status = value);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildDialogLabel('Base Price (₹)'),
                        TextFormField(
                          controller: basePriceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Base price is required';
                            }
                            if (double.tryParse(v.trim()) == null) {
                              return 'Enter a valid number';
                            }
                            if (double.parse(v.trim()) <= 0) {
                              return 'Price must be greater than 0';
                            }
                            return null;
                          },
                          decoration: _dialogInputDecoration(
                            'e.g. 450',
                            Icons.currency_rupee_rounded,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 4),
                          child: Row(
                            children: const [
                              Icon(
                                Icons.auto_graph_rounded,
                                size: 13,
                                color: Color(0xFF64748B),
                              ),
                              SizedBox(width: 4),
                              Text(
                                'This is the base fare. Dynamic pricing applies on top.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // ── Driver Details Section ──────────────────────────
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E3A5F).withOpacity(0.05),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.badge_rounded,
                                size: 16,
                                color: Color(0xFF1E3A5F),
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Driver Details',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: Color(0xFF1E3A5F),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildDialogLabel('Driver Name'),
                        TextFormField(
                          controller: driverNameController,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Driver name is required';
                            }
                            return null;
                          },
                          decoration: _dialogInputDecoration(
                            'e.g. Ramesh Kumar',
                            Icons.person_rounded,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildDialogLabel('Driver Contact Number'),
                        TextFormField(
                          controller: driverContactController,
                          keyboardType: TextInputType.phone,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Contact number is required';
                            }
                            if (v.trim().length < 10) {
                              return 'Enter a valid contact number';
                            }
                            return null;
                          },
                          decoration: _dialogInputDecoration(
                            'e.g. 9876543210',
                            Icons.phone_rounded,
                          ),
                        ),

                        // ── End Driver Details ──────────────────────────────
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(dialogContext),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF1E3A5F),
                                  side: const BorderSide(
                                    color: Color(0xFF1E3A5F),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text('Cancel'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  if (!formKey.currentState!.validate() ||
                                      selectedBusId == null) {
                                    _showMessage(
                                      'Please select a bus and fill all fields',
                                    );
                                    return;
                                  }

                                  String rawRoute = routeController.text;
                                  String source = '';
                                  String destination = '';

                                  if (rawRoute.contains('→')) {
                                    final parts = rawRoute.split('→');
                                    source = parts[0].trim();
                                    destination = parts.length > 1
                                        ? parts[1].trim()
                                        : '';
                                  } else if (rawRoute.contains(' - ')) {
                                    final parts = rawRoute.split(' - ');
                                    source = parts[0].trim();
                                    destination = parts.length > 1
                                        ? parts.sublist(1).join(' - ').trim()
                                        : '';
                                  } else if (rawRoute.contains('-')) {
                                    final parts = rawRoute.split('-');
                                    source = parts[0].trim();
                                    destination = parts.length > 1
                                        ? parts.sublist(1).join('-').trim()
                                        : '';
                                  }

                                  final String travelDate =
                                      '${selectedDate.year}-'
                                      '${selectedDate.month.toString().padLeft(2, '0')}-'
                                      '${selectedDate.day.toString().padLeft(2, '0')}';

                                  final double price = double.parse(
                                    basePriceController.text.trim(),
                                  );

                                  final data = {
                                    'bus_id': int.parse(selectedBusId!),
                                    'source': source,
                                    'destination': destination,
                                    'travel_date': travelDate,
                                    'departure_time': _formatTime24(
                                      departureTime,
                                    ),
                                    'arrival_time': _formatTime24(arrivalTime),
                                    'base_price': price,
                                    'current_price': price,
                                    'status': status,
                                    // Driver details
                                    'driver_name': driverNameController.text
                                        .trim(),
                                    'driver_contact': driverContactController
                                        .text
                                        .trim(),
                                  };

                                  try {
                                    final success = isEdit
                                        ? await ApiService.updateSchedule(
                                            schedules[index!]['id'].toString(),
                                            data,
                                          )
                                        : await ApiService.addSchedule(data);

                                    if (success) {
                                      await _loadData();
                                      if (mounted) {
                                        Navigator.pop(dialogContext);
                                      }
                                      _showMessage(
                                        isEdit
                                            ? 'Schedule updated'
                                            : 'Schedule added',
                                      );
                                    } else {
                                      _showMessage('Failed to save schedule');
                                    }
                                  } catch (e) {
                                    _showMessage('Error saving schedule: $e');
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1E3A5F),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  isEdit ? 'Update' : 'Save Schedule',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTimeTile(String timeDisplay, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD8DEE8)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF64748B), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              timeDisplay,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
          const Icon(Icons.arrow_drop_down, color: Color(0xFF94A3B8)),
        ],
      ),
    );
  }

  String _formatTime24(TimeOfDay t) {
    final hour = t.hour.toString().padLeft(2, '0');
    final minute = t.minute.toString().padLeft(2, '0');
    return "$hour:$minute:00";
  }

  String _formatTimeOfDay(TimeOfDay t) {
    final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  TimeOfDay? _parseTimeOfDay(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final s = raw.trim().toUpperCase();
      final isPM = s.contains('PM');
      final isAM = s.contains('AM');
      final timePart = s.replaceAll('AM', '').replaceAll('PM', '').trim();
      final parts = timePart.split(':');
      if (parts.length < 2) return null;
      int hour = int.parse(parts[0]);
      final int minute = int.parse(parts[1]);
      if (isPM && hour != 12) hour += 12;
      if (isAM && hour == 12) hour = 0;
      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      return null;
    }
  }

  Widget _buildDialogLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        color: Color(0xFF1E3A5F),
      ),
    ),
  );

  InputDecoration _dialogInputDecoration(String hint, IconData icon) =>
      InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFF64748B)),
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
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1E3A5F), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
        ),
      );

  void _toggleScheduleStatus(int index) async {
    final current = schedules[index];
    final currentStatus = current['status'] ?? 'On Time';
    final newStatus = currentStatus == 'On Time' ? 'Delayed' : 'On Time';

    final success = await ApiService.updateScheduleStatus(
      current['id'].toString(),
      newStatus,
    );

    if (success) {
      await _loadData();
      _showMessage('Status updated to $newStatus');
    } else {
      _showMessage('Failed to update status');
    }
  }

  void _deleteSchedule(int index) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Schedule'),
        content: const Text('Delete this schedule?'),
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

    if (confirm == true) {
      final success = await ApiService.deleteSchedule(
        schedules[index]['id'].toString(),
      );
      if (success) {
        await _loadData();
        _showMessage('Schedule deleted');
      } else {
        _showMessage('Failed to delete');
      }
    }
  }

  Color _statusColor(String status) =>
      status == 'On Time' ? const Color(0xFF10B981) : const Color(0xFFF59E0B);

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}
