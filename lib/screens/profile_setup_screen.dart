import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/pulse.dart';
import '../core/services.dart';
import '../core/store.dart';
import '../widgets/common.dart';
import 'photo_editor_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  final ShadowStore store;
  final bool isSetup;
  const ProfileSetupScreen({super.key, required this.store, this.isSetup = false});
  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  late final TextEditingController _name;
  late final TextEditingController _bio;
  String? _avatar;
  String _status = 'available';
  bool _busy = false;

  ShadowStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    final me = store.currentUser;
    _name = TextEditingController(text: me?.displayName ?? '');
    _bio = TextEditingController(text: me?.bio ?? '');
    _avatar = me?.avatarPath;
    _status = me?.status ?? 'available';
  }

  @override
  void dispose() { _name.dispose(); _bio.dispose(); super.dispose(); }

  Future<void> _pickPhoto() async {
    final s = store.strings;
    final source = await MediaTools.pickSourceSheet(context, galleryLabel: s.t('gallery'), cameraLabel: s.t('camera'));
    if (source == null || !mounted) return;
    final raw = await MediaTools.pickRaw(source);
    if (raw == null || !mounted) return;
    final edited = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => PhotoEditorScreen(store: store, imagePath: raw)),
    );
    if (edited != null && mounted) setState(() => _avatar = edited);
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    await store.updateProfile(
      displayName: _name.text.trim().isEmpty ? null : _name.text.trim(),
      bio: _bio.text.trim(),
      status: _status,
      avatarPath: _avatar,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    Pulse.celebrate();
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final me = store.currentUser;
    final statuses = ['available', 'busy', 'dnd', 'offline'];
    return Scaffold(
      appBar: AppBar(title: Text(widget.isSetup ? s.t('profile_setup_title') : s.t('edit_profile'))),
      body: MeshBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
            child: Column(children: [
              Text(widget.isSetup ? s.t('profile_setup_sub') : s.t('edit_profile'),
                  textAlign: TextAlign.center, style: TextStyle(color: G.muted(context), fontSize: 13)),
              const SizedBox(height: 18),
              // avatar with edit button + visitors counter
              Stack(children: [
                UserAvatar(imagePath: _avatar, name: _name.text.isEmpty ? (me?.displayName ?? 'S') : _name.text, radius: 46),
                PositionedDirectional(
                  bottom: 2, end: 2,
                  child: TapScale(
                    onTap: _pickPhoto,
                    child: Container(
                      width: 30, height: 30,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: G.teal, border: Border.all(color: Colors.white, width: 2), boxShadow: [BoxShadow(color: G.teal.withValues(alpha: 0.4), blurRadius: 8)]),
                      child: const Icon(Icons.edit_outlined, size: 15, color: Colors.white),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 10),
              Wrap(spacing: 8, children: [
                TapScale(onTap: _pickPhoto, child: _chip(Icons.photo_outlined, s.t('choose_avatar'))),
                if (_avatar != null)
                  TapScale(onTap: () => setState(() => _avatar = null), child: _chip(Icons.delete_outline, s.t('remove_photo'), danger: true)),
              ]),
              const SizedBox(height: 10),
              if (me != null)
                GlassBox(
                  a: 0.12,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.visibility_outlined, size: 17, color: G.teal),
                    const SizedBox(width: 7),
                    AnimatedCounter(value: me.profileViews, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                    const SizedBox(width: 5),
                    Text(s.t('profile_views'), style: TextStyle(color: G.muted(context), fontSize: 12.5)),
                    if (me.verified) ...[const SizedBox(width: 8), const VerifiedBadge(size: 16)],
                  ]),
                ),
              const SizedBox(height: 18),
              GlassBox(
                a: 0.13,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  TextField(
                    controller: _name,
                    decoration: InputDecoration(labelText: s.t('display_name'), hintText: s.t('display_name_hint'), prefixIcon: const Icon(Icons.person_outline, size: 19, color: G.teal)),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _bio,
                    maxLines: 2,
                    decoration: InputDecoration(labelText: s.t('bio'), hintText: s.t('bio_hint'), prefixIcon: const Icon(Icons.edit_outlined, size: 19, color: G.teal)),
                  ),
                  const SizedBox(height: 14),
                  Text(s.t('status_label'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final st in statuses)
                      TapScale(
                        onTap: () => setState(() => _status = st),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: _status == st ? G.teal : G.glass(context, a: 0.10),
                            border: Border.all(color: _status == st ? G.teal : G.glass(context, a: 0.14)),
                          ),
                          child: Text(s.t('status_$st'), style: TextStyle(color: _status == st ? Colors.white : null, fontSize: 13, fontWeight: FontWeight.w700)),
                        ),
                      ),
                  ]),
                  const SizedBox(height: 18),
                  Center(child: GButton(label: s.t('save_continue'), icon: Icons.check, loading: _busy, onPressed: _save)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String label, {bool danger = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: (danger ? G.danger : G.teal).withValues(alpha: 0.12),
        border: Border.all(color: (danger ? G.danger : G.teal).withValues(alpha: 0.3)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: danger ? G.danger : G.teal),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: danger ? G.danger : G.teal)),
      ]),
    );
  }
}
