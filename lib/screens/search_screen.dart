import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/services.dart';
import '../core/store.dart';
import '../widgets/common.dart';
import 'home_shell.dart';

class SearchScreen extends StatefulWidget {
  final ShadowStore store;
  const SearchScreen({super.key, required this.store});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _q = '';
  ShadowStore get store => widget.store;

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final q = _q.trim().toLowerCase();
    final users = q.isEmpty
        ? const []
        : store.users.values.where((u) => u.id != store.myUid && (u.displayName.toLowerCase().contains(q) || u.username.contains(q))).toList();
    final channels = q.isEmpty
        ? const []
        : store.channels.where((c) => c.name.toLowerCase().contains(q) || c.username.contains(q)).toList();
    final msgs = q.isEmpty ? const [] : store.searchMessages(_q);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          autofocus: true,
          onChanged: (v) => setState(() => _q = v),
          decoration: InputDecoration(
            hintText: s.t('search_hint'),
            prefixIcon: const Icon(Icons.search, color: G.teal, size: 21),
            filled: true,
            fillColor: G.inputFill(context),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
          ),
        ),
      ),
      body: q.isEmpty
          ? EmptyState(icon: Icons.search, title: s.t('search_everywhere'), subtitle: s.t('search_users'))
          : (users.isEmpty && channels.isEmpty && msgs.isEmpty
              ? EmptyState(icon: Icons.search_off, title: s.t('no_results'))
              : ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    if (users.isNotEmpty) ...[
                      _header(s.t('verified_users')),
                      for (final u in users)
                        ListTile(
                          leading: UserAvatar(imagePath: u.avatarPath, imageUrl: u.avatarUrl, name: u.displayName, online: u.isOnline),
                          title: NameWithBadge(u.displayName, verified: u.verified, style: const TextStyle(fontWeight: FontWeight.w800)),
                          subtitle: Text('@${u.username}'),
                          onTap: () {
                            final t = store.getOrCreateDirect(u.id);
                            openChat(context, store, t);
                          },
                        ),
                    ],
                    if (channels.isNotEmpty) ...[
                      _header(s.t('channels')),
                      for (final c in channels)
                        ListTile(
                          leading: UserAvatar(imagePath: c.avatarPath, imageUrl: c.avatarUrl, name: c.name),
                          title: NameWithBadge(c.name, verified: c.verified, style: const TextStyle(fontWeight: FontWeight.w800)),
                          subtitle: Text('@${c.username} • ${TimeFmt.compact(c.subscribers)} ${s.t('subscribers')}'),
                        ),
                    ],
                    if (msgs.isNotEmpty) ...[
                      _header(s.t('search_messages')),
                      for (final r in msgs)
                        ListTile(
                          leading: UserAvatar(imagePath: r.thread.avatarPath, imageUrl: r.thread.avatarUrl, name: r.thread.title, radius: 21),
                          title: Text(r.message.text.isNotEmpty ? r.message.text : (r.message.pollQuestion ?? '📎'), maxLines: 2, overflow: TextOverflow.ellipsis),
                          subtitle: Text('${r.thread.title} • ${r.message.senderName} • ${TimeFmt.ago(r.message.time, isAr: store.isAr)}'),
                          onTap: () => openChat(context, store, r.thread),
                        ),
                    ],
                  ],
                )),
    );
  }

  Widget _header(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(label, style: TextStyle(color: G.muted(context), fontWeight: FontWeight.w800, fontSize: 13)),
    );
  }
}
