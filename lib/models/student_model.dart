// lib/models/student_model.dart
import 'dart:convert';

class StudentModel {
  final String id;
  final String studentName;
  final String studentRegNo;
  final String password;
  final String program;
  final int semester;

  StudentModel({
    required this.id,
    required this.studentName,
    required this.studentRegNo,
    required this.password,
    required this.program,
    required this.semester,
  });

  factory StudentModel.fromMap(Map<String, dynamic> data, String documentId) {
    return StudentModel(
      id: documentId,
      studentName: data['studentName'],
      studentRegNo: data['studentRegNo'],
      password: data['password'],
      program: data['program'],
      semester: data['semester'],
    );
  }

  // For storing in SharedPreferences
  factory StudentModel.fromJson(String source) {
    final map = json.decode(source) as Map<String, dynamic>;
    return StudentModel.fromMap(map, map['id']);
  }

  String toJson() {
    return json.encode({
      'id': id,
      'studentName': studentName,
      'studentRegNo': studentRegNo,
      'password': password,
      'program': program,
      'semester': semester,
    });
  }
}