import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/design.dart';
import '../core/models.dart';
import '../core/services.dart';
import '../core/store.dart';
import '../widgets/common.dart';

class StoriesScreen extends StatefulWidget {
  final ShadowStore store;
  final bool startAdd;
  final String? startOwnerUid;
  const StoriesScreen({super.key, required this.store, this.startAdd = false, this.startOwnerUid});
  @override
  State<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends State<StoriesScreen> {
  ShadowStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.startAdd) _addStory();
      if (widget.startOwnerUid != null) _openOwner(widget.startOwnerUid!);
    });
  }

  void _openOwner(String uid) {
    final list = store.activeStories.where((s) => s.ownerUid == uid).toList()
      ..sort((a, b) => a.time.compareTo(b.time));
    if (list.isEmpty) return;
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => _StoryViewer(store: store, stories: list, startIndex: 0)));
  }

  Future<void> _addStory() async {
    final s = store.strings;
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              ListTile(leading: const Icon(Icons.text_fields, color: G.teal), title: Text(s.t('story_text_hint')), onTap: () => Navigator.pop(ctx, 'text')),
              ListTile(leading: const Icon(Icons.photo_library_outlined, color: G.violet), title: Text(s.t('gallery')), onTap: () => Navigator.pop(ctx, 'gallery')),
              ListTile(leading: const Icon(Icons.photo_camera_outlined, color: G.gold), title: Text(s.t('camera')), onTap: () => Navigator.pop(ctx, 'camera')),
            ]),
          ),
        ),
      ),
    );
    if (choice == null || !mounted) return;
    if (choice == 'text') {
      final c = TextEditingController();
      final text = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(s.t('add_story')),
          content: TextField(controller: c, autofocus: true, maxLines: 3, decoration: InputDecoration(hintText: s.t('story_text_hint'))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.t('cancel'))),
            FilledButton(style: FilledButton.styleFrom(backgroundColor: G.teal), onPressed: () => Navigator.pop(ctx, c.text), child: Text(s.t('add'))),
          ],
        ),
      );
      if (text != null && text.trim().isNotEmpty) await store.addStory(text: text.trim());
    } else {
      final src = choice == 'camera' ? ImageSource.camera : ImageSource.gallery;
      final raw = await MediaTools.pickRaw(src);
      if (raw == null) return;
      final copied = await MediaTools.copyToApp(raw, sub: 'stories');
      await store.addStory(imagePath: copied);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final me = store.currentUser;
    final mine = store.activeStories.where((x) => x.ownerUid == store.myUid).toList();
    final byOwner = <String, List<StoryItem>>{};
    for (final st in store.activeStories) {
      if (st.ownerUid != store.myUid) byOwner.putIfAbsent(st.ownerUid, () => []).add(st);
    }
    final owners = byOwner.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('stories_title')),
        actions: [
          IconButton(icon: const Icon(Icons.add_circle_outline), tooltip: s.t('add_story'), onPressed: _addStory),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: G.teal, foregroundColor: Colors.white,
        onPressed: _addStory,
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          ListTile(
            leading: Stack(children: [
              UserAvatar(imagePath: me?.avatarPath, imageUrl: me?.avatarUrl, name: me?.displayName ?? 'S', radius: 26),
              PositionedDirectional(
                bottom: 0, end: 0,
                child: Container(width: 19, height: 19, decoration: BoxDecoration(shape: BoxShape.circle, color: G.teal, border: Border.all(color: G.surface(context), width: 2)), child: const Icon(Icons.add, size: 12, color: Colors.white)),
              ),
            ]),
            title: Text(s.t('my_story'), style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text(mine.isEmpty ? s.t('add_story') : '${mine.length} • ${s.t('story_viewers')}: ${mine.fold<int>(0, (a, x) => a + x.viewers.length)}'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 15),
            onTap: () {
              if (mine.isNotEmpty) {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => _StoryViewer(store: store, stories: mine, startIndex: 0)));
              } else {
                _addStory();
              }
            },
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(s.t('stories_title'), style: TextStyle(color: G.muted(context), fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 6),
          if (owners.isEmpty)
            EmptyState(icon: Icons.auto_stories_outlined, title: s.t('no_chats'))
          else
            for (final uid in owners)
              Builder(builder: (ctx) {
                final list = byOwner[uid]!;
                final first = list.first;
                final user = store.userById(uid);
                return ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [G.teal, G.telegram, G.violet])),
                    child: UserAvatar(imagePath: user?.avatarPath, imageUrl: user?.avatarUrl, name: first.ownerName, radius: 24),
                  ),
                  title: NameWithBadge(first.ownerName, verified: user?.verified ?? false, style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(TimeFmt.ago(first.time, isAr: store.isAr)),
                  trailing: Text('${list.length}', style: TextStyle(color: G.muted(context))),
                  onTap: () => _openOwner(uid),
                );
              }),
        ],
      ),
    );
  }
}

class _StoryViewer extends StatefulWidget {
  final ShadowStore store;
  final List<StoryItem> stories;
  final int startIndex;
  const _StoryViewer({required this.store, required this.stories, required this.startIndex});
  @override
  State<_StoryViewer> createState() => _StoryViewerState();
}

class _StoryViewerState extends State<_StoryViewer> {
  int _idx = 0;
  Timer? _timer;
  final _reply = TextEditingController();

  ShadowStore get store => widget.store;
  StoryItem get _current => widget.stories[_idx.clamp(0, widget.stories.length - 1)];

  @override
  void initState() {
    super.initState();
    _idx = widget.startIndex;
    _markAndSchedule();
  }

  void _markAndSchedule() {
    store.viewStory(_current.id);
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 5), () {
      if (!mounted) return;
      if (_idx < widget.stories.length - 1) {
        setState(() => _idx++);
        _markAndSchedule();
      } else {
        Navigator.pop(context);
      }
    });
  }

  @override
  void dispose() { _timer?.cancel(); _reply.dispose(); super.dispose(); }

  void _go(int delta) {
    final next = _idx + delta;
    if (next < 0 || next >= widget.stories.length) {
      if (delta > 0) Navigator.pop(context);
      return;
    }
    setState(() => _idx = next);
    _markAndSchedule();
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final st = _current;
    final isMine = st.ownerUid == store.myUid;
    final owner = store.userById(st.ownerUid);
    final gradientColors = [
      [G.teal, G.telegram],
      [G.violet, G.pink],
      [G.gold, G.danger],
      [G.blue, G.violet],
    ];
    final g = gradientColors[st.ownerUid.hashCode.abs() % gradientColors.length];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(fit: StackFit.expand, children: [
        if (st.imagePath != null || st.imageUrl != null)
          st.imageUrl != null && st.imageUrl!.isNotEmpty
              ? CachedNetworkImage(imageUrl: st.imageUrl!, fit: BoxFit.cover)
              : Image.file(File(st.imagePath!), fit: BoxFit.cover, errorBuilder: (_, __, ___) => _gradient(g))
        else
          _gradient(g),
        if (st.text != null && st.text!.isNotEmpty && st.imagePath == null && st.imageUrl == null)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Text(st.text!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900, height: 1.4)),
            ),
          ),
        if (st.text != null && st.text!.isNotEmpty && (st.imagePath != null || st.imageUrl != null))
          PositionedDirectional(
            bottom: 110, start: 20, end: 20,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.45), borderRadius: BorderRadius.circular(16)),
              child: Text(st.text!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
            ),
          ),
        // tap zones
        Row(children: [
          Expanded(child: GestureDetector(onTap: () => _go(-1), child: Container(color: Colors.transparent))),
          Expanded(child: GestureDetector(onTap: () => _go(1), child: Container(color: Colors.transparent))),
        ]),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: Row(children: [
                for (var i = 0; i < widget.stories.length; i++)
                  Expanded(
                    child: Container(
                      height: 3.5,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(color: i <= _idx ? Colors.white : Colors.white.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(3)),
                    ),
                  ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(children: [
                UserAvatar(imagePath: owner?.avatarPath, imageUrl: owner?.avatarUrl, name: st.ownerName, radius: 19),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  NameWithBadge(st.ownerName, verified: owner?.verified ?? false, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                  Text(TimeFmt.ago(st.time, isAr: store.isAr), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ])),
                IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.pop(context)),
              ]),
            ),
            const Spacer(),
            if (isMine)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                child: Row(children: [
                  const Icon(Icons.visibility_outlined, color: Colors.white, size: 19),
                  const SizedBox(width: 7),
                  Text('${st.viewers.length} ${s.t('story_views')}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  TapScale(
                    onTap: () => _showViewers(st),
                    child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(16)), child: Text(s.t('story_viewers'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13))),
                  ),
                ]),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                child: Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _reply,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: s.t('reply_story_hint'),
                        hintStyle: const TextStyle(color: Colors.white70),
                        filled: true, fillColor: Colors.white.withValues(alpha: 0.16),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.35))),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.35))),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TapScale(
                    onTap: () {
                      final text = _reply.text.trim();
                      if (text.isEmpty) return;
                      final thread = store.getOrCreateDirect(st.ownerUid);
                      store.sendMessage(thread.id, text);
                      _reply.clear();
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('send_reply'))));
                    },
                    child: Container(width: 48, height: 48, decoration: const BoxDecoration(shape: BoxShape.circle, color: G.teal), child: const Icon(Icons.send, color: Colors.white, size: 21)),
                  ),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }

  Widget _gradient(List<Color> colors) => DecoratedBox(
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors)),
      );

  void _showViewers(StoryItem st) {
    final s = store.strings;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(padding: const EdgeInsets.all(12), child: Text('${s.t('story_views')} (${st.viewers.length})', style: Theme.of(context).textTheme.titleMedium)),
              if (st.viewers.isEmpty)
                Padding(padding: const EdgeInsets.all(16), child: Text(s.t('no_results')))
              else
                for (final uid in st.viewers)
                  Builder(builder: (c) {
                    final u = store.userById(uid);
                    return ListTile(
                      leading: UserAvatar(imagePath: u?.avatarPath, imageUrl: u?.avatarUrl, name: u?.displayName ?? uid, radius: 21),
                      title: Text(u?.displayName ?? uid, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(u != null ? '@${u.username}' : ''),
                    );
                  }),
            ]),
          ),
        ),
      ),
    );
  }
}

