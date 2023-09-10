import 'package:flutter/material.dart';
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
  final ApiService apiService = ApiService(baseUrl: 'http://192.168.0.4:8000/appointments/');
  final _formKey = GlobalKey<FormState>();
  DateTime _selectedDate = DateTime.now(); // Initialize with the current date

  int? createdAppointmentId;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  String _timeChoice = '0'; // Default value, change as needed
  String _dentChoice = 'NONE'; // Default value, change as needed
  String _serviceChoice = 'chk_up'; // Default value, change as needed

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Appointment'),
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
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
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


              // Date Picker
              GestureDetector(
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


              DropdownButtonFormField(
                value: _timeChoice,
                onChanged: (newValue) {
                  setState(() {
                    _timeChoice = newValue.toString();
                  });
                },
                items: List.generate(
                  17,
                      (index) => DropdownMenuItem(
                    value: index.toString(),
                    child: Text(convertTimeChoiceToAMPM(index.toString())),
                  ),
                ),
                decoration: InputDecoration(labelText: 'Time Choice'),
              ),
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
                  DropdownMenuItem(value: 'KING', child: Text('Dr. Rochelle King')),
                  DropdownMenuItem(value: 'ANDREW', child: Text('Andrew Williams')),
                ],
                decoration: InputDecoration(labelText: 'Dent Choice'),
              ),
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
              ElevatedButton(
                onPressed: _saveAppointment,
                child: Text('Save Appointment'),
              ),
              if (createdAppointmentId != null)
                Text('Appointment created with ID: $createdAppointmentId'),
            ],
          ),
        ),
      ),
    );
  }

  // Function to open the date picker dialog
  Future<void> _selectDate(BuildContext context) async {
    final DateTime currentDate = DateTime.now();
    DateTime selectedDate = currentDate.add(Duration(days: 1)); // Initialize with one day after the current date

    // Find the first selectable date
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
        _selectedDate = selectedDate;
        _dateController.text = DateFormat('yyyy-MM-dd').format(selectedDate);
      });
    }
  }

  bool selectableDayPredicate(DateTime date) {
    // Return true to allow selection of the date, false to block it
    final DateTime currentDate = DateTime.now();
    return date.weekday != DateTime.sunday && !date.isBefore(currentDate.add(Duration(days: 1)));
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

  void _saveAppointment() async {
    if (_formKey.currentState!.validate()) {
      // Form is valid, create an Appointment object
      final newAppointment = Appointment(
        id: 0,
        name: _nameController.text,
        phone: int.parse(_phoneController.text),
        date: _dateController.text,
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
    }
  }

  String _convertTimeChoiceToAMPM(String timeChoice) {
    int timeChoiceInt = int.tryParse(timeChoice) ?? -1; // Convert to int or default to -1 if parsing fails

    if (timeChoiceInt >= 0 && timeChoiceInt <= 7) {
      int hour = 8 + (timeChoiceInt ~/ 2); // Calculate hour for AM
      int minute = (timeChoiceInt % 2) * 30; // Calculate minute based on even or odd

      if (hour == 12) {
        return '12:00 PM'; // Special case for 12:00 PM
      } else {
        return '$hour:${minute.toString().padLeft(2, '0')} AM';
      }
    } else if (timeChoiceInt >= 8 && timeChoiceInt <= 16) {
      int hour = (timeChoiceInt - 8) ~/ 2; // Calculate hour for PM
      int minute = (timeChoiceInt % 2) * 30; // Calculate minute based on even or odd

      if (hour == 0) {
        return '12:00 PM'; // Special case for 12:00 PM
      } else {
        return '$hour:${minute.toString().padLeft(2, '0')} PM';
      }
    } else {
      return 'Unknown';
    }
  }
}