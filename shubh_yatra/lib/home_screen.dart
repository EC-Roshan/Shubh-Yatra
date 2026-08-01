import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // ← needed for current user UID
import 'seat_selection_screen.dart';
import 'notifications_screen.dart';
import 'profile_option_screens.dart';
import 'login_screen.dart';
import 'services/api_service.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  final String userEmail;

  const HomeScreen({
    super.key,
    this.userName = "Traveler",
    this.userEmail = "traveler@example.com",
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime selectedDate = DateTime.now();
  String selectedFromCity = "Mumbai";
  String selectedToCity = "Pune";
  bool isSearching = false;
  List<Map<String, dynamic>> searchResults = [];

  late String firstName;
  String middleName = '';
  String lastName = '';
  String phoneNumber = '';
  late String email;
  String gender = 'Male';
  String password = '123456';

  // ── helper: get current Firebase UID safely ──────────────────────────────
  String get _firebaseUid => FirebaseAuth.instance.currentUser?.uid ?? '';

  String get fullName {
    final parts = [
      firstName,
      middleName,
      lastName,
    ].where((part) => part.trim().isNotEmpty).toList();
    return parts.isEmpty ? 'Traveler' : parts.join(' ');
  }

  @override
  void initState() {
    super.initState();
    final initialName = widget.userName.trim();
    final nameParts = initialName
        .split(' ')
        .where((p) => p.isNotEmpty)
        .toList();
    firstName = nameParts.isNotEmpty ? nameParts.first : 'Traveler';
    if (nameParts.length > 1) {
      lastName = nameParts.sublist(1).join(' ');
    }
    email = widget.userEmail;
  }

  final List<String> indianCities = [
    "Mumbai",
    "Pune",
    "Delhi",
    "Bangalore",
    "Chennai",
    "Hyderabad",
    "Kolkata",
    "Ahmedabad",
    "Jaipur",
    "Surat",
    "Lucknow",
    "Kanpur",
    "Nagpur",
    "Indore",
    "Thane",
    "Bhopal",
    "Visakhapatnam",
    "Patna",
    "Vadodara",
    "Ghaziabad",
    "Ludhiana",
    "Agra",
    "Nashik",
    "Faridabad",
    "Meerut",
    "Rajkot",
    "Varanasi",
    "Srinagar",
    "Aurangabad",
    "Dhanbad",
    "Amritsar",
    "Navi Mumbai",
    "Allahabad",
    "Prayagraj",
    "Ranchi",
    "Howrah",
    "Coimbatore",
    "Jabalpur",
    "Gwalior",
    "Vijayawada",
    "Jodhpur",
    "Madurai",
    "Raipur",
    "Kota",
  ];

  final List<Map<String, String>> popularBuses = [
    {
      "name": "IntrCity SmartBus",
      "time": "06:30 AM",
      "price": "₹850",
      "type": "AC Sleeper",
      "rating": "4.5",
      "seats": "12",
    },
    {
      "name": "Orange Travels",
      "time": "09:15 AM",
      "price": "₹650",
      "type": "AC Semi-Sleeper",
      "rating": "4.3",
      "seats": "8",
    },
  ];

  // ─────────────────────────────────────────────────────────────────────────
  // SEARCH
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> _searchBuses() async {
    setState(() {
      isSearching = true;
      searchResults = [];
    });

    try {
      final allSchedules = List<Map<String, dynamic>>.from(
        await ApiService.getSchedules(),
      );

      final travelDate =
          '${selectedDate.year}-'
          '${selectedDate.month.toString().padLeft(2, '0')}-'
          '${selectedDate.day.toString().padLeft(2, '0')}';

      print('🔍 Searching: $selectedFromCity → $selectedToCity on $travelDate');
      print('🔍 Total schedules fetched: ${allSchedules.length}');

      final filtered = allSchedules.where((s) {
        final src = (s['source'] ?? '').toString().toLowerCase().trim();
        final dst = (s['destination'] ?? '').toString().toLowerCase().trim();
        final rawDate = (s['travel_date'] ?? '').toString();
        final String date;
        if (rawDate.contains('T')) {
          final utc = DateTime.tryParse(rawDate);
          final ist = utc?.add(const Duration(hours: 5, minutes: 30));
          date = ist != null
              ? '${ist.year}-${ist.month.toString().padLeft(2, '0')}-${ist.day.toString().padLeft(2, '0')}'
              : rawDate.split('T')[0];
        } else {
          date = rawDate.trim();
        }
        return src == selectedFromCity.toLowerCase().trim() &&
            dst == selectedToCity.toLowerCase().trim() &&
            date == travelDate;
      }).toList();

      print('✅ Filtered results: ${filtered.length}');

      final mapped = filtered.map((s) {
        final rawPrice = s['base_price'];
        final double price = rawPrice != null
            ? (double.tryParse(rawPrice.toString()) ?? 0)
            : 0;

        return {
          'id': s['id']?.toString() ?? '',
          'name': s['bus_name'] ?? 'Unknown Bus',
          'operator': s['bus_name'] ?? 'Unknown',
          'departureTime': s['departure_time'] ?? '',
          'arrivalTime': s['arrival_time'] ?? '',
          'duration': _calculateDuration(
            s['departure_time']?.toString(),
            s['arrival_time']?.toString(),
          ),
          'price': price.toInt(),
          'type': s['bus_type'] ?? 'AC Seater',
          'rating': double.tryParse(s['rating']?.toString() ?? '') ?? 4.0,
          'totalSeats': int.tryParse(s['total_seats']?.toString() ?? '') ?? 40,
          'availableSeats':
              int.tryParse(s['available_seats']?.toString() ?? '') ?? 20,
          'amenities': _parseAmenities(s['amenities']),
          'boardingPoints': _parseList(s['boarding_points']),
          'droppingPoints': _parseList(s['dropping_points']),
          'status': s['status'] ?? 'On Time',
          'travel_date': travelDate,
          'driverName': s['driver_name']?.toString() ?? '',
          'driverContact': s['driver_contact']?.toString() ?? '',
        };
      }).toList();

      if (mounted) {
        setState(() {
          searchResults = mapped;
          isSearching = false;
        });
        if (mapped.isEmpty) _showNoResultsSnack();
      }
    } catch (e) {
      print('❌ Search error: $e');
      if (mounted) {
        setState(() => isSearching = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  String _calculateDuration(String? dep, String? arr) {
    if (dep == null || arr == null) return '—';
    try {
      final depTime = _parseTime(dep);
      var arrTime = _parseTime(arr);
      if (arrTime.isBefore(depTime)) {
        arrTime = arrTime.add(const Duration(hours: 24));
      }
      final diff = arrTime.difference(depTime);
      final h = diff.inHours;
      final m = diff.inMinutes % 60;
      return '${h}h ${m.toString().padLeft(2, '0')}m';
    } catch (_) {
      return '—';
    }
  }

  DateTime _parseTime(String raw) {
    final s = raw.trim().toUpperCase();
    final isPM = s.contains('PM');
    final isAM = s.contains('AM');
    final timePart = s.replaceAll('AM', '').replaceAll('PM', '').trim();
    final parts = timePart.split(':');
    int hour = int.parse(parts[0]);
    final int minute = int.parse(parts[1]);
    if (isPM && hour != 12) hour += 12;
    if (isAM && hour == 12) hour = 0;
    return DateTime(2000, 1, 1, hour, minute);
  }

  List<String> _parseAmenities(dynamic raw) {
    if (raw == null) return ['WiFi', 'Charging Point'];
    if (raw is List) return List<String>.from(raw);
    return raw.toString().split(',').map((e) => e.trim()).toList();
  }

  List<String> _parseList(dynamic raw) {
    if (raw == null) return [];
    if (raw is List) return List<String>.from(raw);
    return raw.toString().split(',').map((e) => e.trim()).toList();
  }

  void _showNoResultsSnack() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'No buses found from $selectedFromCity to $selectedToCity on '
          '${_formatDate(selectedDate)}',
        ),
        backgroundColor: const Color(0xFF1E3A5F),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            _buildCleanHeader(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    _buildSearchCard(context),

                    if (isSearching) ...[
                      const SizedBox(height: 32),
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Column(
                            children: [
                              CircularProgressIndicator(
                                color: Color(0xFF1E3A5F),
                              ),
                              SizedBox(height: 16),
                              Text(
                                'Searching for buses…',
                                style: TextStyle(color: Color(0xFF64748B)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ] else if (searchResults.isNotEmpty) ...[
                      const SizedBox(height: 32),
                      _buildSectionHeader(
                        'Available Buses (${searchResults.length} found)',
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          '$selectedFromCity → $selectedToCity  •  ${_formatDate(selectedDate)}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildSearchResultsList(),
                      const SizedBox(height: 32),
                    ],

                    const SizedBox(height: 32),
                    _buildSectionHeader("Popular Routes"),
                    const SizedBox(height: 16),
                    _buildBusList(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // HEADER
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildCleanHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF1E3A5F),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.directions_bus_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ShubhYatra',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                Text(
                  'Welcome, $fullName',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Stack(
              children: [
                const Icon(
                  Icons.notifications_outlined,
                  color: Color(0xFF64748B),
                  size: 24,
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEF4444),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    const NotificationsScreen(firebaseUid: ''),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.account_circle_outlined,
              color: Color(0xFF64748B),
              size: 24,
            ),
            onPressed: _showProfileSheet,
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // SEARCH CARD
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildSearchCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Book Your Journey',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 20),
            _buildLocationField(
              'From',
              selectedFromCity,
              Icons.trip_origin,
              const Color(0xFF3B82F6),
              () => _showCityPicker(true),
            ),
            const SizedBox(height: 8),
            Center(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    final tmp = selectedFromCity;
                    selectedFromCity = selectedToCity;
                    selectedToCity = tmp;
                    searchResults = [];
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E3A5F).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.swap_vert_rounded,
                    color: Color(0xFF1E3A5F),
                    size: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            _buildLocationField(
              'To',
              selectedToCity,
              Icons.location_on,
              const Color(0xFFEF4444),
              () => _showCityPicker(false),
            ),
            const SizedBox(height: 16),
            _buildDateField(),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A5F),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                onPressed: isSearching ? null : _searchBuses,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isSearching)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    else
                      const Icon(Icons.search, color: Colors.white, size: 20),
                    const SizedBox(width: 10),
                    Text(
                      isSearching ? 'Searching…' : 'Search Buses',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationField(
    String label,
    String value,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Color(0xFF94A3B8),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateField() {
    return InkWell(
      onTap: _showDatePicker,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.calendar_today_rounded,
                color: Color(0xFF10B981),
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Journey Date',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatDate(selectedDate),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Color(0xFF94A3B8),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF0F172A),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // SEARCH RESULTS
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildSearchResultsList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: searchResults.length,
      itemBuilder: (context, index) =>
          _buildSearchResultCard(searchResults[index]),
    );
  }

  Widget _buildSearchResultCard(Map<String, dynamic> bus) {
    final int availableSeats = bus['availableSeats'] as int? ?? 0;
    final bool lowSeats = availableSeats < 10;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SeatSelectionScreen(
                bus: bus,
                fromCity: selectedFromCity,
                toCity: selectedToCity,
                journeyDate: selectedDate,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bus['name'] ?? 'Unknown Bus',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF3B82F6,
                                  ).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  bus['type'] ?? 'AC Seater',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF3B82F6),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: Colors.orange[400],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${bus['rating'] ?? 4.0}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '₹${bus['price'] ?? 0}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const Text(
                          'per seat',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bus['departureTime'] ?? '—',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            selectedFromCity,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: Color(0xFF94A3B8),
                          size: 20,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          bus['duration'] ?? '—',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            bus['arrivalTime'] ?? '—',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            selectedToCity,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if ((bus['status'] ?? 'On Time') != 'On Time')
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Delayed',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFF59E0B),
                          ),
                        ),
                      ),
                    Icon(
                      Icons.airline_seat_recline_normal,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$availableSeats seats available',
                      style: TextStyle(
                        fontSize: 13,
                        color: lowSeats
                            ? const Color(0xFFEF4444)
                            : const Color(0xFF10B981),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Select Seats',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF3B82F6),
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
  }

  // ─────────────────────────────────────────────────────────────────────────
  // POPULAR BUSES
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildBusList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: popularBuses.length,
      itemBuilder: (context, index) => _buildBusCard(popularBuses[index]),
    );
  }

  Widget _buildBusCard(Map<String, String> bus) {
    Map<String, dynamic> toFullBus() => {
      'id': 'BUS_${bus['name']!.replaceAll(' ', '_')}',
      'name': bus['name']!,
      'operator': bus['name']!.split(' ')[0],
      'departureTime': bus['time']!,
      'arrivalTime': _calculateArrivalTime(bus['time']!),
      'duration': '3h 45m',
      'price': int.parse(bus['price']!.replaceAll('₹', '').replaceAll(',', '')),
      'type': bus['type']!,
      'rating': double.parse(bus['rating']!),
      'totalSeats': 40,
      'availableSeats': int.parse(bus['seats']!),
      'amenities': ['WiFi', 'Charging Point', 'Water Bottle'],
      'boardingPoints': ['Dadar', 'Thane', 'Kurla'],
      'droppingPoints': ['Wakad', 'Hinjewadi', 'Shivaji Nagar'],
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SeatSelectionScreen(
                bus: toFullBus(),
                fromCity: selectedFromCity,
                toCity: selectedToCity,
                journeyDate: selectedDate,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bus['name']!,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF3B82F6,
                            ).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            bus['type']!,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF3B82F6),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        bus['price']!,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'per seat',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildBusInfo(Icons.access_time_rounded, bus['time']!),
                  const SizedBox(width: 20),
                  _buildBusInfo(Icons.star_rounded, bus['rating']!),
                  const SizedBox(width: 20),
                  _buildBusInfo(
                    Icons.airline_seat_recline_normal,
                    '${bus['seats']} seats',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SeatSelectionScreen(
                        bus: toFullBus(),
                        fromCity: selectedFromCity,
                        toCity: selectedToCity,
                        journeyDate: selectedDate,
                      ),
                    ),
                  ),
                  child: const Text(
                    'View Seats',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _calculateArrivalTime(String departureTime) {
    final hour = int.parse(departureTime.split(':')[0]);
    final isPM = departureTime.contains('PM');
    var newHour = hour + 4;
    if (isPM && newHour > 12) {
      newHour = newHour - 12;
      return '$newHour:${departureTime.split(':')[1]}';
    }
    return '$newHour:${departureTime.split(':')[1]}';
  }

  Widget _buildBusInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF64748B)),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // PICKERS
  // ─────────────────────────────────────────────────────────────────────────

  void _showCityPicker(bool isFromCity) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color:
                          (isFromCity
                                  ? const Color(0xFF3B82F6)
                                  : const Color(0xFFEF4444))
                              .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isFromCity ? Icons.trip_origin : Icons.location_on,
                      color: isFromCity
                          ? const Color(0xFF3B82F6)
                          : const Color(0xFFEF4444),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    isFromCity ? 'Select Departure' : 'Select Destination',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: indianCities.length,
                itemBuilder: (context, index) {
                  final city = indianCities[index];
                  final isSelected = isFromCity
                      ? city == selectedFromCity
                      : city == selectedToCity;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 4,
                    ),
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF3B82F6).withValues(alpha: 0.1)
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.location_city_rounded,
                        color: isSelected
                            ? const Color(0xFF3B82F6)
                            : const Color(0xFF64748B),
                        size: 20,
                      ),
                    ),
                    title: Text(
                      city,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                        color: isSelected
                            ? const Color(0xFF0F172A)
                            : const Color(0xFF374151),
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_circle,
                            color: Color(0xFF3B82F6),
                            size: 22,
                          )
                        : null,
                    onTap: () {
                      setState(() {
                        if (isFromCity) {
                          selectedFromCity = city;
                        } else {
                          selectedToCity = city;
                        }
                        searchResults = [];
                      });
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDatePicker() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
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
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        searchResults = [];
      });
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // ─────────────────────────────────────────────────────────────────────────
  // PROFILE SHEET
  // ─────────────────────────────────────────────────────────────────────────

  void _showProfileSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 24),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            CircleAvatar(
              radius: 40,
              backgroundColor: const Color(0xFF1E3A5F),
              child: Text(
                fullName[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              fullName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              email,
              style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 24),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // ── Edit Profile ──────────────────────────────────────
                  _buildProfileOption(
                    Icons.person_outline,
                    'Edit Profile',
                    () async {
                      Navigator.pop(context);
                      final updatedProfile =
                          await Navigator.push<Map<String, dynamic>>(
                            this.context,
                            MaterialPageRoute(
                              builder: (context) => profile_option_screen(
                                firebaseUid: _firebaseUid, // ← fixed
                                firstName: firstName,
                                middleName: middleName,
                                lastName: lastName,
                                phoneNumber: phoneNumber,
                                email: email,
                                gender: gender,
                                password: password,
                              ),
                            ),
                          );
                      if (updatedProfile != null) {
                        setState(() {
                          firstName = updatedProfile['firstName'] as String;
                          middleName = updatedProfile['middleName'] as String;
                          lastName = updatedProfile['lastName'] as String;
                          phoneNumber = updatedProfile['phoneNumber'] as String;
                          email = updatedProfile['email'] as String;
                          gender = updatedProfile['gender'] as String;
                          password = updatedProfile['password'] as String;
                        });
                      }
                    },
                  ),

                  // ── Booking History ───────────────────────────────────
                  _buildProfileOption(
                    Icons.history_rounded,
                    'Booking History',
                    () {
                      Navigator.pop(context);
                      Navigator.push(
                        this.context,
                        MaterialPageRoute(
                          builder: (context) => BookingHistoryScreen(
                            firebaseUid: _firebaseUid, // ← fixed
                          ),
                        ),
                      );
                    },
                  ),

                  // ── Payment Methods ───────────────────────────────────
                  _buildProfileOption(
                    Icons.payment_rounded,
                    'Payment Methods',
                    () {
                      Navigator.pop(context);
                      Navigator.push(
                        this.context,
                        MaterialPageRoute(
                          builder: (context) => const PaymentMethodsScreen(),
                        ),
                      );
                    },
                  ),

                  // ── Help & Support ────────────────────────────────────
                  _buildProfileOption(Icons.help_outline, 'Help & Support', () {
                    Navigator.pop(context);
                    Navigator.push(
                      this.context,
                      MaterialPageRoute(
                        builder: (context) => const HelpSupportScreen(),
                      ),
                    );
                  }),

                  const SizedBox(height: 8),

                  // ── Logout ────────────────────────────────────────────
                  _buildProfileOption(Icons.logout_rounded, 'Logout', () {
                    Navigator.pop(context);
                    Navigator.of(this.context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                      (route) => false,
                    );
                  }, isDestructive: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileOption(
    IconData icon,
    String title,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color:
              (isDestructive
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF3B82F6))
                  .withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: isDestructive
              ? const Color(0xFFEF4444)
              : const Color(0xFF3B82F6),
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: isDestructive
              ? const Color(0xFFEF4444)
              : const Color(0xFF0F172A),
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios_rounded,
        size: 16,
        color: Colors.grey[400],
      ),
      onTap: onTap,
    );
  }
}
