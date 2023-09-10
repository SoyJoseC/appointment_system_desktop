import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../models/appointment_model.dart';

class AppointmentDetailsPage extends StatelessWidget {
  final String token;
  final int appointmentId ; // ID of the appointment to display

  const AppointmentDetailsPage({super.key, required this.token, required this.appointmentId});


  Future<Appointment> fetchAppointmentDetails(String token, int appointmentId) async {
    // Use both 'token' and 'appointmentId' when calling the API
    final ApiService apiService = ApiService(baseUrl: 'http://192.168.0.4:8000/appointments/$appointmentId/');
    return await apiService.getAppointmentDetails(token, appointmentId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Appointment Details'),
      ),
      body: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.5,
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.0),
            color: Colors.white, // Customize the card background color
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.5),
                spreadRadius: 2,
                blurRadius: 5,
                offset: Offset(0, 3), // Customize the shadow
              ),
            ],
          ),
          child: FutureBuilder<Appointment>(
            future: fetchAppointmentDetails(token, appointmentId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else {
                final appointment = snapshot.data;

                if (appointment == null) {
                  return Center(child: Text('No appointment data available.'));
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Appointment Details',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16.0),
                    Text('Name: ${appointment.name}'),
                    Text('Phone: ${appointment.phone}'),
                    Text('Date: ${appointment.date}'),
                    Text('Time Choice: ${appointment.timeChoice}'),
                    Text('Dent Choice: ${appointment.dentChoice}'),
                    Text('Service Choice: ${appointment.serviceChoice}'),
                  ],
                );
              }
            },
          ),
        ),
      ),
      persistentFooterButtons: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                color: Colors.blue, // Footer background color
                padding: EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Text(
                      '\u00a9 2023 GEMHSMED. All rights reserved.',
                      style: TextStyle(
                        color: Colors.white, // Text color
                      ),
                    ),
                    Text(
                      'Developed by',
                      style: TextStyle(
                        color: Colors.white, // Text color
                      ),
                    ),
                    TextButton(
                      onPressed: () {

                      },
                      child: Text(
                        'GEMHS',
                        style: TextStyle(
                          color: Colors.white, // Text color
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Future<Appointment> fetchAppointmentDetails(String token, int appointmentId) async {
  //   // Use both 'token' and 'appointmentId' when calling the API
  //   final ApiService apiService = ApiService(baseUrl: 'http://192.168.0.4:8000/appointments/$appointmentId/');
  //   return await apiService.getAppointmentDetails(token, appointmentId);
  // }


}
