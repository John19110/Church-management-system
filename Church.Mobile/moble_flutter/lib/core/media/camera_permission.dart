import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

/// Outcome of a camera permission check/request.
enum CameraPermissionResult {
  granted,
  denied,
  permanentlyDenied,
  error,
}

/// Ensures camera access before opening the device camera.
///
/// Gallery picks must not call this. On web, the browser prompts via getUserMedia
/// when [ImagePicker] opens the camera, so this returns [granted] without a check.
Future<CameraPermissionResult> ensureCameraPermission() async {
  if (kIsWeb) return CameraPermissionResult.granted;

  try {
    var status = await Permission.camera.status;
    if (status.isGranted || status.isLimited) {
      return CameraPermissionResult.granted;
    }

    if (status.isPermanentlyDenied || status.isRestricted) {
      return CameraPermissionResult.permanentlyDenied;
    }

    status = await Permission.camera.request();
    if (status.isGranted || status.isLimited) {
      return CameraPermissionResult.granted;
    }
    if (status.isPermanentlyDenied || status.isRestricted) {
      return CameraPermissionResult.permanentlyDenied;
    }
    return CameraPermissionResult.denied;
  } catch (e, st) {
    debugPrint('ensureCameraPermission: $e\n$st');
    return CameraPermissionResult.error;
  }
}

/// Opens the OS application settings screen (for permanently denied camera).
Future<bool> openCameraPermissionSettings() => openAppSettings();
