import 'package:flutter/material.dart';

import '../core/models.dart';
import '../core/store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'auth_screen.dart';
import 'profile_setup_screen.dart';

/// Settings: profile, language (AR RTL / EN LTR), appearance, toggles,
/// optional AI key, about — and the OWNER-ONLY verification panel.
class SettingsScreen extends StatelessWidget {
  final ShadowStore store;
  const SettingsScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final theme = Theme.of(context);
    final me = store.currentUser;

    return Scaffold(
      appBar: AppBar(title: Text(s.t('settings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile header
          Card(
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              leading: UserAvatar(
                imagePath: me?.avatarPath,
                name: me?.displayName ?? 'S',
                radius: 28,
              ),
              title: Row(
                children: [
                  Flexible(
                    child: Text(me?.displayName ?? '',
                        overflow: TextOverflow.ellipsis),
                  ),
                  if (me?.verified == true) ...[
                    const SizedBox(width: 6),
                    const VerifiedBadge(),
                  ],
                  if (me?.isOwner == true) ...[
                    const SizedBox(width: 8),
                    Chip(
                      visualDensity: VisualDensity.compact,
                      avatar: const Icon(Icons.admin_panel_settings,
                          size: 15, color: ShadowPalette.gold),
                      label: Text(s.t('owner_badge'),
                          style: const TextStyle(
                              fontSize: 11.5, fontWeight: FontWeight.w800)),
                    ),
                  ],
                ],
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(me?.handle ?? '',
                      textDirection: TextDirection.ltr),
                  if ((me?.bio ?? '').isNotEmpty)
                    Text(me!.bio,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => ProfileSetupScreen(store: store)),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Language
          _SectionTitle(s.t('language')),
          Card(
            child: Column(
              children: [
                RadioListTile<String>(
                  value: 'ar',
                  groupValue: store.languageCode,
                  title: Text(s.t('language_ar')),
                  subtitle: const Text('العربية — اتجاه من اليمين لليُسر (RTL)'),
                  onChanged: (v) => store.setLanguage(v ?? 'ar'),
                ),
                RadioListTile<String>(
                  value: 'en',
                  groupValue: store.languageCode,
                  title: Text(s.t('language_en')),
                  subtitle: const Text('English — Left to Right (LTR)'),
                  onChanged: (v) => store.setLanguage(v ?? 'en'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Appearance
          _SectionTitle(s.t('app_theme')),
          Card(
            child: Column(
              children: [
                RadioListTile<String>(
                  value: 'dark',
                  groupValue: store.themeMode,
                  title: Text(s.t('dark')),
                  secondary: const Icon(Icons.dark_mode_outlined),
                  onChanged: (v) => store.setThemeMode(v ?? 'dark'),
                ),
                RadioListTile<String>(
                  value: 'light',
                  groupValue: store.themeMode,
                  title: Text(s.t('light')),
                  secondary: const Icon(Icons.light_mode_outlined),
                  onChanged: (v) => store.setThemeMode(v ?? 'light'),
                ),
                RadioListTile<String>(
                  value: 'system',
                  groupValue: store.themeMode,
                  title: Text(s.t('follow_system')),
                  secondary: const Icon(Icons.phone_android_outlined),
                  onChanged: (v) => store.setThemeMode(v ?? 'system'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Preferences
          _SectionTitle(s.t('notifications')),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: store.notificationsOn,
                  title: Text(s.t('notifications')),
                  secondary: const Icon(Icons.notifications_outlined),
                  onChanged: store.setNotifications,
                ),
                SwitchListTile(
                  value: store.hidePhone,
                  title: Text(s.t('hide_phone')),
                  secondary: const Icon(Icons.phone_iphone_outlined),
                  onChanged: store.setHidePhone,
                ),
                SwitchListTile(
                  value: store.readReceipts,
                  title: Text(s.t('read_receipts')),
                  secondary: const Icon(Icons.done_all),
                  onChanged: store.setReadReceipts,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // AI key (optional advanced model)
          _SectionTitle(s.t('ai_key_title')),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(s.t('ai_key_sub'), style: theme.textTheme.bodySmall),
                  const SizedBox(height: 12),
                  _AiKeyForm(store: store),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // OWNER-ONLY verification panel
          if (store.isOwner) ...[
            _SectionTitle(s.t('admin_panel')),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.admin_panel_settings,
                            color: ShadowPalette.gold),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(s.t('admin_panel_sub'),
                              style: theme.textTheme.bodySmall),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(s.t('verified_users'),
                        style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    ..._ownerUserRows(context),
                    const SizedBox(height: 16),
                    Text(s.t('verified_channels'),
                        style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    ..._ownerChannelRows(context),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: theme.dividerColor.withValues(alpha: 0.6)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_user_outlined,
                      color: ShadowPalette.gold),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(s.t('owner_only_hint'),
                        style: theme.textTheme.bodySmall),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // About
          _SectionTitle(s.t('about_app')),
          Card(
            child: ListTile(
              leading: const ShadowLogo(size: 44),
              title: Text(s.t('app_name')),
              subtitle: Text(
                  '${s.t('about_app_sub')}\n${s.t('version_label')}: 2.0.0'),
            ),
          ),
          const SizedBox(height: 20),

          OutlinedButton.icon(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            label: Text(s.t('logout'),
                style: const TextStyle(color: Colors.redAccent)),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(s.t('logout_confirm')),
                  content: Text(s.t('logout_confirm_sub')),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: Text(s.t('cancel'))),
                    FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(s.t('logout'))),
                  ],
                ),
              );
              if (ok == true) {
                await store.logout();
                if (!context.mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                      builder: (_) => AuthScreen(store: store)),
                  (r) => false,
                );
              }
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  List<Widget> _ownerUserRows(BuildContext context) {
    final s = store.strings;
    final list = store.users.values.toList()
      ..sort((a, b) => a.displayName.compareTo(b.displayName));
    return list.map((u) {
      return SwitchListTile(
        contentPadding: EdgeInsets.zero,
        value: u.verified,
        title: NameWithBadge(u.displayName, verified: u.verified),
        subtitle: Text(u.handle, textDirection: TextDirection.ltr),
        onChanged: u.isOwner
            ? null // owner badge cannot be removed from self
            : (v) => store.setUserVerified(u.username, v),
        secondary: UserAvatar(
            imagePath: u.avatarPath, name: u.displayName, radius: 20),
      );
    }).toList();
  }

  List<Widget> _ownerChannelRows(BuildContext context) {
    return store.channels.map((ch) {
      return SwitchListTile(
        contentPadding: EdgeInsets.zero,
        value: ch.verified,
        title: NameWithBadge(ch.name, verified: ch.verified),
        subtitle: Text(ch.handle, textDirection: TextDirection.ltr),
        onChanged: (v) => store.setChannelVerified(ch.id, v),
        secondary: const CircleAvatar(
          radius: 20,
          backgroundColor: Color(0xFF1B2F4D),
          child: Icon(Icons.campaign, color: Colors.white, size: 20),
        ),
      );
    }).toList();
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: ShadowPalette.teal,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _AiKeyForm extends StatefulWidget {
  final ShadowStore store;
  const _AiKeyForm({required this.store});

  @override
  State<_AiKeyForm> createState() => _AiKeyFormState();
}

class _AiKeyFormState extends State<_AiKeyForm> {
  late final TextEditingController _keyCtrl;
  late final TextEditingController _modelCtrl;

  @override
  void initState() {
    super.initState();
    _keyCtrl = TextEditingController(text: widget.store.aiApiKey ?? '');
    _modelCtrl = TextEditingController(text: widget.store.aiModel);
  }

  @override
  void dispose() {
    _keyCtrl.dispose();
    _modelCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store.strings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _keyCtrl,
          obscureText: true,
          decoration: InputDecoration(
            labelText: s.t('ai_key_title'),
            hintText: s.t('ai_key_hint'),
            prefixIcon: const Icon(Icons.vpn_key_outlined),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _modelCtrl,
          decoration: InputDecoration(
            labelText: s.t('ai_model_hint'),
            prefixIcon: const Icon(Icons.model_training_outlined),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () async {
            await widget.store
                .saveAiSettings(_keyCtrl.text, _modelCtrl.text);
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(s.t('ai_saved'))),
            );
          },
          child: Text(s.t('ai_save')),
        ),
      ],
    );
  }
}
