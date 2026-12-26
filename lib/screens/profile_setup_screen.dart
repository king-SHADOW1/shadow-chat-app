import 'package:flutter/material.dart';

import '../core/media_tools.dart';
import '../core/store.dart';
import '../widgets/common.dart';

/// Profile setup / edit: name, optional photo (preview -> change/remove),
/// bio, status. Buttons are correctly sized, permissions just-in-time.
class ProfileSetupScreen extends StatefulWidget {
  final ShadowStore store;
  final bool isFirstSetup;
  final VoidCallback? onDone;
  const ProfileSetupScreen({
    super.key,
    required this.store,
    this.isFirstSetup = false,
    this.onDone,
  });

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _bioCtrl;
  late String _status;
  String? _avatarPath;
  bool _clearAvatar = false;

  ShadowStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    final u = store.currentUser;
    _nameCtrl = TextEditingController(text: u?.displayName ?? '');
    _bioCtrl = TextEditingController(text: u?.bio ?? '');
    _status = u?.status ?? 'available';
    _avatarPath = u?.avatarPath;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final path = await MediaTools.pickFromSheet(context);
    if (path == null || !mounted) return;
    setState(() {
      _avatarPath = path;
      _clearAvatar = false;
    });
  }

  void _remove() => setState(() {
        _avatarPath = null;
        _clearAvatar = true;
      });

  Future<void> _save() async {
    await store.updateProfile(
      displayName: _nameCtrl.text,
      bio: _bioCtrl.text,
      status: _status,
      avatarPath: _avatarPath,
      clearAvatar: _clearAvatar,
    );
    if (!mounted) return;
    if (widget.onDone != null) {
      widget.onDone!();
    } else {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(store.strings.t('saved_successfully'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final theme = Theme.of(context);
    final u = store.currentUser;
    return Scaffold(
      appBar: widget.isFirstSetup ? null : AppBar(title: Text(s.t('edit_profile'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.isFirstSetup) ...[
                const SizedBox(height: 10),
                Center(child: ShadowLogo(size: 76)),
                const SizedBox(height: 16),
                Text(s.t('profile_setup_title'),
                    textAlign: TextAlign.center, style: theme.textTheme.headlineMedium),
                const SizedBox(height: 6),
                Text(s.t('profile_setup_sub'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.62))),
                const SizedBox(height: 10),
              ],
              if (u != null)
                Center(
                  child: Chip(
                    avatar: const Icon(Icons.alternate_email, size: 16),
                    label: Text(u.handle,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              const SizedBox(height: 24),
              Center(
                child: Stack(
                  children: [
                    UserAvatar(
                      imagePath: _clearAvatar ? null : _avatarPath,
                      name: _nameCtrl.text.isEmpty ? 'S' : _nameCtrl.text,
                      radius: 56,
                    ),
                    PositionedDirectional(
                      bottom: 0,
                      end: 0,
                      child: GestureDetector(
                        onTap: _pick,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF00A884),
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(Icons.camera_alt, size: 19, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton.icon(
                    onPressed: _pick,
                    icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                    label: Text(s.t('choose_avatar')),
                  ),
                  if ((_avatarPath != null && _avatarPath!.isNotEmpty) || u?.avatarPath != null)
                    if (!_clearAvatar)
                      TextButton.icon(
                        onPressed: _remove,
                        icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                        label: Text(s.t('remove_photo'),
                            style: const TextStyle(color: Colors.redAccent)),
                      ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameCtrl,
                decoration: InputDecoration(
                  labelText: s.t('display_name'),
                  hintText: s.t('display_name_hint'),
                  prefixIcon: const Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _bioCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: s.t('bio'),
                  hintText: s.t('bio_hint'),
                  prefixIcon: const Icon(Icons.notes_outlined),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: InputDecoration(
                  labelText: s.t('status'),
                  prefixIcon: const Icon(Icons.circle_outlined),
                ),
                items: [
                  DropdownMenuItem(value: 'available', child: Text(s.t('status_available'))),
                  DropdownMenuItem(value: 'busy', child: Text(s.t('status_busy'))),
                  DropdownMenuItem(value: 'dnd', child: Text(s.t('status_dnd'))),
                  DropdownMenuItem(value: 'offline', child: Text(s.t('status_offline'))),
                ],
                onChanged: (v) => setState(() => _status = v ?? 'available'),
              ),
              const SizedBox(height: 28),
              PrimaryActionButton(
                label: widget.isFirstSetup ? s.t('save_continue') : s.t('save_changes'),
                icon: Icons.check,
                onPressed: _save,
              ),
              if (widget.isFirstSetup) ...[
                const SizedBox(height: 10),
                Center(
                  child: TextButton(
                    onPressed: widget.onDone,
                    child: Text(s.t('skip')),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
