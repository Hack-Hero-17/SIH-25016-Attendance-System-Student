// lib/screens/course_registration_screen.dart
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/class_model.dart';
import '../models/student_model.dart';

class CourseRegistrationScreen extends StatefulWidget {
  final StudentModel student;
  const CourseRegistrationScreen({Key? key, required this.student}) : super(key: key);

  @override
  _CourseRegistrationScreenState createState() => _CourseRegistrationScreenState();
}

class _CourseRegistrationScreenState extends State<CourseRegistrationScreen> {
  final _firestoreService = FirestoreService();

  // We will use two FutureBuilders to handle async data loading
  late Future<List<ClassModel>> _allClassesFuture;
  late Future<List<ClassModel>> _enrolledClassesFuture;

  @override
  void initState() {
    super.initState();
    _allClassesFuture = _firestoreService.getAllAvailableClasses();
    _enrolledClassesFuture = _firestoreService.getEnrolledClasses(widget.student.id).first; // .first converts stream to future
  }

  void _enroll(ClassModel course) async {
    await _firestoreService.enrollInClass(widget.student.id, course);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Successfully enrolled in ${course.subjectName}')),
    );
    // Refresh the list of enrolled classes
    setState(() {
      _enrolledClassesFuture = _firestoreService.getEnrolledClasses(widget.student.id).first;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Course Registration')),
      body: FutureBuilder<List<dynamic>>(
        // Use Future.wait to load both sets of data at the same time
        future: Future.wait([_allClassesFuture, _enrolledClassesFuture]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error loading courses."));
          }
          if (!snapshot.hasData) {
            return Center(child: Text("No courses available."));
          }

          final allCourses = snapshot.data![0] as List<ClassModel>;
          final enrolledCourses = snapshot.data![1] as List<ClassModel>;
          final enrolledCourseIds = enrolledCourses.map((c) => c.id).toSet();

          return ListView.builder(
            itemCount: allCourses.length,
            itemBuilder: (context, index) {
              final course = allCourses[index];
              final isEnrolled = enrolledCourseIds.contains(course.id);

              return ListTile(
                title: Text(course.subjectName),
                subtitle: Text(course.program),
                trailing: ElevatedButton(
                  // If enrolled, onPressed is null (disabled), otherwise it calls _enroll
                  onPressed: isEnrolled ? null : () => _enroll(course),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isEnrolled ? Colors.grey : Theme.of(context).primaryColor,
                  ),
                  child: Text(isEnrolled ? 'Registered' : 'Register'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}