import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'list.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Future<void> _login() async {
  //   final String username = _usernameController.text;
  //   final String password = _passwordController.text;
  //
  //   final response = await http.post(
  //     Uri.parse("http://192.168.0.4:8000/api-token-auth/"),
  //     headers: <String, String>{
  //       'Content-Type': 'application/json; charset=UTF-8',
  //     },
  //     body: jsonEncode(<String, String>{
  //       'username': username,
  //       'password': password,
  //     }),
  //   );
  //
  //   if (response.statusCode == 200) {
  //     final token = jsonDecode(response.body)['token'] as String;
  //     // Store the token securely
  //     await storeAuthToken(token);
  //
  //     // Make an authenticated request to the API using the token
  //     final authenticatedResponse = await _makeAuthenticatedRequest(token);
  //
  //     // Handle the authenticatedResponse as needed
  //     if (authenticatedResponse.statusCode == 200) {
  //       // Successfully authenticated and received data, navigate to AppointmentApp
  //       Navigator.pushReplacement(
  //         context,
  //         MaterialPageRoute(builder: (context) => AppointmentApp(appointmentId: 0,)),
  //       );
  //     } else {
  //       // Handle other cases as needed
  //     }
  //   } else {
  //     // Authentication failed
  //     // Handle errors, show a message, etc.
  //     showDialog(
  //       context: context,
  //       builder: (context) => AlertDialog(
  //         title: Text('Login Failed'),
  //         content: Text('Invalid username or password.'),
  //         actions: <Widget>[
  //           TextButton(
  //             onPressed: () => Navigator.of(context).pop(),
  //             child: Text('OK'),
  //           ),
  //         ],
  //       ),
  //     );
  //   }
  // }

  Future<void> _login() async {
    final String username = _usernameController.text;
    final String password = _passwordController.text;

    final response = await http.post(
      Uri.parse("http://192.168.0.4:8000/api-token-auth/"),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        'username': username,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final token = jsonDecode(response.body)['token'] as String;
      // Store the token securely
      await storeAuthToken(token);

      // Make an authenticated request to the API using the token
      final authenticatedResponse = await _makeAuthenticatedRequest(token);

      // Handle the authenticatedResponse as needed
      if (authenticatedResponse.statusCode == 200) {
        // Successfully authenticated and received data, navigate to AppointmentApp
        final appointmentId = 0; // Set your appointmentId here
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => AppointmentApp(
              appointmentId: appointmentId,
              token: token,
            ),
          ),
        );
      } else {
        // Handle other cases as needed
      }
    } else {
      // Authentication failed
      // Handle errors, show a message, etc.
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Login Failed'),
          content: Text('Invalid username or password.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('OK'),
            ),
          ],
        ),
      );
    }
  }


  Future<http.Response> _makeAuthenticatedRequest(String token) async {
    final authenticatedResponse = await http.get(
      Uri.parse("http://192.168.0.4:8000/appointments/"),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Token $token', // Include the token in the header
      },
    );
    return authenticatedResponse;
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Login"),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            TextField(
              controller: _usernameController,
              decoration: InputDecoration(labelText: "Username"),
            ),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(labelText: "Password"),
              obscureText: true,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _login,
              child: Text("Login"),
            ),
          ],
        ),
      ),
    );
  }
}


// Utility functions to store and retrieve the authentication token using shared_preferences

Future<void> storeAuthToken(String token) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('auth_token', token);
}

Future<String?> getAuthToken() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('auth_token');
}

Future<void> clearAuthToken() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('auth_token');
}
