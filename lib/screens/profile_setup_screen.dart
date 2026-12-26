import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/services.dart';
import '../core/store.dart';
import '../widgets/common.dart';

class ProfileSetupScreen extends StatefulWidget {
  final ShadowStore store;
  final bool isEdit;
  const ProfileSetupScreen({super.key, required this.store, this.isEdit = false});
  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  late final TextEditingController _name;
  late final TextEditingController _bio;
  String? _avatarPath;
  bool _busy = false;

  ShadowStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    final me = store.currentUser;
    _name = TextEditingController(text: me?.displayName ?? '');
    _bio = TextEditingController(text: me?.bio ?? '');
    _avatarPath = me?.avatarPath;
  }

  @override
  void dispose() { _name.dispose(); _bio.dispose(); super.dispose(); }

  Future<void> _pick() async {
    final src = await MediaTools.pickSourceSheet(context, galleryLabel: store.strings.t('gallery'), cameraLabel: store.strings.t('camera'));
    if (src == null) return;
    final raw = await MediaTools.pickRaw(src);
    if (raw == null) return;
    final copied = await MediaTools.copyToApp(raw, sub: 'avatars');
    setState(() => _avatarPath = copied);
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    await store.updateProfile(
      displayName: _name.text.trim().isEmpty ? null : _name.text.trim(),
      bio: _bio.text,
      avatarPath: _avatarPath,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final me = store.currentUser;
    return Scaffold(
      appBar: AppBar(title: Text(widget.isEdit ? s.t('edit_profile') : s.t('profile_setup_title'))),
      body: MeshBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              Text(widget.isEdit ? s.t('edit_profile') : s.t('profile_setup_sub'),
                  textAlign: TextAlign.center, style: TextStyle(color: G.muted(context), height: 1.5)),
              const SizedBox(height: 22),
              TapScale(
                onTap: _pick,
                child: Stack(alignment: Alignment.bottomRight, children: [
                  UserAvatar(imagePath: _avatarPath, imageUrl: me?.avatarUrl, name: _name.text.isEmpty ? (me?.displayName ?? 'S') : _name.text, radius: 56),
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: G.teal, border: Border.all(color: G.surface(context), width: 2.5)),
                    child: const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 18),
                  ),
                ]),
              ),
              const SizedBox(height: 8),
              Text(s.t('choose_avatar'), style: const TextStyle(color: G.teal, fontWeight: FontWeight.w700)),
              if (_avatarPath != null)
                TextButton(
                  onPressed: () async {
                    await store.updateProfile(clearAvatar: true);
                    setState(() => _avatarPath = null);
                  },
                  child: Text(s.t('remove_photo'), style: const TextStyle(color: G.danger)),
                ),
              const SizedBox(height: 16),
              GlassBox(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  TextField(
                    controller: _name,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(labelText: s.t('display_name'), hintText: s.t('display_name_hint'), prefixIcon: const Icon(Icons.person_outline, size: 19, color: G.teal)),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _bio,
                    maxLines: 3,
                    decoration: InputDecoration(labelText: s.t('bio'), hintText: s.t('bio_hint'), prefixIcon: const Icon(Icons.edit_outlined, size: 19, color: G.teal)),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(color: G.inputFill(context), borderRadius: BorderRadius.circular(13)),
                    child: Row(children: [
                      const Icon(Icons.alternate_email_outlined, size: 17, color: G.teal),
                      const SizedBox(width: 8),
                      Text('@${me?.username ?? ''}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      const Spacer(),
                      if (me?.verified == true) const VerifiedBadge(size: 17),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 20),
              GButton(label: widget.isEdit ? s.t('done') : s.t('save_continue'), icon: Icons.check, loading: _busy, onPressed: _save),
              if (!widget.isEdit)
                TextButton(onPressed: () => Navigator.pop(context), child: Text(s.t('skip'))),
            ]),
          ),
        ),
      ),
    );
  }
}
