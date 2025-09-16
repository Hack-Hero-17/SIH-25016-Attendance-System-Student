// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/student_model.dart';
import '../models/class_model.dart';
import '../services/firestore_service.dart';
import '../services/attendance_handler.dart';
import 'course_registration_screen.dart';
import 'scan_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final StudentModel student;
  const HomeScreen({Key? key, required this.student}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final AttendanceHandler _attendanceHandler = AttendanceHandler();

  /// This is the clean, new method for manual attendance scanning.
  void _scanForAttendance() async {
    // 1. Navigate to the ScanScreen, PASSING THE STUDENT OBJECT.
    final String? sessionId = await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => ScanScreen(student: widget.student)),
    );

    // 2. If no ID was returned, show a message and stop.
    if (sessionId == null || sessionId.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("No attendance signal found or scan was cancelled.")),
        );
      }
      return;
    }

    // 3. If an ID was found, show a "Verifying..." dialog.
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text("Verifying..."),
            ],
          ),
        ),
      ),
    );

    // 4. Pass the found ID and the student object to the handler.
    final result = await _attendanceHandler.processSessionId(sessionId, widget.student);

    if (!mounted) return;
    Navigator.of(context).pop(); // Close the dialog

    // 5. Show the final success/failure message from the handler.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor: result.status == AttendanceScanStatus.success ? Colors.green : Colors.red,
      ),
    );
  }

  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('student_id');

    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => LoginScreen()),
            (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileSection(),
            Divider(height: 30, thickness: 1),
            _buildEnrolledCoursesSection(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _scanForAttendance,
        label: Text("Mark Attendance"),
        icon: Icon(Icons.bluetooth_searching),
      ),
    );
  }

  Widget _buildProfileSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Profile", style: Theme.of(context).textTheme.headlineSmall),
        SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: Icon(Icons.person, size: 40),
            title: Text(widget.student.studentName, style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Reg No: ${widget.student.studentRegNo}'),
                Text('Program: ${widget.student.program} - Semester ${widget.student.semester}'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEnrolledCoursesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Registered Courses", style: Theme.of(context).textTheme.headlineSmall),
            TextButton(
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => CourseRegistrationScreen(student: widget.student))
                ),
                child: Text("Add More")
            )
          ],
        ),
        SizedBox(height: 8),
        StreamBuilder<List<ClassModel>>(
          stream: _firestoreService.getEnrolledClasses(widget.student.id),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Text("Error loading courses.");
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Text("You have not registered for any courses yet.");
            }

            final courses = snapshot.data!;
            return ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: courses.length,
              itemBuilder: (context, index) {
                final course = courses[index];
                return Card(
                  child: ListTile(
                    leading: Icon(Icons.book_outlined),
                    title: Text(course.subjectName),
                    subtitle: Text(course.subjectCode),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}