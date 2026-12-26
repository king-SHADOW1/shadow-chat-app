import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../core/design.dart';
import '../core/models.dart';
import '../core/services.dart';
import '../core/store.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';

class NearbyScreen extends StatefulWidget {
  final ShadowStore store;
  const NearbyScreen({super.key, required this.store});
  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> with SingleTickerProviderStateMixin {
  bool _loading = true;
  bool _demo = false;
  Position? _pos;
  List<NearbyPerson> _people = [];
  late final AnimationController _radar = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();

  ShadowStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() { _radar.dispose(); super.dispose(); }

  String _distLabel(double m) {
    if (m < 1000) return '${m.round()} م';
    return '${(m / 1000).toStringAsFixed(1)} كم';
  }

  void _buildDemo() {
    final rnd = math.Random(42);
    _people = store.users.values
        .where((u) => u.username != store.currentUser?.username)
        .map((u) => NearbyPerson(
              username: u.username, displayName: u.displayName, bio: u.bio,
              online: u.isDemo, verified: u.verified,
              distanceMeters: (120 + rnd.nextInt(4200)).toDouble(),
              avatarPath: u.avatarPath,
            ))
        .toList()
      ..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
  }

  Future<void> _load() async {
    final s = store.strings;
    if (!mounted) return;
    setState(() => _loading = true);
    final ok = await Perms.location(context,
        title: s.t('location_permission_title'), body: s.t('location_permission_body'),
        open: s.t('open_settings'), cancel: s.t('cancel'));
    if (!mounted) return;
    if (ok) {
      try {
        _pos = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 12)));
        _demo = false;
      } catch (_) {
        _demo = true;
      }
    } else {
      _demo = true;
    }
    _buildDemo();
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.t('nearby'))),
      body: MeshBackground(
        child: SafeArea(
          child: Column(children: [
            const SizedBox(height: 10),
            // radar
            SizedBox(
              width: 150, height: 150,
              child: AnimatedBuilder(
                animation: _radar,
                builder: (_, __) {
                  final t = _radar.value;
                  return Stack(alignment: Alignment.center, children: [
                    for (var i = 0; i < 3; i++)
                      Container(
                        width: 60 + ((t + i / 3) % 1) * 85,
                        height: 60 + ((t + i / 3) % 1) * 85,
                        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: G.teal.withValues(alpha: 0.28 * (1 - ((t + i / 3) % 1))))),
                      ),
                    Container(
                      width: 54, height: 54,
                      decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [G.teal, G.tealDark]), boxShadow: [BoxShadow(color: G.teal.withValues(alpha: 0.4), blurRadius: 14)]),
                      child: const Icon(Icons.near_me_outlined, color: Colors.white, size: 24),
                    ),
                  ]);
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(_demo ? s.t('nearby_demo_note') : s.t('radar_hint'), textAlign: TextAlign.center, style: TextStyle(color: G.muted(context), fontSize: 12.5)),
            if (_pos != null)
              Text('${_pos!.latitude.toStringAsFixed(4)}, ${_pos!.longitude.toStringAsFixed(4)}', style: const TextStyle(fontSize: 11.5, color: G.teal, fontWeight: FontWeight.w700), textDirection: TextDirection.ltr),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                Expanded(child: Text(s.t('nearby_sub'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5))),
                TapScale(
                  onTap: _load,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: G.teal.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(18), border: Border.all(color: G.teal.withValues(alpha: 0.3))),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.refresh_outlined, size: 15, color: G.teal),
                      const SizedBox(width: 5),
                      Text(s.t('refresh_location'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: G.teal)),
                    ]),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const CircularProgressIndicator(color: G.teal, strokeWidth: 2.6),
                      const SizedBox(height: 12),
                      Text(s.t('finding_nearby'), style: TextStyle(color: G.muted(context))),
                    ]))
                  : _people.isEmpty
                      ? EmptyState(icon: Icons.radar_outlined, title: s.t('no_results'), subtitle: s.t('nearby_sub'))
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
                          itemCount: _people.length,
                          itemBuilder: (ctx, i) => _personTile(_people[i], s),
                        ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _personTile(NearbyPerson p, dynamic s) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TapScale(
        onTap: () {
          final t = store.getOrCreateDirect(p.username);
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatScreen(store: store, threadId: t.id)));
        },
        child: GlassBox(
          a: 0.11,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(children: [
            UserAvatar(imagePath: p.avatarPath, name: p.displayName, radius: 24, online: p.online),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                NameWithBadge(p.displayName, verified: p.verified, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
                Text('${p.handle}${p.bio.isNotEmpty ? ' • ${p.bio}' : ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: G.muted(context))),
              ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: G.teal.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14), border: Border.all(color: G.teal.withValues(alpha: 0.28))),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.location_on_outlined, size: 13, color: G.teal),
                const SizedBox(width: 4),
                Text(_distLabel(p.distanceMeters), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: G.teal)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
