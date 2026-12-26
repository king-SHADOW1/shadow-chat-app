import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/store.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';

class SearchScreen extends StatefulWidget {
  final ShadowStore store;
  const SearchScreen({super.key, required this.store});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  String _query = '';

  ShadowStore get store => widget.store;

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  String _time(DateTime dt) => '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final q = _query.trim();
    final results = q.isEmpty ? const [] : store.searchMessages(q);
    final starred = store.starredMessages();
    final users = q.isEmpty
        ? const []
        : store.users.values.where((u) => u.username != store.currentUser?.username && (u.displayName.toLowerCase().contains(q.toLowerCase()) || u.username.toLowerCase().contains(q.toLowerCase()))).toList();

    return Scaffold(
      appBar: AppBar(title: Text(s.t('search_everywhere'))),
      body: MeshBackground(
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
              child: TextField(
                controller: _ctrl,
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: s.t('search_everywhere'),
                  prefixIcon: const Icon(Icons.search_outlined, size: 19, color: G.teal),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () { _ctrl.clear(); setState(() => _query = ''); })
                      : null,
                ),
              ),
            ),
            Expanded(
              child: q.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.fromLTRB(12, 2, 12, 20),
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
                          child: Row(children: [
                            const Icon(Icons.star_outline, size: 17, color: G.gold),
                            const SizedBox(width: 7),
                            Text(s.t('starred'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                          ]),
                        ),
                        if (starred.isEmpty)
                          EmptyState(icon: Icons.star_outline, title: s.t('no_starred'))
                        else
                          for (final m in starred)
                            _msgTile(m.text.isEmpty ? (m.pollQuestion ?? '📎') : m.text, m.senderName, _time(m.time), () {}),
                      ],
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(12, 2, 12, 20),
                      children: [
                        if (users.isNotEmpty) ...[
                          _section(s.t('search_users')),
                          for (final u in users)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: TapScale(
                                onTap: () {
                                  final t = store.getOrCreateDirect(u.username);
                                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatScreen(store: store, threadId: t.id)));
                                },
                                child: GlassBox(
                                  a: 0.11,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  child: Row(children: [
                                    UserAvatar(imagePath: u.avatarPath, name: u.displayName, radius: 21),
                                    const SizedBox(width: 11),
                                    Expanded(
                                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        NameWithBadge(u.displayName, verified: u.verified, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                                        Text(u.handle, style: TextStyle(fontSize: 12, color: G.muted(context))),
                                      ]),
                                    ),
                                  ]),
                                ),
                              ),
                            ),
                        ],
                        _section('${s.t('search_messages')} • ${results.length}'),
                        if (results.isEmpty && users.isEmpty)
                          EmptyState(icon: Icons.search_off_outlined, title: s.t('no_results'))
                        else
                          for (final r in results)
                            _msgTile(r.message.text.isEmpty ? (r.message.pollQuestion ?? '📎') : r.message.text,
                                '${r.thread.title} • ${r.message.senderName}', _time(r.message.time), () {
                              Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatScreen(store: store, threadId: r.thread.id)));
                            }),
                      ],
                    ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, top: 6, bottom: 9),
      child: Text(title, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: G.muted(context))),
    );
  }

  Widget _msgTile(String text, String sub, String time, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TapScale(
        onTap: onTap,
        child: GlassBox(
          a: 0.11,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(children: [
            Container(width: 38, height: 38, decoration: BoxDecoration(color: G.gold.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.star_outline, size: 18, color: G.gold)),
            const SizedBox(width: 11),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: G.muted(context))),
              ]),
            ),
            Text(time, style: TextStyle(fontSize: 11, color: G.muted(context))),
          ]),
        ),
      ),
    );
  }
}
