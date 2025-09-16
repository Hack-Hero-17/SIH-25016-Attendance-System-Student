// lib/services/attendance_handler.dart
import 'firestore_service.dart';
import '../models/student_model.dart';
import '../models/attendance_slot_model.dart';

// We define the result classes here so they can be shared.
// This is the enum from the old ble_scanner_service.
enum AttendanceScanStatus { success, notEnrolled, noSlotFound, alreadyMarked, scanTimeout, error, bluetoothOff, permissionDenied }

// This is the result class from the old ble_scanner_service.
class AttendanceScanResult {
  final AttendanceScanStatus status;
  final String message;
  AttendanceScanResult(this.status, this.message);
}

class AttendanceHandler {
  final FirestoreService _firestoreService = FirestoreService();

  /// This is the core logic that processes a found sessionId.
  /// It's called by the HomeScreen after the ScanScreen finds an ID.
  Future<AttendanceScanResult> processSessionId(String sessionId, StudentModel student) async {
    print("Handler: Processing Session ID: $sessionId");

    try {
      // 1. Find the class associated with this session in the 'attendance_slots' collection.
      final AttendanceSlotModel? slot = await _firestoreService.getSlotBySessionId(sessionId);
      if (slot == null) {
        return AttendanceScanResult(AttendanceScanStatus.noSlotFound, "Found a signal, but no open attendance slot matches it.");
      }

      // 2. Check if the student is enrolled in that class.
      final bool isEnrolled = await _firestoreService.isEnrolled(student.id, slot.classId);
      if (!isEnrolled) {
        return AttendanceScanResult(AttendanceScanStatus.notEnrolled, "Attendance signal found for ${slot.subjectName}, but you are not enrolled.");
      }

      // 3. Mark the attendance in the 'attendance_records' collection.
      final bool success = await _firestoreService.markAttendance(student, slot);
      if (success) {
        return AttendanceScanResult(AttendanceScanStatus.success, "Attendance successfully marked for ${slot.subjectName}!");
      } else {
        return AttendanceScanResult(AttendanceScanStatus.alreadyMarked, "Attendance was already marked for ${slot.subjectName}.");
      }
    } catch (e) {
      print("Error in AttendanceHandler: $e");
      return AttendanceScanResult(AttendanceScanStatus.error, "An error occurred while processing attendance.");
    }
  }
}