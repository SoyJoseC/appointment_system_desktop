import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/appointment_model.dart';
import '../pages/login.dart';

class ApiService {
  final String apiUrl = "http://192.168.0.4:8000/appointments";
  final String baseUrl; // Your API base URL

  ApiService({required this.baseUrl});

  Future<Appointment> getAppointmentDetails(String token, int appointmentId) async {
    final response = await http.get(
      Uri.parse('$apiUrl/$appointmentId/'), // Replace with your API endpoint
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Token $token', // Include the token in the header
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> appointmentData = jsonDecode(response.body);
      final Appointment appointment = Appointment.fromJson(appointmentData);
      return appointment;
    } else {
      throw Exception('Failed to load appointment details');
    }
  }

  Future<List<Appointment>> getAppointments() async {
    final token = await getAuthToken(); // Retrieve the token from storage
    final headers = getHeadersWithToken(token!);

    final response = await http.get(
      Uri.parse("http://192.168.0.4:8000/appointments/"),
      headers: headers,
    );
    // final response = await http.get(Uri.parse(apiUrl));

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((appointment) => Appointment.fromJson(appointment)).toList();
    } else {
      throw Exception('Failed to load appointments');
    }
  }

  Map<String, String> getHeadersWithToken(String token) {
    return {
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Token $token', // Include the token in the header
    };
  }

}
