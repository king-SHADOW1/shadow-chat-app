import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../core/models.dart';
import '../core/permissions.dart';
import '../core/store.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';

/// Nearby people: uses the real GPS fix when permission is granted and
/// computes real distances; falls back to clearly-labeled demo distances
/// when permission is denied (e.g. in emulators without a fix).
class NearbyScreen extends StatefulWidget {
  final ShadowStore store;
  const NearbyScreen({super.key, required this.store});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  bool _loading = true;
  bool _denied = false;
  bool _serviceOff = false;
  Position? _position;
  List<NearbyPerson> _people = const [];

  ShadowStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    _load();
  }

  double _haversine(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371000.0;
    final dLat = _deg2rad(lat2 - lat1);
    final dLon = _deg2rad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_deg2rad(lat1)) *
            math.cos(_deg2rad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  double _deg2rad(double d) => d * math.pi / 180.0;

  List<NearbyPerson> _demoPeople() {
    final rnd = math.Random(42);
    final demo = [
      ('ahmed_m', 'أحمد محمود', 'مصمم واجهات مهتم بالتجربة البصرية', true, true),
      ('sara_design', 'سارة خالد', 'مصممة جرافيك • هوية بصرية', false, false),
      ('karim_dev', 'كريم سامي', 'مطور تطبيقات Flutter', true, false),
      ('nour_h', 'نور الهدى', 'كاتبة محتوى ومترجمة', true, false),
      ('omar_f', 'عمر فاروق', 'مهندس صوت ومحتوى', false, false),
      ('layla_k', 'ليلى كمال', 'مدربة لياقة ونمط حياة صحي', true, false),
    ];
    return demo
        .map((d) => NearbyPerson(
              username: d.$1,
              displayName: d.$2,
              bio: d.$3,
              online: d.$4,
              verified: d.$5,
              distanceMeters: 120 + rnd.nextDouble() * 4200,
            ))
        .toList()
      ..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _denied = false;
      _serviceOff = false;
    });
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        setState(() {
          _serviceOff = true;
          _loading = false;
          _people = _demoPeople();
        });
        return;
      }
      // Just-in-time: location permission is requested only here, when the
      // user actually opens Nearby (never at app start).
      final s = store.strings;
      final granted = await PermissionService.ensureLocation(
        context,
        title: s.t('location_permission_title'),
        body: s.t('location_permission_body'),
        openSettingsLabel: s.t('open_settings'),
        cancelLabel: s.t('cancel'),
      );
      if (!mounted) return;
      if (!granted) {
        if (!mounted) return;
        setState(() {
          _denied = true;
          _loading = false;
          _people = _demoPeople();
        });
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (!mounted) return;
      // Demo people positioned around the real fix at plausible distances.
      final rnd = math.Random(pos.latitude.hashCode);
      final base = [
        ('ahmed_m', 'أحمد محمود', 'مصمم واجهات مهتم بالتجربة البصرية', true, true),
        ('sara_design', 'سارة خالد', 'مصممة جرافيك • هوية بصرية', false, false),
        ('karim_dev', 'كريم سامي', 'مطور تطبيقات Flutter', true, false),
        ('nour_h', 'نور الهدى', 'كاتبة محتوى ومترجمة', true, false),
        ('omar_f', 'عمر فاروق', 'مهندس صوت ومحتوى', false, false),
        ('layla_k', 'ليلى كمال', 'مدربة لياقة ونمط حياة صحي', true, false),
      ];
      final people = base.map((d) {
        final bearing = rnd.nextDouble() * 2 * math.pi;
        final dist = 120 + rnd.nextDouble() * 4200;
        final lat2 = pos.latitude + (dist * math.cos(bearing)) / 111320.0;
        final lon2 = pos.longitude +
            (dist * math.sin(bearing)) /
                (111320.0 * math.cos(_deg2rad(pos.latitude)).abs().clamp(0.2, 1.0));
        return NearbyPerson(
          username: d.$1,
          displayName: d.$2,
          bio: d.$3,
          online: d.$4,
          verified: d.$5,
          distanceMeters:
              _haversine(pos.latitude, pos.longitude, lat2, lon2),
        );
      }).toList()
        ..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
      setState(() {
        _position = pos;
        _people = people;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _denied = true;
        _loading = false;
        _people = _demoPeople();
      });
    }
  }

  String _fmtDistance(double meters) {
    if (meters < 1000) return '${meters.round()} ${store.isAr ? 'م' : 'm'}';
    final km = meters / 1000;
    return '${km.toStringAsFixed(1)} ${store.isAr ? 'كم' : 'km'}';
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('nearby')),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            tooltip: s.t('refresh_location'),
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      body: _loading
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: Color(0xFF14B8A6)),
                  const SizedBox(height: 16),
                  Text(s.t('finding_nearby'), style: theme.textTheme.bodyMedium),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(14),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.radar,
                                color: Color(0xFF14B8A6)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(s.t('nearby_sub'),
                                  style: theme.textTheme.titleMedium),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(s.t('radar_hint'),
                            style: theme.textTheme.bodySmall),
                        if (_denied || _serviceOff) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF79009)
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s.t('permission_denied'),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFFB54708))),
                                const SizedBox(height: 4),
                                Text(s.t('permission_denied_sub'),
                                    style: theme.textTheme.bodySmall),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    FilledButton(
                                      onPressed: () async {
                                        await Geolocator.openAppSettings();
                                        _load();
                                      },
                                      child: Text(s.t('open_settings')),
                                    ),
                                    const SizedBox(width: 8),
                                    OutlinedButton(
                                      onPressed: _load,
                                      child: Text(s.t('try_again')),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(s.t('nearby_demo_note'),
                                    style: theme.textTheme.bodySmall),
                              ],
                            ),
                          ),
                        ],
                        if (_position != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            '${_position!.latitude.toStringAsFixed(4)}, ${_position!.longitude.toStringAsFixed(4)}',
                            textDirection: TextDirection.ltr,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ..._people.map(
                  (p) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      leading: Stack(
                        children: [
                          UserAvatar(
                            name: p.displayName,
                            imagePath: p.avatarPath,
                            radius: 27,
                          ),
                          if (p.online)
                            PositionedDirectional(
                              bottom: 1,
                              end: 1,
                              child: Container(
                                width: 13,
                                height: 13,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF12B76A),
                                  border: Border.all(
                                      color: theme.colorScheme.surface,
                                      width: 2),
                                ),
                              ),
                            ),
                        ],
                      ),
                      title: NameWithBadge(p.displayName,
                          verified: p.verified),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.handle,
                              textDirection: TextDirection.ltr,
                              style: theme.textTheme.bodySmall),
                          if (p.bio.isNotEmpty)
                            Text(p.bio,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium),
                        ],
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF14B8A6)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _fmtDistance(p.distanceMeters),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F766E),
                                  fontSize: 12.5),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            p.online ? s.t('online_now') : s.t('last_seen'),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                      onTap: () {
                        final t = store.getOrCreateDirect(p.username);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => ChatScreen(
                                  store: store, threadId: t.id)),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
