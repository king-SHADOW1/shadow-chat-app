import 'dart:io';

import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/models.dart';
import '../core/pulse.dart';
import '../core/services.dart';
import '../core/store.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';
import 'photo_editor_screen.dart';

class StoriesScreen extends StatefulWidget {
  final ShadowStore store;
  const StoriesScreen({super.key, required this.store});
  @override
  State<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends State<StoriesScreen> {
  ShadowStore get store => widget.store;

  String _ago(DateTime dt) {
    final d = DateTime.now().difference(dt);
    if (d.inMinutes < 1) return 'الآن';
    if (d.inMinutes < 60) return '${d.inMinutes}m';
    if (d.inHours < 24) return '${d.inHours}h';
    return '${d.inDays}d';
  }

  void _viewStory(StoryItem st) {
    final s = store.strings;
    store.viewStory(st.id);
    showModalBottomSheet<void>(
      context: context, backgroundColor: Colors.transparent, isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            a: 0.16,
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                UserAvatar(name: st.ownerName, radius: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    NameWithBadge(st.ownerName, verified: store.users[st.ownerUsername]?.verified ?? false, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                    Text('@${st.ownerUsername} • ${_ago(st.time)}', style: TextStyle(fontSize: 11.5, color: G.muted(context))),
                  ]),
                ),
                TapScale(onTap: () => Navigator.pop(ctx), child: const Icon(Icons.close, size: 20)),
              ]),
              const SizedBox(height: 12),
              if (st.imagePath != null && File(st.imagePath!).existsSync())
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.file(File(st.imagePath!), fit: BoxFit.cover, width: double.infinity, height: 260,
                      errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined, size: 30)),
                ),
              if (st.text != null && st.text!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(st.text!, style: const TextStyle(fontSize: 16, height: 1.45, fontWeight: FontWeight.w600)),
              ],
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  child: TapScale(
                    onTap: () {
                      Navigator.pop(ctx);
                      final t = store.getOrCreateDirect(st.ownerUsername);
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatScreen(store: store, threadId: t.id)));
                    },
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: G.teal.withValues(alpha: 0.14), border: Border.all(color: G.teal.withValues(alpha: 0.3))),
                      alignment: Alignment.center,
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.reply_outlined, size: 16, color: G.teal),
                        const SizedBox(width: 6),
                        Text(s.t('story_reply'), style: const TextStyle(color: G.teal, fontWeight: FontWeight.w800, fontSize: 13)),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: G.glass(context, a: 0.12)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.visibility_outlined, size: 15, color: G.teal),
                    const SizedBox(width: 5),
                    Text('${st.viewers.length}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                  ]),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  Future<void> _addStory() async {
    final s = store.strings;
    final ctrl = TextEditingController();
    String? imagePath;
    await showModalBottomSheet<void>(
      context: context, backgroundColor: Colors.transparent, isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + MediaQuery.of(ctx).viewInsets.bottom),
          child: GlassBox(
            padding: const EdgeInsets.all(16),
            child: StatefulBuilder(
              builder: (ctx2, setLocal) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  const Icon(Icons.auto_awesome_outlined, color: G.pink, size: 20),
                  const SizedBox(width: 8),
                  Text(s.t('add_story'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5)),
                ]),
                const SizedBox(height: 14),
                TextField(controller: ctrl, maxLines: 3, decoration: InputDecoration(hintText: s.t('story_text_hint'))),
                const SizedBox(height: 10),
                if (imagePath != null)
                  ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.file(File(imagePath!), height: 150, width: double.infinity, fit: BoxFit.cover))
                else
                  TapScale(
                    onTap: () async {
                      final source = await MediaTools.pickSourceSheet(context, galleryLabel: s.t('gallery'), cameraLabel: s.t('camera'));
                      if (source == null || !mounted) return;
                      final raw = await MediaTools.pickRaw(source);
                      if (raw == null || !mounted) return;
                      final edited = await Navigator.of(context).push<String>(
                        MaterialPageRoute(builder: (_) => PhotoEditorScreen(store: store, imagePath: raw)),
                      );
                      if (edited != null) setLocal(() => imagePath = edited);
                    },
                    child: Container(
                      height: 84,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: G.glass(context, a: 0.10), border: Border.all(color: G.glass(context, a: 0.16))),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Icon(Icons.photo_outlined, color: G.teal, size: 24),
                        const SizedBox(height: 6),
                        Text(s.t('send_photo'), style: TextStyle(fontSize: 12.5, color: G.muted(context), fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  ),
                const SizedBox(height: 16),
                Center(
                  child: GButton(
                    label: s.t('add_story'),
                    icon: Icons.add,
                    onPressed: () {
                      if (ctrl.text.trim().isEmpty && imagePath == null) return;
                      Navigator.pop(ctx);
                      Pulse.celebrate();
                      store.addStory(text: ctrl.text.trim().isEmpty ? null : ctrl.text.trim(), imagePath: imagePath);
                    },
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final me = store.currentUser;
    final mine = store.activeStories.where((x) => x.ownerUsername == me?.username).toList();
    final others = store.activeStories.where((x) => x.ownerUsername != me?.username).toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Row(children: [
          const Icon(Icons.auto_awesome_outlined, color: G.pink, size: 22),
          const SizedBox(width: 8),
          Text(s.t('stories_title'), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
          const Spacer(),
          TapScale(
            onTap: _addStory,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
              decoration: BoxDecoration(color: G.pink, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: G.pink.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))]),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.add, size: 16, color: Colors.white),
                const SizedBox(width: 4),
                Text(s.t('add_story'), style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w800)),
              ]),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 2, 12, 96),
          children: [
            if (me != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TapScale(
                  onTap: _addStory,
                  child: GlassBox(
                    a: 0.11,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    child: Row(children: [
                      Stack(children: [
                        UserAvatar(imagePath: me.avatarPath, name: me.displayName, radius: 24),
                        PositionedDirectional(
                          bottom: 0, end: 0,
                          child: Container(width: 20, height: 20, decoration: BoxDecoration(shape: BoxShape.circle, color: G.pink, border: Border.all(color: Colors.white, width: 2)), child: const Icon(Icons.add, size: 12, color: Colors.white)),
                        ),
                      ]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(s.t('my_story'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                          Text(mine.isEmpty ? s.t('add_story') : '${mine.length} • ${mine.first.viewers.length} ${s.t('story_viewers')}', style: TextStyle(fontSize: 12, color: G.muted(context))),
                        ]),
                      ),
                      const Icon(Icons.arrow_forward_ios_outlined, size: 15, color: G.teal),
                    ]),
                  ),
                ),
              ),
            for (final st in others)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TapScale(
                  onTap: () => _viewStory(st),
                  child: GlassBox(
                    a: 0.11,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    child: Row(children: [
                      Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [G.pink, G.gold])),
                        child: UserAvatar(imagePath: store.users[st.ownerUsername]?.avatarPath, name: st.ownerName, radius: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          NameWithBadge(st.ownerName, verified: store.users[st.ownerUsername]?.verified ?? false, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 2),
                          Text(st.text ?? s.t('send_photo'), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: G.muted(context))),
                        ]),
                      ),
                      Text(_ago(st.time), style: TextStyle(fontSize: 11.5, color: G.muted(context))),
                    ]),
                  ),
                ),
              ),
            if (others.isEmpty && mine.isEmpty)
              EmptyState(icon: Icons.auto_awesome_outlined, title: s.t('stories_title'), subtitle: s.t('add_story')),
          ],
        ),
      ),
    ]);
  }
}
