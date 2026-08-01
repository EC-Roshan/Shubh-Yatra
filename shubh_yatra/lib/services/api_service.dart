import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://10.93.36.211:3000";

  // ================== BUS APIs ==================

  static Future<List<Map<String, dynamic>>> getBuses() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/buses'));
      print("GET /buses → Status: ${response.statusCode}");
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['buses'] ?? []);
      }
      return [];
    } catch (e) {
      print("❌ ERROR FETCHING BUSES: $e");
      return [];
    }
  }

  static Future<bool> addBus({
    required String busName,
    required String busNumber,
    String busType = 'AC Seater',
    int totalSeats = 40,
  }) async {
    try {
      final url = '$baseUrl/add-bus';
      final res = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "bus_name": busName,
          "bus_number": busNumber,
          "bus_type": busType,
          "total_seats": totalSeats,
        }),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = jsonDecode(res.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print("❌ EXCEPTION in addBus: $e");
      return false;
    }
  }

  static Future<bool> updateBus({
    required String busId,
    required String busName,
    required String busNumber,
    required String busType,
    required int totalSeats,
    String busStatus = 'Active',
  }) async {
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/update-bus/$busId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "bus_name": busName,
          "bus_number": busNumber,
          "bus_type": busType,
          "total_seats": totalSeats,
          "status": busStatus,
          "route": "Not Assigned",
        }),
      );
      final data = jsonDecode(res.body);
      return data['success'] == true;
    } catch (e) {
      print("❌ Error updating bus: $e");
      return false;
    }
  }

  static Future<bool> deleteBus(String id) async {
    try {
      final res = await http.delete(Uri.parse('$baseUrl/delete-bus/$id'));
      final data = jsonDecode(res.body);
      return data['success'] == true;
    } catch (e) {
      print("❌ Error deleting bus: $e");
      return false;
    }
  }

  // ================== SCHEDULE APIs ==================

  static Future<List<Map<String, dynamic>>> getSchedules() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/schedules'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true) {
          return List<Map<String, dynamic>>.from(data['schedules'] ?? []);
        }
      }
      return [];
    } catch (e) {
      print("❌ Error fetching schedules: $e");
      return [];
    }
  }

  static Future<bool> addSchedule(Map<String, dynamic> schedule) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/add-schedule'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(schedule),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = jsonDecode(res.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print("❌ Error adding schedule: $e");
      return false;
    }
  }

  static Future<bool> updateSchedule(
    String id,
    Map<String, dynamic> schedule,
  ) async {
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/update-schedule/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(schedule),
      );
      final data = jsonDecode(res.body);
      return data['success'] == true;
    } catch (e) {
      print('❌ Error updating schedule: $e');
      return false;
    }
  }

  static Future<bool> updateScheduleStatus(String id, String status) async {
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/update-schedule/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'status': status}),
      );
      final data = jsonDecode(res.body);
      return data['success'] == true;
    } catch (e) {
      print('❌ Error updating schedule status: $e');
      return false;
    }
  }

  static Future<bool> deleteSchedule(String id) async {
    try {
      final res = await http.delete(Uri.parse('$baseUrl/delete-schedule/$id'));
      final data = jsonDecode(res.body);
      return data['success'] == true;
    } catch (e) {
      print('❌ Error deleting schedule: $e');
      return false;
    }
  }

  // ================== BOOKING APIs ==================

  static Future<Set<int>> getBookedSeats(String scheduleId) async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/booked-seats/$scheduleId'),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true) {
          final List seats = data['seats'] ?? [];
          return seats
              .map((s) => int.tryParse(s.toString()))
              .whereType<int>()
              .toSet();
        }
      }
      return {};
    } catch (e) {
      print('❌ Error fetching booked seats: $e');
      return {};
    }
  }

  static Future<List<Map<String, dynamic>>> getAllBookings() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/all-bookings'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true) {
          return List<Map<String, dynamic>>.from(data['bookings'] ?? []);
        }
      }
      return [];
    } catch (e) {
      print('❌ Error fetching bookings: $e');
      return [];
    }
  }

  static Future<bool> deleteBooking(String id) async {
    try {
      final res = await http.delete(Uri.parse('$baseUrl/delete-booking/$id'));
      final data = jsonDecode(res.body);
      return data['success'] == true;
    } catch (e) {
      print('❌ Error deleting booking: $e');
      return false;
    }
  }

  // ✅ NEW: Cancel a booking — sets status to 'Cancelled' in DB
  // Admin's ManageUsers screen will reflect this automatically on next refresh
  static Future<bool> cancelBooking(String bookingId) async {
    try {
      print("📤 Cancelling booking ID: $bookingId");
      final res = await http.put(
        Uri.parse('$baseUrl/cancel-booking/$bookingId'),
        headers: {'Content-Type': 'application/json'},
      );
      print("📥 CANCEL BOOKING RESPONSE: ${res.body}");
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('❌ Error cancelling booking: $e');
      return false;
    }
  }

  static Future<bool> createBooking(Map<String, dynamic> bookingData) async {
    try {
      final Map<String, dynamic> payload = {
        "firebase_uid": bookingData['firebase_uid']?.toString() ?? '',
        "schedule_id":
            int.tryParse(bookingData['schedule_id']?.toString() ?? '0') ?? 0,
        "seat_number": bookingData['seat_number']?.toString() ?? '',
        "ticket_id": bookingData['ticket_id']?.toString() ?? '',
        "pnr": bookingData['pnr']?.toString() ?? '',
        "full_name": bookingData['full_name']?.toString() ?? '',
        "user_email": bookingData['user_email']?.toString() ?? '',
        "source": bookingData['source']?.toString() ?? '',
        "destination": bookingData['destination']?.toString() ?? '',
        "travel_date": bookingData['travel_date']?.toString() ?? '',
        "boarding_point": bookingData['boarding_point']?.toString() ?? '',
        "dropping_point": bookingData['dropping_point']?.toString() ?? '',
        "departure_time": bookingData['departure_time']?.toString() ?? '',
        "arrival_time": bookingData['arrival_time']?.toString() ?? '',
        "bus_name": bookingData['bus_name']?.toString() ?? '',
        "bus_type": bookingData['bus_type']?.toString() ?? 'Standard',
        "operator": bookingData['operator']?.toString() ?? 'ShubhYatra',
        "base_price": bookingData['base_price']?.toString() ?? '0',
        "payment_method": bookingData['payment_method']?.toString() ?? '',
        "status": bookingData['status']?.toString() ?? 'Confirmed',
      };

      print("📤 SENDING TO /book-seat: ${jsonEncode(payload)}");
      final res = await http.post(
        Uri.parse('$baseUrl/book-seat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );
      print("📥 BOOKING RESPONSE: ${res.body}");

      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = jsonDecode(res.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print("❌ Error creating booking: $e");
      return false;
    }
  }

  static Future<List<Map<String, dynamic>>> getMyBookings(
    String firebaseUid,
  ) async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/my-bookings/$firebaseUid'),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true) {
          return List<Map<String, dynamic>>.from(data['bookings'] ?? []);
        }
      }
      return [];
    } catch (e) {
      print('❌ Error fetching my bookings: $e');
      return [];
    }
  }

  // ================== USER PROFILE APIs ==================

  static Future<bool> updateUserProfile({
    required String firebaseUid,
    required String firstName,
    required String middleName,
    required String lastName,
    required String phoneNumber,
    required String email,
    required String gender,
    required String password,
  }) async {
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/update-profile/$firebaseUid'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "first_name": firstName,
          "middle_name": middleName,
          "last_name": lastName,
          "phone_number": phoneNumber,
          "email": email,
          "gender": gender,
          "password": password,
        }),
      );
      print("📥 UPDATE PROFILE RESPONSE: ${res.body}");
      final data = jsonDecode(res.body);
      return data['success'] == true;
    } catch (e) {
      print("❌ Error updating profile: $e");
      return false;
    }
  }
}
