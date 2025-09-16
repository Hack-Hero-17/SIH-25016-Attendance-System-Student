import 'firestore_service.dart';
import '../models/student_model.dart';
import '../models/attendance_slot_model.dart';

// --- USING ONE CONSISTENT ENUM AND CLASS NAME ---
enum AttendanceScanStatus { success, notEnrolled, noSlotFound, alreadyMarked, error }

class AttendanceScanResult {
final AttendanceScanStatus status;
final String message;
AttendanceScanResult(this.status, this.message);
}

class AttendanceHandler {
final FirestoreService _firestoreService = FirestoreService();

Future<AttendanceScanResult> processSessionId(String sessionId, StudentModel student) async {
try {
final AttendanceSlotModel? slot = await _firestoreService.getSlotBySessionId(sessionId);
if (slot == null) {
return AttendanceScanResult(AttendanceScanStatus.noSlotFound, "No open attendance slot matches this signal.");
}

final bool isEnrolled = await _firestoreService.isEnrolled(student.id, slot.classId);
if (!isEnrolled) {
return AttendanceScanResult(AttendanceScanStatus.notEnrolled, "Signal found for ${slot.subjectName}, but you are not enrolled.");
}

final bool success = await _firestoreService.markAttendance(student, slot);
if (success) {
return AttendanceScanResult(AttendanceScanStatus.success, "Attendance marked for ${slot.subjectName}!");
} else {
return AttendanceScanResult(AttendanceScanStatus.alreadyMarked, "Attendance was already marked for ${slot.subjectName}.");
}
} catch (e) {
return AttendanceScanResult(AttendanceScanStatus.error, "An error occurred: $e");
}
}
}