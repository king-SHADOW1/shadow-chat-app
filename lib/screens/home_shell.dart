import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/models.dart';
import '../core/pulse.dart';
import '../core/store.dart';
import '../widgets/common.dart';
import 'ai_screen.dart';
import 'channels_screen.dart';
import 'chat_screen.dart';
import 'nearby_screen.dart';
import 'profile_setup_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'stories_screen.dart';

class HomeShell extends StatefulWidget {
  final ShadowStore store;
  const HomeShell({super.key, required this.store});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  String _filter = 'all';
  String _query = '';

  ShadowStore get store => widget.store;

  void _openThread(ChatThread t) {
    store.markRead(t.id);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatScreen(store: store, threadId: t.id)));
  }

  void _openDirect(String username) {
    final t = store.getOrCreateDirect(username);
    _openThread(t);
  }

  String _timeLabel(DateTime dt) {
    final s = store.strings;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(dt.year, dt.month, dt.day);
    if (d == today) return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    if (d == today.subtract(const Duration(days: 1))) return s.t('yesterday');
    return '${dt.day}/${dt.month}';
  }

  List<ChatThread> get _filtered {
    var list = store.threads.where((t) => !t.archived).toList();
    if (_filter == 'unread') list = list.where((t) => t.unread > 0).toList();
    if (_filter == 'groups') list = list.where((t) => t.kind == 'group').toList();
    if (_filter == 'pinned') list = list.where((t) => t.pinned).toList();
    if (_query.trim().isNotEmpty) {
      final q = _query.trim().toLowerCase();
      list = list.where((t) => t.title.toLowerCase().contains(q) || t.username.toLowerCase().contains(q)).toList();
    }
    list.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      final at = a.lastMessage?.time ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bt = b.lastMessage?.time ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bt.compareTo(at);
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final me = store.currentUser;
    final pages = [
      _chatsPage(s),
      ChannelsScreen(store: store),
      StoriesScreen(store: store),
      AiScreen(store: store),
    ];
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        const MeshBackground(),
        SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: KeyedSubtree(key: ValueKey(_tab), child: pages[_tab]),
          ),
        ),
      ]),
      bottomNavigationBar: _bottomBar(s, me),
      floatingActionButton: _tab == 0
          ? TapScale(
              onTap: _newChatSheet,
              child: Container(
                width: 54, height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [G.teal, G.tealDark]),
                  boxShadow: [BoxShadow(color: G.teal.withValues(alpha: 0.4), blurRadius: 16, offset: const Offset(0, 7))],
                ),
                child: const Icon(Icons.edit_outlined, color: Colors.white, size: 23),
              ),
            )
          : null,
    );
  }

  Widget _chatsPage(dynamic s) {
    final me = store.currentUser;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: Row(children: [
          const ShadowLogo(size: 36),
          const SizedBox(width: 10),
          Expanded(child: Text(s.t('app_name'), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900))),
          TapScale(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => SearchScreen(store: store))),
            child: Container(width: 40, height: 40, decoration: BoxDecoration(shape: BoxShape.circle, color: G.glass(context, a: 0.13), border: Border.all(color: G.glass(context, a: 0.15))), child: const Icon(Icons.search_outlined, size: 20, color: G.teal)),
          ),
          const SizedBox(width: 8),
          TapScale(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProfileSetupScreen(store: store))),
            child: UserAvatar(imagePath: me?.avatarPath, name: me?.displayName ?? 'S', radius: 20),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(hintText: s.t('search_hint'), prefixIcon: const Icon(Icons.search_outlined, size: 19, color: G.teal)),
        ),
      ),
      const SizedBox(height: 10),
      SizedBox(
        height: 36,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            for (final f in ['all', 'unread', 'groups', 'pinned'])
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: TapScale(
                  onTap: () => setState(() => _filter = f),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: _filter == f ? G.teal : G.glass(context, a: 0.12),
                      border: Border.all(color: _filter == f ? G.teal : G.glass(context, a: 0.14)),
                    ),
                    child: Text(s.t('${f}_filter'), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: _filter == f ? Colors.white : null)),
                  ),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 8),
      Expanded(
        child: _filtered.isEmpty
            ? EmptyState(icon: Icons.chat_bubble_outline, title: s.t('no_chats'), subtitle: s.t('no_chats_sub'))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
                itemCount: _filtered.length,
                itemBuilder: (ctx, i) => _threadTile(_filtered[i], s),
              ),
      ),
    ]);
  }

  Widget _threadTile(ChatThread t, dynamic s) {
    final last = t.lastMessage;
    final user = store.users[t.username];
    final preview = t.typing
        ? s.t('typing')
        : (last == null ? '' : (last.text.isNotEmpty ? last.text : (last.isVoice ? '🎤 ${s.t('voice_message')}' : (last.isPoll ? '📊 ${last.pollQuestion ?? ''}' : '📎'))));
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TapScale(
        onTap: () => _openThread(t),
        child: GlassBox(
          a: 0.11,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(children: [
            UserAvatar(imagePath: user?.avatarPath, name: t.title, radius: 24, online: t.isOnline),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: NameWithBadge(t.title, verified: t.verified, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800))),
                  if (t.muted) Icon(Icons.volume_off_outlined, size: 14, color: G.muted(context)),
                  if (t.pinned) const Padding(padding: EdgeInsetsDirectional.only(start: 4), child: Icon(Icons.push_pin_outlined, size: 14, color: G.blue)),
                  const SizedBox(width: 6),
                  Text(last == null ? '' : _timeLabel(last.time), style: TextStyle(fontSize: 11, color: t.unread > 0 ? G.teal : G.muted(context), fontWeight: t.unread > 0 ? FontWeight.w800 : FontWeight.w400)),
                ]),
                const SizedBox(height: 3),
                Row(children: [
                  Expanded(
                    child: Text(preview, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: t.typing ? G.teal : G.muted(context), fontWeight: t.unread > 0 ? FontWeight.w700 : FontWeight.w400)),
                  ),
                  if (t.unread > 0)
                    Container(
                      margin: const EdgeInsetsDirectional.only(start: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: G.teal, borderRadius: BorderRadius.circular(12)),
                      child: Text('${t.unread}', style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w900)),
                    ),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _bottomBar(dynamic s, AppUser? me) {
    final items = <({IconData icon, String label, int idx})>[
      (icon: Icons.chat_bubble_outline, label: s.t('chats'), idx: 0),
      (icon: Icons.campaign_outlined, label: s.t('channels'), idx: 1),
      (icon: Icons.auto_awesome_outlined, label: s.t('stories'), idx: 2),
      (icon: Icons.smart_toy_outlined, label: s.t('ai_assistant'), idx: 3),
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
        child: GlassBox(
          a: 0.16,
          r: 28,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          child: Row(children: [
            for (final it in items)
              Expanded(
                child: TapScale(
                  onTap: () => setState(() => _tab = it.idx),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    height: 46,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: _tab == it.idx ? G.teal.withValues(alpha: 0.92) : Colors.transparent,
                      boxShadow: _tab == it.idx ? [BoxShadow(color: G.teal.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))] : null,
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(it.icon, size: 19, color: _tab == it.idx ? Colors.white : G.muted(context)),
                      const SizedBox(height: 2),
                      Text(it.label, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: _tab == it.idx ? Colors.white : G.muted(context))),
                    ]),
                  ),
                ),
              ),
            TapScale(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => SettingsScreen(store: store))),
              child: Container(
                width: 46, height: 46,
                decoration: BoxDecoration(shape: BoxShape.circle, color: G.glass(context, a: 0.10)),
                child: const Icon(Icons.settings_outlined, size: 19, color: G.teal),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  void _newChatSheet() {
    final s = store.strings;
    showModalBottomSheet<void>(
      context: context, backgroundColor: Colors.transparent, isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 6), child: Row(children: [
                const Icon(Icons.person_add_outlined, color: G.teal, size: 20),
                const SizedBox(width: 8),
                Text(s.t('new_chat'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5)),
              ])),
              ListTile(
                leading: const Icon(Icons.group_outlined, color: G.violet, size: 21),
                title: Text(s.t('new_group')),
                onTap: () { Navigator.pop(ctx); _createGroupSheet(); },
              ),
              ListTile(
                leading: const Icon(Icons.near_me_outlined, color: G.pink, size: 21),
                title: Text(s.t('nearby')),
                onTap: () { Navigator.pop(ctx); Navigator.of(context).push(MaterialPageRoute(builder: (_) => NearbyScreen(store: store))); },
              ),
              const Divider(height: 1),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final u in store.users.values.where((u) => u.username != store.currentUser?.username))
                      ListTile(
                        leading: UserAvatar(imagePath: u.avatarPath, name: u.displayName, radius: 20, online: u.isDemo),
                        title: NameWithBadge(u.displayName, verified: u.verified, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                        subtitle: Text(u.handle, style: TextStyle(fontSize: 12, color: G.muted(context))),
                        trailing: u.isOwner ? const Icon(Icons.verified, size: 16, color: G.verified) : null,
                        onTap: () { Navigator.pop(ctx); _openDirect(u.username); },
                      ),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  void _createGroupSheet() {
    final s = store.strings;
    final nameCtrl = TextEditingController();
    final selected = <String>{};
    showModalBottomSheet<void>(
      context: context, backgroundColor: Colors.transparent, isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + MediaQuery.of(ctx).viewInsets.bottom),
          child: GlassBox(
            padding: const EdgeInsets.all(16),
            child: StatefulBuilder(
              builder: (ctx2, setLocal) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  const Icon(Icons.group_outlined, color: G.violet, size: 20),
                  const SizedBox(width: 8),
                  Text(s.t('new_group'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5)),
                ]),
                const SizedBox(height: 14),
                TextField(controller: nameCtrl, decoration: InputDecoration(labelText: s.t('group_name'), hintText: s.t('group_name_hint'))),
                const SizedBox(height: 12),
                Text(s.t('select_members'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                const SizedBox(height: 6),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final u in store.users.values.where((u) => u.username != store.currentUser?.username))
                        CheckboxListTile(
                          value: selected.contains(u.username),
                          activeColor: G.teal,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: NameWithBadge(u.displayName, verified: u.verified),
                          subtitle: Text(u.handle),
                          onChanged: (v) => setLocal(() { v == true ? selected.add(u.username) : selected.remove(u.username); }),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: GButton(
                    label: s.t('create_group_btn'),
                    icon: Icons.check,
                    onPressed: selected.isEmpty || nameCtrl.text.trim().isEmpty
                        ? null
                        : () {
                            final t = store.createGroup(name: nameCtrl.text, members: selected.toList());
                            Navigator.pop(ctx);
                            Pulse.celebrate();
                            _openThread(t);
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
}
