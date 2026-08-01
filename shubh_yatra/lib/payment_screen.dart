import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'profile_option_screens.dart';
import 'services/api_service.dart';

class PaymentScreen extends StatefulWidget {
  final Map<String, dynamic> bookingDetails;

  const PaymentScreen({super.key, required this.bookingDetails});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String selectedPaymentMethod = 'UPI';
  final TextEditingController upiIdController = TextEditingController();
  final TextEditingController cardNumberController = TextEditingController();
  final TextEditingController cardNameController = TextEditingController();
  final TextEditingController expiryController = TextEditingController();
  final TextEditingController cvvController = TextEditingController();

  @override
  void dispose() {
    upiIdController.dispose();
    cardNumberController.dispose();
    cardNameController.dispose();
    expiryController.dispose();
    cvvController.dispose();
    super.dispose();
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
          'Payment',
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
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBookingSummary(),
                  const SizedBox(height: 24),
                  _buildPaymentMethods(),
                  const SizedBox(height: 24),
                  _buildPaymentForm(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildBookingSummary() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A5F), Color(0xFF2C5282)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E3A5F).withValues(alpha: 0.2),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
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
                    Text(
                      widget.bookingDetails['busName'] ?? '',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.bookingDetails['fromCity']} → ${widget.bookingDetails['toCity']}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 16),
          _buildSummaryRow('Date', widget.bookingDetails['date'] ?? '-'),
          const SizedBox(height: 8),
          _buildSummaryRow('Seats', widget.bookingDetails['seats'] ?? '-'),
          const SizedBox(height: 8),
          _buildSummaryRow(
            'Boarding',
            widget.bookingDetails['boarding'] ?? '-',
          ),
          const SizedBox(height: 8),
          _buildSummaryRow(
            'Dropping',
            widget.bookingDetails['dropping'] ?? '-',
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Amount',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              Text(
                '₹${widget.bookingDetails['amount']}',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Colors.white70),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethods() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select Payment Method',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 16),
          _buildPaymentMethodTile(
            'UPI',
            'Pay using UPI ID',
            Icons.account_balance_wallet_rounded,
            const Color(0xFF10B981),
          ),
          const SizedBox(height: 12),
          _buildPaymentMethodTile(
            'Card',
            'Debit / Credit Card',
            Icons.credit_card_rounded,
            const Color(0xFF3B82F6),
          ),
          const SizedBox(height: 12),
          _buildPaymentMethodTile(
            'Wallet',
            'Paytm, PhonePe, Google Pay',
            Icons.wallet_rounded,
            const Color(0xFFF59E0B),
          ),
          const SizedBox(height: 12),
          _buildPaymentMethodTile(
            'Net Banking',
            'All major banks',
            Icons.account_balance_rounded,
            const Color(0xFF8B5CF6),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodTile(
    String method,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    final isSelected = selectedPaymentMethod == method;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => selectedPaymentMethod = method),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : const Color(0xFFE2E8F0),
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? color : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? color : const Color(0xFFE2E8F0),
                    width: 2,
                  ),
                  color: isSelected ? color : Colors.transparent,
                ),
                child: isSelected
                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentForm() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter $selectedPaymentMethod Details',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 20),
            if (selectedPaymentMethod == 'UPI') _buildUPIForm(),
            if (selectedPaymentMethod == 'Card') _buildCardForm(),
            if (selectedPaymentMethod == 'Wallet') _buildWalletForm(),
            if (selectedPaymentMethod == 'Net Banking') _buildNetBankingForm(),
          ],
        ),
      ),
    );
  }

  Widget _buildUPIForm() {
    return Column(
      children: [
        TextField(
          controller: upiIdController,
          decoration: InputDecoration(
            labelText: 'UPI ID',
            hintText: 'example@upi',
            prefixIcon: const Icon(Icons.alternate_email),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF10B981), width: 2),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildQuickUPI('Google Pay'),
            const SizedBox(width: 12),
            _buildQuickUPI('PhonePe'),
            const SizedBox(width: 12),
            _buildQuickUPI('Paytm'),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickUPI(String name) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.payment, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF64748B),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardForm() {
    return Column(
      children: [
        TextField(
          controller: cardNumberController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Card Number',
            hintText: '1234 5678 9012 3456',
            prefixIcon: const Icon(Icons.credit_card),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: cardNameController,
          decoration: InputDecoration(
            labelText: 'Cardholder Name',
            hintText: 'John Doe',
            prefixIcon: const Icon(Icons.person_outline),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: expiryController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Expiry',
                  hintText: 'MM/YY',
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF3B82F6),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: cvvController,
                keyboardType: TextInputType.number,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'CVV',
                  hintText: '123',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF3B82F6),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWalletForm() {
    final wallets = [
      'Paytm',
      'PhonePe',
      'Google Pay',
      'Amazon Pay',
      'Mobikwik',
    ];
    return Column(
      children: wallets
          .map(
            (wallet) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet,
                    color: Color(0xFFF59E0B),
                  ),
                ),
                title: Text(
                  wallet,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0F172A),
                  ),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: Color(0xFF94A3B8),
                ),
                onTap: () {},
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildNetBankingForm() {
    final banks = [
      'SBI',
      'HDFC Bank',
      'ICICI Bank',
      'Axis Bank',
      'Kotak Mahindra',
    ];
    return Column(
      children: banks
          .map(
            (bank) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.account_balance,
                    color: Color(0xFF8B5CF6),
                  ),
                ),
                title: Text(
                  bank,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0F172A),
                  ),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: Color(0xFF94A3B8),
                ),
                onTap: () {},
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: _processPayment,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E3A5F),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_outline, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Text(
                  'Pay ₹${widget.bookingDetails['amount']}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // PAYMENT PROCESSING
  // ─────────────────────────────────────────────────────────────────────────

  void _processPayment() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Processing Payment...'),
              ],
            ),
          ),
        ),
      ),
    );

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pop(context);
      _saveBookingAndShowSuccess();
    });
  }

  Future<void> _saveBookingAndShowSuccess() async {
    // ── 1. Generate ticket ID ──────────────────────────────────────────────
    final ticketId =
        'ET${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final pnr =
        'PNR${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';

    final currentUser = FirebaseAuth.instance.currentUser;
    final firebaseUid =
        currentUser?.uid ?? widget.bookingDetails['firebase_uid'] ?? '';
    final userEmail =
        currentUser?.email ?? widget.bookingDetails['userEmail'] ?? '';
    final fullName =
        widget.bookingDetails['passengerName'] ?? userEmail.split('@').first;

    // ── 2. Full ticket object (for Booking History screen) ─────────────────
    final Map<String, dynamic> ticket = {
      'ticketId': ticketId,
      'pnr': pnr,
      'busId': widget.bookingDetails['busId']?.toString() ?? 'BUS-NA',
      'busName': widget.bookingDetails['busName']?.toString() ?? 'Bus Ticket',
      'operator': widget.bookingDetails['operator']?.toString() ?? 'ShubhYatra',
      'busType': widget.bookingDetails['busType']?.toString() ?? 'Standard',
      'route':
          '${widget.bookingDetails['fromCity'] ?? ''} → ${widget.bookingDetails['toCity'] ?? ''}',
      'fromCity': widget.bookingDetails['fromCity']?.toString() ?? '-',
      'toCity': widget.bookingDetails['toCity']?.toString() ?? '-',
      'departureTime':
          widget.bookingDetails['departureTime']?.toString() ?? '--:--',
      'arrivalTime':
          widget.bookingDetails['arrivalTime']?.toString() ?? '--:--',
      'date': widget.bookingDetails['date']?.toString() ?? '-',
      'seats': widget.bookingDetails['seats']?.toString() ?? '-',
      'seat_number': widget.bookingDetails['seats']?.toString() ?? '-',
      'boarding': widget.bookingDetails['boarding']?.toString() ?? '-',
      'dropping': widget.bookingDetails['dropping']?.toString() ?? '-',
      'paymentMethod': selectedPaymentMethod,
      'amount': widget.bookingDetails['amount']?.toString() ?? '0',
      'base_price':
          widget.bookingDetails['amount']
              ?.toString()
              .replaceAll('₹', '')
              .trim() ??
          '0',
      'status': 'Confirmed',
      'bookingTime': DateTime.now().toIso8601String(),
      'travel_date': widget.bookingDetails['date']?.toString() ?? '-',
      // User info
      'full_name': fullName,
      'userId': userEmail,
      'userEmail': userEmail,
      'firebase_uid': firebaseUid,
      // ✅ Driver details — passed from SeatSelectionScreen → PaymentScreen
      'driverName': widget.bookingDetails['driverName']?.toString() ?? '',
      'driverContact': widget.bookingDetails['driverContact']?.toString() ?? '',
    };

    // ── 3. Save locally → shows in Booking History immediately ────────────
    BookingTicketStore.addTicket(
      ticket.map((key, value) => MapEntry(key, value?.toString() ?? '')),
      uid: '',
    );

    // ── 4. Save to MySQL via backend API ──────────────────────────────────
    final Map<String, dynamic> apiPayload = {
      'firebase_uid': firebaseUid,
      'schedule_id':
          widget.bookingDetails['schedule_id'] ??
          widget.bookingDetails['busId'] ??
          0,
      'seat_number': widget.bookingDetails['seats']?.toString() ?? '',
      'full_name': fullName,
      'user_email': userEmail,
      'ticket_id': ticketId,
      'pnr': pnr,
      'source': widget.bookingDetails['fromCity'] ?? '',
      'destination': widget.bookingDetails['toCity'] ?? '',
      'travel_date': widget.bookingDetails['date'] ?? '',
      'boarding_point': widget.bookingDetails['boarding'] ?? '',
      'dropping_point': widget.bookingDetails['dropping'] ?? '',
      'departure_time': widget.bookingDetails['departureTime'] ?? '',
      'arrival_time': widget.bookingDetails['arrivalTime'] ?? '',
      'bus_name': widget.bookingDetails['busName'] ?? '',
      'bus_type': widget.bookingDetails['busType'] ?? 'Standard',
      'operator': widget.bookingDetails['operator'] ?? 'ShubhYatra',
      'base_price':
          widget.bookingDetails['amount']
              ?.toString()
              .replaceAll('₹', '')
              .trim() ??
          '0',
      'payment_method': selectedPaymentMethod,
      'status': 'Confirmed',
    };

    try {
      final success = await ApiService.createBooking(apiPayload);
      if (success) {
        if (kDebugMode) print('✅ Booking saved to MySQL successfully');
      } else {
        if (kDebugMode) print('⚠️ Backend returned false — check server logs');
      }
    } catch (e) {
      if (kDebugMode) print('❌ Backend error: $e');
    }

    // ── 5. Show success dialog ─────────────────────────────────────────────
    if (!mounted) return;
    _showSuccessDialog(ticketId);
  }

  void _showSuccessDialog(String ticketId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFF10B981),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 48),
            ),
            const SizedBox(height: 24),
            const Text(
              'Payment Successful!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Amount Paid: ₹${widget.bookingDetails['amount']}',
              style: const TextStyle(fontSize: 16, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 8),
            Text(
              'E-Ticket ID: $ticketId',
              style: const TextStyle(fontSize: 14, color: Color(0xFF1E3A5F)),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your e-ticket is saved in My Bookings',
              style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // close dialog
                Navigator.pop(context); // close payment
                Navigator.pop(context); // close seat selection
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Done',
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
    );
  }
}
