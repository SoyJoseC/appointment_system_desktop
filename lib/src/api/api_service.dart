import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/appointment_model.dart';
import '../pages/login.dart';

class ApiService {
  final String apiUrl = "http://170.187.159.133/appointments";
  final String baseUrl; // Your API base URL

  ApiService({required this.baseUrl});

  // Details //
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
  // ~Details //

  // List //
  Future<List<Appointment>> getAppointments() async {
    final token = await getAuthToken(); // Retrieve the token from storage
    final headers = getHeadersWithToken(token!);

    final response = await http.get(
      Uri.parse("http://170.187.159.133/appointments/"),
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
  // ~List //

  // Create //
  Future<Appointment?> createAppointment(String token, Appointment appointment) async {
    final token = await getAuthToken(); // Retrieve the token from storage
    final headers = getHeadersWithToken(token!);

    final response = await http.post(
      Uri.parse('$apiUrl/'),
      headers: headers,
      body: jsonEncode(appointment.toJson()), // Convert the Appointment object to JSON
    );

    if (response.statusCode == 201) {
      // If the request is successful (status code 201), parse the response JSON
      final Map<String, dynamic> responseData = jsonDecode(response.body);
      return Appointment.fromJson(responseData);
    } else {
      // If the request is not successful, print the error and return null
      print('Failed to create appointment. Status code: ${response.statusCode}');
      print('Response body: ${response.body}');
      return null;
    }
  }
  // ~Create //

  // Update //
  Future<Appointment?> updateAppointmentAPI(String token, int appointmentId, Appointment appointment) async {
    final token = await getAuthToken(); // Retrieve the token from storage
    final headers = getHeadersWithToken(token!);

    final response = await http.put(
      Uri.parse('$apiUrl/$appointmentId/'), // Use the appointment ID for the update
      headers: headers,
      body: jsonEncode(appointment.toJson()),
    );

    if (response.statusCode == 200) {
      // If the request is successful (status code 200), parse the response JSON
      final Map<String, dynamic> responseData = jsonDecode(response.body);
      return Appointment.fromJson(responseData);
    } else {
      // If the request is not successful, print the error and return null
      print('Failed to update appointment. Status code: ${response.statusCode}');
      print('Response body: ${response.body}');
      return null;
    }
  }
  // ~Update //

  // Delete //
  Future<bool> deleteAppointment(int appointmentId, String token) async {
    final token = await getAuthToken(); // Retrieve the token from storage
    final headers = getHeadersWithToken(token!);

    final response = await http.delete(
      Uri.parse('$apiUrl/$appointmentId/'), // Use the appointment ID for the delete
      headers: headers,
    );

    if (response.statusCode == 204) {
      // If the request is successful (status code 204), return true to indicate success
      return true;
    } else if (response.statusCode == 301 || response.statusCode == 302) {
      // If a redirection status code is received (301 or 302), follow the Location header
      final locationHeader = response.headers['location'];
      if (locationHeader != null) {
        final newUri = Uri.parse(locationHeader);
        // Recursively call deleteAppointment with the new URI
        return deleteAppointment(appointmentId, token);
      } else {
        // If no Location header is found, return false to indicate failure
        return false;
      }
    } else {
      // If the request is not successful and not redirected, print the error and return false to indicate failure
      print('Failed to delete appointment. Status code: ${response.statusCode}');
      print('Response body: ${response.body}');
      return false;
    }
  }
  // ~Delete //

  // Token //
  Map<String, String> getHeadersWithToken(String token) {
    return {
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Token $token', // Include the token in the header
    };
  }
  // ~Token //

}
