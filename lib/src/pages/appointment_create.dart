import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../api/api_service.dart';
import '../models/appointment_model.dart';
import 'package:intl/intl.dart';
import 'login.dart';

class NewAppointmentPage extends StatefulWidget {
  final String token;

  NewAppointmentPage({Key? key, required this.token}) : super(key: key);

  @override
  _NewAppointmentPageState createState() => _NewAppointmentPageState();
}

class _NewAppointmentPageState extends State<NewAppointmentPage> {
  final ApiService apiService = ApiService(baseUrl: 'http://170.187.159.133/appointments/');
  final _formKey = GlobalKey<FormState>();
  final Uri _url = Uri.parse('https://www.gemhs.net');

  int? createdAppointmentId;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  String _timeChoice = ''; // Remove the default value
  String _dentChoice = ''; // Remove the default value
  String _serviceChoice = ''; // Remove the default value

  @override
  void initState() {
    super.initState();
    // Set default values for the dropdowns when the widget is created
    _timeChoice = '0';
    _dentChoice = 'NONE';
    _serviceChoice = 'chk_up';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('New Appointment'),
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
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Card(
          elevation: 4, // Adjust the card elevation as needed
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Form(
              child: SingleChildScrollView(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Center(
                      child: Text(
                        'New Appointment',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: 16.0),
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(labelText: 'Name'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a name';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16.0), // Add spacing between fields
                    TextFormField(
                      controller: _phoneController,
                      decoration: InputDecoration(labelText: 'Phone'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a phone number';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16.0), // Add spacing between fields
                    InkWell(
                      onTap: () {
                        _selectDate(context);
                      },
                      child: AbsorbPointer(
                        child: TextFormField(
                          controller: _dateController,
                          decoration: InputDecoration(labelText: 'Date'),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter a date';
                            }
                            return null;
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: 16.0), // Add spacing between fields
                    DropdownButtonFormField(
                      value: _timeChoice,
                      onChanged: (newValue) {
                        setState(() {
                          _timeChoice = newValue.toString();
                        });
                      },
                      items: [
                        DropdownMenuItem(value: '0', child: Text('8:00 AM')),
                        DropdownMenuItem(value: '1', child: Text('8:30 AM')),
                        DropdownMenuItem(value: '2', child: Text('9:00 AM')),
                        DropdownMenuItem(value: '3', child: Text('9:30 AM')),
                        DropdownMenuItem(value: '4', child: Text('10:00 AM')),
                        DropdownMenuItem(value: '5', child: Text('10:30 AM')),
                        DropdownMenuItem(value: '6', child: Text('11:00 AM')),
                        DropdownMenuItem(value: '7', child: Text('11:30 AM')),
                        DropdownMenuItem(value: '8', child: Text('12:00 PM')),
                        DropdownMenuItem(value: '9', child: Text('12:30 PM')),
                        DropdownMenuItem(value: '10', child: Text('1:00 PM')),
                        DropdownMenuItem(value: '11', child: Text('1:30 PM')),
                        DropdownMenuItem(value: '12', child: Text('2:00 PM')),
                        DropdownMenuItem(value: '13', child: Text('2:30 PM')),
                        DropdownMenuItem(value: '14', child: Text('3:00 PM')),
                        DropdownMenuItem(value: '15', child: Text('3:30 PM')),
                        DropdownMenuItem(value: '16', child: Text('4:00 PM')),
                      ],
                      decoration: InputDecoration(labelText: 'Time Choice'),
                    ),
                    SizedBox(height: 16.0), // Add spacing between fields
                    DropdownButtonFormField(
                      value: _dentChoice,
                      onChanged: (newValue) {
                        setState(() {
                          _dentChoice = newValue.toString();
                        });
                      },
                      items: [
                        DropdownMenuItem(value: 'ROSE', child: Text('Dr. Rose')),
                        DropdownMenuItem(value: 'NONE', child: Text('No Preference')),
                        DropdownMenuItem(value: 'ANDREW', child: Text('Andrew Williams')),
                      ],
                      decoration: InputDecoration(labelText: 'Dentist Choice'),
                    ),
                    SizedBox(height: 16.0), // Add spacing between fields
                    DropdownButtonFormField(
                      value: _serviceChoice,
                      onChanged: (newValue) {
                        setState(() {
                          _serviceChoice = newValue.toString();
                        });
                      },
                      items: [
                        DropdownMenuItem(value: 'chk_up', child: Text('Check Up')),
                        DropdownMenuItem(value: 'fill', child: Text('Filling')),
                        DropdownMenuItem(value: 'ext', child: Text('Extraction')),
                        DropdownMenuItem(value: 'clean', child: Text('Cleaning')),
                        DropdownMenuItem(value: 'rct', child: Text('Root Canal Therapy')),
                        DropdownMenuItem(value: 'oth', child: Text('Other')),
                      ],
                      decoration: InputDecoration(labelText: 'Service Choice'),
                    ),
                    SizedBox(height: 16.0), // Add spacing between fields
                    ElevatedButton(
                      onPressed: _saveAppointment,
                      child: Text("Save"),
                    ),
                    if (createdAppointmentId != null)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          'Appointment created with ID: $createdAppointmentId',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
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

  // Function to open the date picker dialog
  Future<void> _selectDate(BuildContext context) async {
    final DateTime currentDate = DateTime.now();

    // Find the first selectable date starting from the current day
    DateTime selectedDate = currentDate;
    while (!selectableDayPredicate(selectedDate)) {
      selectedDate = selectedDate.add(Duration(days: 1));
    }

    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: selectedDate,
      lastDate: DateTime(currentDate.year + 1), // Allow selection for one year in the future
      selectableDayPredicate: selectableDayPredicate,
    );

    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        _dateController.text = DateFormat('yyyy-MM-dd').format(selectedDate);
      });
    }
  }


  bool selectableDayPredicate(DateTime date) {
    // Return true to allow selection of the date, false to block it
    return date.weekday != DateTime.sunday;
  }


  // void _saveAppointment() async {
  //   if (_formKey.currentState!.validate()) {
  //     print('Name: ${_nameController.text}');
  //     print('Phone: ${_phoneController.text}');
  //     print('Date: ${_dateController.text}');
  //     print('Time Choice: $_timeChoice');
  //     print('Dent Choice: $_dentChoice');
  //     print('Service Choice: $_serviceChoice');
  //     // Form is valid, create an Appointment object
  //     final newAppointment = Appointment(
  //       id: 0,
  //       name: _nameController.text,
  //       phone: int.parse(_phoneController.text),
  //       date: _dateController.text,
  //       timeChoice: _timeChoice,
  //       dentChoice: _dentChoice,
  //       serviceChoice: _serviceChoice,
  //     );
  //
  //     // Send a POST request to save the new appointment
  //     final savedAppointment = await apiService.createAppointment(widget.token, newAppointment);
  //
  //     // Check if the appointment was saved successfully
  //     if (savedAppointment != null) {
  //       // Navigate back to the list of appointments
  //       Navigator.pop(context, savedAppointment);
  //     } else {
  //       // Handle error if the appointment couldn't be saved
  //       ScaffoldMessenger.of(context).showSnackBar(SnackBar(
  //         content: Text('Failed to save appointment'),
  //       ));
  //     }
  //   }
  // }


  void _saveAppointment() async {
    if (_formKey.currentState?.validate() ?? true ) {
      final name = _nameController.text;
      final phone = _phoneController.text;
      final date = _dateController.text;

      if (name != null && phone != null && date != null) {
        print('Name: $name');
        print('Phone: $phone');
        print('Date: $date');
        print('Time Choice: $_timeChoice');
        print('Dent Choice: $_dentChoice');
        print('Service Choice: $_serviceChoice');

        try {
          // Form is valid, create an Appointment object
          final newAppointment = Appointment(
            id: 0,
            name: name,
            phone: int.parse(phone),
            date: date,
            timeChoice: _timeChoice,
            dentChoice: _dentChoice,
            serviceChoice: _serviceChoice,
          );

          // Send a POST request to save the new appointment
          final savedAppointment = await apiService.createAppointment(widget.token, newAppointment);

          // Check if the appointment was saved successfully
          if (savedAppointment != null) {
            // Navigate back to the list of appointments
            Navigator.pop(context, savedAppointment);
          } else {
            // Handle error if the appointment couldn't be saved
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('Failed to save appointment'),
            ));
          }
        } catch (e) {
          print('Error in _saveAppointment: $e');
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('An error occurred while saving the appointment.'),
          ));
        }
      }
    }
  }




  Future<void> _launchUrl() async {
    if (!await launchUrl(_url)) {
      throw Exception('Could not launch $_url');
    }
  }

}