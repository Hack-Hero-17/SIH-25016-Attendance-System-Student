// lib/models/attendance_slot_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceSlotModel {
  final String sessionId;
  final String classId;
  final String subjectName;
  final String teacherId;
  final DateTime date;

  AttendanceSlotModel({
    required this.sessionId,
    required this.classId,
    required this.subjectName,
    required this.teacherId,
    required this.date,
  });

  factory AttendanceSlotModel.fromMap(Map<String, dynamic> data) {
    return AttendanceSlotModel(
      sessionId: data['sessionId'] ?? '',
      classId: data['classId'] ?? '',
      subjectName: data['subjectName'] ?? '',
      teacherId: data['teacherId'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
    );
  }
}