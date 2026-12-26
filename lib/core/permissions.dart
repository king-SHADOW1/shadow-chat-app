import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// Just-in-time permissions: we NEVER ask up front. The system dialog appears
/// only when the user actually taps the feature that needs it
/// (photo -> camera/gallery handled by the system picker,
///  voice note -> microphone, nearby -> location).
/// If denied, we explain gently and offer to open settings — no dead ends.
class PermissionService {
  PermissionService._();

  /// Ask for microphone (voice notes). Returns true if granted.
  static Future<bool> ensureMicrophone(BuildContext context,
      {required String title, required String body, required String openSettingsLabel, required String cancelLabel}) async {
    var status = await Permission.microphone.status;
    if (status.isGranted) return true;
    if (status.isDenied) {
      status = await Permission.microphone.request();
      if (status.isGranted) return true;
    }
    if (!context.mounted) return false;
    if (status.isPermanentlyDenied) {
      final go = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(cancelLabel)),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(openSettingsLabel)),
          ],
        ),
      );
      if (go == true) await openAppSettings();
    }
    return false;
  }

  /// Ask for precise location (nearby). Returns true if granted.
  static Future<bool> ensureLocation(BuildContext context,
      {required String title, required String body, required String openSettingsLabel, required String cancelLabel}) async {
    var status = await Permission.locationWhenInUse.status;
    if (status.isGranted) return true;
    if (status.isDenied) {
      status = await Permission.locationWhenInUse.request();
      if (status.isGranted) return true;
    }
    if (!context.mounted) return false;
    if (status.isPermanentlyDenied) {
      final go = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(cancelLabel)),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(openSettingsLabel)),
          ],
        ),
      );
      if (go == true) await openAppSettings();
    }
    return false;
  }
}
