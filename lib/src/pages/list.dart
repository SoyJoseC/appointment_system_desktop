import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../models/appointment_model.dart';
import 'package:url_launcher/url_launcher.dart';
import 'create_appointment.dart';
import 'login.dart';

class AppointmentApp extends StatelessWidget {
  final ApiService apiService;
  final Uri _url = Uri.parse('https://www.gemhs.net');
  final int appointmentId;
  final String token;

  AppointmentApp({
    Key? key,
    required this.appointmentId,
    required this.token,
  })  : apiService =
            ApiService(baseUrl: 'http://192.168.0.4:8000/appointments/'),
        super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Appointments'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              // Clear the authentication token and navigate to the login page
              await clearAuthToken();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginPage()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => NewAppointmentPage(token: token),
                      ),
                    );
                  },
                  child: Text('Create New Appointment'),
                ),
              ),
            ],
          ),
          Expanded(
            child: FutureBuilder<List<Appointment>>(
              future: apiService.getAppointments(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else {
                  final appointments = snapshot.data ?? [];

                  // Sort appointments by date
                  appointments.sort((a, b) => a.date.compareTo(b.date));

                  // Initialize a variable to hold the current date
                  String? currentDate;
                  List<Appointment> currentAppointments = [];

                  final List<Widget> appointmentWidgets = [];

                  for (final appointment in appointments) {
                    final appointmentDate = appointment.date;

                    if (currentDate != appointmentDate) {
                      // Add an ExpansionTile for a new date
                      if (currentDate != null) {
                        appointmentWidgets.add(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ExpansionTile(
                                title: Text(currentDate),
                                children:
                                    currentAppointments.map((appointment) {
                                  String timeChoiceAMPM =
                                      convertTimeChoiceToAMPM(
                                          appointment.timeChoice);

                                  return ListTile(
                                    title: Text('Patient: ${appointment.name}'),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text('Time: $timeChoiceAMPM'),
                                        // Display AM or PM
                                        Text(
                                            'Service: ${appointment.serviceChoice}'),
                                      ],
                                    ),
                                    trailing: Icon(Icons.remove_red_eye),
                                    onTap: () {
                                      Navigator.pushNamed(
                                        context,
                                        'details',
                                        arguments: {
                                          'token': token,
                                          'appointmentId': appointment.id
                                        },
                                      );
                                      // Implement logic to view more details here
                                    },
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        );
                      }

                      currentDate = appointmentDate;
                      currentAppointments = [appointment];
                    } else {
                      // Add the appointment to the current list for the same date
                      currentAppointments.add(appointment);
                    }
                  }

                  // Add the last ExpansionTile for the last date group
                  if (currentDate != null) {
                    appointmentWidgets.add(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ExpansionTile(
                            title: Text(currentDate),
                            children: currentAppointments.map((appointment) {
                              String timeChoiceAMPM = convertTimeChoiceToAMPM(
                                  appointment.timeChoice);

                              return ListTile(
                                title: Text(appointment.name),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Time: $timeChoiceAMPM'),
                                    // Display AM or PM
                                    Text(
                                        'Service: ${appointment.serviceChoice}'),
                                  ],
                                ),
                                trailing: Icon(Icons.remove_red_eye),
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    'details',
                                    arguments: {
                                      'token': token,
                                      // Replace with the actual token
                                      'appointmentId': appointment.id,
                                      // Use the appointment's ID
                                    },
                                  );
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView(
                    children: appointmentWidgets,
                  );
                }
              },
            ),
          ),
        ],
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
                        _launchUrl();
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

  String convertTimeChoiceToAMPM(String timeChoice) {
    int timeChoiceInt = int.tryParse(timeChoice) ??
        -1; // Convert to int or default to -1 if parsing fails

    if (timeChoiceInt >= 0 && timeChoiceInt <= 7) {
      int hour = 8 + (timeChoiceInt ~/ 2); // Calculate hour for AM
      int minute =
          (timeChoiceInt % 2) * 30; // Calculate minute based on even or odd

      if (hour == 12) {
        return '12:00 PM'; // Special case for 12:00 PM
      } else {
        return '$hour:${minute.toString().padLeft(2, '0')} AM';
      }
    } else if (timeChoiceInt >= 8 && timeChoiceInt <= 16) {
      int hour = (timeChoiceInt - 8) ~/ 2; // Calculate hour for PM
      int minute =
          (timeChoiceInt % 2) * 30; // Calculate minute based on even or odd

      if (hour == 0) {
        return '12:00 PM'; // Special case for 12:00 PM
      } else {
        return '$hour:${minute.toString().padLeft(2, '0')} PM';
      }
    } else {
      return 'Unknown';
    }
  }

  Future<void> _launchUrl() async {
    if (!await canLaunch(_url.toString())) {
      throw Exception('Could not launch $_url');
    }
    await launch(_url.toString());
  }
}
