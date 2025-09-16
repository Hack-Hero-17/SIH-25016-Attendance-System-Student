// lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import 'home_screen.dart';
import 'signup_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _regNoController = TextEditingController();
  final _passwordController = TextEditingController();
  final _firestoreService = FirestoreService();

  void _login() async {
    final student = await _firestoreService.loginStudent(
      _regNoController.text,
      _passwordController.text,
    );
    if (student != null && mounted) {

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('student_id', student.id);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => HomeScreen(student: student)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Invalid credentials')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Student Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: _regNoController, decoration: InputDecoration(labelText: 'Registration Number')),
            TextField(controller: _passwordController, decoration: InputDecoration(labelText: 'Password'), obscureText: true),
            SizedBox(height: 20),
            ElevatedButton(onPressed: _login, child: Text('Login')),
            TextButton(onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (context) => SignUpScreen()));
            }, child: Text('Don\'t have an account? Sign Up')),
          ],
        ),
      ),
    );
  }
}