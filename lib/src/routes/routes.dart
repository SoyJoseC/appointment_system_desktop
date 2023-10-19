import 'package:appointment/src/pages/appointment_details.dart';
import 'package:appointment/src/pages/login.dart';
import 'package:flutter/material.dart';
import '../pages/appointment_create.dart';
import '../pages/appointment_list.dart';
import '../pages/appointment_update.dart';

Map<String, WidgetBuilder> getApplicationRoutes(){
  return <String, WidgetBuilder>{
    'list'    : (BuildContext context){
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
      final token = args['token'] as String;
      final appointmentId = args['appointmentId'] as int;
      return AppointmentList(appointmentId: appointmentId, token: token,);
    },
    'details': (BuildContext context) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
      final token = args['token'] as String;
      final appointmentId = args['appointmentId'] as int;
      return AppointmentDetailsPage(token: token, appointmentId: appointmentId);
    },
    'create': (BuildContext context){
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
      final token = args['token'] as String;
      return NewAppointmentPage(token: token);
    },
    'update': (BuildContext context) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
      final token = args['token'] as String;
      final appointmentId = args['appointmentId'] as int; // Include the appointment object if needed
      return UpdateAppointmentPage(token: token, appointmentId: appointmentId);
    },
    'login'   : (BuildContext context) => LoginPage()
  };
}