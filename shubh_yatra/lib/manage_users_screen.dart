import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'services/api_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// TICKET DETAIL SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class TicketDetailScreen extends StatelessWidget {
  final Map<String, dynamic> booking;

  const TicketDetailScreen({super.key, required this.booking});

  // Helper: safely read any field as String
  String _s(String key, [String fallback = '-']) =>
      booking[key]?.toString().trim().isNotEmpty == true
      ? booking[key].toString()
      : fallback;

  @override
  Widget build(BuildContext context) {
    final status = _s('status');
    final statusColor = status.toLowerCase() == 'confirmed'
        ? const Color(0xFF10B981)
        : status.toLowerCase() == 'pending'
        ? const Color(0xFFF59E0B)
        : const Color(0xFFEF4444);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A5F),
        foregroundColor: Colors.white,
        title: const Text('Ticket Details'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero ticket card ──────────────────────────────────────────
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E3A5F), Color(0xFF2D5F9E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1E3A5F).withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.confirmation_number_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _s(
                                  'ticket_id',
                                  _s('ticketId', 'TKT-${_s('id')}'),
                                ),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Passenger: ${_s('full_name')}',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.75),
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Email: ${_s('user_email', _s('userId'))}',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.65),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: statusColor.withValues(alpha: 0.6),
                            ),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              color: statusColor == const Color(0xFF10B981)
                                  ? const Color(0xFFD1FAE5)
                                  : statusColor == const Color(0xFFF59E0B)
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
                  // dashed line
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    child: Row(
                      children: List.generate(
                        40,
                        (i) => Expanded(
                          child: Container(
                            height: 1,
                            color: i.isEven
                                ? Colors.white.withValues(alpha: 0.3)
                                : Colors.transparent,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Route row
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _s('source', _s('fromCity')),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _s(
                                  'departure_time',
                                  _s('departureTime', '--:--'),
                                ),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              const Text(
                                'Departure',
                                style: TextStyle(
                                  color: Colors.white60,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Column(
                          children: [
                            Icon(
                              Icons.directions_bus_rounded,
                              color: Colors.white70,
                              size: 22,
                            ),
                            SizedBox(height: 2),
                            SizedBox(
                              width: 60,
                              child: Divider(color: Colors.white38),
                            ),
                          ],
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                _s('destination', _s('toCity')),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _s('arrival_time', _s('arrivalTime', '--:--')),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              const Text(
                                'Arrival',
                                style: TextStyle(
                                  color: Colors.white60,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── PASSENGER DETAILS ─────────────────────────────────────────
            _sectionLabel('PASSENGER DETAILS'),
            const SizedBox(height: 12),
            _buildInfoCard([
              _infoRow(
                Icons.person_outline_rounded,
                'Full Name',
                _s('full_name'),
              ),
              _divider(),
              _infoRow(
                Icons.email_outlined,
                'Email',
                _s('user_email', _s('userId')),
              ),
              _divider(),
              _infoRow(
                Icons.fingerprint_rounded,
                'Firebase UID',
                _s('firebase_uid'),
              ),
            ]),

            const SizedBox(height: 24),

            // ── BOOKING INFORMATION ───────────────────────────────────────
            _sectionLabel('BOOKING INFORMATION'),
            const SizedBox(height: 12),
            _buildInfoCard([
              _infoRow(
                Icons.confirmation_number_outlined,
                'Ticket ID',
                _s('ticket_id', _s('ticketId')),
              ),
              _divider(),
              _infoRow(Icons.qr_code_rounded, 'PNR', _s('pnr')),
              _divider(),
              _infoRow(
                Icons.event_seat_outlined,
                'Seat(s)',
                _s('seat_number', _s('seats')),
              ),
              _divider(),
              _infoRow(
                Icons.calendar_today_outlined,
                'Travel Date',
                _s('travel_date', _s('date')),
              ),
              _divider(),
              _infoRow(
                Icons.access_time_rounded,
                'Departure',
                _s('departure_time', _s('departureTime', '--:--')),
              ),
              _divider(),
              _infoRow(
                Icons.access_time_filled_rounded,
                'Arrival',
                _s('arrival_time', _s('arrivalTime', '--:--')),
              ),
              _divider(),
              _infoRow(
                Icons.location_on_outlined,
                'Boarding',
                _s('boarding_point', _s('boarding')),
              ),
              _divider(),
              _infoRow(
                Icons.location_off_outlined,
                'Dropping',
                _s('dropping_point', _s('dropping')),
              ),
            ]),

            const SizedBox(height: 24),

            // ── BUS & PAYMENT DETAILS ─────────────────────────────────────
            _sectionLabel('BUS & PAYMENT DETAILS'),
            const SizedBox(height: 12),
            _buildInfoCard([
              _infoRow(
                Icons.directions_bus_rounded,
                'Bus Name',
                _s('bus_name', _s('busName')),
              ),
              _divider(),
              _infoRow(
                Icons.category_outlined,
                'Bus Type',
                _s('bus_type', _s('busType')),
              ),
              _divider(),
              _infoRow(Icons.business_rounded, 'Operator', _s('operator')),
              _divider(),
              _infoRow(
                Icons.payment_rounded,
                'Payment Method',
                _s('payment_method', _s('paymentMethod')),
              ),
              _divider(),
              _infoRow(
                Icons.currency_rupee_rounded,
                'Amount Paid',
                '₹${_s('base_price', _s('amount', '0'))}',
                valueColor: const Color(0xFF1E3A5F),
                valueBold: true,
              ),
            ]),

            const SizedBox(height: 24),

            // ── STATUS ───────────────────────────────────────────────────
            _sectionLabel('BOOKING STATUS'),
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
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      status.toLowerCase() == 'confirmed'
                          ? Icons.check_circle_outline_rounded
                          : Icons.cancel_outlined,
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
                          status.toLowerCase() == 'confirmed'
                              ? 'Ticket confirmed and ready to board.'
                              : 'This booking has been recorded.',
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
    );
  }

  Widget _sectionLabel(String text) => Text(
    text,
    style: const TextStyle(
      color: Color(0xFF94A3B8),
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.4,
    ),
  );

  Widget _buildInfoCard(List<Widget> children) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFD8DEE8)),
    ),
    child: Column(children: children),
  );

  Widget _infoRow(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
    bool valueBold = false,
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
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valueColor ?? const Color(0xFF0F172A),
                fontWeight: valueBold ? FontWeight.w700 : FontWeight.w500,
                fontSize: 13,
              ),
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
}

// ─────────────────────────────────────────────────────────────────────────────
// MANAGE USERS SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  String searchQuery = '';
  List<Map<String, dynamic>> _bookings = [];
  bool _isLoading = true;
  String? _errorMessage;

  // Helper: safely read any field as String for display
  String _s(Map<String, dynamic> b, String key, [String fallback = '-']) =>
      b[key]?.toString().trim().isNotEmpty == true
      ? b[key].toString()
      : fallback;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      // Fetch from MySQL DB via your backend API
      final data = await ApiService.getAllBookings();
      setState(() {
        _bookings = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load bookings: $e';
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredBookings {
    if (searchQuery.trim().isEmpty) return _bookings;
    final q = searchQuery.toLowerCase();
    return _bookings.where((b) {
      final combined = [
        _s(b, 'full_name'),
        _s(b, 'user_email'),
        _s(b, 'ticket_id'),
        _s(b, 'ticketId'),
        _s(b, 'pnr'),
        _s(b, 'source'),
        _s(b, 'destination'),
        _s(b, 'status'),
        _s(b, 'seat_number'),
        _s(b, 'travel_date'),
      ].join(' ').toLowerCase();
      return combined.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredBookings;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A5F),
        foregroundColor: Colors.white,
        title: const Text('Manage Users'),
        actions: [
          // Refresh button
          IconButton(
            onPressed: _loadBookings,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
          ),
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? _buildError()
          : Column(
              children: [
                _buildTopSummary(filtered.length),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: TextField(
                    onChanged: (v) => setState(() => searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Search by name, email, ticket ID, route…',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () => setState(() => searchQuery = ''),
                            )
                          : null,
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
                  child: filtered.isEmpty
                      ? const Center(
                          child: Text(
                            'No bookings found.',
                            style: TextStyle(color: Color(0xFF64748B)),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadBookings,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) =>
                                _buildBookingCard(filtered[index], index),
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Color(0xFFEF4444),
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage ?? 'Unknown error',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadBookings,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E3A5F),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopSummary(int filteredCount) {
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
          const Icon(Icons.people_alt_outlined, color: Color(0xFF1E3A5F)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$filteredCount shown  •  ${_bookings.length} total bookings',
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

  Widget _buildBookingCard(Map<String, dynamic> b, int index) {
    final status = _s(b, 'status');
    final isConfirmed = status.toLowerCase() == 'confirmed';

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
          // ── Row 1: icon + ticket ID + status chip ──────────────────
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E3A5F).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.confirmation_number_rounded,
                  color: Color(0xFF1E3A5F),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _s(b, 'ticket_id', _s(b, 'ticketId', 'TKT-?')),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'PNR: ${_s(b, 'pnr')}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              _statusChip(status),
            ],
          ),

          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 10),

          // ── Row 2: Passenger info ───────────────────────────────────
          Row(
            children: [
              const Icon(
                Icons.person_outline_rounded,
                size: 16,
                color: Color(0xFF1E3A5F),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${_s(b, 'full_name')}  •  ${_s(b, 'user_email', _s(b, 'userId'))}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF334155),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // ── Row 3: Route ────────────────────────────────────────────
          Row(
            children: [
              const Icon(
                Icons.route_rounded,
                size: 16,
                color: Color(0xFF1E3A5F),
              ),
              const SizedBox(width: 6),
              Text(
                '${_s(b, 'source', _s(b, 'fromCity'))} → ${_s(b, 'destination', _s(b, 'toCity'))}',
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // ── Row 4: Seat / Date / Amount ─────────────────────────────
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              _metaChip(
                Icons.event_seat_outlined,
                'Seat: ${_s(b, 'seat_number', _s(b, 'seats'))}',
              ),
              _metaChip(
                Icons.calendar_today_outlined,
                _s(b, 'travel_date', _s(b, 'date')),
              ),
              _metaChip(
                Icons.currency_rupee_rounded,
                '₹${_s(b, 'base_price', _s(b, 'amount', '0'))}',
              ),
            ],
          ),

          const SizedBox(height: 10),

          // ── Row 5: Action buttons ───────────────────────────────────
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TicketDetailScreen(booking: b),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A5F),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  textStyle: const TextStyle(fontSize: 13),
                ),
                icon: const Icon(Icons.visibility_outlined, size: 16),
                label: const Text('View Details'),
              ),
              OutlinedButton.icon(
                onPressed: () => _confirmDelete(b, index),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFEF4444),
                  side: const BorderSide(color: Color(0xFFEF4444)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  textStyle: const TextStyle(fontSize: 13),
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 16),
                label: const Text('Remove'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metaChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: const Color(0xFF64748B)),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 12, color: Color(0xFF334155)),
        ),
      ],
    );
  }

  Widget _statusChip(String status) {
    final isConfirmed = status.toLowerCase() == 'confirmed';
    final color = isConfirmed
        ? const Color(0xFF10B981)
        : const Color(0xFFEF4444);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }

  void _confirmDelete(Map<String, dynamic> b, int index) {
    final ticketId = b['ticket_id'] ?? b['ticketId'] ?? 'Unknown';
    final bookingId = b['id']?.toString() ?? '';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Remove Booking'),
        content: Text('Remove ticket $ticketId permanently?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              if (bookingId.isEmpty) {
                _showMessage('Error: Booking ID not found');
                return;
              }
              final success = await ApiService.deleteBooking(bookingId);
              if (success) {
                setState(
                  () => _bookings.removeWhere(
                    (x) => x['id']?.toString() == bookingId,
                  ),
                );
                _showMessage('Booking deleted successfully');
              } else {
                _showMessage('Failed to delete booking');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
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

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}
