// lib/models/class_model.dart

class ClassModel {
  final String id;
  final String subjectName;
  final String subjectCode;
  final String program;
  final int semester;
  final String teacherId;

  ClassModel({
    required this.id,
    required this.subjectName,
    required this.subjectCode,
    required this.program,
    required this.semester,
    required this.teacherId,
  });

  /// Factory constructor to create a ClassModel from a Firestore document.
  /// This is how you will turn the data you get from Firestore into a
  /// usable Dart object.
  factory ClassModel.fromMap(Map<String, dynamic> data, String documentId) {
    return ClassModel(
      id: documentId,
      subjectName: data['subjectName'] ?? 'Unknown Subject',
      subjectCode: data['subjectCode'] ?? 'N/A',
      program: data['program'] ?? 'N/A',
      semester: data['semester'] ?? 0,
      teacherId: data['teacherId'] ?? '',
    );
  }
}