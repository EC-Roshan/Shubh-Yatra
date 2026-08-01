import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notificationsEnabled = true;
  bool autoAssignBuses = true;
  bool dynamicPricing = false;
  bool maintenanceAlerts = true;
  bool _isLoading = true;

  static const _keyNotifications = 'setting_notifications';
  static const _keyAutoAssign = 'setting_auto_assign';
  static const _keyDynamicPricing = 'setting_dynamic_pricing';
  static const _keyMaintenanceAlerts = 'setting_maintenance_alerts';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      notificationsEnabled = prefs.getBool(_keyNotifications) ?? true;
      autoAssignBuses = prefs.getBool(_keyAutoAssign) ?? true;
      dynamicPricing = prefs.getBool(_keyDynamicPricing) ?? false;
      maintenanceAlerts = prefs.getBool(_keyMaintenanceAlerts) ?? true;
      _isLoading = false;
    });
  }

  Future<void> _saveSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(
                Icons.check_circle_outline_rounded,
                color: Colors.white,
                size: 18,
              ),
              SizedBox(width: 8),
              Text('Setting saved'),
            ],
          ),
          backgroundColor: const Color(0xFF1E3A5F),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A5F),
        foregroundColor: Colors.white,
        title: const Text('Settings'),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const _SectionLabel(label: 'GENERAL'),
                const SizedBox(height: 8),
                _buildSwitchTile(
                  icon: Icons.notifications_outlined,
                  title: 'Enable Notifications',
                  subtitle: 'Receive booking and operation alerts',
                  value: notificationsEnabled,
                  onChanged: (value) {
                    setState(() => notificationsEnabled = value);
                    _saveSetting(_keyNotifications, value);
                  },
                ),
                const SizedBox(height: 10),
                const _SectionLabel(label: 'OPERATIONS'),
                const SizedBox(height: 8),
                _buildSwitchTile(
                  icon: Icons.directions_bus_outlined,
                  title: 'Auto Assign Buses',
                  subtitle: 'Automatically assign available buses to schedules',
                  value: autoAssignBuses,
                  onChanged: (value) {
                    setState(() => autoAssignBuses = value);
                    _saveSetting(_keyAutoAssign, value);
                  },
                ),
                const SizedBox(height: 10),
                _buildSwitchTile(
                  icon: Icons.trending_up_rounded,
                  title: 'Dynamic Pricing',
                  subtitle: 'Adjust fares based on demand',
                  value: dynamicPricing,
                  onChanged: (value) {
                    setState(() => dynamicPricing = value);
                    _saveSetting(_keyDynamicPricing, value);
                  },
                ),
                const SizedBox(height: 10),
                _buildSwitchTile(
                  icon: Icons.build_outlined,
                  title: 'Maintenance Alerts',
                  subtitle:
                      'Alert admins for scheduled and emergency maintenance',
                  value: maintenanceAlerts,
                  onChanged: (value) {
                    setState(() => maintenanceAlerts = value);
                    _saveSetting(_keyMaintenanceAlerts, value);
                  },
                ),
                const SizedBox(height: 24),

                // ── Info note ──
              ],
            ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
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
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: const Color(0xFF1E3A5F).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFF1E3A5F), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 3),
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
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF1E3A5F),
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

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF94A3B8),
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
      ),
    );
  }
}
