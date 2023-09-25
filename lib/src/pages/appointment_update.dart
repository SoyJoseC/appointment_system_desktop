import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/appointment_model.dart';
import '../api/api_service.dart';
import 'login.dart';
import 'dart:io';


class UpdateAppointmentPage extends StatefulWidget {
  final String token;
  final int appointmentId;

  UpdateAppointmentPage({required this.token, required this.appointmentId});

  @override
  _UpdateAppointmentPageState createState() => _UpdateAppointmentPageState();
}

class _UpdateAppointmentPageState extends State<UpdateAppointmentPage> {
  final Uri _url = Uri.parse('https://www.gemhs.net');
  final ApiService apiService =
  ApiService(baseUrl: 'http://170.187.159.133/appointments');
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dateController = TextEditingController();
  String? _timeChoice;
  String? _dentChoice;
  String? _serviceChoice;


  @override
  void initState() {
    super.initState();
    // Fetch appointment details and initialize the form fields
    _fetchAppointmentDetails();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final halfScreenHeight = screenSize.height * 0.5;

    return Scaffold(
      appBar: AppBar(
        title: Text('Update Appointment'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Card(
          elevation: 4, // Adjust the card elevation as needed
          child: Padding(
            padding: const EdgeInsets.only(right: 20.0, left: 10.0, top: 10.0, bottom: 1.0),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const Text(
                      'Update Appointment',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
                    SizedBox(height: 16.0),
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
                    SizedBox(height: 16.0),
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
                    SizedBox(height: 16.0),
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
                    SizedBox(height: 16.0),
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
                        DropdownMenuItem(value: 'KING', child: Text('King')),
                        DropdownMenuItem(value: 'ANDREW', child: Text('Andrew Williams')),
                      ],
                      decoration: InputDecoration(labelText: 'Dentist Choice'),
                    ),
                    SizedBox(height: 16.0),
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
                    SizedBox(height: 16.0),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: ElevatedButton(
                        onPressed: _updateAppointment,
                        child: Text("Update"),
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


  // To obtain appointment details //
  Future<void> _fetchAppointmentDetails() async {
    try {
      final appointment = await apiService.getAppointmentDetails(widget.token, widget.appointmentId);
      if (appointment != null) {
        setState(() {
          _nameController.text = appointment.name ?? '';
          _phoneController.text = appointment.phone?.toString() ?? '';
          _dateController.text = appointment.date ?? '';
          _timeChoice = appointment.timeChoice ?? '';
          _dentChoice = appointment.dentChoice ?? '';
          _serviceChoice = appointment.serviceChoice ?? '';
        });

      } else {
        // Handle the case where the appointment is null (e.g., show an error message).
      }
    } catch (e) {
      // Handle the error (e.g., show an error message or log the error).
      print('Error fetching appointment details: $e');
    }
  }


  // To submit the object from the form //
  void _updateAppointment() async {
    if (_formKey.currentState!.validate()) {
      final token = await getAuthToken(); // Retrieve the token from storage
      final updatedAppointmentId = widget.appointmentId; // The appointment ID you want to update

      final updatedAppointment = Appointment(
        id: updatedAppointmentId,
        name: _nameController.text,
        phone: int.parse(_phoneController.text),
        date: _dateController.text,
        timeChoice: _timeChoice!,
        dentChoice: _dentChoice!,
        serviceChoice: _serviceChoice!,
      );

      // Call your API's updateAppointment method to update the appointment
      final updated = await apiService.updateAppointmentAPI(widget.token, widget.appointmentId, updatedAppointment);

      if (updated != null) {
        // Handle success, navigate back to the details page or another page
        Navigator.pop(context, updated);
      } else {
        // Handle error
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Failed to update appointment'),
        ));
      }
    }
  }


  // To display calender to select date //
  Future<void> _selectDate(BuildContext context) async {
    final DateTime currentDate = DateTime.now();
    DateTime selectedDate = currentDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: currentDate,
      lastDate: DateTime(currentDate.year + 1),
      selectableDayPredicate: selectableDayPredicate,
    );

    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        _dateController.text = DateFormat('yyyy-MM-dd').format(selectedDate);
      });
    }
  }


  // To restrict days seen on calender //
  bool selectableDayPredicate(DateTime date) {
    return date.weekday != DateTime.sunday;
  }


  // To launch URL //
  Future<void> _launchUrl() async {
    if (!await launchUrl(_url)) {
      throw Exception('Could not launch $_url');
    }
  }
}
