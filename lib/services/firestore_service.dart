// lib/services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student_model.dart';
import '../models/class_model.dart';
import '../models/attendance_slot_model.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  // --- Student Management ---
  Future<StudentModel?> signUpStudent(Map<String, dynamic> studentData) async {
    final query = await _db.collection('students').where('studentRegNo', isEqualTo: studentData['studentRegNo']).get();
    if (query.docs.isNotEmpty) return null; // Already exists

    final docRef = await _db.collection('students').add(studentData);
    return StudentModel.fromMap(studentData, docRef.id);
  }

  Future<StudentModel?> loginStudent(String regNo, String password) async {
    final query = await _db.collection('students').where('studentRegNo', isEqualTo: regNo).where('password', isEqualTo: password).limit(1).get();
    if (query.docs.isEmpty) return null; // Invalid credentials

    final studentDoc = query.docs.first;
    return StudentModel.fromMap(studentDoc.data(), studentDoc.id);
  }

  Future<StudentModel?> getStudentById(String studentId) async {
    final doc = await _db.collection('students').doc(studentId).get();
    if (!doc.exists) return null;
    return StudentModel.fromMap(doc.data()!, doc.id);
  }

  // --- Course / Class Management ---
  Future<List<ClassModel>> getAllAvailableClasses() async {
    final query = await _db.collection('classes').get();
    return query.docs.map((doc) => ClassModel.fromMap(doc.data(), doc.id)).toList();
  }

  Future<void> enrollInClass(String studentId, ClassModel course) async {
    await _db.collection('student_enrollments').add({
      'studentId': studentId,
      'classId': course.id,
      'subjectName': course.subjectName,
      'teacherId': course.teacherId,
    });
  }

  Stream<List<ClassModel>> getEnrolledClasses(String studentId) {
    return _db.collection('student_enrollments').where('studentId', isEqualTo: studentId)
        .snapshots().asyncMap((snapshot) async {
      if (snapshot.docs.isEmpty) return [];

      final classIds = snapshot.docs.map((doc) => doc.data()['classId'] as String).toList();

      // Firestore 'in' query is limited to 10 items. For more, you'd need multiple queries.
      final classesSnapshot = await _db.collection('classes').where(FieldPath.documentId, whereIn: classIds).get();
      return classesSnapshot.docs.map((doc) => ClassModel.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<bool> isEnrolled(String studentId, String classId) async {
    final query = await _db.collection('student_enrollments')
        .where('studentId', isEqualTo: studentId)
        .where('classId', isEqualTo: classId)
        .limit(1).get();
    return query.docs.isNotEmpty;
  }

  // --- Attendance Management ---
  Future<AttendanceSlotModel?> getSlotBySessionId(String sessionId) async {
    final query = await _db.collection('attendance_slots').where('sessionId', isEqualTo: sessionId).limit(1).get();
    if (query.docs.isEmpty) return null;
    return AttendanceSlotModel.fromMap(query.docs.first.data());
  }

  Future<bool> markAttendance(StudentModel student, AttendanceSlotModel slot) async {
    final existingRecord = await _db.collection('attendance_records')
        .where('sessionId', isEqualTo: slot.sessionId)
        .where('studentRegNo', isEqualTo: student.studentRegNo)
        .limit(1).get();

    if (existingRecord.docs.isNotEmpty) {
      print("Attendance already marked for session: ${slot.sessionId}");
      return false; // Already marked
    }

    await _db.collection('attendance_records').add({
      'sessionId': slot.sessionId,
      'studentName': student.studentName,
      'studentRegNo': student.studentRegNo,
      'subjectName': slot.subjectName,
      'teacherId': slot.teacherId,
      'timestamp': FieldValue.serverTimestamp(),
    });
    print("ATTENDANCE MARKED for session: ${slot.sessionId}");
    return true; // Success
  }
}