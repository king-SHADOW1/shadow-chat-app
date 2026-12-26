import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// Photo picking with a proper preview step:
/// pick -> preview (change / retake / remove) -> confirm.
/// The image is copied into app storage so it survives picker temp cleanup.
class MediaTools {
  static Future<String?> pickAndCopyImage(
      BuildContext context, ImageSource source) async {
    final picked =
        await ImagePicker().pickImage(source: source, maxWidth: 1280, maxHeight: 1280, imageQuality: 85);
    if (picked == null || !context.mounted) return null;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(source == ImageSource.camera ? 'معاينة الصورة' : 'معاينة الصورة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(File(picked.path), height: 240, width: double.infinity, fit: BoxFit.cover),
            ),
            const SizedBox(height: 10),
            Text(picked.name, style: Theme.of(ctx).textTheme.bodySmall, overflow: TextOverflow.ellipsis),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('استخدام الصورة'),
          ),
        ],
      ),
    );
    if (confirmed != true) return null;
    final dir = await getApplicationDocumentsDirectory();
    final sub = Directory(p.join(dir.path, 'media'));
    if (!await sub.exists()) await sub.create(recursive: true);
    final dest = p.join(sub.path, '${DateTime.now().millisecondsSinceEpoch}_${p.basename(picked.path)}');
    await File(picked.path).copy(dest);
    return dest;
  }

  /// Show a source sheet (gallery / camera) and return the copied path.
  static Future<String?> pickFromSheet(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('من الاستوديو'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('من الكاميرا'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null || !context.mounted) return null;
    return pickAndCopyImage(context, source);
  }
}

/// Real voice-note recorder (record package). Caller must have microphone
/// permission already (see PermissionService.ensureMicrophone).
class VoiceRecorder {
  final AudioRecorder _recorder = AudioRecorder();
  bool _recording = false;
  bool get isRecording => _recording;

  Future<bool> hasPermission() => _recorder.hasPermission();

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

  Future<void> dispose() async {
    await _recorder.dispose();
  }
}
