import 'package:flutter/material.dart';
import 'services/api_service.dart';

class AddEditBusScreen extends StatefulWidget {
  final Map<String, dynamic>? existingBus;

  const AddEditBusScreen({super.key, this.existingBus});

  @override
  State<AddEditBusScreen> createState() => _AddEditBusScreenState();
}

class _AddEditBusScreenState extends State<AddEditBusScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _vehicleController = TextEditingController();
  final _seatsController = TextEditingController();

  String _selectedType = 'AC Seater';
  bool _isLoading = false;
  bool get _isEdit => widget.existingBus != null;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  static const _busTypes = [
    _BusType(
      value: 'AC Seater',
      icon: Icons.event_seat_rounded,
      label: 'AC Seater',
      desc: 'Standard air-conditioned seating',
    ),
    _BusType(
      value: 'AC Sleeper',
      icon: Icons.airline_seat_flat_rounded,
      label: 'AC Sleeper',
      desc: 'Full sleeper berths with AC',
    ),
    _BusType(
      value: 'AC Semi',
      icon: Icons.airline_seat_recline_extra_rounded,
      label: 'AC Semi-Sleeper',
      desc: 'Semi-recline with air conditioning',
    ),
    _BusType(
      value: 'Luxury',
      icon: Icons.stars_rounded,
      label: 'Luxury AC',
      desc: 'Premium seats with amenities',
    ),
  ];

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
        );

    if (_isEdit) {
      final b = widget.existingBus!;
      _nameController.text =
          b['bus_name']?.toString() ?? b['name']?.toString() ?? '';
      _vehicleController.text =
          b['bus_number']?.toString() ?? b['vehicleNumber']?.toString() ?? '';
      _seatsController.text = (b['total_seats'] ?? b['seats'] ?? 40).toString();
      _selectedType =
          b['bus_type']?.toString() ?? b['type']?.toString() ?? 'AC Seater';
    } else {
      _seatsController.text = '40';
    }

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _nameController.dispose();
    _vehicleController.dispose();
    _seatsController.dispose();
    super.dispose();
  }

  // ✅ FIXED _submit — snackbar shown BEFORE pop, with error feedback
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final busName = _nameController.text.trim();
      final busNumber = _vehicleController.text.trim().toUpperCase();
      final busType = _selectedType;
      final totalSeats = int.tryParse(_seatsController.text.trim()) ?? 40;

      print(
        "📤 Submitting bus: $busName | $busNumber | $busType | $totalSeats",
      );

      bool success = false;

      if (_isEdit) {
        success = await ApiService.updateBus(
          busId: widget.existingBus!['id'].toString(),
          busName: busName,
          busNumber: busNumber,
          busType: busType,
          totalSeats: totalSeats,
        );
      } else {
        success = await ApiService.addBus(
          busName: busName,
          busNumber: busNumber,
          busType: busType,
          totalSeats: totalSeats,
        );
      }

      print("📥 API success: $success");

      if (!mounted) return;

      if (success) {
        // ✅ Show snackbar FIRST, then pop after short delay
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Text(
                  _isEdit
                      ? 'Bus updated successfully!'
                      : 'Bus added successfully!',
                ),
              ],
            ),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
        await Future.delayed(const Duration(milliseconds: 400));
        if (mounted) Navigator.pop(context, true); // ✅ pop AFTER snackbar
      } else {
        // ✅ Show failure message so you know it failed
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _isEdit
                        ? 'Failed to update bus. Check connection.'
                        : 'Failed to add bus. Check connection.',
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      print("❌ Exception in _submit: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(child: Text('Error: $e')),
              ],
            ),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F9),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: const Color(0xFF1E3A5F),
            foregroundColor: Colors.white,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1A3354), Color(0xFF2A5298)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            _isEdit
                                ? Icons.edit_rounded
                                : Icons.directions_bus_filled_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _isEdit ? 'Edit Bus' : 'Add New Bus',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _isEdit
                                  ? 'Update fleet details'
                                  : 'Register a new bus to your fleet',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.72),
                                fontSize: 13,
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
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionLabel('BUS IDENTITY'),
                        const SizedBox(height: 12),
                        _card(
                          child: Column(
                            children: [
                              _field(
                                controller: _nameController,
                                label: 'Bus Name',
                                hint: 'e.g. ShubhYatra Express',
                                icon: Icons.directions_bus_rounded,
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? 'Bus name is required'
                                    : null,
                                textCapitalization: TextCapitalization.words,
                              ),
                              _fieldDivider(),
                              _field(
                                controller: _vehicleController,
                                label: 'Vehicle Number',
                                hint: 'e.g. UP80AB1234',
                                icon: Icons.pin_outlined,
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty)
                                    return 'Vehicle number is required';
                                  if (v.trim().length < 6)
                                    return 'Enter a valid vehicle number';
                                  return null;
                                },
                                textCapitalization:
                                    TextCapitalization.characters,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        _sectionLabel('SEATING CAPACITY'),
                        const SizedBox(height: 12),
                        _card(
                          child: _field(
                            controller: _seatsController,
                            label: 'Total Seats',
                            hint: '40',
                            icon: Icons.event_seat_rounded,
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty)
                                return 'Seat count is required';
                              final n = int.tryParse(v.trim());
                              if (n == null || n < 1 || n > 100)
                                return 'Enter a valid number (1–100)';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        _sectionLabel('BUS TYPE'),
                        const SizedBox(height: 12),
                        ...(_busTypes.map((t) => _typeCard(t))),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E3A5F),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        _isEdit
                                            ? Icons.save_rounded
                                            : Icons.add_circle_rounded,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        _isEdit
                                            ? 'Update Bus'
                                            : 'Add Bus to Fleet',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF64748B),
                              side: const BorderSide(color: Color(0xFFD8DEE8)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _typeCard(_BusType t) {
    final isSelected = _selectedType == t.value;
    return GestureDetector(
      onTap: () => setState(() => _selectedType = t.value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF1E3A5F).withOpacity(0.06)
              : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF1E3A5F)
                : const Color(0xFFD8DEE8),
            width: isSelected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF1E3A5F).withOpacity(0.12)
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                t.icon,
                color: isSelected
                    ? const Color(0xFF1E3A5F)
                    : const Color(0xFF94A3B8),
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.label,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: isSelected
                          ? const Color(0xFF1E3A5F)
                          : const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    t.desc,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: Color(0xFF1E3A5F),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 14,
                ),
              )
            else
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFD8DEE8),
                    width: 1.5,
                  ),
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

  Widget _card({required Widget child}) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFD8DEE8)),
    ),
    child: child,
  );

  Widget _fieldDivider() => const Divider(
    height: 1,
    indent: 52,
    endIndent: 0,
    color: Color(0xFFF1F5F9),
  );

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization,
        validator: validator,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF0F172A),
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: const Color(0xFF1E3A5F), size: 20),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          labelStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
          hintStyle: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
          errorStyle: const TextStyle(fontSize: 11),
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}

class _BusType {
  final String value;
  final IconData icon;
  final String label;
  final String desc;

  const _BusType({
    required this.value,
    required this.icon,
    required this.label,
    required this.desc,
  });
}
