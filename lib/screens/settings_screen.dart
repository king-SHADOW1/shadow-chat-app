import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/design.dart';
import '../core/pulse.dart';
import '../core/services.dart';
import '../core/store.dart';
import '../widgets/common.dart';
import 'nearby_screen.dart';
import 'profile_setup_screen.dart';

class SettingsScreen extends StatefulWidget {
  final ShadowStore store;
  const SettingsScreen({super.key, required this.store});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  ShadowStore get store => widget.store;

  Future<void> _editProfile() async {
    final me = store.currentUser;
    if (me == null) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProfileSetupScreen(store: store, isEdit: true)));
  }

  Future<void> _pickAvatar() async {
    final src = await MediaTools.pickSourceSheet(context, galleryLabel: store.strings.t('gallery'), cameraLabel: store.strings.t('camera'));
    if (src == null) return;
    final raw = await MediaTools.pickRaw(src);
    if (raw == null) return;
    final copied = await MediaTools.copyToApp(raw, sub: 'avatars');
    await store.updateProfile(avatarPath: copied);
  }

  Future<void> _logout() async {
    final s = store.strings;
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(s.t('logout_confirm')),
        content: Text(s.t('logout_confirm_sub')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.t('cancel'))),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: G.danger), onPressed: () => Navigator.pop(ctx, true), child: Text(s.t('logout'))),
        ],
      ),
    );
    if (go == true) await store.logout();
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final me = store.currentUser;
    final statusLabel = switch (me?.status ?? 'available') {
      'busy' => s.t('status_busy'),
      'dnd' => s.t('status_dnd'),
      'offline' => s.t('status_offline'),
      _ => s.t('status_available'),
    };
    return Scaffold(
      appBar: AppBar(title: Text(s.t('settings'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
        children: [
          if (me != null)
            GlassBox(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                TapScale(
                  onTap: _pickAvatar,
                  child: Stack(children: [
                    UserAvatar(imagePath: me.avatarPath, imageUrl: me.avatarUrl, name: me.displayName, radius: 32, online: me.isOnline),
                    PositionedDirectional(bottom: 0, end: 0, child: Container(width: 20, height: 20, decoration: BoxDecoration(shape: BoxShape.circle, color: G.teal, border: Border.all(color: G.surface(context), width: 2)), child: const Icon(Icons.camera_alt, size: 11, color: Colors.white))),
                  ]),
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  NameWithBadge(me.displayName, verified: me.verified, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                  Text('@${me.username}', style: TextStyle(color: G.muted(context))),
                  if (me.bio.isNotEmpty) Text(me.bio, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: G.muted(context), fontSize: 13)),
                  const SizedBox(height: 3),
                  Row(children: [
                    Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: me.isOnline ? G.green : G.muted(context))),
                    const SizedBox(width: 5),
                    Text(statusLabel, style: TextStyle(fontSize: 12.5, color: G.muted(context), fontWeight: FontWeight.w600)),
                    const SizedBox(width: 10),
                    const Icon(Icons.visibility_outlined, size: 14, color: G.teal),
                    const SizedBox(width: 3),
                    Text('${me.profileViews} ${s.t('profile_views')}', style: const TextStyle(fontSize: 12.5, color: G.teal, fontWeight: FontWeight.w700)),
                    const SizedBox(width: 6),
                    const Icon(Icons.star_outline, size: 15, color: G.gold),
                    Text('${store.myPoints}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                  ]),
                ])),
                IconButton(icon: const Icon(Icons.edit_outlined, color: G.teal), tooltip: s.t('edit_profile'), onPressed: _editProfile),
              ]),
            ),
          const SizedBox(height: 14),

          _section(s.t('profile')),
          GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(children: [
              ListTile(
                leading: const Icon(Icons.person_outline, color: G.teal),
                title: Text(s.t('edit_profile')),
                trailing: const Icon(Icons.arrow_forward_ios, size: 15),
                onTap: _editProfile,
              ),
              const Divider(height: 1, indent: 56),
              ListTile(
                leading: const Icon(Icons.circle_outlined, color: G.teal),
                title: Text(s.t('status_label')),
                subtitle: Text(statusLabel),
                trailing: const Icon(Icons.arrow_forward_ios, size: 15),
                onTap: () => _statusSheet(),
              ),
              const Divider(height: 1, indent: 56),
              ListTile(
                leading: const Icon(Icons.location_on_outlined, color: G.teal),
                title: Text(s.t('nearby')),
                subtitle: Text(store.shareLocation ? s.t('radar_hint') : s.t('location_permission_body')),
                trailing: const Icon(Icons.arrow_forward_ios, size: 15),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => NearbyScreen(store: store))),
              ),
            ]),
          ),
          const SizedBox(height: 14),

          _section(s.t('app_theme')),
          GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(children: [
              ListTile(
                leading: const Icon(Icons.language_outlined, color: G.teal),
                title: Text(s.t('language')),
                subtitle: Text(store.isAr ? 'العربية' : 'English'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 15),
                onTap: () async {
                  final code = await showModalBottomSheet<String>(
                    context: context,
                    backgroundColor: Colors.transparent,
                    builder: (ctx) => SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: GlassBox(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            ListTile(title: const Text('العربية'), trailing: store.languageCode == 'ar' ? const Icon(Icons.check, color: G.teal) : null, onTap: () => Navigator.pop(ctx, 'ar')),
                            ListTile(title: const Text('English'), trailing: store.languageCode == 'en' ? const Icon(Icons.check, color: G.teal) : null, onTap: () => Navigator.pop(ctx, 'en')),
                          ]),
                        ),
                      ),
                    ),
                  );
                  if (code != null) await store.setLanguage(code);
                },
              ),
              const Divider(height: 1, indent: 56),
              ListTile(
                leading: const Icon(Icons.brightness_6_outlined, color: G.teal),
                title: Text(s.t('app_theme')),
                subtitle: Text(switch (store.themeMode) { 'light' => s.t('light'), 'system' => s.t('follow_system'), _ => s.t('dark') }),
                trailing: const Icon(Icons.arrow_forward_ios, size: 15),
                onTap: () async {
                  final mode = await showModalBottomSheet<String>(
                    context: context,
                    backgroundColor: Colors.transparent,
                    builder: (ctx) => SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: GlassBox(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            for (final (value, label) in [('dark', s.t('dark')), ('light', s.t('light')), ('system', s.t('follow_system'))])
                              ListTile(title: Text(label), trailing: store.themeMode == value ? const Icon(Icons.check, color: G.teal) : null, onTap: () => Navigator.pop(ctx, value)),
                          ]),
                        ),
                      ),
                    ),
                  );
                  if (mode != null) await store.setThemeMode(mode);
                },
              ),
            ]),
          ),
          const SizedBox(height: 14),

          _section(s.t('notifications')),
          GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(children: [
              _switchTile(Icons.notifications_outlined, s.t('notifications'), store.notificationsOn, (v) => store.setNotifications(v)),
              const Divider(height: 1, indent: 56),
              _switchTile(Icons.volume_up_outlined, s.t('sound'), store.soundOn, (v) => store.setSound(v)),
              const Divider(height: 1, indent: 56),
              _switchTile(Icons.vibration_outlined, s.t('haptics'), store.hapticsOn, (v) => store.setHaptics(v)),
              const Divider(height: 1, indent: 56),
              _switchTile(Icons.visibility_off_outlined, s.t('hide_phone'), store.hidePhone, (v) => store.setHidePhone(v)),
              const Divider(height: 1, indent: 56),
              _switchTile(Icons.done_all, s.t('read_receipts'), store.readReceipts, (v) => store.setReadReceipts(v)),
              const Divider(height: 1, indent: 56),
              _switchTile(Icons.my_location_outlined, s.t('nearby'), store.shareLocation, (v) async {
                await store.setShareLocation(v);
                if (!v) await store.updateMyLocation(null, null);
              }),
            ]),
          ),
          const SizedBox(height: 14),

          if (me != null)
            ListTile(
              leading: const Icon(Icons.share_outlined, color: G.teal),
              title: Text(s.t('share_profile')),
              subtitle: Text('@${me.username}'),
              onTap: () => shareText('Shadow Chat: @${me.username}'),
            ),
          ListTile(
            leading: const Icon(Icons.copy_outlined, color: G.teal),
            title: Text(s.t('copy_link')),
            subtitle: Text(me != null ? '@${me.username}' : ''),
            onTap: () {
              Clipboard.setData(ClipboardData(text: '@${me?.username ?? ''}'));
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('copied'))));
            },
          ),

          if (store.isOwner) ...[
            const SizedBox(height: 10),
            _section(s.t('admin_panel')),
            GlassBox(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.t('admin_panel_sub'), style: TextStyle(color: G.muted(context), fontSize: 13, height: 1.5)),
                const SizedBox(height: 12),
                Text(s.t('verified_users'), style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                for (final u in store.users.values.where((x) => !x.isOwner))
                  ListTile(
                    dense: true,
                    leading: UserAvatar(imagePath: u.avatarPath, imageUrl: u.avatarUrl, name: u.displayName, radius: 19),
                    title: Text(u.displayName),
                    subtitle: Text('@${u.username}'),
                    trailing: Switch(value: u.verified, activeThumbColor: G.verified, onChanged: (v) => store.setUserVerified(u.id, v)),
                  ),
                const SizedBox(height: 8),
                Text(s.t('verified_channels'), style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                for (final ch in store.channels)
                  ListTile(
                    dense: true,
                    leading: UserAvatar(imagePath: ch.avatarPath, imageUrl: ch.avatarUrl, name: ch.name, radius: 19),
                    title: Text(ch.name),
                    subtitle: Text('@${ch.username}'),
                    trailing: Switch(value: ch.verified, activeThumbColor: G.verified, onChanged: (v) => store.setChannelVerified(ch.id, v)),
                  ),
                if (store.users.isEmpty && store.channels.isEmpty)
                  Text(s.t('no_results'), style: TextStyle(color: G.muted(context))),
              ]),
            ),
            const SizedBox(height: 14),
          ],

          _section(s.t('about_app')),
          GlassBox(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const ShadowLogo(size: 44),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.t('app_name'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  Text('${s.t('version_label')} 5.0.0', style: TextStyle(color: G.muted(context), fontSize: 12.5)),
                ]),
              ]),
              const SizedBox(height: 12),
              Text(s.t('about_app_sub'), style: TextStyle(color: G.muted(context), height: 1.5)),
              const SizedBox(height: 10),
              Row(children: [
                Icon(store.firebaseEnabled ? Icons.cloud_done_outlined : Icons.smartphone_outlined, size: 16, color: G.teal),
                const SizedBox(width: 7),
                Expanded(child: Text(store.firebaseEnabled ? 'Firebase ✓' : s.t('firebase_local_note'), style: TextStyle(color: G.muted(context), fontSize: 12.5))),
              ]),
            ]),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout, color: G.danger),
            label: Text(s.t('logout'), style: const TextStyle(color: G.danger, fontWeight: FontWeight.w800)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: G.danger),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
          ),
          const SizedBox(height: 10),
          Center(child: Text('${s.t('version_label')} 5.0.0 • Shadow Chat', style: TextStyle(color: G.muted(context), fontSize: 12))),
        ],
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(title, style: TextStyle(color: G.teal, fontWeight: FontWeight.w900, fontSize: 13.5)),
    );
  }

  Widget _switchTile(IconData icon, String title, bool value, Future<void> Function(bool) onChanged) {
    return SwitchListTile(
      secondary: Icon(icon, color: G.teal),
      title: Text(title),
      value: value,
      activeThumbColor: G.teal,
      onChanged: (v) { Pulse.tap(); onChanged(v); },
    );
  }

  void _statusSheet() {
    final s = store.strings;
    final options = [
      ('available', s.t('status_available'), Icons.circle, G.green),
      ('busy', s.t('status_busy'), Icons.do_not_disturb_on_outlined, G.danger),
      ('dnd', s.t('status_dnd'), Icons.notifications_off_outlined, G.gold),
      ('offline', s.t('status_offline'), Icons.cloud_off_outlined, G.muted(context)),
    ];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              for (final (value, label, icon, color) in options)
                ListTile(
                  leading: Icon(icon, color: color),
                  title: Text(label),
                  trailing: (store.currentUser?.status ?? 'available') == value ? const Icon(Icons.check, color: G.teal) : null,
                  onTap: () {
                    Navigator.pop(ctx);
                    store.updateProfile(status: value);
                  },
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
