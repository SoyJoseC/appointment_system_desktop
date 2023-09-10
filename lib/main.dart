import 'package:flutter/material.dart';
import 'package:appointment/src/routes/routes.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DentAlt',
      themeMode: ThemeMode.system,
      initialRoute: 'login',
      routes: getApplicationRoutes(),
    );
  }
}


