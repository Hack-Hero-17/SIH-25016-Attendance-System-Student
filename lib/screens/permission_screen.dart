// lib/screens/permission_screen.dart
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'splash_screen.dart'; // After handling permissions, we'll check login status.

class PermissionScreen extends StatefulWidget {
  @override
  _PermissionScreenState createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> {
  @override
  void initState() {
    super.initState();
    // Start the permission request process as soon as the screen is built.
    _requestPermissions();
  }

  /// This is the core logic for requesting all necessary permissions at once.
  Future<void> _requestPermissions() async {
    // This list contains all the permissions required for BLE scanning to
    // function correctly on modern Android devices.
    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      // THIS IS THE CRITICAL PERMISSION THAT WAS MISSING.
      // Without it, the OS will not deliver any scan results to the app.
      Permission.locationWhenInUse,
    ].request();

    // After the user has responded to the permission dialogs, we check if the widget
    // is still part of the screen before navigating away. This is a safety measure.
    if (mounted) {
      // Regardless of whether permissions were granted or denied, we proceed.
      // The app will handle the denied-permission case gracefully later on
      // (e.g., in the ScanScreen).
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => SplashScreen()),
      );
    }
  }

  /// This is the UI that the user sees while the permission dialogs are shown.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40.0),
              child: Text(
                "Requesting necessary permissions...",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}