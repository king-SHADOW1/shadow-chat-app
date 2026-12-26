import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

import 'design.dart';

/// Just-in-time permissions: asked ONLY when the feature runs.
class Perms {
  Perms._();

  static Future<bool> _ask(
    BuildContext context, {
    required Permission permission,
    required String title,
    required String body,
    required String openLabel,
    required String cancelLabel,
  }) async {
    var status = await permission.status;
    if (status.isGranted) return true;
    if (status.isDenied) {
      status = await permission.request();
      if (status.isGranted) return true;
    }
    if (!context.mounted) return false;
    if (status.isPermanentlyDenied) {
      final go = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(cancelLabel)),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: G.teal, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(openLabel),
            ),
          ],
        ),
      );
      if (go == true) await openAppSettings();
    }
    return false;
  }

  static Future<bool> microphone(BuildContext c, {required String title, required String body, required String open, required String cancel}) =>
      _ask(c, permission: Permission.microphone, title: title, body: body, openLabel: open, cancelLabel: cancel);

  static Future<bool> location(BuildContext c, {required String title, required String body, required String open, required String cancel}) =>
      _ask(c, permission: Permission.locationWhenInUse, title: title, body: body, openLabel: open, cancelLabel: cancel);
}

/// Real voice recorder (record package).
class VoiceRecorder {
  final AudioRecorder _recorder = AudioRecorder();
  bool _recording = false;
  bool get isRecording => _recording;

  Future<String?> start() async {
    if (await _recorder.isRecording()) return null;
    final dir = await getApplicationDocumentsDirectory();
    final sub = Directory(p.join(dir.path, 'voice'));
    if (!await sub.exists()) await sub.create(recursive: true);
    final path = p.join(sub.path, 'voice_${DateTime.now().millisecondsSinceEpoch}.m4a');
    await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
    _recording = true;
    return path;
  }

  Future<String?> stop() async {
    final path = await _recorder.stop();
    _recording = false;
    return path;
  }

  Future<void> cancel() async {
    await _recorder.cancel();
    _recording = false;
  }

  Future<void> dispose() async { await _recorder.dispose(); }
}

/// Photo picking with preview + copy into app storage (survives temp cleanup).
/// Returns copied path or null. The caller shows its own preview when needed;
/// here we only pick + copy (editor is a separate step in the UI).
class MediaTools {
  static Future<Directory> docsDir() => getApplicationDocumentsDirectory();
  static Future<String?> pickRaw(ImageSource source) async {
    final picked = await ImagePicker().pickImage(source: source, maxWidth: 1600, maxHeight: 1600, imageQuality: 88);
    return picked?.path;
  }

  static Future<String> copyToApp(String srcPath, {String sub = 'media'}) async {
    final dir = await getApplicationDocumentsDirectory();
    final d = Directory(p.join(dir.path, sub));
    if (!await d.exists()) await d.create(recursive: true);
    final dest = p.join(d.path, '${DateTime.now().millisecondsSinceEpoch}_${p.basename(srcPath)}');
    await File(srcPath).copy(dest);
    return dest;
  }

  static Future<ImageSource?> pickSourceSheet(BuildContext context, {required String galleryLabel, required String cameraLabel}) {
    return showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: G.teal),
                title: Text(galleryLabel),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined, color: G.violet),
                title: Text(cameraLabel),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
