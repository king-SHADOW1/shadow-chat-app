import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../core/design.dart';
import '../core/models.dart';
import '../core/services.dart';
import '../core/store.dart';
import '../widgets/common.dart';
import 'home_shell.dart';

class NearbyScreen extends StatefulWidget {
  final ShadowStore store;
  const NearbyScreen({super.key, required this.store});
  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  bool _loading = false;
  String? _error;
  double? _lat;
  double? _lng;

  ShadowStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  String _fmtDist(double m) {
    if (m < 1000) return '${m.round()} م';
    return '${(m / 1000).toStringAsFixed(1)} كم';
  }

  Future<void> _refresh() async {
    final s = store.strings;
    setState(() { _loading = true; _error = null; });
    final ok = await Perms.location(context,
        title: s.t('location_permission_title'), body: s.t('location_permission_body'),
        open: s.t('open_settings'), cancel: s.t('cancel'));
    if (!ok || !mounted) {
      setState(() { _loading = false; _error = s.t('permission_denied'); });
      return;
    }
    try {
      final pos = await Geolocator.getCurrentPosition();
      _lat = pos.latitude;
      _lng = pos.longitude;
      await store.updateMyLocation(_lat, _lng);
      if (store.shareLocation == false) {
        // keep local coords for distance calc without forcing share flag on
        final me = store.currentUser;
        if (me != null) { me.lat = _lat; me.lng = _lng; }
      }
    } catch (_) {
      if (mounted) setState(() => _error = s.t('network_error'));
    }
    if (mounted) setState(() => _loading = false);
  }

  List<NearbyPerson> get _people {
    final me = store.currentUser;
    final lat = _lat ?? me?.lat;
    final lng = _lng ?? me?.lng;
    final out = <NearbyPerson>[];
    for (final u in store.users.values) {
      if (u.id == store.myUid) continue;
      double dist = 0;
      if (lat != null && lng != null && u.lat != null && u.lng != null) {
        dist = TimeFmt.distanceMeters(lat, lng, u.lat!, u.lng!);
      }
      out.add(NearbyPerson(
        uid: u.id, username: u.username, displayName: u.displayName, bio: u.bio,
        online: u.isOnline, verified: u.verified, distanceMeters: dist,
        avatarPath: u.avatarPath, avatarUrl: u.avatarUrl,
      ));
    }
    out.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final people = _people;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('nearby')),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), tooltip: s.t('refresh_location'), onPressed: _loading ? null : _refresh),
        ],
      ),
      body: Column(children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(14, 10, 14, 6),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: G.teal.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(18)),
          child: Row(children: [
            const Icon(Icons.radar_outlined, color: G.teal, size: 26),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.t('nearby_sub'), style: const TextStyle(fontWeight: FontWeight.w800)),
              Text(_lat != null ? '${_lat!.toStringAsFixed(4)}, ${_lng!.toStringAsFixed(4)}' : s.t('finding_nearby'),
                  style: TextStyle(fontSize: 12.5, color: G.muted(context))),
              Text(s.t('radar_hint'), style: TextStyle(fontSize: 12, color: G.muted(context))),
            ])),
            if (_loading) const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.2, color: G.teal)),
          ]),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(children: [
              const Icon(Icons.error_outline, size: 16, color: G.danger),
              const SizedBox(width: 6),
              Expanded(child: Text(_error!, style: const TextStyle(color: G.danger, fontSize: 13))),
              TextButton(onPressed: _refresh, child: Text(s.t('try_again'))),
            ]),
          ),
        Expanded(
          child: _loading && people.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const CircularProgressIndicator(color: G.teal),
                  const SizedBox(height: 12),
                  Text(s.t('finding_nearby')),
                ]))
              : people.isEmpty
                  ? EmptyState(icon: Icons.person_search_outlined, title: s.t('no_results'), subtitle: s.t('nearby_sub'))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      itemCount: people.length,
                      itemBuilder: (_, i) {
                        final p = people[i];
                        final hasCoords = _lat != null && store.userById(p.uid)?.lat != null;
                        return ListTile(
                          leading: UserAvatar(imagePath: p.avatarPath, imageUrl: p.avatarUrl, name: p.displayName, radius: 26, online: p.online),
                          title: NameWithBadge(p.displayName, verified: p.verified, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          subtitle: Text(p.bio.isNotEmpty ? p.bio : '@${p.username}', maxLines: 1, overflow: TextOverflow.ellipsis),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(color: G.teal.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
                            child: Text(hasCoords ? _fmtDist(p.distanceMeters) : '—', style: const TextStyle(color: G.teal, fontWeight: FontWeight.w800, fontSize: 12.5)),
                          ),
                          onTap: () {
                            final t = store.getOrCreateDirect(p.uid);
                            openChat(context, store, t);
                          },
                        );
                      },
                    ),
        ),
      ]),
    );
  }
}
