import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/design.dart';
import '../core/models.dart';
import '../core/pulse.dart';
import '../core/services.dart';
import '../core/store.dart';
import '../widgets/common.dart';
import 'photo_editor_screen.dart';

class ChannelsScreen extends StatefulWidget {
  final ShadowStore store;
  const ChannelsScreen({super.key, required this.store});
  @override
  State<ChannelsScreen> createState() => _ChannelsScreenState();
}

class _ChannelsScreenState extends State<ChannelsScreen> {
  String? _openId;
  final _postCtrl = TextEditingController();

  ShadowStore get store => widget.store;

  @override
  void dispose() { _postCtrl.dispose(); super.dispose(); }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return '$n';
  }

  String _time(DateTime dt) => '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final open = store.channels.where((c) => c.id == _openId).firstOrNull;
    if (open != null) return _channelDetail(open, s);
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Row(children: [
          const Icon(Icons.campaign_outlined, color: G.teal, size: 22),
          const SizedBox(width: 8),
          Text(s.t('channels'), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
          const Spacer(),
          TapScale(
            onTap: _createChannelSheet,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
              decoration: BoxDecoration(color: G.teal, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: G.teal.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))]),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.add, size: 16, color: Colors.white),
                const SizedBox(width: 4),
                Text(s.t('new_channel'), style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w800)),
              ]),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 10),
      Expanded(
        child: store.channels.isEmpty
            ? EmptyState(icon: Icons.campaign_outlined, title: s.t('no_channels'), subtitle: s.t('no_channels_sub'))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
                itemCount: store.channels.length,
                itemBuilder: (ctx, i) => _channelTile(store.channels[i], s),
              ),
      ),
    ]);
  }

  Widget _channelTile(Channel c, dynamic s) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TapScale(
        onTap: () => setState(() => _openId = c.id),
        child: GlassBox(
          a: 0.11,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(colors: [G.violet, G.teal]),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.campaign_outlined, color: Colors.white, size: 23),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(child: NameWithBadge(c.name, verified: c.verified, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800))),
                  if (c.muted) Padding(padding: const EdgeInsetsDirectional.only(start: 5), child: Icon(Icons.volume_off_outlined, size: 14, color: G.muted(context))),
                ]),
                const SizedBox(height: 2),
                Text('${c.handle} • ${_fmt(c.subscribers)} ${s.t('subscribers')}', style: TextStyle(fontSize: 12, color: G.muted(context)), maxLines: 1, overflow: TextOverflow.ellipsis),
                if (c.description.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(c.description, style: TextStyle(fontSize: 12.5, color: G.muted(context)), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ]),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: c.subscribed ? G.glass(context, a: 0.14) : G.teal,
                border: Border.all(color: c.subscribed ? G.glass(context, a: 0.16) : G.teal),
              ),
              child: Text(c.subscribed ? s.t('subscribed') : s.t('subscribe'),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: c.subscribed ? G.teal : Colors.white)),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _channelDetail(Channel c, dynamic s) {
    final me = store.currentUser?.username ?? '';
    final isOwner = c.ownerUsername == me;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
        child: Row(children: [
          IconButton(icon: const Icon(Icons.arrow_back_outlined, size: 21), onPressed: () => setState(() => _openId = null)),
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), gradient: const LinearGradient(colors: [G.violet, G.teal])),
            child: const Icon(Icons.campaign_outlined, color: Colors.white, size: 21),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              NameWithBadge(c.name, verified: c.verified, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
              Text('${c.handle} • ${_fmt(c.subscribers)} ${s.t('subscribers')}', style: TextStyle(fontSize: 11.5, color: G.muted(context))),
            ]),
          ),
          TapScale(
            onTap: () => store.toggleChannelMute(c.id),
            child: Container(
              width: 38, height: 38,
              decoration: BoxDecoration(shape: BoxShape.circle, color: G.glass(context, a: 0.12)),
              child: Icon(c.muted ? Icons.volume_off_outlined : Icons.volume_up_outlined, size: 18, color: c.muted ? G.danger : G.teal),
            ),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: Row(children: [
          Expanded(
            child: TapScale(
              onTap: () => store.toggleSubscribe(c.id),
              child: Container(
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(21),
                  color: c.subscribed ? G.glass(context, a: 0.14) : G.teal,
                  border: Border.all(color: c.subscribed ? G.glass(context, a: 0.16) : G.teal),
                  boxShadow: c.subscribed ? null : [BoxShadow(color: G.teal.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                alignment: Alignment.center,
                child: Text(c.subscribed ? s.t('subscribed') : s.t('subscribe'),
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: c.subscribed ? G.teal : Colors.white)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          TapScale(
            onTap: () {
              Clipboard.setData(ClipboardData(text: c.handle));
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('copied'))));
            },
            child: Container(
              width: 42, height: 42,
              decoration: BoxDecoration(shape: BoxShape.circle, color: G.glass(context, a: 0.12)),
              child: const Icon(Icons.share_outlined, size: 18, color: G.teal),
            ),
          ),
        ]),
      ),
      if (c.description.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(c.description, style: TextStyle(color: G.muted(context), fontSize: 13)),
          ),
        ),
      const SizedBox(height: 10),
      Expanded(
        child: c.posts.isEmpty
            ? EmptyState(icon: Icons.post_add_outlined, title: s.t('no_posts'), subtitle: isOwner ? s.t('owner_post_hint') : null)
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
                itemCount: c.posts.length,
                itemBuilder: (ctx, i) => _postCard(c, c.posts[i], s),
              ),
      ),
      if (isOwner) _composer(c, s),
    ]);
  }

  Widget _postCard(Channel c, ChannelPost p, dynamic s) {
    final counts = <String, int>{};
    for (final e in p.reactions.values) { counts[e] = (counts[e] ?? 0) + 1; }
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: GlassBox(
        a: 0.11,
        padding: const EdgeInsets.fromLTRB(13, 11, 13, 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(11), gradient: const LinearGradient(colors: [G.violet, G.teal])),
              child: const Icon(Icons.campaign_outlined, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 9),
            Expanded(child: NameWithBadge(c.name, verified: c.verified, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800))),
            Text(_time(p.time), style: TextStyle(fontSize: 11, color: G.muted(context))),
          ]),
          const SizedBox(height: 9),
          if (p.attachmentPath != null && File(p.attachmentPath!).existsSync())
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.file(File(p.attachmentPath!), fit: BoxFit.cover, width: double.infinity, height: 190,
                    errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined, size: 28)),
              ),
            ),
          LinkText(p.text, style: const TextStyle(fontSize: 14, height: 1.4)),
          const SizedBox(height: 10),
          Row(children: [
            for (final e in ['❤️', '🔥', '👍', '🎉'])
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 7),
                child: TapScale(
                  onTap: () => store.reactToPost(c.id, p.id, e),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: (counts[e] ?? 0) > 0 ? G.pink.withValues(alpha: 0.14) : G.glass(context, a: 0.10),
                      border: Border.all(color: (counts[e] ?? 0) > 0 ? G.pink.withValues(alpha: 0.35) : G.glass(context, a: 0.14)),
                    ),
                    child: Text('$e ${counts[e] ?? 0}', style: const TextStyle(fontSize: 12.5)),
                  ),
                ),
              ),
            const Spacer(),
            Icon(Icons.visibility_outlined, size: 15, color: G.muted(context)),
            const SizedBox(width: 4),
            Text('${_fmt(p.views)} ${s.t('views')}', style: TextStyle(fontSize: 11.5, color: G.muted(context))),
            const SizedBox(width: 10),
            Icon(Icons.forward_outlined, size: 15, color: G.muted(context)),
            const SizedBox(width: 4),
            Text('${p.forwards}', style: TextStyle(fontSize: 11.5, color: G.muted(context))),
          ]),
        ]),
      ),
    );
  }

  Widget _composer(Channel c, dynamic s) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Row(children: [
        TapScale(
          onTap: _publishPhoto,
          child: Container(width: 44, height: 44, decoration: BoxDecoration(shape: BoxShape.circle, color: G.glass(context, a: 0.14)), child: const Icon(Icons.photo_outlined, size: 20, color: G.teal)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: _postCtrl,
            minLines: 1, maxLines: 3,
            decoration: InputDecoration(hintText: s.t('write_post')),
            onSubmitted: (_) => _publishText(c),
          ),
        ),
        const SizedBox(width: 8),
        TapScale(
          onTap: () => _publishText(c),
          child: Container(
            width: 44, height: 44,
            decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [G.teal, G.tealDark]), boxShadow: [BoxShadow(color: G.teal.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 5))]),
            child: const Icon(Icons.send_outlined, size: 19, color: Colors.white),
          ),
        ),
      ]),
    );
  }

  Future<void> _publishText(Channel c) async {
    final text = _postCtrl.text.trim();
    if (text.isEmpty) return;
    _postCtrl.clear();
    Pulse.send();
    await store.addChannelPost(c.id, text);
  }

  Future<void> _publishPhoto() async {
    final c = store.channels.where((x) => x.id == _openId).firstOrNull;
    if (c == null) return;
    final s = store.strings;
    final source = await MediaTools.pickSourceSheet(context, galleryLabel: s.t('gallery'), cameraLabel: s.t('camera'));
    if (source == null || !mounted) return;
    final raw = await MediaTools.pickRaw(source);
    if (raw == null || !mounted) return;
    final edited = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => PhotoEditorScreen(store: store, imagePath: raw)),
    );
    if (edited == null || !mounted) return;
    Pulse.send();
    await store.addChannelPost(c.id, _postCtrl.text.trim(), attachmentPath: edited, attachmentKind: 'photo', attachmentName: s.t('photo_attached'));
    _postCtrl.clear();
  }

  void _createChannelSheet() {
    final s = store.strings;
    final name = TextEditingController();
    final user = TextEditingController();
    final desc = TextEditingController();
    showModalBottomSheet<void>(
      context: context, backgroundColor: Colors.transparent, isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + MediaQuery.of(ctx).viewInsets.bottom),
          child: GlassBox(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                const Icon(Icons.campaign_outlined, color: G.teal, size: 20),
                const SizedBox(width: 8),
                Text(s.t('new_channel'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5)),
              ]),
              const SizedBox(height: 14),
              TextField(controller: name, decoration: InputDecoration(labelText: s.t('channel_name'), hintText: s.t('channel_name_hint'))),
              const SizedBox(height: 10),
              TextField(controller: user, decoration: InputDecoration(labelText: s.t('channel_username'), hintText: s.t('channel_username_hint'), prefixText: '@ ')),
              const SizedBox(height: 10),
              TextField(controller: desc, maxLines: 2, decoration: InputDecoration(labelText: s.t('channel_desc'), hintText: s.t('channel_desc_hint'))),
              const SizedBox(height: 16),
              Center(
                child: GButton(
                  label: s.t('create_channel_btn'),
                  icon: Icons.check,
                  onPressed: () {
                    if (name.text.trim().isEmpty || user.text.trim().isEmpty) return;
                    final ch = store.createChannel(name: name.text, username: user.text.replaceAll('@', ''), description: desc.text);
                    Navigator.pop(ctx);
                    Pulse.celebrate();
                    setState(() => _openId = ch.id);
                  },
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
