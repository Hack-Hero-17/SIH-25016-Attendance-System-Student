// lib/screens/scan_screen.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../models/student_model.dart';
import '../services/attendance_handler.dart';

class ScanScreen extends StatefulWidget {
  final StudentModel student;
  const ScanScreen({Key? key, required this.student}) : super(key: key);

  @override
  _ScanScreenState createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final Guid _targetServiceUuid = Guid('bf2774e1-3248-4467-9c48-3b36cec554c0');
  final AttendanceHandler _attendanceHandler = AttendanceHandler();

  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamSubscription<bool>? _isScanningSubscription;

  bool _isScanning = false;
  String _statusMessage = "Press 'Start Scan' to begin.";
  Color _statusColor = Colors.black;
  String? _foundSessionId;

  @override
  void initState() {
    super.initState();
    // Automatically start scanning when the screen opens
    _startScan();
  }

  @override
  void dispose() {
    _scanSubscription?.cancel();
    _isScanningSubscription?.cancel();
    FlutterBluePlus.stopScan();
    super.dispose();
  }

  void _startScan() {
    print("--- SCAN BUTTON PRESSED ---");
    setState(() {
      _isScanning = true;
      _statusMessage = 'Scanning for teacher\'s signal...';
      _statusColor = Colors.blue;
      _foundSessionId = null;
    });

    // Cancel any previous subscriptions
    _scanSubscription?.cancel();
    _isScanningSubscription?.cancel();

    // Setup the listener BEFORE starting the scan
    _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
      // THIS IS THE MOST IMPORTANT DEBUGGING STEP
      if (results.isNotEmpty) {
        print("--- RESULTS RECEIVED! Found ${results.length} device(s). Checking them now... ---");
      }

      for (ScanResult r in results) {
        // Print details for EVERY device found
        print("Device Found: ${r.device.remoteId} | Name: ${r.advertisementData.advName}");
        print("  Service UUIDs: ${r.advertisementData.serviceUuids}");
        print("  Manufacturer Data: ${r.advertisementData.manufacturerData}");

        if (r.advertisementData.manufacturerData.containsKey(1234)) {
          _scanSubscription?.cancel();
          FlutterBluePlus.stopScan();

          final sessionId = utf8.decode(r.advertisementData.manufacturerData[1234]!);
          _foundSessionId = sessionId;
          _processFoundId(sessionId);
          return; // Exit after processing
        }
      }
    }, onError: (error) {
      print("!!! SCAN ERROR: $error !!!");
    });

    _isScanningSubscription = FlutterBluePlus.isScanning.listen((isScanning) {
      if (mounted) setState(() => _isScanning = isScanning);
      if (!isScanning && _foundSessionId == null) {
        setState(() {
          _statusMessage = "Scan finished. No signal found.";
          _statusColor = Colors.red;
        });
      }
    });

    print("--- Starting hardware-filtered scan... ---");
    FlutterBluePlus.startScan(
      withServices: [_targetServiceUuid],
      timeout: Duration(seconds: 10),
    );
  }

  Future<void> _processFoundId(String sessionId) async {
    setState(() {
      _statusMessage = 'Signal found! Verifying...';
    });

    // --- THIS IS THE FIX ---
    // The method name is now correct: processSessionId
    final result = await _attendanceHandler.processSessionId(sessionId, widget.student);

    if (mounted) {
      setState(() {
        _statusMessage = result.message;
        // The enum name is MarkAttendanceStatus, but the result class uses a different one
        // We will fix this in the handler file. For now, let's use the correct one.
        _statusColor = result.status == AttendanceScanStatus.success ? Colors.green : Colors.red;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mark Attendance')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                _isScanning ? Icons.bluetooth_searching : (_foundSessionId != null ? Icons.check_circle : Icons.error_outline),
                size: 80,
                color: _statusColor,
              ),
              SizedBox(height: 20),
              Text(
                _statusMessage,
                style: TextStyle(fontSize: 18, color: _statusColor, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 40),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
                onPressed: _isScanning ? null : _startScan,
                child: Text(
                  _isScanning ? 'SCANNING...' : (_foundSessionId == null ? 'START SCAN' : 'RESCAN'),
                  style: TextStyle(fontSize: 16),
                ),
              ),
              SizedBox(height: 20),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Back to Dashboard'),
              )
            ],
          ),
        ),
      ),
    );
  }
}