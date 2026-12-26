import 'package:flutter/material.dart';
import 'dart:io';

import '../core/media_tools.dart';
import '../core/models.dart';
import '../core/store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

/// Channels list + channel detail (posts, subscribe, owner posting).
class ChannelsScreen extends StatelessWidget {
  final ShadowStore store;
  const ChannelsScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('channels')),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: s.t('new_channel'),
            onPressed: () => _createChannelDialog(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: ShadowPalette.teal,
        foregroundColor: Colors.white,
        onPressed: () => _createChannelDialog(context),
        tooltip: s.t('new_channel'),
        child: const Icon(Icons.add),
      ),
      body: store.channels.isEmpty
          ? EmptyState(
              icon: Icons.campaign_outlined,
              title: s.t('no_channels'),
              subtitle: s.t('no_channels_sub'))
          : ListView.separated(
              padding: const EdgeInsets.all(14),
              itemCount: store.channels.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final ch = store.channels[i];
                final last = ch.posts.isEmpty ? null : ch.posts.first;
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      radius: 27,
                      backgroundColor: ShadowPalette.tealDark,
                      child: const Icon(Icons.campaign,
                          color: Colors.white, size: 26),
                    ),
                    title: NameWithBadge(ch.name, verified: ch.verified),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ch.handle,
                          textDirection: TextDirection.ltr,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          last?.text ??
                              (ch.description.isEmpty
                                  ? s.t('no_posts')
                                  : ch.description),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${ch.subscribers} ${s.t('subscribers')}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    trailing: ch.subscribed
                        ? const Icon(Icons.check_circle,
                            color: ShadowPalette.teal)
                        : null,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => ChannelDetailScreen(
                              store: store, channelId: ch.id)),
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _createChannelDialog(BuildContext context) {
    final s = store.strings;
    final nameCtrl = TextEditingController();
    final userCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('new_channel')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: s.t('channel_name'),
                  hintText: s.t('channel_name_hint'),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: userCtrl,
                decoration: InputDecoration(
                  labelText: s.t('channel_username'),
                  hintText: s.t('channel_username_hint'),
                  prefixText: '@',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: s.t('channel_desc'),
                  hintText: s.t('channel_desc_hint'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(s.t('cancel'))),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              store.createChannel(
                name: nameCtrl.text.trim(),
                username: userCtrl.text.trim(),
                description: descCtrl.text.trim(),
              );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(s.t('channel_created'))),
              );
            },
            child: Text(s.t('create_channel_btn')),
          ),
        ],
      ),
    );
  }
}

class ChannelDetailScreen extends StatefulWidget {
  final ShadowStore store;
  final String channelId;
  const ChannelDetailScreen(
      {super.key, required this.store, required this.channelId});

  @override
  State<ChannelDetailScreen> createState() => _ChannelDetailScreenState();
}

class _ChannelDetailScreenState extends State<ChannelDetailScreen> {
  final _postCtrl = TextEditingController();
  String? _pendingPhoto;

  ShadowStore get store => widget.store;

  Channel? get _channel {
    for (final c in store.channels) {
      if (c.id == widget.channelId) return c;
    }
    return null;
  }

  @override
  void dispose() {
    _postCtrl.dispose();
    super.dispose();
  }

  String _fmtNum(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return '$n';
  }

  String _fmtTime(DateTime t) {
    final now = DateTime.now();
    final diff = now.difference(t);
    if (diff.inMinutes < 1) return store.strings.t('today');
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays == 1) return store.strings.t('yesterday');
    return '${t.day}/${t.month}/${t.year}';
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final theme = Theme.of(context);
    final ch = _channel;
    if (ch == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
            icon: Icons.campaign_outlined,
            title: s.t('no_channels'),
            subtitle: s.t('no_channels_sub')),
      );
    }
    final isMine = ch.ownerUsername == (store.currentUser?.username ?? '');
    final canPost = isMine || store.isOwner;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            NameWithBadge(ch.name, verified: ch.verified),
            Text(
              '${ch.handle} • ${_fmtNum(ch.subscribers)} ${s.t('subscribers')}',
              style: theme.textTheme.bodySmall,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          if (!isMine)
            TextButton(
              onPressed: () => store.toggleSubscribe(ch.id),
              child: Text(ch.subscribed ? s.t('subscribed') : s.t('subscribe')),
            ),
        ],
      ),
      body: Column(
        children: [
          if (ch.description.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: theme.colorScheme.surface,
              child: Text(ch.description, style: theme.textTheme.bodyMedium),
            ),
          if (canPost)
            Container(
              padding: const EdgeInsets.all(12),
              color: theme.colorScheme.surface,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.photo_library_outlined),
                    tooltip: s.t('send_photo'),
                    onPressed: () async {
                      final path =
                          await MediaTools.pickFromSheet(context);
                      if (path != null && mounted) {
                        setState(() => _pendingPhoto = path);
                      }
                    },
                  ),
                  Expanded(
                    child: TextField(
                      controller: _postCtrl,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: s.t('write_post'),
                        filled: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(52, 52),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () {
                      final text = _postCtrl.text.trim();
                      if (text.isEmpty && _pendingPhoto == null) return;
                      final photo = _pendingPhoto;
                      _postCtrl.clear();
                      setState(() => _pendingPhoto = null);
                      store.addChannelPost(ch.id, text,
                          attachmentPath: photo,
                          attachmentKind: photo != null ? 'photo' : null);
                    },
                    child: const Icon(Icons.send, size: 19),
                  ),
                ],
              ),
            ),
          if (canPost && _pendingPhoto != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: theme.colorScheme.surface,
              child: Row(
                children: [
                  const Icon(Icons.photo_outlined,
                      color: ShadowPalette.teal),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(s.t('photo_attached'),
                        style: theme.textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis),
                  ),
                  TextButton(
                    onPressed: () async {
                      final path = await MediaTools.pickFromSheet(context);
                      if (path != null && mounted) {
                        setState(() => _pendingPhoto = path);
                      }
                    },
                    child: Text(s.t('change_photo')),
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => _pendingPhoto = null),
                    child: Text(s.t('remove_photo')),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ch.posts.isEmpty
                ? EmptyState(
                    icon: Icons.post_add_outlined,
                    title: s.t('no_posts'),
                    subtitle: canPost ? s.t('owner_post_hint') : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(14),
                    itemCount: ch.posts.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final p = ch.posts[i];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const CircleAvatar(
                                    radius: 19,
                                    backgroundColor: ShadowPalette.tealDark,
                                    child: Icon(Icons.campaign,
                                        color: Colors.white, size: 19),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: NameWithBadge(ch.name,
                                        verified: ch.verified,
                                        style: theme.textTheme.titleSmall),
                                  ),
                                  Text(_fmtTime(p.time),
                                      style: theme.textTheme.bodySmall),
                                ],
                              ),
                              const SizedBox(height: 10),
                              if (p.attachmentPath != null &&
                                  File(p.attachmentPath!).existsSync()) ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Image.file(
                                    File(p.attachmentPath!),
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],
                              if (p.text.isNotEmpty)
                                Text(p.text,
                                    style: theme.textTheme.bodyLarge
                                        ?.copyWith(height: 1.45)),
                              const SizedBox(height: 10),
                              Row(
                                children: ['❤️', '🔥', '👍', '😂', '😮']
                                    .map((e) => Padding(
                                          padding: const EdgeInsetsDirectional.only(end: 2),
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(14),
                                            onTap: () => store.reactToPost(ch.id, p.id, e),
                                            child: Padding(
                                              padding: const EdgeInsets.all(4),
                                              child: Text(e, style: const TextStyle(fontSize: 19)),
                                            ),
                                          ),
                                        ))
                                    .toList(),
                              ),
                              if (p.reactions.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    p.reactions.values.toSet().join(' '),
                                    style: const TextStyle(fontSize: 15),
                                  ),
                                ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(Icons.visibility_outlined,
                                      size: 16,
                                      color: theme.textTheme.bodySmall?.color),
                                  const SizedBox(width: 5),
                                  Text(_fmtNum(p.views),
                                      style: theme.textTheme.bodySmall),
                                  const SizedBox(width: 16),
                                  Text(s.t('channel_posts'),
                                      style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
