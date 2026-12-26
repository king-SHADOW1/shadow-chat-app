import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:url_launcher/url_launcher.dart';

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
    if (status.isGranted || status.isLimited) return true;
    if (status.isDenied) {
      status = await permission.request();
      if (status.isGranted || status.isLimited) return true;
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

  static Future<bool> camera(BuildContext c, {required String title, required String body, required String open, required String cancel}) =>
      _ask(c, permission: Permission.camera, title: title, body: body, openLabel: open, cancelLabel: cancel);

  static Future<bool> notifications(BuildContext c, {required String title, required String body, required String open, required String cancel}) =>
      _ask(c, permission: Permission.notification, title: title, body: body, openLabel: open, cancelLabel: cancel);
}

/// Real voice recorder with live waveform + elapsed seconds (record package).
class VoiceRecorder {
  final AudioRecorder _recorder = AudioRecorder();
  bool _recording = false;
  bool get isRecording => _recording;
  final List<double> waveform = [];
  Timer? _ampTimer;
  DateTime? _startedAt;
  int get seconds => _startedAt == null ? 0 : DateTime.now().difference(_startedAt!).inSeconds;

  Future<String?> start() async {
    if (await _recorder.isRecording()) return null;
    final dir = await getApplicationDocumentsDirectory();
    final sub = Directory(p.join(dir.path, 'voice'));
    if (!await sub.exists()) await sub.create(recursive: true);
    final path = p.join(sub.path, 'voice_${DateTime.now().millisecondsSinceEpoch}.m4a');
    await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
    _recording = true;
    _startedAt = DateTime.now();
    waveform.clear();
    _ampTimer?.cancel();
    _ampTimer = Timer.periodic(const Duration(milliseconds: 120), (_) async {
      try {
        final amp = await _recorder.getAmplitude();
        final db = amp.current; // -160..0 dB
        final v = ((db + 60) / 60).clamp(0.05, 1.0);
        waveform.add(v.toDouble());
        if (waveform.length > 90) waveform.removeAt(0);
      } catch (_) {}
    });
    return path;
  }

  Future<String?> stop() async {
    _ampTimer?.cancel();
    final path = await _recorder.stop();
    _recording = false;
    _startedAt = null;
    return path;
  }

  Future<void> cancel() async {
    _ampTimer?.cancel();
    await _recorder.cancel();
    _recording = false;
    _startedAt = null;
    waveform.clear();
  }

  Future<void> dispose() async {
    _ampTimer?.cancel();
    await _recorder.dispose();
  }
}

/// Photo picking with preview + copy into app storage (survives temp cleanup).
class MediaTools {
  static Future<Directory> docsDir() => getApplicationDocumentsDirectory();
  static Future<String?> pickRaw(ImageSource source) async {
    final picked = await ImagePicker().pickImage(source: source, maxWidth: 1920, maxHeight: 1920, imageQuality: 88);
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

/// Opens things for real: files via system viewer, locations via maps,
/// links/emails/phones via url_launcher.
class MediaOpener {
  static Future<bool> openFile(String? path, String? url) async {
    try {
      if (url != null && url.isNotEmpty) {
        return launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      }
      if (path == null || path.isEmpty) return false;
      // open_filex is used by screens when available; fall back to external open.
      final uri = Uri.file(path);
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> openLocation(double? lat, double? lng, String? label) async {
    if (lat == null || lng == null) {
      if (label != null && label.isNotEmpty) {
        return launchUrl(Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(label)}'),
            mode: LaunchMode.externalApplication);
      }
      return false;
    }
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> openUrl(String url) async {
    final u = url.startsWith('http') ? url : 'https://$url';
    return launchUrl(Uri.parse(u), mode: LaunchMode.externalApplication);
  }

  static Future<bool> mailto(String email) => launchUrl(Uri.parse('mailto:$email'));
  static Future<bool> tel(String phone) => launchUrl(Uri.parse('tel:$phone'));
}

/// Small shared time/number formatting (Arabic-friendly digits kept Latin for clarity).
class TimeFmt {
  static String clock(DateTime dt) => '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  static String ago(DateTime dt, {required bool isAr}) {
    final d = DateTime.now().difference(dt);
    if (d.inMinutes < 1) return isAr ? 'الآن' : 'now';
    if (d.inMinutes < 60) return isAr ? 'منذ ${d.inMinutes} د' : '${d.inMinutes}m ago';
    if (d.inHours < 24) return isAr ? 'منذ ${d.inHours} س' : '${d.inHours}h ago';
    if (d.inDays == 1) return isAr ? 'أمس' : 'yesterday';
    if (d.inDays < 7) return isAr ? 'منذ ${d.inDays} يوم' : '${d.inDays}d ago';
    return '${dt.day}/${dt.month}';
  }

  static String lastSeenLabel(DateTime? dt, {required bool isAr}) {
    if (dt == null) return isAr ? 'آخر ظهور مؤخرًا' : 'last seen recently';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(dt.year, dt.month, dt.day);
    if (d == today) return '${isAr ? 'آخر ظهور اليوم' : 'last seen today'} ${clock(dt)}';
    if (d == today.subtract(const Duration(days: 1))) return '${isAr ? 'آخر ظهور أمس' : 'last seen yesterday'} ${clock(dt)}';
    return '${isAr ? 'آخر ظهور' : 'last seen'} ${dt.day}/${dt.month} ${clock(dt)}';
  }

  static String compact(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return '$n';
  }

  static String duration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  static double distanceMeters(double lat1, double lng1, double lat2, double lng2) {
    const r = 6371000.0;
    final dLat = (lat2 - lat1) * math.pi / 180;
    final dLng = (lng2 - lng1) * math.pi / 180;
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * math.pi / 180) * math.cos(lat2 * math.pi / 180) * math.sin(dLng / 2) * math.sin(dLng / 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }
}
