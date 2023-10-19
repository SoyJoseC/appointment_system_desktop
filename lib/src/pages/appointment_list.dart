import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../api/api_service.dart';
import '../models/appointment_model.dart';
import 'package:url_launcher/url_launcher.dart';
import 'appointment_create.dart';
import 'login.dart';

class AppointmentList extends StatefulWidget {
  final String token;
  final int appointmentId;

  AppointmentList({super.key, required this.appointmentId, required this.token});

  @override
  _AppointmentListState createState() => _AppointmentListState();
}

class _AppointmentListState extends State<AppointmentList> {
  // final ApiService apiService;
  // final Uri _url = Uri.parse('https://www.gemhs.net');
  // final int appointmentId;
  // final String token;
  //
  // AppointmentApp({
  //   Key? key,
  //   required this.appointmentId,
  //   required this.token,
  // })  : apiService =
  //           ApiService(baseUrl: 'http://170.187.159.133/appointments/'),
  //       super(key: key);

  final ApiService apiService = ApiService(baseUrl: 'http://170.187.159.133/appointments/');
  final Uri _url = Uri.parse('https://www.gemhs.net');
  List<Appointment> appointments = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    setState(() {
      isLoading = true;
    });

    final updatedAppointments = await apiService.getAppointments();

    setState(() {
      appointments = updatedAppointments;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Appointments'),
        // actions: [
        //   IconButton(
        //     icon: Icon(Icons.logout),
        //     onPressed: () async {
        //       // Clear the authentication token and navigate to the login page
        //       await clearAuthToken();
        //       Navigator.pushReplacement(
        //         context,
        //         MaterialPageRoute(builder: (context) => LoginPage()),
        //       );
        //     },
        //   ),
        // ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              child: Image.asset('assets/images/logo.png')
            ),
            ListTile(
              leading: Icon(Icons.supervisor_account_outlined),
              title: Text('Profile'),
              onTap: () {

              },
            ),
            ListTile(
              leading: Icon(Icons.settings),
              title: Text('Settings'),
              onTap: () {

              },
            ),
            ListTile(
              leading: Icon(Icons.logout),
              title: Text('Logout'),
              onTap: () async {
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
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 50),
            child: RefreshIndicator(
              onRefresh: _loadAppointments, // Function to execute when refreshing,
              child: ListView(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(10.0)),
                    ),
                    child: Column(
                      children: [
                        FutureBuilder<List<Appointment>>(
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
                                            title: Text(formatDate(currentDate)),
                                            children: currentAppointments.map((appointment) {

                                              return ListTile(
                                                title: Text('Patient: ${appointment.name}'),
                                                subtitle: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text('Time: ${timeChoiceNames[appointment.timeChoice]}'),
                                                    // Display AM or PM
                                                    Text('Service: ${serviceNames[appointment.serviceChoice]}'),
                                                  ],
                                                ),
                                                trailing: Icon(Icons.remove_red_eye),
                                                onTap: () {
                                                  Navigator.pushNamed(
                                                    context,
                                                    'details',
                                                    arguments: {
                                                      'token': widget.token,
                                                      'appointmentId': appointment.id,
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
                                        title: Text(formatDate(currentDate)),
                                        children: currentAppointments.map((appointment) {

                                          return ListTile(
                                            title: Text(appointment.name),
                                            subtitle: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text('Time: ${timeChoiceNames[appointment.timeChoice]}'),
                                                // Display AM or PM
                                                Text('Service: ${serviceNames[appointment.serviceChoice]}'),
                                              ],
                                            ),
                                            trailing: Icon(Icons.remove_red_eye),
                                            onTap: () {
                                              Navigator.pushNamed(
                                                context,
                                                'details',
                                                arguments: {
                                                  'token': widget.token,
                                                  'appointmentId': appointment.id,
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

                              return Column(
                                children: appointmentWidgets,
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NewAppointmentPage(token: widget.token),
                    ),
                  );
                },
                child: Text('New Appointment'),
              ),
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

  Future<void> _launchUrl() async {
    if (!await launchUrl(_url)) {
      throw Exception('Could not launch $_url');
    }
  }


  String formatDate(String dateStr) {
    final date = DateTime.parse(dateStr);
    final day = DateFormat('d').format(date);
    final month = DateFormat('MMMM').format(date);
    final year = DateFormat('y').format(date);

    String daySuffix;
    if (day.endsWith('1') && day != '11') {
      daySuffix = 'st';
    } else if (day.endsWith('2') && day != '12') {
      daySuffix = 'nd';
    } else if (day.endsWith('3') && day != '13') {
      daySuffix = 'rd';
    } else {
      daySuffix = 'th';
    }

    return '${DateFormat('EEEE').format(date)}, $day$daySuffix $month $year';
  }

  Future<void> _handleRefresh() async {
    // Fetch the updated appointment data from your API
    final updatedAppointments = await apiService.getAppointments();

    setState(() {
      // Update the appointment list with the refreshed data
      appointments = updatedAppointments;
    });
  }

}


