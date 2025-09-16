// lib/screens/signup_screen.dart
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import 'home_screen.dart';

class SignUpScreen extends StatefulWidget {
  @override
  _SignUpScreenState createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameController = TextEditingController();
  final _regNoController = TextEditingController();
  final _passwordController = TextEditingController();
  final _programController = TextEditingController();
  final _semesterController = TextEditingController();
  final _firestoreService = FirestoreService();

  void _signUp() async {
    final studentData = {
      'studentName': _nameController.text,
      'studentRegNo': _regNoController.text,
      'password': _passwordController.text,
      'program': _programController.text,
      'semester': int.tryParse(_semesterController.text) ?? 0,
    };

    final student = await _firestoreService.signUpStudent(studentData);
    if (student != null && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => HomeScreen(student: student)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Registration number already exists')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sign Up')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(controller: _nameController, decoration: InputDecoration(labelText: 'Full Name')),
            TextField(controller: _regNoController, decoration: InputDecoration(labelText: 'Registration Number')),
            TextField(controller: _passwordController, decoration: InputDecoration(labelText: 'Password'), obscureText: true),
            TextField(controller: _programController, decoration: InputDecoration(labelText: 'Program (e.g., B.Tech)')),
            TextField(controller: _semesterController, decoration: InputDecoration(labelText: 'Semester'), keyboardType: TextInputType.number),
            SizedBox(height: 20),
            ElevatedButton(onPressed: _signUp, child: Text('Sign Up')),
          ],
        ),
      ),
    );
  }
}