import 'package:appointment/src/pages/appointment_update.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../api/api_service.dart';
import '../models/appointment_model.dart';
import 'appointment_list.dart';

class AppointmentDetailsPage extends StatelessWidget {
  final Uri _url = Uri.parse('https://www.gemhs.net');
  final String token;
  final int appointmentId ; // ID of the appointment to display

  AppointmentDetailsPage({super.key, required this.token, required this.appointmentId});


  Future<Appointment> fetchAppointmentDetails(String token, int appointmentId) async {
    // Use both 'token' and 'appointmentId' when calling the API
    final ApiService apiService = ApiService(baseUrl: 'http://170.187.159.133/appointments/$appointmentId/');
    return await apiService.getAppointmentDetails(token, appointmentId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Appointment Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Center(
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

                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Text(
                            'Appointment Details',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(height: 16.0),
                        Text('Name: ${appointment.name}'),
                        SizedBox(height: 8.0,),
                        Text('Phone: ${appointment.phone}'),
                        SizedBox(height: 8.0,),
                        Text('Date: ${appointment.date}'),
                        SizedBox(height: 8.0,),
                        Text('Time: ${timeChoiceNames[appointment.timeChoice]}'),
                        SizedBox(height: 8.0,),
                        Text('Dentist: ${dentNames[appointment.dentChoice]}'),
                        SizedBox(height: 8.0,),
                        Text('Service: ${serviceNames[appointment.serviceChoice]}'),
                        SizedBox(height: MediaQuery.of(context).size.height*0.1,),
                        Padding(
                          padding: const EdgeInsets.only(top: 130.0),
                          child: Row(
                            children: [
                              ElevatedButton(
                                style: ButtonStyle(
                                  padding: MaterialStatePropertyAll(EdgeInsets.only(left: 3.0, right: 8.0, top: 5.0, bottom: 5.0)),
                                  backgroundColor: MaterialStateProperty.resolveWith<Color?>((states) {
                                    if (states.contains(MaterialState.pressed)) {
                                      // Color when the button is pressed
                                      return Colors.red;
                                    } else {
                                      // Default color
                                      return Colors.blue; // You can change this to your desired default color
                                    }
                                  }),
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => UpdateAppointmentPage(
                                        token: token,
                                        appointmentId: appointmentId, // Pass the appointment to update
                                      ),
                                    ),
                                  );
                                },
                                child: Row(
                                  children: [
                                    Icon(Icons.edit),
                                    SizedBox(width: 1.0,),
                                    Text('Edit'),
                                  ],
                                ),
                              ),
                              SizedBox(width: MediaQuery.of(context).size.width*0.02,),
                              ElevatedButton(
                                style: ButtonStyle(
                                  padding: MaterialStatePropertyAll(EdgeInsets.only(left: 3.0, right: 8.0, top: 5.0, bottom: 5.0)),
                                  backgroundColor: MaterialStateProperty.resolveWith<Color?>((states) {
                                    if (states.contains(MaterialState.pressed)) {
                                      // Color when the button is pressed
                                      return Colors.red;
                                    } else {
                                      // Default color
                                      return Colors.blue; // You can change this to your desired default color
                                    }
                                  }),
                                ),
                                onPressed: () {
                                  _showDeleteConfirmationDialog(context); // Show the confirmation dialog
                                },
                                child: Row(
                                  children: [
                                    Icon(Icons.delete),
                                    SizedBox(width: 1.0,),
                                    Text('Delete'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  );
                }
              },
            ),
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

  Map<String, String> serviceNames = {
    'chk_up': 'Check Up',
    'fill': 'Filling',
    'ext': 'Extraction',
    'clean': 'Cleaning',
    'rct': 'Root Canal Therapy',
    'oth': 'Other',
  };

  Map<String, String> timeChoiceNames = {
    '0': '8:00 AM',
    '1': '8:30 AM',
    '2': '9:00 AM',
    '3': '9:30 AM',
    '4': '10:00 AM',
    '5': '10:30 AM',
    '6': '11:00 AM',
    '7': '11:30 AM',
    '8': '12:00 PM',
    '9': '12:30 PM',
    '10': '1:00 PM',
    '11': '1:30 PM',
    '12': '2:00 PM',
    '13': '2:30 PM',
    '14': '3:00 PM',
    '15': '3:30 PM',
    '16': '4:00 PM',
  };

  Map<String, String> dentNames = {
    'ROSE': 'Dr. Rose',
    'ANDREW': 'Andrew Williams',
    'NONE': 'No Preference',
  };

  Future<void> _showDeleteConfirmationDialog(BuildContext context) async {
    final ApiService apiService = ApiService(baseUrl: 'http://170.187.159.133/appointments/$appointmentId/');

    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Confirm Deletion'),
          content: Text('Are you sure you want to delete this appointment?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                // Call the API service to delete the appointment
                final deleted = await apiService.deleteAppointment(appointmentId, token);

                if (deleted) {
                  // Deletion was successful
                  Navigator.of(context).pop(); // Close the dialog
                  Navigator.of(context).pop(); // Close the details page

                  // Navigate to the list of appointments
                  Navigator.of(context).pushReplacement(MaterialPageRoute(
                    builder: (context) => AppointmentList(token: token, appointmentId: appointmentId,),
                  ));
                } else {
                  // Handle deletion failure (show an error message or retry)
                  // You can also show a snackbar with an error message
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to delete appointment. Please try again.'),
                    ),
                  );
                  Navigator.of(context).pop(); // Close the dialog
                }
              },
              child: Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _launchUrl() async {
    if (!await launchUrl(_url)) {
      throw Exception('Could not launch $_url');
    }
  }
}
