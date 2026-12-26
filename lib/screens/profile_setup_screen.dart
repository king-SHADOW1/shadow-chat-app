import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/store.dart';
import '../widgets/common.dart';

/// Post-registration profile step (and reusable for later edits):
/// display name, optional photo, bio and status.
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

  Future<void> _pick(ImageSource source) async {
    final file = await ImagePicker()
        .pickImage(source: source, maxWidth: 512, maxHeight: 512);
    if (file == null || !mounted) return;
    setState(() {
      _avatarPath = file.path;
      _clearAvatar = false;
    });
  }

  void _sheet() {
    final s = store.strings;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(s.t('gallery')),
              onTap: () {
                Navigator.pop(ctx);
                _pick(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(s.t('camera')),
              onTap: () {
                Navigator.pop(ctx);
                _pick(ImageSource.camera);
              },
            ),
            if (_avatarPath != null || store.currentUser?.avatarPath != null)
              ListTile(
                leading:
                    const Icon(Icons.delete_outline, color: Colors.redAccent),
                title: Text(s.t('remove_photo'),
                    style: const TextStyle(color: Colors.redAccent)),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() {
                    _avatarPath = null;
                    _clearAvatar = true;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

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
      appBar: widget.isFirstSetup
          ? null
          : AppBar(title: Text(s.t('edit_profile'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.isFirstSetup) ...[
                const SizedBox(height: 12),
                Center(child: ShadowLogo(size: 72)),
                const SizedBox(height: 16),
                Text(s.t('profile_setup_title'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium),
                const SizedBox(height: 6),
                Text(s.t('profile_setup_sub'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.65))),
                const SizedBox(height: 8),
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
              const SizedBox(height: 22),
              Center(
                child: Stack(
                  children: [
                    UserAvatar(
                      imagePath: _clearAvatar ? null : _avatarPath,
                      name: _nameCtrl.text.isEmpty ? 'S' : _nameCtrl.text,
                      radius: 52,
                    ),
                    PositionedDirectional(
                      bottom: 0,
                      end: 0,
                      child: GestureDetector(
                        onTap: _sheet,
                        child: Container(
                          padding: const EdgeInsets.all(9),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF14B8A6),
                          ),
                          child: const Icon(Icons.camera_alt,
                              size: 18, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              TextButton(onPressed: _sheet, child: Text(s.t('choose_avatar'))),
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
                  DropdownMenuItem(
                      value: 'available', child: Text(s.t('status_available'))),
                  DropdownMenuItem(
                      value: 'busy', child: Text(s.t('status_busy'))),
                  DropdownMenuItem(
                      value: 'dnd', child: Text(s.t('status_dnd'))),
                  DropdownMenuItem(
                      value: 'offline', child: Text(s.t('status_offline'))),
                ],
                onChanged: (v) => setState(() => _status = v ?? 'available'),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _save,
                child: Text(widget.isFirstSetup
                    ? s.t('save_continue')
                    : s.t('save_changes')),
              ),
              if (widget.isFirstSetup) ...[
                const SizedBox(height: 10),
                TextButton(
                  onPressed: widget.onDone,
                  child: Text(s.t('skip')),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
