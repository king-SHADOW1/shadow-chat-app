import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/design.dart';
import '../core/models.dart';
import '../core/services.dart';
import '../core/store.dart';
import '../widgets/common.dart';
import 'stories_screen.dart';

class ChannelsScreen extends StatefulWidget {
  final ShadowStore store;
  const ChannelsScreen({super.key, required this.store});
  @override
  State<ChannelsScreen> createState() => _ChannelsScreenState();
}

class _ChannelsScreenState extends State<ChannelsScreen> {
  String _q = '';
  ShadowStore get store => widget.store;

  List<Channel> get _list {
    var list = store.channels.toList();
    if (_q.isNotEmpty) {
      list = list.where((c) => c.name.toLowerCase().contains(_q) || c.username.contains(_q) || c.description.toLowerCase().contains(_q)).toList();
    }
    list.sort((a, b) {
      if (a.subscribed != b.subscribed) return a.subscribed ? -1 : 1;
      return b.subscribers.compareTo(a.subscribers);
    });
    return list;
  }

  void _createChannel() {
    final s = store.strings;
    final name = TextEditingController();
    final user = TextEditingController();
    final desc = TextEditingController();
    String? avatarPath;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setLocal) => Container(
          decoration: BoxDecoration(color: G.surface(context), borderRadius: const BorderRadius.vertical(top: Radius.circular(26))),
          padding: EdgeInsets.fromLTRB(18, 12, 18, 18 + MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: G.muted(context).withValues(alpha: 0.4), borderRadius: BorderRadius.circular(4)))),
              const SizedBox(height: 12),
              Text(s.t('new_channel'), style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              Center(
                child: TapScale(
                  onTap: () async {
                    final src = await MediaTools.pickSourceSheet(context, galleryLabel: s.t('gallery'), cameraLabel: s.t('camera'));
                    if (src == null) return;
                    final raw = await MediaTools.pickRaw(src);
                    if (raw == null) return;
                    final copied = await MediaTools.copyToApp(raw, sub: 'avatars');
                    setLocal(() => avatarPath = copied);
                  },
                  child: UserAvatar(imagePath: avatarPath, name: name.text.isEmpty ? 'C' : name.text, radius: 40),
                ),
              ),
              const SizedBox(height: 6),
              Center(child: Text(s.t('choose_avatar'), style: TextStyle(color: G.muted(context), fontSize: 12))),
              const SizedBox(height: 14),
              TextField(controller: name, decoration: InputDecoration(labelText: s.t('channel_name'), hintText: s.t('channel_name_hint')), onChanged: (_) => setLocal(() {})),
              const SizedBox(height: 10),
              TextField(controller: user, decoration: InputDecoration(labelText: s.t('channel_username'), hintText: s.t('channel_username_hint'))),
              const SizedBox(height: 10),
              TextField(controller: desc, maxLines: 3, decoration: InputDecoration(labelText: s.t('channel_desc'), hintText: s.t('channel_desc_hint'))),
              const SizedBox(height: 16),
              GButton(
                label: s.t('create_channel_btn'),
                icon: Icons.campaign_outlined,
                onPressed: () {
                  if (name.text.trim().isEmpty || user.text.trim().isEmpty) return;
                  final ch = store.createChannel(name: name.text, username: user.text, description: desc.text, avatarPath: avatarPath);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('channel_created'))));
                  _openChannel(ch);
                },
              ),
            ]),
          ),
        ),
      ),
    );
  }

  void _openChannel(Channel ch) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => _ChannelDetail(store: store, channelId: ch.id)));
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('channels')),
        actions: [
          IconButton(icon: const Icon(Icons.add_circle_outline), tooltip: s.t('new_channel'), onPressed: _createChannel),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: G.teal, foregroundColor: Colors.white,
        onPressed: _createChannel,
        child: const Icon(Icons.add),
      ),
      body: Column(children: [
        _StoriesSection(store: store),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          child: TextField(
            onChanged: (v) => setState(() => _q = v.toLowerCase()),
            decoration: InputDecoration(hintText: s.t('search_users'), prefixIcon: const Icon(Icons.search, size: 20, color: G.teal)),
          ),
        ),
        Expanded(
          child: _list.isEmpty
              ? EmptyState(icon: Icons.campaign_outlined, title: s.t('no_channels'), subtitle: s.t('no_channels_sub'))
              : ListView.builder(
                  itemCount: _list.length,
                  itemBuilder: (_, i) {
                    final ch = _list[i];
                    return ListTile(
                      leading: UserAvatar(imagePath: ch.avatarPath, imageUrl: ch.avatarUrl, name: ch.name, radius: 26),
                      title: NameWithBadge(ch.name, verified: ch.verified, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      subtitle: Text(
                        ch.description.isNotEmpty ? ch.description : '${TimeFmt.compact(ch.subscribers)} ${s.t('subscribers')}',
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                      ),
                      trailing: ch.subscribed
                          ? const Icon(Icons.check_circle, color: G.teal, size: 20)
                          : Text(TimeFmt.compact(ch.subscribers), style: TextStyle(color: G.muted(context), fontSize: 12)),
                      onTap: () => _openChannel(ch),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}

class _ChannelDetail extends StatefulWidget {
  final ShadowStore store;
  final String channelId;
  const _ChannelDetail({required this.store, required this.channelId});
  @override
  State<_ChannelDetail> createState() => _ChannelDetailState();
}

class _ChannelDetailState extends State<_ChannelDetail> {
  final _ctrl = TextEditingController();
  String? _attachPath;
  String? _attachName;

  ShadowStore get store => widget.store;
  Channel? get ch => store.channels.where((c) => c.id == widget.channelId).firstOrNull;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      store.subscribePosts(widget.channelId);
      store.incrementPostViews(widget.channelId);
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  bool get _isOwner {
    final c = ch;
    if (c == null) return false;
    return c.ownerUid == store.myUid || c.ownerUsername == store.myUsername;
  }

  Future<void> _publish() async {
    final c = ch;
    if (c == null) return;
    await store.addChannelPost(c.id, _ctrl.text,
        attachmentPath: _attachPath, attachmentName: _attachName,
        attachmentKind: _attachPath != null ? 'photo' : null);
    setState(() { _ctrl.clear(); _attachPath = null; _attachName = null; });
  }

  Future<void> _attachPhoto() async {
    final src = await MediaTools.pickSourceSheet(context, galleryLabel: store.strings.t('gallery'), cameraLabel: store.strings.t('camera'));
    if (src == null) return;
    final raw = await MediaTools.pickRaw(src);
    if (raw == null) return;
    final copied = await MediaTools.copyToApp(raw);
    setState(() { _attachPath = copied; _attachName = copied.split('/').last; });
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final c = ch;
    if (c == null) return Scaffold(appBar: AppBar(), body: EmptyState(icon: Icons.campaign_outlined, title: s.t('no_channels')));
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(children: [
          UserAvatar(imagePath: c.avatarPath, imageUrl: c.avatarUrl, name: c.name, radius: 19),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            NameWithBadge(c.name, verified: c.verified, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            Text('${TimeFmt.compact(c.subscribers)} ${s.t('subscribers')}', style: TextStyle(fontSize: 12, color: G.muted(context))),
          ])),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => shareText('Shadow Chat channel: @${c.username}'),
          ),
          IconButton(
            icon: const Icon(Icons.copy_outlined),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: '@${c.username}'));
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('copied'))));
            },
          ),
        ],
      ),
      body: Column(children: [
        if (c.description.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: G.surface(context),
            child: Text(c.description, style: TextStyle(color: G.muted(context), fontSize: 13.5)),
          ),
        Expanded(
          child: c.posts.isEmpty
              ? EmptyState(icon: Icons.article_outlined, title: s.t('no_posts'), subtitle: _isOwner ? s.t('owner_post_hint') : s.t('no_posts'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: c.posts.length,
                  itemBuilder: (_, i) => _postTile(c, c.posts[i]),
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (_attachPath != null)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: G.surface(context), borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  const Icon(Icons.image_outlined, color: G.teal, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_attachName ?? '', maxLines: 1, overflow: TextOverflow.ellipsis)),
                  IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () => setState(() { _attachPath = null; _attachName = null; })),
                ]),
              ),
            Row(children: [
              if (_isOwner) ...[
                IconButton(icon: const Icon(Icons.photo_library_outlined, color: G.teal), onPressed: _attachPhoto),
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    maxLines: 4, minLines: 1,
                    decoration: InputDecoration(hintText: s.t('write_post')),
                  ),
                ),
                const SizedBox(width: 8),
                TapScale(
                  onTap: _publish,
                  child: Container(width: 48, height: 48, decoration: const BoxDecoration(shape: BoxShape.circle, color: G.teal), child: const Icon(Icons.send, color: Colors.white, size: 21)),
                ),
              ] else ...[
                Expanded(
                  child: GButton(
                    label: c.subscribed ? s.t('subscribed') : s.t('subscribe'),
                    icon: c.subscribed ? Icons.check : Icons.add,
                    onPressed: () => store.toggleSubscribe(c.id),
                  ),
                ),
              ],
            ]),
            if (_isOwner)
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                TextButton.icon(
                  onPressed: () => store.toggleChannelMute(c.id),
                  icon: Icon(c.muted ? Icons.notifications_outlined : Icons.notifications_off_outlined, size: 17),
                  label: Text(c.muted ? s.t('unmute') : s.t('mute')),
                ),
                TextButton.icon(
                  onPressed: () => store.toggleSubscribe(c.id),
                  icon: Icon(c.subscribed ? Icons.check : Icons.add, size: 17),
                  label: Text(c.subscribed ? s.t('subscribed') : s.t('subscribe')),
                ),
              ]),
          ]),
        ),
      ]),
    );
  }

  Widget _postTile(Channel c, ChannelPost p) {
    final s = store.strings;
    final grouped = <String, int>{};
    for (final e in p.reactions.values) { grouped[e] = (grouped[e] ?? 0) + 1; }
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: G.glassCard(context),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          UserAvatar(imagePath: c.avatarPath, imageUrl: c.avatarUrl, name: c.name, radius: 19),
          const SizedBox(width: 9),
          Expanded(child: NameWithBadge(c.name, verified: c.verified, style: const TextStyle(fontWeight: FontWeight.w800))),
          Text(TimeFmt.ago(p.time, isAr: store.isAr), style: TextStyle(fontSize: 12, color: G.muted(context))),
        ]),
        const SizedBox(height: 10),
        if (p.attachmentPath != null || p.attachmentUrl != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: p.attachmentUrl != null && p.attachmentUrl!.isNotEmpty
                ? CachedNetworkImage(imageUrl: p.attachmentUrl!, width: double.infinity, height: 220, fit: BoxFit.cover)
                : Image.network(p.attachmentPath!, width: double.infinity, height: 220, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(height: 120, color: G.divider(context), child: const Icon(Icons.broken_image_outlined))),
          ),
          const SizedBox(height: 10),
        ],
        if (p.text.isNotEmpty) LinkText(p.text, style: const TextStyle(fontSize: 15, height: 1.4)),
        const SizedBox(height: 10),
        Row(children: [
          Icon(Icons.visibility_outlined, size: 16, color: G.muted(context)),
          const SizedBox(width: 4),
          Text('${TimeFmt.compact(p.views)} ${s.t('views')}', style: TextStyle(fontSize: 12.5, color: G.muted(context))),
          const SizedBox(width: 14),
          Icon(Icons.reply_outlined, size: 16, color: G.muted(context)),
          const SizedBox(width: 4),
          Text('${p.forwards}', style: TextStyle(fontSize: 12.5, color: G.muted(context))),
          const Spacer(),
          for (final e in ['❤️', '👍', '🔥'])
            TapScale(
              onTap: () => store.reactToPost(c.id, p.id, e),
              child: Container(
                margin: const EdgeInsetsDirectional.only(start: 5),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: p.reactions[store.myUid] == e ? G.teal.withValues(alpha: 0.16) : G.inputFill(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('$e ${grouped[e] ?? 0}', style: const TextStyle(fontSize: 13)),
              ),
            ),
        ]),
      ]),
    );
  }
}


/// WhatsApp-style Updates layout: stories row sits above the channels list.
class _StoriesSection extends StatelessWidget {
  final ShadowStore store;
  const _StoriesSection({required this.store});
  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final me = store.currentUser;
    final byOwner = <String, List<StoryItem>>{};
    for (final st in store.activeStories) {
      byOwner.putIfAbsent(st.ownerUid, () => []).add(st);
    }
    final owners = byOwner.keys.where((uid) => uid != store.myUid).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
        child: Row(children: [
          Text(s.t('stories_title'), style: Theme.of(context).textTheme.titleMedium),
          const Spacer(),
          TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => StoriesScreen(store: store))),
            child: Text(s.t('stories')),
          ),
        ]),
      ),
      SizedBox(
        height: 96,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          children: [
            TapScale(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => StoriesScreen(store: store, startAdd: true))),
              child: SizedBox(
                width: 68,
                child: Column(children: [
                  Stack(children: [
                    UserAvatar(imagePath: me?.avatarPath, imageUrl: me?.avatarUrl, name: me?.displayName ?? 'S', radius: 26),
                    PositionedDirectional(
                      bottom: 0, end: 0,
                      child: Container(width: 20, height: 20, decoration: BoxDecoration(shape: BoxShape.circle, color: G.violet, border: Border.all(color: G.surface(context), width: 2)), child: const Icon(Icons.add, size: 13, color: Colors.white)),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  Text(s.t('my_story'), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
            for (final uid in owners)
              TapScale(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => StoriesScreen(store: store, startOwnerUid: uid))),
                child: SizedBox(
                  width: 68,
                  child: Column(children: [
                    Container(
                      padding: const EdgeInsets.all(2.5),
                      decoration: const BoxDecoration(shape: BoxShape.circle, gradient: G.brandGradient),
                      child: UserAvatar(imagePath: byOwner[uid]!.first.imagePath, imageUrl: byOwner[uid]!.first.imageUrl, name: byOwner[uid]!.first.ownerName, radius: 24),
                    ),
                    const SizedBox(height: 4),
                    Text(byOwner[uid]!.first.ownerName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
          ],
        ),
      ),
      Divider(height: 1, color: G.divider(context)),
    ]);
  }
}
