import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/pulse.dart';
import '../core/store.dart';
import '../widgets/common.dart';
import 'profile_setup_screen.dart';

class SettingsScreen extends StatelessWidget {
  final ShadowStore store;
  const SettingsScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (ctx, _) {
        final s = store.strings;
        final me = store.currentUser;
        return Scaffold(
          appBar: AppBar(title: Text(s.t('settings'))),
          body: MeshBackground(
            child: SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 26),
                children: [
                  // profile card
                  TapScale(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProfileSetupScreen(store: store))),
                    child: GlassBox(
                      a: 0.13,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                      child: Row(children: [
                        UserAvatar(imagePath: me?.avatarPath, name: me?.displayName ?? 'S', radius: 26),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            NameWithBadge(me?.displayName ?? '', verified: me?.verified ?? false, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                            const SizedBox(height: 2),
                            Text(me?.handle ?? '', style: TextStyle(fontSize: 12.5, color: G.muted(context))),
                            if (me != null) ...[
                              const SizedBox(height: 3),
                              Row(mainAxisSize: MainAxisSize.min, children: [
                                const Icon(Icons.visibility_outlined, size: 14, color: G.teal),
                                const SizedBox(width: 5),
                                AnimatedCounter(value: me.profileViews, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                                const SizedBox(width: 4),
                                Text(s.t('profile_views'), style: TextStyle(fontSize: 12, color: G.muted(context))),
                                const SizedBox(width: 10),
                                const Icon(Icons.emoji_events_outlined, size: 14, color: G.gold),
                                const SizedBox(width: 4),
                                Text('${store.myPoints} ${s.t('my_points')}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: G.gold)),
                              ]),
                            ],
                          ]),
                        ),
                        const Icon(Icons.arrow_forward_ios_outlined, size: 15, color: G.teal),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _sectionTitle(s.t('language')),
                  _card(context, [
                    _seg(context, [
                      ('العربية', store.languageCode == 'ar', () => store.setLanguage('ar')),
                      ('English', store.languageCode == 'en', () => store.setLanguage('en')),
                    ]),
                  ]),
                  const SizedBox(height: 12),
                  _sectionTitle(s.t('app_theme')),
                  _card(context, [
                    _seg(context, [
                      (s.t('dark'), store.themeMode == 'dark', () => store.setThemeMode('dark')),
                      (s.t('light'), store.themeMode == 'light', () => store.setThemeMode('light')),
                      (s.t('follow_system'), store.themeMode == 'system', () => store.setThemeMode('system')),
                    ]),
                  ]),
                  const SizedBox(height: 12),
                  _sectionTitle(s.t('settings')),
                  _card(context, [
                    _switchTile(Icons.notifications_outlined, G.teal, s.t('notifications'), store.notificationsOn, store.setNotifications),
                    _divider(),
                    _switchTile(Icons.volume_up_outlined, G.violet, s.t('sound'), store.soundOn, (v) { store.setSound(v); Pulse.soundOn = v; }),
                    _divider(),
                    _switchTile(Icons.vibration_outlined, G.pink, s.t('haptics'), store.hapticsOn, (v) { store.setHaptics(v); Pulse.hapticsOn = v; }),
                    _divider(),
                    _switchTile(Icons.phone_android_outlined, G.blue, s.t('hide_phone'), store.hidePhone, store.setHidePhone),
                    _divider(),
                    _switchTile(Icons.done_all, G.gold, s.t('read_receipts'), store.readReceipts, store.setReadReceipts),
                  ]),
                  const SizedBox(height: 12),
                  _sectionTitle(s.t('about_app')),
                  _card(context, [
                    ListTile(
                      leading: const Icon(Icons.info_outline, color: G.teal, size: 20),
                      title: Text(s.t('about_app')),
                      subtitle: Text(s.t('about_app_sub')),
                    ),
                    _divider(),
                    ListTile(
                      leading: const Icon(Icons.new_releases_outlined, color: G.violet, size: 20),
                      title: Text(s.t('version_label')),
                      trailing: const Text('4.0.0', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ]),
                  if (store.isOwner) ...[
                    const SizedBox(height: 16),
                    _adminPanel(context, s),
                  ] else ...[
                    const SizedBox(height: 14),
                    Center(child: Text(s.t('owner_only_hint'), style: TextStyle(color: G.muted(context), fontSize: 12))),
                  ],
                  const SizedBox(height: 18),
                  Center(
                    child: TapScale(
                      onTap: () => _confirmLogout(context, s),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                        decoration: BoxDecoration(color: G.danger.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20), border: Border.all(color: G.danger.withValues(alpha: 0.32))),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.logout_outlined, size: 17, color: G.danger),
                          const SizedBox(width: 7),
                          Text(s.t('logout'), style: const TextStyle(color: G.danger, fontWeight: FontWeight.w800, fontSize: 13.5)),
                        ]),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String t, [BuildContext? ctx]) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, bottom: 7),
      child: Text(t, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: ctx == null ? G.teal : G.muted(ctx))),
    );
  }

  Widget _card(BuildContext context, List<Widget> children) {
    return GlassBox(a: 0.12, padding: const EdgeInsets.symmetric(vertical: 4), child: Column(children: children));
  }

  Widget _divider() => const Divider(height: 1, indent: 56, endIndent: 16);

  Widget _seg(BuildContext context, List<(String, bool, VoidCallback)> opts) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      child: Row(children: [
        for (final (label, active, onTap) in opts)
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: TapScale(
                onTap: onTap,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 38,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: active ? G.teal : G.glass(context, a: 0.10),
                    border: Border.all(color: active ? G.teal : G.glass(context, a: 0.14)),
                  ),
                  alignment: Alignment.center,
                  child: Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: active ? Colors.white : null)),
                ),
              ),
            ),
          ),
      ]),
    );
  }

  Widget _switchTile(IconData icon, Color color, String label, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      secondary: Icon(icon, color: color, size: 20),
      title: Text(label, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
      value: value,
      activeThumbColor: G.teal,
      onChanged: onChanged,
    );
  }

  Widget _adminPanel(BuildContext context, dynamic s) {
    final others = store.users.values.where((u) => !u.isOwner).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsetsDirectional.only(start: 4, bottom: 7),
        child: Row(children: [
          const Icon(Icons.admin_panel_settings_outlined, size: 16, color: G.gold),
          const SizedBox(width: 6),
          Text(s.t('admin_panel'), style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: G.gold)),
        ]),
      ),
      GlassBox(
        a: 0.12,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(s.t('admin_panel_sub'), style: TextStyle(fontSize: 12, color: G.muted(context), height: 1.5)),
          const SizedBox(height: 10),
          Text(s.t('verified_users'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          for (final u in others)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Row(mainAxisSize: MainAxisSize.min, children: [
                Flexible(child: Text(u.displayName, overflow: TextOverflow.ellipsis)),
                const SizedBox(width: 6),
                Text(u.handle, style: TextStyle(fontSize: 11.5, color: G.muted(context))),
              ]),
              value: u.verified,
              activeThumbColor: G.verified,
              onChanged: (v) => store.setUserVerified(u.username, v),
            ),
          const SizedBox(height: 6),
          Text(s.t('verified_channels'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          for (final c in store.channels)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(c.name),
              subtitle: Text(c.handle, style: TextStyle(fontSize: 11.5, color: G.muted(context))),
              value: c.verified,
              activeThumbColor: G.verified,
              onChanged: (v) => store.setChannelVerified(c.id, v),
            ),
          const SizedBox(height: 6),
        ]),
      ),
    ]);
  }

  void _confirmLogout(BuildContext context, dynamic s) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(s.t('logout_confirm')),
        content: Text(s.t('logout_confirm_sub')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.t('cancel'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: G.danger, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
            onPressed: () async {
              Navigator.pop(ctx);
              await store.logout();
            },
            child: Text(s.t('logout')),
          ),
        ],
      ),
    );
  }
}
