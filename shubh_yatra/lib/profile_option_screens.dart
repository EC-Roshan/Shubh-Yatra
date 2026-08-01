import 'package:flutter/material.dart';
import 'services/api_service.dart';

// ─── In-memory ticket store (per-user) ───────────────────────────────────────
class BookingTicketStore {
  static final Map<String, List<Map<String, String>>> _ticketsByUser = {};

  /// Add a ticket for a specific user
  static void addTicket(Map<String, String> ticket, {required String uid}) {
    _ticketsByUser.putIfAbsent(uid, () => []);
    // Avoid duplicates by ticketId
    final existingIds = _ticketsByUser[uid]!.map((t) => t['ticketId']).toSet();
    if (!existingIds.contains(ticket['ticketId'])) {
      _ticketsByUser[uid]!.insert(0, ticket);
    }
  }

  /// Get tickets only for the given user
  static List<Map<String, String>> ticketsForUser(String uid) {
    return List.unmodifiable(_ticketsByUser[uid] ?? []);
  }

  /// Remove a ticket by ticketId for a given user
  static void removeTicket(String ticketId, {required String uid}) {
    _ticketsByUser[uid]?.removeWhere((t) => t['ticketId'] == ticketId);
  }

  /// Clear all tickets for a user (call on logout)
  static void clearUser(String uid) {
    _ticketsByUser.remove(uid);
  }

  // ── Legacy (no-uid) methods kept for backward compatibility ──
  static final List<Map<String, String>> _tickets = [];
  static List<Map<String, String>> get tickets => List.unmodifiable(_tickets);
  static void addTicketLegacy(Map<String, String> ticket) =>
      _tickets.insert(0, ticket);
  static void clear() => _tickets.clear();
}

// ─── Edit Profile Screen ──────────────────────────────────────────────────────
class profile_option_screen extends StatefulWidget {
  final String firebaseUid;
  final String firstName;
  final String middleName;
  final String lastName;
  final String phoneNumber;
  final String email;
  final String gender;
  final String password;

  const profile_option_screen({
    super.key,
    required this.firebaseUid,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.phoneNumber,
    required this.email,
    required this.gender,
    required this.password,
  });

  @override
  State<profile_option_screen> createState() => _ProfileOptionScreenState();
}

class _ProfileOptionScreenState extends State<profile_option_screen> {
  late TextEditingController _firstNameCtrl;
  late TextEditingController _middleNameCtrl;
  late TextEditingController _lastNameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _passwordCtrl;
  late String _gender;
  bool _isSaving = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _firstNameCtrl = TextEditingController(text: widget.firstName);
    _middleNameCtrl = TextEditingController(text: widget.middleName);
    _lastNameCtrl = TextEditingController(text: widget.lastName);
    _phoneCtrl = TextEditingController(text: widget.phoneNumber);
    _emailCtrl = TextEditingController(text: widget.email);
    _passwordCtrl = TextEditingController(text: widget.password);
    _gender = widget.gender.isEmpty ? 'Male' : widget.gender;
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _middleNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_firstNameCtrl.text.trim().isEmpty) {
      _showSnack('First name cannot be empty', isError: true);
      return;
    }
    if (_phoneCtrl.text.trim().length < 10) {
      _showSnack('Enter a valid phone number', isError: true);
      return;
    }
    if (_emailCtrl.text.trim().isEmpty || !_emailCtrl.text.contains('@')) {
      _showSnack('Enter a valid email address', isError: true);
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ApiService.updateUserProfile(
        firebaseUid: widget.firebaseUid,
        firstName: _firstNameCtrl.text.trim(),
        middleName: _middleNameCtrl.text.trim(),
        lastName: _lastNameCtrl.text.trim(),
        phoneNumber: _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        gender: _gender,
        password: _passwordCtrl.text,
      );
      if (!mounted) return;
      _showSnack('Profile updated successfully');
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      Navigator.pop(context, {
        'firstName': _firstNameCtrl.text.trim(),
        'middleName': _middleNameCtrl.text.trim(),
        'lastName': _lastNameCtrl.text.trim(),
        'phoneNumber': _phoneCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'gender': _gender,
        'password': _passwordCtrl.text,
      });
    } catch (e) {
      if (!mounted) return;
      _showSnack('Failed to update profile. Please try again.', isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError
            ? const Color(0xFFEF4444)
            : const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Color(0xFF0F172A),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Edit Profile',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE2E8F0)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        children: [
          Center(
            child: Stack(
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E3A5F), Color(0xFF4A90E2)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1E3A5F).withOpacity(0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      _firstNameCtrl.text.isNotEmpty
                          ? _firstNameCtrl.text[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: Color(0xFF4A90E2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.edit,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          _sectionLabel('Personal Information'),
          const SizedBox(height: 12),
          _field(
            'First Name',
            _firstNameCtrl,
            icon: Icons.person_outline_rounded,
          ),
          _field(
            'Middle Name',
            _middleNameCtrl,
            icon: Icons.person_outline_rounded,
          ),
          _field(
            'Last Name',
            _lastNameCtrl,
            icon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: 8),
          _sectionLabel('Contact Details'),
          const SizedBox(height: 12),
          _field(
            'Phone Number',
            _phoneCtrl,
            type: TextInputType.phone,
            icon: Icons.phone_outlined,
          ),
          _field(
            'Email Address',
            _emailCtrl,
            type: TextInputType.emailAddress,
            icon: Icons.email_outlined,
          ),
          const SizedBox(height: 8),
          _sectionLabel('Account Settings'),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: TextField(
              controller: _passwordCtrl,
              obscureText: _obscurePassword,
              decoration:
                  _inputDecoration(
                    'Password',
                    icon: Icons.lock_outline_rounded,
                  ).copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: const Color(0xFF94A3B8),
                        size: 20,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: DropdownButtonFormField<String>(
              value: _gender,
              decoration: _inputDecoration('Gender', icon: Icons.wc_outlined),
              items: [
                'Male',
                'Female',
                'Other',
              ].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
              onChanged: (v) => setState(() => _gender = v ?? _gender),
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E3A5F),
                disabledBackgroundColor: const Color(
                  0xFF1E3A5F,
                ).withOpacity(0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.save_outlined,
                          color: Colors.white,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Save Changes',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) => Text(
    label,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: Color(0xFF64748B),
      letterSpacing: 0.5,
    ),
  );

  Widget _field(
    String label,
    TextEditingController ctrl, {
    TextInputType type = TextInputType.text,
    bool obscure = false,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: ctrl,
        keyboardType: type,
        obscureText: obscure,
        decoration: _inputDecoration(label, icon: icon),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, {IconData? icon}) =>
      InputDecoration(
        labelText: label,
        prefixIcon: icon != null
            ? Icon(icon, color: const Color(0xFF94A3B8), size: 20)
            : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1E3A5F), width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
        labelStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
      );
}

// ─── Booking History Screen ───────────────────────────────────────────────────
class BookingHistoryScreen extends StatefulWidget {
  final String firebaseUid;
  const BookingHistoryScreen({super.key, required this.firebaseUid});

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  // ✅ FIX: Each booking carries a _localStatus so cancel works offline too
  List<Map<String, dynamic>> _bookings = [];
  bool _loading = true;
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);

    // ✅ FIX: Pass firebaseUid so backend only returns THIS user's bookings
    final remote = await ApiService.getMyBookings(widget.firebaseUid);

    // ✅ FIX: Only local tickets belonging to this user
    final local = BookingTicketStore.ticketsForUser(
      widget.firebaseUid,
    ).map((t) => Map<String, dynamic>.from(t)).toList();

    // Merge: remote wins if same ticket_id exists
    final remoteIds = remote.map((b) => b['ticket_id']?.toString()).toSet();
    final localOnly = local
        .where((t) => !remoteIds.contains(t['ticketId']))
        .toList();

    setState(() {
      _bookings = [...remote, ...localOnly];
      _loading = false;
    });
  }

  List<Map<String, dynamic>> get _filtered {
    if (_selectedFilter == 'All') return _bookings;
    return _bookings.where((b) {
      final status = _effectiveStatus(b);
      return status.toLowerCase() == _selectedFilter.toLowerCase();
    }).toList();
  }

  /// ✅ Returns the effective status, respecting local cancellation
  String _effectiveStatus(Map<String, dynamic> b) {
    // _localStatus is set when user cancels locally before API sync
    return b['_localStatus']?.toString() ??
        b['status']?.toString() ??
        'Confirmed';
  }

  // ── Cancel booking ──────────────────────────────────────────────────────────
  Future<void> _cancelBooking(Map<String, dynamic> booking) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Cancel Ticket',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: const Text(
          'Are you sure you want to cancel this ticket? This cannot be undone.',
          style: TextStyle(color: Color(0xFF64748B), height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'No, Keep It',
              style: TextStyle(color: Color(0xFF64748B)),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Yes, Cancel',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // Get the booking ID (remote) or ticketId (local)
    final bookingId = booking['id']?.toString() ?? '';
    final ticketId =
        booking['ticket_id']?.toString() ?? booking['ticketId']?.toString();

    // ✅ Call API to update status to 'Cancelled' in DB (admin sees it)
    bool apiSuccess = false;
    if (bookingId.isNotEmpty) {
      try {
        apiSuccess = await ApiService.cancelBooking(bookingId);
      } catch (_) {
        apiSuccess = false;
      }
    }

    // ✅ Update locally so UI reflects immediately
    setState(() {
      final idx = _bookings.indexOf(booking);
      if (idx >= 0) {
        _bookings[idx] = {
          ...booking,
          '_localStatus': 'Cancelled',
          'status': 'Cancelled',
        };
      }
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          apiSuccess
              ? 'Ticket cancelled successfully'
              : 'Ticket marked as cancelled',
        ),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ── Delete booking ──────────────────────────────────────────────────────────
  Future<void> _deleteBooking(Map<String, dynamic> booking) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete Booking',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: const Text(
          'Are you sure you want to delete this booking record?',
          style: TextStyle(color: Color(0xFF64748B), height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF64748B)),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final ticketId =
        booking['ticket_id']?.toString() ?? booking['ticketId']?.toString();
    if (ticketId != null) {
      BookingTicketStore.removeTicket(ticketId, uid: widget.firebaseUid);
    }
    setState(() => _bookings.remove(booking));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Booking deleted'),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A5F),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Booking History',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            if (!_loading && _bookings.isNotEmpty)
              Text(
                '${_bookings.length} booking${_bookings.length > 1 ? 's' : ''}',
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _load,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF1E3A5F)),
            )
          : _bookings.isEmpty
          ? _buildEmpty()
          : Column(
              children: [
                _buildFilterRow(),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _load,
                    color: const Color(0xFF1E3A5F),
                    child: _filtered.isEmpty
                        ? _buildEmptyFilter()
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                            itemCount: _filtered.length,
                            itemBuilder: (_, i) =>
                                _buildTicketCard(_filtered[i]),
                          ),
                  ),
                ),
              ],
            ),
    );
  }

  // ── Filter chips ─────────────────────────────────────────────────────────
  Widget _buildFilterRow() {
    const filters = ['All', 'Confirmed', 'Cancelled'];
    return Container(
      color: const Color(0xFF1E3A5F),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Row(
        children: filters.map((f) {
          final selected = _selectedFilter == f;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _selectedFilter = f),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white
                      : Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  f,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? const Color(0xFF1E3A5F) : Colors.white,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Main ticket card — matches screenshot style ───────────────────────────
  Widget _buildTicketCard(Map<String, dynamic> b) {
    final status = _effectiveStatus(b);
    final isConfirmed = status.toLowerCase() == 'confirmed';
    final isCancelled = status.toLowerCase() == 'cancelled';

    final statusColor = isConfirmed
        ? const Color(0xFF10B981)
        : isCancelled
        ? const Color(0xFFEF4444)
        : const Color(0xFFF59E0B);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Blue header with bus name + status badge ──────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF1E3A5F),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.confirmation_number_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'E-Ticket',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.75),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        b['bus_name'] ?? b['busName'] ?? 'Bus Ticket',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isCancelled
                        ? statusColor.withOpacity(0.25)
                        : Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isCancelled
                          ? statusColor
                          : Colors.white.withOpacity(0.5),
                    ),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: isCancelled ? statusColor : Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Route row below header ───────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: const Color(0xFF1E3A5F).withOpacity(0.06),
            child: Row(
              children: [
                Text(
                  b['source'] ?? b['fromCity'] ?? '-',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: Color(0xFF64748B),
                ),
                const SizedBox(width: 8),
                Text(
                  b['destination'] ?? b['toCity'] ?? '-',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),

          // ── Details grid (matching screenshot) ──────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _detailRow(
                  left: _detailCell(
                    'Ticket ID',
                    b['ticket_id'] ?? b['ticketId'] ?? '-',
                  ),
                  right: _detailCell('PNR', b['pnr'] ?? '-'),
                ),
                const SizedBox(height: 12),
                _detailRow(
                  left: _detailCell(
                    'Bus ID',
                    b['bus_id'] ??
                        b['busId'] ??
                        b['bus_name'] ??
                        b['busName'] ??
                        '-',
                  ),
                  right: _detailCell(
                    'Type',
                    b['bus_type'] ?? b['busType'] ?? '-',
                  ),
                ),
                const SizedBox(height: 12),
                _detailRow(
                  left: _detailCell(
                    'Date',
                    b['travel_date'] ?? b['date'] ?? '-',
                  ),
                  right: _detailCell(
                    'Timing',
                    '${b['departure_time'] ?? b['departureTime'] ?? '-'} - ${b['arrival_time'] ?? b['arrivalTime'] ?? '-'}',
                  ),
                ),
                const SizedBox(height: 12),
                _detailRow(
                  left: _detailCell(
                    'Seats',
                    b['seat_number'] ?? b['seats'] ?? '-',
                  ),
                  right: _detailCell(
                    'Amount',
                    '₹${b['base_price'] ?? b['amount'] ?? '0'}',
                  ),
                ),
                const SizedBox(height: 12),
                _detailRow(
                  left: _detailCell(
                    'Boarding',
                    b['boarding_point'] ?? b['boarding'] ?? '-',
                  ),
                  right: _detailCell(
                    'Dropping',
                    b['dropping_point'] ?? b['dropping'] ?? '-',
                  ),
                ),
                const SizedBox(height: 12),
                _detailRow(
                  left: _detailCell('Operator', b['operator'] ?? '-'),
                  right: _detailCell(
                    'Payment',
                    b['payment_method'] ?? b['paymentMethod'] ?? '-',
                  ),
                ),

                // ── Divider before action buttons ─────────────────────
                const SizedBox(height: 14),
                const Divider(color: Color(0xFFE2E8F0), height: 1),
                const SizedBox(height: 14),

                // ── Action buttons ────────────────────────────────────
                Row(
                  children: [
                    // Cancel button — only show if not already cancelled
                    if (!isCancelled)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _cancelBooking(b),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFEF4444),
                            side: const BorderSide(color: Color(0xFFEF4444)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.cancel_outlined, size: 16),
                          label: const Text(
                            'Cancel Ticket',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                    if (!isCancelled) const SizedBox(width: 10),

                    // Delete button
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _deleteBooking(b),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF64748B),
                          side: const BorderSide(color: Color(0xFFD8DEE8)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 16,
                        ),
                        label: const Text(
                          'Delete',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // Cancelled label at bottom if cancelled
                if (isCancelled) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFFEF4444).withOpacity(0.3),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.cancel_rounded,
                          color: Color(0xFFEF4444),
                          size: 16,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'This ticket has been cancelled',
                          style: TextStyle(
                            color: Color(0xFFEF4444),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Two detail cells side by side
  Widget _detailRow({required Widget left, required Widget right}) {
    return Row(
      children: [
        Expanded(child: left),
        const SizedBox(width: 12),
        Expanded(child: right),
      ],
    );
  }

  /// Individual labelled detail cell — matches the screenshot grid style
  Widget _detailCell(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF94A3B8),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 2,
        ),
      ],
    );
  }

  Widget _buildEmpty() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: const Color(0xFF1E3A5F).withOpacity(0.06),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.receipt_long_outlined,
            size: 40,
            color: Color(0xFF1E3A5F),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'No Bookings Yet',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Your booked tickets will appear here',
          style: TextStyle(fontSize: 14, color: Color(0xFF94A3B8)),
        ),
      ],
    ),
  );

  Widget _buildEmptyFilter() => Center(
    child: Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.filter_list_off_rounded,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No $_selectedFilter bookings',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    ),
  );
}

// ─── Payment Methods Screen ───────────────────────────────────────────────────
class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final List<Map<String, dynamic>> _savedMethods = [
    {
      'type': 'upi',
      'name': 'Google Pay',
      'detail': 'user@okicici',
      'icon': Icons.account_balance_wallet_outlined,
      'color': const Color(0xFF4A90E2),
      'isDefault': true,
    },
    {
      'type': 'upi',
      'name': 'PhonePe',
      'detail': 'user@ybl',
      'icon': Icons.phone_android_outlined,
      'color': const Color(0xFF6B46C1),
      'isDefault': false,
    },
  ];

  final List<Map<String, dynamic>> _upiApps = [
    {
      'name': 'Google Pay',
      'icon': Icons.g_mobiledata_rounded,
      'color': const Color(0xFF4285F4),
    },
    {
      'name': 'PhonePe',
      'icon': Icons.phone_android_rounded,
      'color': const Color(0xFF6B46C1),
    },
    {
      'name': 'Paytm',
      'icon': Icons.account_balance_wallet_rounded,
      'color': const Color(0xFF00B9F1),
    },
    {
      'name': 'BHIM UPI',
      'icon': Icons.currency_rupee_rounded,
      'color': const Color(0xFF138808),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Color(0xFF0F172A),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Payment Methods',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE2E8F0)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _sectionHeader('Saved Methods'),
          const SizedBox(height: 12),
          ..._savedMethods.map((m) => _savedMethodCard(m)).toList(),
          const SizedBox(height: 24),
          _sectionHeader('Pay via UPI'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: _upiApps.map((app) => _upiRow(app)).toList(),
            ),
          ),
          const SizedBox(height: 24),
          _sectionHeader('Net Banking'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E3A5F).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.account_balance_outlined,
                    color: Color(0xFF1E3A5F),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'All Indian Banks',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'SBI, HDFC, ICICI, Axis & more',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF94A3B8),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _sectionHeader('Credit / Debit Cards'),
          const SizedBox(height: 12),
          _addCardButton(),
          const SizedBox(height: 24),
          _sectionHeader('Other Options'),
          const SizedBox(height: 12),
          _otherOption(
            Icons.money_outlined,
            'Cash on Bus',
            'Pay directly to the driver at boarding',
            const Color(0xFF10B981),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) => Text(
    title,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: Color(0xFF64748B),
      letterSpacing: 0.5,
    ),
  );

  Widget _savedMethodCard(Map<String, dynamic> m) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: m['isDefault']
              ? const Color(0xFF1E3A5F).withOpacity(0.4)
              : const Color(0xFFE2E8F0),
          width: m['isDefault'] ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (m['color'] as Color).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              m['icon'] as IconData,
              color: m['color'] as Color,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      m['name'],
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    if (m['isDefault'] == true) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E3A5F).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Default',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E3A5F),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  m['detail'],
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Color(0xFFEF4444),
              size: 20,
            ),
            onPressed: () => setState(() => _savedMethods.remove(m)),
          ),
        ],
      ),
    );
  }

  Widget _upiRow(Map<String, dynamic> app) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (app['color'] as Color).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          app['icon'] as IconData,
          color: app['color'] as Color,
          size: 22,
        ),
      ),
      title: Text(
        app['name'],
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF0F172A),
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: Color(0xFF94A3B8),
      ),
      onTap: () {},
    );
  }

  Widget _addCardButton() {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF4A90E2).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.add_card_outlined,
                color: Color(0xFF4A90E2),
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Text(
                'Add Credit / Debit Card',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0F172A),
                ),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    );
  }

  Widget _otherOption(
    IconData icon,
    String title,
    String subtitle,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Help & Support Screen ────────────────────────────────────────────────────
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Color(0xFF0F172A),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Help & Support',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE2E8F0)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _contactCard(),
          const SizedBox(height: 20),
          const Text(
            'FAQs',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          _faqTile(
            'How do I cancel a booking?',
            'You can cancel directly from the Booking History screen. Tap "Cancel Ticket" on any confirmed booking.',
          ),
          _faqTile(
            'When will I get my refund?',
            'Refunds are processed within 5–7 business days to your original payment method.',
          ),
          _faqTile(
            'How do I contact support?',
            'Email: support@shubhyatra.in\nPhone: 1800-XXX-XXXX (9 AM – 9 PM)',
          ),
          _faqTile(
            'Is my payment secure?',
            'Yes. All payments are encrypted and processed through PCI-DSS compliant gateways.',
          ),
          _faqTile(
            'Can I change my seat after booking?',
            'Seat changes are subject to availability. Please contact our support team at least 24 hours before departure.',
          ),
        ],
      ),
    );
  }

  Widget _contactCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A5F), Color(0xFF2C5282)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Need Help?',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Our support team is available 9 AM – 9 PM',
            style: TextStyle(fontSize: 13, color: Colors.white70),
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.email_outlined, color: Colors.white70, size: 18),
              SizedBox(width: 8),
              Text(
                'support@shubhyatra.in',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.phone_outlined, color: Colors.white70, size: 18),
              SizedBox(width: 8),
              Text(
                '1800-XXX-XXXX',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _faqTile(String question, String answer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Text(
          question,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0F172A),
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              answer,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
