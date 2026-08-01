import 'package:flutter/material.dart';
import 'payment_screen.dart';
import 'services/api_service.dart';

class SeatSelectionScreen extends StatefulWidget {
  final Map<String, dynamic> bus;
  final String fromCity;
  final String toCity;
  final DateTime journeyDate;

  const SeatSelectionScreen({
    super.key,
    required this.bus,
    required this.fromCity,
    required this.toCity,
    required this.journeyDate,
  });

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  final Set<int> selectedSeats = {};

  // ── No hardcoded booked seats — loaded from DB ──────────────────────────
  Set<int> bookedSeats = {};
  bool _isLoadingSeats = true;

  String selectedBoardingPoint = '';
  String selectedDroppingPoint = '';

  // ── Hardcoded boarding & dropping points for every city ─────────────────
  final Map<String, List<String>> _boardingPoints = {
    'Mumbai': [
      'Dadar Bus Stand',
      'Borivali Station',
      'Kurla Terminal',
      'Thane Bus Depot',
      'Andheri East',
    ],
    'Pune': [
      'Pune Station',
      'Shivajinagar',
      'Wakad Phata',
      'Hinjewadi',
      'Swargate',
    ],
    'Delhi': [
      'Kashmere Gate ISBT',
      'Anand Vihar ISBT',
      'Sarai Kale Khan',
      'Dhaula Kuan',
      'Nehru Place',
    ],
    'Bangalore': [
      'Majestic Bus Stand',
      'Silk Board',
      'Electronic City',
      'Hebbal',
      'Whitefield',
    ],
    'Chennai': [
      'CMBT Koyambedu',
      'Tambaram',
      'Guindy',
      'Vadapalani',
      'Anna Nagar',
    ],
    'Hyderabad': [
      'Mahatma Gandhi Bus Station',
      'Uppal',
      'Dilsukhnagar',
      'Ameerpet',
      'Secunderabad',
    ],
    'Kolkata': [
      'Esplanade Bus Terminus',
      'Howrah Station',
      'Salt Lake Sector V',
      'Ultadanga',
      'Park Street',
    ],
    'Ahmedabad': [
      'Geeta Mandir Bus Stand',
      'Paldi',
      'Naroda',
      'Satellite Road',
      'Maninagar',
    ],
    'Jaipur': [
      'Sindhi Camp Bus Stand',
      'Narayan Singh Circle',
      'Ajmer Road',
      'Sodala',
      'Mansarovar',
    ],
    'Surat': [
      'Surat Central Bus Terminal',
      'Udhna',
      'Katargam',
      'Varachha Road',
      'Althan',
    ],
    'Lucknow': [
      'Alambagh Bus Stand',
      'Charbagh Station',
      'Hazratganj',
      'Gomti Nagar',
      'Chinhat',
    ],
    'Kanpur': [
      'Kanpur Central',
      'Jhakarkati Bus Stand',
      'Naveen Market',
      'Kidwai Nagar',
      'Kalyanpur',
    ],
    'Nagpur': [
      'Nagpur Central Bus Stand',
      'Sitabuldi',
      'Dharampeth',
      'Wardha Road',
      'Hingna',
    ],
    'Indore': [
      'Sarwate Bus Stand',
      'Gangwal Bus Stand',
      'Vijay Nagar',
      'Palasia',
      'LIG Square',
    ],
    'Thane': [
      'Thane Bus Depot',
      'Kalwa',
      'Wagle Estate',
      'Majiwada',
      'Manpada',
    ],
    'Bhopal': [
      'Hamidia Bus Stand',
      'ISBT Bhopal',
      'MP Nagar',
      'Bittan Market',
      'Arera Colony',
    ],
    'Visakhapatnam': [
      'RTC Complex',
      'Gajuwaka',
      'Mvp Colony',
      'Steel Plant Area',
      'Pendurthi',
    ],
    'Patna': [
      'Patna Junction Bus Stand',
      'Mithapur Bus Stand',
      'Gandhi Maidan',
      'Kankarbagh',
      'Bailey Road',
    ],
    'Vadodara': [
      'Sayajigunj Bus Stand',
      'Alkapuri',
      'Manjalpur',
      'Waghodia Road',
      'Race Course',
    ],
    'Ghaziabad': [
      'Ghaziabad Bus Stand',
      'Vaishali',
      'Kaushambi',
      'Raj Nagar',
      'Mohan Nagar',
    ],
    'Ludhiana': [
      'Ludhiana Bus Stand',
      'Civil Lines',
      'Ferozepur Road',
      'Dugri',
      'BRS Nagar',
    ],
    'Agra': [
      'Idgah Bus Stand',
      'Agra Fort',
      'Sikandra',
      'Fatehabad Road',
      'Kamla Nagar',
    ],
    'Nashik': [
      'Nashik Central Bus Stand',
      'Mahamarg Bus Stand',
      'Gangapur Road',
      'Satpur',
      'Cidco',
    ],
    'Faridabad': [
      'Faridabad Bus Stand',
      'NIT Faridabad',
      'Ballabhgarh',
      'Old Faridabad',
      'Sector 37',
    ],
    'Meerut': [
      'Meerut Bus Stand',
      'Modipuram',
      'Shastri Nagar',
      'Hapur Road',
      'Pallavpuram',
    ],
    'Rajkot': [
      'Rajkot Central Bus Stand',
      'Saurashtra University',
      'Kalawad Road',
      'Gondal Road',
      '150 Ft Ring Road',
    ],
    'Varanasi': [
      'Varanasi Cantt',
      'Lanka Bus Stop',
      'BHU Gate',
      'Godowlia',
      'Sarnath',
    ],
    'Srinagar': [
      'Batmaloo Bus Stand',
      'Lal Chowk',
      'Dalgate',
      'Soura',
      'Bemina',
    ],
    'Aurangabad': [
      'Central Bus Stand Aurangabad',
      'Cidco Bus Stand',
      'Osmanpura',
      'Garkheda',
      'Waluj',
    ],
    'Dhanbad': ['Dhanbad Bus Stand', 'Jharia', 'Katras', 'Sindri', 'Baghmara'],
    'Amritsar': [
      'Amritsar Bus Stand',
      'Golden Temple',
      'Ranjit Avenue',
      'GT Road',
      'Chheharta',
    ],
    'Navi Mumbai': [
      'Vashi Bus Terminal',
      'Nerul',
      'Panvel Bus Stand',
      'Kharghar',
      'Belapur',
    ],
    'Allahabad': [
      'Zero Road Bus Stand',
      'Civil Lines',
      'Naini',
      'Prayagraj Junction',
      'Phaphamau',
    ],
    'Prayagraj': [
      'Prayagraj Bus Stand',
      'Civil Lines',
      'Naini',
      'Zero Road',
      'Phaphamau',
    ],
    'Ranchi': [
      'Ranchi Bus Stand',
      'Kanke Road',
      'Doranda',
      'Lalpur',
      'Ratu Road',
    ],
    'Howrah': ['Howrah Bus Stand', 'Shibpur', 'Bally', 'Liluah', 'Santragachi'],
    'Coimbatore': [
      'Gandhipuram Bus Stand',
      'Ukkadam',
      'Singanallur',
      'Peelamedu',
      'Rs Puram',
    ],
    'Jabalpur': [
      'Jabalpur Bus Stand',
      'Gorakhpur Chowk',
      'Napier Town',
      'Wright Town',
      'Adhartal',
    ],
    'Gwalior': [
      'Gwalior Bus Stand',
      'Lashkar',
      'Morar',
      'City Centre',
      'Thatipur',
    ],
    'Vijayawada': [
      'Pandit Nehru Bus Station',
      'Benz Circle',
      'MG Road',
      'Governorpet',
      'Gunadala',
    ],
    'Jodhpur': [
      'Jodhpur Central Bus Stand',
      'Paota',
      'Ratanada',
      'Shastri Nagar',
      'Sardarpura',
    ],
    'Madurai': [
      'Mattuthavani Bus Stand',
      'Periyar Bus Stand',
      'Anna Nagar',
      'KK Nagar',
      'Tallakulam',
    ],
    'Raipur': [
      'Raipur Bus Stand',
      'Pandri',
      'Tatibandh',
      'Shankar Nagar',
      'Avanti Vihar',
    ],
    'Kota': [
      'Kota Bus Stand',
      'Gumanpura',
      'Talwandi',
      'Vigyan Nagar',
      'Rangbari',
    ],
  };

  final Map<String, List<String>> _droppingPoints = {
    'Mumbai': [
      'Dadar Bus Stand',
      'Borivali Station',
      'Kurla Terminal',
      'Thane Bus Depot',
      'Andheri East',
    ],
    'Pune': [
      'Pune Station',
      'Shivajinagar',
      'Wakad Phata',
      'Hinjewadi',
      'Swargate',
    ],
    'Delhi': [
      'Kashmere Gate ISBT',
      'Anand Vihar ISBT',
      'Sarai Kale Khan',
      'Dhaula Kuan',
      'Nehru Place',
    ],
    'Bangalore': [
      'Majestic Bus Stand',
      'Silk Board',
      'Electronic City',
      'Hebbal',
      'Whitefield',
    ],
    'Chennai': [
      'CMBT Koyambedu',
      'Tambaram',
      'Guindy',
      'Vadapalani',
      'Anna Nagar',
    ],
    'Hyderabad': [
      'Mahatma Gandhi Bus Station',
      'Uppal',
      'Dilsukhnagar',
      'Ameerpet',
      'Secunderabad',
    ],
    'Kolkata': [
      'Esplanade Bus Terminus',
      'Howrah Station',
      'Salt Lake Sector V',
      'Ultadanga',
      'Park Street',
    ],
    'Ahmedabad': [
      'Geeta Mandir Bus Stand',
      'Paldi',
      'Naroda',
      'Satellite Road',
      'Maninagar',
    ],
    'Jaipur': [
      'Sindhi Camp Bus Stand',
      'Narayan Singh Circle',
      'Ajmer Road',
      'Sodala',
      'Mansarovar',
    ],
    'Surat': [
      'Surat Central Bus Terminal',
      'Udhna',
      'Katargam',
      'Varachha Road',
      'Althan',
    ],
    'Lucknow': [
      'Alambagh Bus Stand',
      'Charbagh Station',
      'Hazratganj',
      'Gomti Nagar',
      'Chinhat',
    ],
    'Kanpur': [
      'Kanpur Central',
      'Jhakarkati Bus Stand',
      'Naveen Market',
      'Kidwai Nagar',
      'Kalyanpur',
    ],
    'Nagpur': [
      'Nagpur Central Bus Stand',
      'Sitabuldi',
      'Dharampeth',
      'Wardha Road',
      'Hingna',
    ],
    'Indore': [
      'Sarwate Bus Stand',
      'Gangwal Bus Stand',
      'Vijay Nagar',
      'Palasia',
      'LIG Square',
    ],
    'Thane': [
      'Thane Bus Depot',
      'Kalwa',
      'Wagle Estate',
      'Majiwada',
      'Manpada',
    ],
    'Bhopal': [
      'Hamidia Bus Stand',
      'ISBT Bhopal',
      'MP Nagar',
      'Bittan Market',
      'Arera Colony',
    ],
    'Visakhapatnam': [
      'RTC Complex',
      'Gajuwaka',
      'Mvp Colony',
      'Steel Plant Area',
      'Pendurthi',
    ],
    'Patna': [
      'Patna Junction Bus Stand',
      'Mithapur Bus Stand',
      'Gandhi Maidan',
      'Kankarbagh',
      'Bailey Road',
    ],
    'Vadodara': [
      'Sayajigunj Bus Stand',
      'Alkapuri',
      'Manjalpur',
      'Waghodia Road',
      'Race Course',
    ],
    'Ghaziabad': [
      'Ghaziabad Bus Stand',
      'Vaishali',
      'Kaushambi',
      'Raj Nagar',
      'Mohan Nagar',
    ],
    'Ludhiana': [
      'Ludhiana Bus Stand',
      'Civil Lines',
      'Ferozepur Road',
      'Dugri',
      'BRS Nagar',
    ],
    'Agra': [
      'Idgah Bus Stand',
      'Agra Fort',
      'Sikandra',
      'Fatehabad Road',
      'Kamla Nagar',
    ],
    'Nashik': [
      'Nashik Central Bus Stand',
      'Mahamarg Bus Stand',
      'Gangapur Road',
      'Satpur',
      'Cidco',
    ],
    'Faridabad': [
      'Faridabad Bus Stand',
      'NIT Faridabad',
      'Ballabhgarh',
      'Old Faridabad',
      'Sector 37',
    ],
    'Meerut': [
      'Meerut Bus Stand',
      'Modipuram',
      'Shastri Nagar',
      'Hapur Road',
      'Pallavpuram',
    ],
    'Rajkot': [
      'Rajkot Central Bus Stand',
      'Saurashtra University',
      'Kalawad Road',
      'Gondal Road',
      '150 Ft Ring Road',
    ],
    'Varanasi': [
      'Varanasi Cantt',
      'Lanka Bus Stop',
      'BHU Gate',
      'Godowlia',
      'Sarnath',
    ],
    'Srinagar': [
      'Batmaloo Bus Stand',
      'Lal Chowk',
      'Dalgate',
      'Soura',
      'Bemina',
    ],
    'Aurangabad': [
      'Central Bus Stand Aurangabad',
      'Cidco Bus Stand',
      'Osmanpura',
      'Garkheda',
      'Waluj',
    ],
    'Dhanbad': ['Dhanbad Bus Stand', 'Jharia', 'Katras', 'Sindri', 'Baghmara'],
    'Amritsar': [
      'Amritsar Bus Stand',
      'Golden Temple',
      'Ranjit Avenue',
      'GT Road',
      'Chheharta',
    ],
    'Navi Mumbai': [
      'Vashi Bus Terminal',
      'Nerul',
      'Panvel Bus Stand',
      'Kharghar',
      'Belapur',
    ],
    'Allahabad': [
      'Zero Road Bus Stand',
      'Civil Lines',
      'Naini',
      'Prayagraj Junction',
      'Phaphamau',
    ],
    'Prayagraj': [
      'Prayagraj Bus Stand',
      'Civil Lines',
      'Naini',
      'Zero Road',
      'Phaphamau',
    ],
    'Ranchi': [
      'Ranchi Bus Stand',
      'Kanke Road',
      'Doranda',
      'Lalpur',
      'Ratu Road',
    ],
    'Howrah': ['Howrah Bus Stand', 'Shibpur', 'Bally', 'Liluah', 'Santragachi'],
    'Coimbatore': [
      'Gandhipuram Bus Stand',
      'Ukkadam',
      'Singanallur',
      'Peelamedu',
      'Rs Puram',
    ],
    'Jabalpur': [
      'Jabalpur Bus Stand',
      'Gorakhpur Chowk',
      'Napier Town',
      'Wright Town',
      'Adhartal',
    ],
    'Gwalior': [
      'Gwalior Bus Stand',
      'Lashkar',
      'Morar',
      'City Centre',
      'Thatipur',
    ],
    'Vijayawada': [
      'Pandit Nehru Bus Station',
      'Benz Circle',
      'MG Road',
      'Governorpet',
      'Gunadala',
    ],
    'Jodhpur': [
      'Jodhpur Central Bus Stand',
      'Paota',
      'Ratanada',
      'Shastri Nagar',
      'Sardarpura',
    ],
    'Madurai': [
      'Mattuthavani Bus Stand',
      'Periyar Bus Stand',
      'Anna Nagar',
      'KK Nagar',
      'Tallakulam',
    ],
    'Raipur': [
      'Raipur Bus Stand',
      'Pandri',
      'Tatibandh',
      'Shankar Nagar',
      'Avanti Vihar',
    ],
    'Kota': [
      'Kota Bus Stand',
      'Gumanpura',
      'Talwandi',
      'Vigyan Nagar',
      'Rangbari',
    ],
  };

  @override
  void initState() {
    super.initState();

    final boardingList =
        _boardingPoints[widget.fromCity] ??
        (widget.bus['boardingPoints'] as List<String>? ?? ['Main Bus Stand']);
    final droppingList =
        _droppingPoints[widget.toCity] ??
        (widget.bus['droppingPoints'] as List<String>? ?? ['Main Bus Stand']);

    selectedBoardingPoint = boardingList.first;
    selectedDroppingPoint = droppingList.first;

    _loadBookedSeats();
  }

  /// Fetches booked seats for this bus schedule from the backend
  Future<void> _loadBookedSeats() async {
    final scheduleId = widget.bus['id']?.toString() ?? '';
    print("🔍 Fetching booked seats for scheduleId: $scheduleId"); // 👈
    if (scheduleId.isEmpty) {
      setState(() => _isLoadingSeats = false);
      return;
    }
    final seats = await ApiService.getBookedSeats(scheduleId);
    print("✅ Booked seats received: $seats"); // 👈
    if (mounted) {
      setState(() {
        bookedSeats = seats;
        _isLoadingSeats = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalSeats = widget.bus['totalSeats'] as int;
    final seatsPerRow = widget.bus['type'] == 'AC Sleeper' ? 4 : 5;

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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.bus['name'],
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            Text(
              '${widget.fromCity} → ${widget.toCity}',
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE2E8F0)),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBusInfo(),
                  _buildSeatLegend(),

                  // ── Show loader while fetching booked seats ──────────────
                  _isLoadingSeats
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Center(
                            child: Column(
                              children: [
                                CircularProgressIndicator(
                                  color: Color(0xFF1E3A5F),
                                  strokeWidth: 2.5,
                                ),
                                SizedBox(height: 14),
                                Text(
                                  'Loading seat availability...',
                                  style: TextStyle(
                                    color: Color(0xFF64748B),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : _buildSeatLayout(totalSeats, seatsPerRow),

                  _buildBoardingDropping(),
                ],
              ),
            ),
          ),
          if (selectedSeats.isNotEmpty) _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildBusInfo() {
    final driverName = widget.bus['driverName']?.toString() ?? '';
    final driverContact = widget.bus['driverContact']?.toString() ?? '';

    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.white,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.directions_bus_rounded,
              color: Color(0xFF3B82F6),
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      widget.bus['departureTime'],
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: Color(0xFF94A3B8),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.bus['arrivalTime'],
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        widget.bus['duration'],
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: (widget.bus['amenities'] as List<String>)
                      .take(4)
                      .map((amenity) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Text(
                            amenity,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        );
                      })
                      .toList(),
                ),
                if (driverName.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E3A5F).withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFF1E3A5F).withValues(alpha: 0.15),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.person_rounded,
                          size: 15,
                          color: Color(0xFF1E3A5F),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            driverName,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ),
                        if (driverContact.isNotEmpty) ...[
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
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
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

  Widget _buildSeatLegend() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildLegendItem(
            'Available',
            const Color(0xFFE2E8F0),
            const Color(0xFF64748B),
          ),
          _buildLegendItem('Selected', const Color(0xFF3B82F6), Colors.white),
          _buildLegendItem('Booked', const Color(0xFF94A3B8), Colors.white),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color bgColor, Color textColor) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Center(
            child: Icon(Icons.event_seat_rounded, color: textColor, size: 18),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSeatLayout(int totalSeats, int seatsPerRow) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          // ── Available seats count chip ─────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${totalSeats - bookedSeats.length} seats available',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF10B981),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E3A5F).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.person, color: Color(0xFF1E3A5F), size: 16),
                    SizedBox(width: 6),
                    Text(
                      'Driver',
                      style: TextStyle(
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
          const SizedBox(height: 24),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: seatsPerRow,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1,
            ),
            itemCount: totalSeats,
            itemBuilder: (context, index) {
              final seatNumber = index + 1;
              final isBooked = bookedSeats.contains(seatNumber);
              final isSelected = selectedSeats.contains(seatNumber);
              return _buildSeat(seatNumber, isBooked, isSelected);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSeat(int seatNumber, bool isBooked, bool isSelected) {
    Color bgColor;
    Color textColor;

    if (isBooked) {
      bgColor = const Color(0xFF94A3B8);
      textColor = Colors.white;
    } else if (isSelected) {
      bgColor = const Color(0xFF3B82F6);
      textColor = Colors.white;
    } else {
      bgColor = const Color(0xFFE2E8F0);
      textColor = const Color(0xFF64748B);
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isBooked
            ? null
            : () {
                setState(() {
                  if (isSelected) {
                    selectedSeats.remove(seatNumber);
                  } else {
                    selectedSeats.add(seatNumber);
                  }
                });
              },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF3B82F6)
                  : const Color(0xFFE2E8F0),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.event_seat_rounded, color: textColor, size: 20),
              const SizedBox(height: 4),
              Text(
                seatNumber.toString(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBoardingDropping() {
    final boardingList =
        _boardingPoints[widget.fromCity] ??
        (widget.bus['boardingPoints'] as List<String>? ?? ['Main Bus Stand']);
    final droppingList =
        _droppingPoints[widget.toCity] ??
        (widget.bus['droppingPoints'] as List<String>? ?? ['Main Bus Stand']);

    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Boarding & Dropping Points',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Boarding Point',
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: selectedBoardingPoint,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
            items: boardingList.map((point) {
              return DropdownMenuItem(value: point, child: Text(point));
            }).toList(),
            onChanged: (value) {
              if (value != null) setState(() => selectedBoardingPoint = value);
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'Dropping Point',
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: selectedDroppingPoint,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
            items: droppingList.map((point) {
              return DropdownMenuItem(value: point, child: Text(point));
            }).toList(),
            onChanged: (value) {
              if (value != null) setState(() => selectedDroppingPoint = value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    final totalPrice = selectedSeats.length * (widget.bus['price'] as int);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${selectedSeats.length} Seat${selectedSeats.length > 1 ? 's' : ''} Selected',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹$totalPrice',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  _showBookingConfirmation(totalPrice);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A5F),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Proceed to Pay',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBookingConfirmation(int totalPrice) {
    final driverName = widget.bus['driverName']?.toString() ?? '';
    final driverContact = widget.bus['driverContact']?.toString() ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Confirm Booking',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildConfirmRow('Bus', widget.bus['name']),
            _buildConfirmRow('Route', '${widget.fromCity} → ${widget.toCity}'),
            _buildConfirmRow('Date', _formatDate(widget.journeyDate)),
            _buildConfirmRow('Seats', selectedSeats.join(', ')),
            _buildConfirmRow('Boarding', selectedBoardingPoint),
            _buildConfirmRow('Dropping', selectedDroppingPoint),
            if (driverName.isNotEmpty) _buildConfirmRow('Driver', driverName),
            if (driverContact.isNotEmpty)
              _buildConfirmRow('Driver Contact', driverContact),
            const Divider(height: 24),
            _buildConfirmRow('Total Amount', '₹$totalPrice', isBold: true),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PaymentScreen(
                    bookingDetails: {
                      'busId': widget.bus['id']?.toString() ?? 'BUS-NA',
                      'busName':
                          widget.bus['name']?.toString() ?? 'Bus Service',
                      'operator':
                          widget.bus['operator']?.toString() ?? 'ShubhYatra',
                      'busType': widget.bus['type']?.toString() ?? 'Standard',
                      'departureTime':
                          widget.bus['departureTime']?.toString() ?? '--:--',
                      'arrivalTime':
                          widget.bus['arrivalTime']?.toString() ?? '--:--',
                      'fromCity': widget.fromCity,
                      'toCity': widget.toCity,
                      'date': _formatDate(widget.journeyDate),
                      'seats': selectedSeats.join(', '),
                      'boarding': selectedBoardingPoint,
                      'dropping': selectedDroppingPoint,
                      'amount': totalPrice,
                      'driverName': driverName,
                      'driverContact': driverContact,
                    },
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E3A5F),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Confirm & Pay',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: const Color(0xFF64748B),
              fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: const Color(0xFF0F172A),
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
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
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
