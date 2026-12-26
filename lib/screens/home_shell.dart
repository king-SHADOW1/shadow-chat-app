import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/models.dart';
import '../core/pulse.dart';
import '../core/services.dart';
import '../core/store.dart';
import '../widgets/common.dart';
import 'ai_screen.dart';
import 'channels_screen.dart';
import 'chat_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'stories_screen.dart';

void openChat(BuildContext context, ShadowStore store, ChatThread thread) {
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => ChatScreen(store: store, threadId: thread.id),
  ));
}

class HomeShell extends StatefulWidget {
  final ShadowStore store;
  const HomeShell({super.key, required this.store});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  ShadowStore get store => widget.store;

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final tabs = [
      _ChatsTab(store: store),
      ChannelsScreen(store: store),
      StoriesScreen(store: store),
      AiScreen(store: store),
      SettingsScreen(store: store),
    ];
    final totalUnread = store.threads
        .where((t) => !store.isArchived(t.id))
        .fold<int>(0, (a, t) => a + t.unread);
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: KeyedSubtree(key: ValueKey(_tab), child: tabs[_tab]),
      ),
      floatingActionButton: _tab == 0
          ? FloatingActionButton(
              backgroundColor: G.teal,
              foregroundColor: Colors.white,
              elevation: 4,
              onPressed: () => showNewChatSheet(context, store),
              child: const Icon(Icons.chat_outlined),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) { Pulse.tap(); setState(() => _tab = i); },
        height: 64,
        indicatorColor: G.teal.withValues(alpha: 0.16),
        destinations: [
          NavigationDestination(
            icon: Badge(isLabelVisible: totalUnread > 0, label: Text('$totalUnread'), child: const Icon(Icons.chat_bubble_outline)),
            selectedIcon: const Icon(Icons.chat_bubble),
            label: s.t('chats'),
          ),
          NavigationDestination(icon: const Icon(Icons.campaign_outlined), selectedIcon: const Icon(Icons.campaign), label: s.t('channels')),
          NavigationDestination(icon: const Icon(Icons.auto_stories_outlined), selectedIcon: const Icon(Icons.auto_stories), label: s.t('stories')),
          NavigationDestination(icon: const Icon(Icons.auto_awesome_outlined), selectedIcon: const Icon(Icons.auto_awesome), label: s.t('ai_assistant')),
          NavigationDestination(icon: const Icon(Icons.settings_outlined), selectedIcon: const Icon(Icons.settings), label: s.t('settings')),
        ],
      ),
    );
  }
}

/// Bottom sheet: start a direct chat or create a group.
void showNewChatSheet(BuildContext context, ShadowStore store) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _NewChatSheet(store: store),
  );
}

class _NewChatSheet extends StatefulWidget {
  final ShadowStore store;
  const _NewChatSheet({required this.store});
  @override
  State<_NewChatSheet> createState() => _NewChatSheetState();
}

class _NewChatSheetState extends State<_NewChatSheet> {
  String _q = '';
  ShadowStore get store => widget.store;

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final users = store.users.values
        .where((u) => u.id != store.myUid)
        .where((u) => _q.isEmpty || u.displayName.toLowerCase().contains(_q) || u.username.contains(_q))
        .toList()
      ..sort((a, b) => a.displayName.compareTo(b.displayName));
    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (ctx, scroll) => Container(
        decoration: BoxDecoration(
          color: G.surface(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Column(children: [
          const SizedBox(height: 10),
          Container(width: 42, height: 4, decoration: BoxDecoration(color: G.muted(context).withValues(alpha: 0.4), borderRadius: BorderRadius.circular(4))),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
            child: Row(children: [
              Text(s.t('new_chat'), style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: (v) => setState(() => _q = v.toLowerCase()),
              decoration: InputDecoration(hintText: s.t('search_users'), prefixIcon: const Icon(Icons.search, size: 20, color: G.teal)),
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: Container(
              width: 48, height: 48,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: G.teal),
              child: const Icon(Icons.group_outlined, color: Colors.white),
            ),
            title: Text(s.t('new_group'), style: const TextStyle(fontWeight: FontWeight.w800)),
            onTap: () {
              Navigator.pop(context);
              showCreateGroupDialog(context, store);
            },
          ),
          const Divider(height: 1, indent: 78),
          Expanded(
            child: users.isEmpty
                ? EmptyState(icon: Icons.person_search_outlined, title: s.t('no_results'), subtitle: s.t('search_users'))
                : ListView.builder(
                    controller: scroll,
                    itemCount: users.length,
                    itemBuilder: (_, i) {
                      final u = users[i];
                      return ListTile(
                        leading: UserAvatar(imagePath: u.avatarPath, imageUrl: u.avatarUrl, name: u.displayName, online: u.isOnline),
                        title: NameWithBadge(u.displayName, verified: u.verified, style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text('@${u.username}', style: TextStyle(color: G.muted(context))),
                        trailing: u.isOnline ? const Icon(Icons.circle, size: 10, color: G.green) : null,
                        onTap: () {
                          final t = store.getOrCreateDirect(u.id);
                          Navigator.pop(context);
                          openChat(context, store, t);
                        },
                      );
                    },
                  ),
          ),
        ]),
      ),
    );
  }
}

void showCreateGroupDialog(BuildContext context, ShadowStore store) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _CreateGroupSheet(store: store),
  );
}

class _CreateGroupSheet extends StatefulWidget {
  final ShadowStore store;
  const _CreateGroupSheet({required this.store});
  @override
  State<_CreateGroupSheet> createState() => _CreateGroupSheetState();
}

class _CreateGroupSheetState extends State<_CreateGroupSheet> {
  final _name = TextEditingController();
  final _desc = TextEditingController();
  final Set<String> _selected = {};
  ShadowStore get store => widget.store;

  @override
  void dispose() { _name.dispose(); _desc.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final users = store.users.values.where((u) => u.id != store.myUid).toList()
      ..sort((a, b) => a.displayName.compareTo(b.displayName));
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
      decoration: BoxDecoration(color: G.surface(context), borderRadius: const BorderRadius.vertical(top: Radius.circular(26))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(height: 10),
        Container(width: 42, height: 4, decoration: BoxDecoration(color: G.muted(context).withValues(alpha: 0.4), borderRadius: BorderRadius.circular(4))),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
          child: Row(children: [
            Text(s.t('new_group'), style: Theme.of(context).textTheme.titleLarge),
            const Spacer(),
            IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: [
            TextField(controller: _name, decoration: InputDecoration(labelText: s.t('group_name'), hintText: s.t('group_name_hint'))),
            const SizedBox(height: 10),
            TextField(controller: _desc, decoration: InputDecoration(labelText: s.t('group_desc'))),
            const SizedBox(height: 8),
            Align(alignment: AlignmentDirectional.centerStart, child: Text(s.t('select_members'), style: TextStyle(color: G.muted(context), fontWeight: FontWeight.w700))),
          ]),
        ),
        Flexible(
          child: users.isEmpty
              ? Padding(padding: const EdgeInsets.all(24), child: Text(s.t('no_results'), style: TextStyle(color: G.muted(context))))
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: users.length,
                  itemBuilder: (_, i) {
                    final u = users[i];
                    final picked = _selected.contains(u.id);
                    return CheckboxListTile(
                      value: picked,
                      activeColor: G.teal,
                      secondary: UserAvatar(imagePath: u.avatarPath, imageUrl: u.avatarUrl, name: u.displayName, radius: 20),
                      title: Text(u.displayName, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('@${u.username}'),
                      onChanged: (v) => setState(() => v == true ? _selected.add(u.id) : _selected.remove(u.id)),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
          child: GButton(
            label: s.t('create_group_btn'),
            icon: Icons.group_add_outlined,
            onPressed: () {
              if (_name.text.trim().isEmpty) return;
              final t = store.createGroup(name: _name.text, memberUids: _selected.toList(), description: _desc.text.trim().isEmpty ? null : _desc.text.trim());
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('group_created'))));
              openChat(context, store, t);
            },
          ),
        ),
      ]),
    );
  }
}

class _ChatsTab extends StatefulWidget {
  final ShadowStore store;
  const _ChatsTab({required this.store});
  @override
  State<_ChatsTab> createState() => _ChatsTabState();
}

class _ChatsTabState extends State<_ChatsTab> {
  String _filter = 'all';
  ShadowStore get store => widget.store;

  List<ChatThread> get _visible {
    var list = store.threads.where((t) => !store.isArchived(t.id)).toList();
    if (_filter == 'unread') list = list.where((t) => t.unread > 0).toList();
    if (_filter == 'groups') list = list.where((t) => t.kind == 'group').toList();
    if (_filter == 'pinned') list = list.where((t) => store.isPinned(t.id)).toList();
    list.sort((a, b) {
      final pa = store.isPinned(a.id) ? 1 : 0;
      final pb = store.isPinned(b.id) ? 1 : 0;
      if (pa != pb) return pb.compareTo(pa);
      final ta = a.lastMessage?.time ?? DateTime.fromMillisecondsSinceEpoch(0);
      final tb = b.lastMessage?.time ?? DateTime.fromMillisecondsSinceEpoch(0);
      return tb.compareTo(ta);
    });
    return list;
  }

  String _preview(ChatThread t) {
    final s = store.strings;
    if (t.typing) return s.t('typing');
    final m = t.lastMessage;
    if (m == null) return t.subtitle.isNotEmpty ? t.subtitle : '@${t.username}';
    final mine = m.senderUid == store.myUid;
    final prefix = mine ? '${s.t('you')}: ' : (t.kind == 'group' ? '${m.senderName}: ' : '');
    if (m.isVoice) return '${prefix}🎤 ${TimeFmt.duration(m.voiceSeconds)}';
    if (m.isPhoto) return '${prefix}📷 ${s.t('photo_attached')}';
    if (m.attachmentKind != null) return '${prefix}📎 ${m.attachmentName ?? s.t('file_attached')}';
    if (m.locationLat != null) return '${prefix}📍 ${m.locationName ?? s.t('location_label')}';
    if (m.isPoll) return '${prefix}📊 ${m.pollQuestion ?? ''}';
    if (m.text.isNotEmpty) return '$prefix${m.text}';
    return prefix;
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final archived = store.threads.where((t) => store.isArchived(t.id)).toList();
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          const ShadowLogo(size: 32),
          const SizedBox(width: 10),
          Text(s.t('app_name')),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: s.t('search_everywhere'),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => SearchScreen(store: store))),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'archived') {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => _ArchivedPage(store: store)));
              } else if (v == 'starred') {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => _StarredPage(store: store)));
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'archived', child: Row(children: [const Icon(Icons.archive_outlined, size: 20), const SizedBox(width: 12), Text(s.t('archived_chats'))])),
              PopupMenuItem(value: 'starred', child: Row(children: [const Icon(Icons.star_outline, size: 20), const SizedBox(width: 12), Text(s.t('starred'))])),
            ],
          ),
        ],
      ),
      body: Column(children: [
        _StoriesRow(store: store),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          child: Row(children: [
            _chip(s.t('all_filter'), 'all'),
            const SizedBox(width: 8),
            _chip(s.t('unread_filter'), 'unread'),
            const SizedBox(width: 8),
            _chip(s.t('groups_filter'), 'groups'),
            const SizedBox(width: 8),
            _chip(s.t('pinned_filter'), 'pinned'),
          ]),
        ),
        if (archived.isNotEmpty)
          ListTile(
            leading: Icon(Icons.archive_outlined, color: G.muted(context)),
            title: Text(s.t('archived_chats')),
            trailing: Text('${archived.length}', style: TextStyle(color: G.muted(context), fontWeight: FontWeight.w700)),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => _ArchivedPage(store: store))),
          ),
        if (!store.firebaseEnabled)
          Container(
            margin: const EdgeInsets.fromLTRB(14, 0, 14, 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: G.gold.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              const Icon(Icons.info_outline, size: 16, color: G.gold),
              const SizedBox(width: 8),
              Expanded(child: Text(s.t('firebase_local_note'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
            ]),
          ),
        Expanded(
          child: _visible.isEmpty
              ? EmptyState(icon: Icons.forum_outlined, title: s.t('no_chats'), subtitle: s.t('no_chats_sub'))
              : ListView.builder(
                  itemCount: _visible.length,
                  itemBuilder: (_, i) => _threadTile(context, _visible[i]),
                ),
        ),
      ]),
    );
  }

  Widget _chip(String label, String value) {
    final active = _filter == value;
    return TapScale(
      onTap: () => setState(() => _filter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? G.teal : G.inputFill(context),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(label, style: TextStyle(color: active ? Colors.white : G.muted(context), fontWeight: FontWeight.w800, fontSize: 13)),
      ),
    );
  }

  Widget _threadTile(BuildContext context, ChatThread t) {
    final m = t.lastMessage;
    final mine = m != null && m.senderUid == store.myUid;
    return ListTile(
      leading: UserAvatar(imagePath: t.avatarPath, imageUrl: t.avatarUrl, name: t.title, radius: 26, online: t.isOnline),
      title: Row(children: [
        Expanded(child: NameWithBadge(t.title, verified: t.verified, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
        if (store.isMuted(t.id)) ...[Icon(Icons.volume_off, size: 15, color: G.muted(context)), const SizedBox(width: 4)],
        if (store.isPinned(t.id)) ...[Icon(Icons.push_pin, size: 15, color: G.muted(context)), const SizedBox(width: 4)],
        if (m != null)
          Text(
            DateTime.now().difference(m.time).inDays < 1 ? TimeFmt.clock(m.time) : TimeFmt.ago(m.time, isAr: store.isAr),
            style: TextStyle(fontSize: 12, color: t.unread > 0 ? G.teal : G.muted(context), fontWeight: t.unread > 0 ? FontWeight.w800 : FontWeight.w500),
          ),
      ]),
      subtitle: Row(children: [
        if (mine) ...[_ticks(m.status), const SizedBox(width: 4)],
        Expanded(
          child: Text(
            _preview(t),
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(color: t.typing ? G.teal : G.muted(context), fontWeight: t.unread > 0 ? FontWeight.w700 : FontWeight.w500),
          ),
        ),
        if (t.unread > 0 && !store.isMuted(t.id))
          Container(
            margin: const EdgeInsetsDirectional.only(start: 6),
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: const BoxDecoration(color: G.teal, borderRadius: BorderRadius.all(Radius.circular(12))),
            child: Text('${t.unread}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
          ),
      ]),
      onTap: () => openChat(context, store, t),
      onLongPress: () => _threadMenu(context, t),
    );
  }

  Widget _ticks(String status) {
    final color = status == 'read' ? G.telegram : G.muted(context);
    return Icon(status == 'sent' ? Icons.check : Icons.done_all, size: 17, color: color);
  }

  void _threadMenu(BuildContext context, ChatThread t) {
    final s = store.strings;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              ListTile(leading: Icon(store.isPinned(t.id) ? Icons.push_pin_outlined : Icons.push_pin, color: G.teal), title: Text(store.isPinned(t.id) ? s.t('unpin') : s.t('pin')), onTap: () { Navigator.pop(ctx); store.togglePin(t.id); }),
              ListTile(leading: Icon(store.isMuted(t.id) ? Icons.notifications_outlined : Icons.notifications_off_outlined, color: G.teal), title: Text(store.isMuted(t.id) ? s.t('unmute') : s.t('mute')), onTap: () { Navigator.pop(ctx); store.toggleMute(t.id); }),
              ListTile(leading: const Icon(Icons.archive_outlined, color: G.teal), title: Text(store.isArchived(t.id) ? s.t('unarchive') : s.t('archive')), onTap: () { Navigator.pop(ctx); store.toggleArchive(t.id); }),
              ListTile(leading: const Icon(Icons.mark_email_unread_outlined, color: G.teal), title: Text(s.t('mark_unread')), onTap: () { Navigator.pop(ctx); t.unread = 1; store.saveNow(); }),
              ListTile(leading: const Icon(Icons.delete_outline, color: G.danger), title: Text(s.t('clear_chat')), onTap: () { Navigator.pop(ctx); store.clearThread(t.id); }),
              if (t.kind == 'direct')
                ListTile(leading: Icon(t.blocked ? Icons.block_outlined : Icons.block, color: G.danger), title: Text(t.blocked ? s.t('unblock') : s.t('block')), onTap: () { Navigator.pop(ctx); store.toggleBlock(t.id); }),
            ]),
          ),
        ),
      ),
    );
  }
}

class _StoriesRow extends StatelessWidget {
  final ShadowStore store;
  const _StoriesRow({required this.store});
  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final me = store.currentUser;
    final byOwner = <String, List<StoryItem>>{};
    for (final st in store.activeStories) {
      byOwner.putIfAbsent(st.ownerUid, () => []).add(st);
    }
    final owners = byOwner.keys.where((uid) => uid != store.myUid).toList();
    return SizedBox(
      height: 104,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        children: [
          TapScale(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => StoriesScreen(store: store, startAdd: true))),
            child: SizedBox(
              width: 68,
              child: Column(children: [
                Stack(children: [
                  UserAvatar(imagePath: me?.avatarPath, imageUrl: me?.avatarUrl, name: me?.displayName ?? 'S', radius: 27),
                  PositionedDirectional(
                    bottom: 0, end: 0,
                    child: Container(width: 20, height: 20, decoration: BoxDecoration(shape: BoxShape.circle, color: G.teal, border: Border.all(color: G.surface(context), width: 2)), child: const Icon(Icons.add, size: 13, color: Colors.white)),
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
                    decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [G.teal, G.telegram, G.violet])),
                    child: UserAvatar(imagePath: byOwner[uid]!.first.imagePath, imageUrl: byOwner[uid]!.first.imageUrl, name: byOwner[uid]!.first.ownerName, radius: 25),
                  ),
                  const SizedBox(height: 4),
                  Text(byOwner[uid]!.first.ownerName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}

class _ArchivedPage extends StatelessWidget {
  final ShadowStore store;
  const _ArchivedPage({required this.store});
  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final list = store.threads.where((t) => store.isArchived(t.id)).toList();
    return Scaffold(
      appBar: AppBar(title: Text(s.t('archived_chats'))),
      body: list.isEmpty
          ? EmptyState(icon: Icons.archive_outlined, title: s.t('no_archived'))
          : ListView.builder(
              itemCount: list.length,
              itemBuilder: (_, i) {
                final t = list[i];
                return ListTile(
                  leading: UserAvatar(imagePath: t.avatarPath, imageUrl: t.avatarUrl, name: t.title),
                  title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(t.lastMessage?.text ?? ''),
                  trailing: IconButton(icon: const Icon(Icons.unarchive_outlined), onPressed: () => store.toggleArchive(t.id)),
                  onTap: () => openChat(context, store, t),
                );
              },
            ),
    );
  }
}

class _StarredPage extends StatelessWidget {
  final ShadowStore store;
  const _StarredPage({required this.store});
  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final msgs = store.starredMessages();
    return Scaffold(
      appBar: AppBar(title: Text(s.t('starred'))),
      body: msgs.isEmpty
          ? EmptyState(icon: Icons.star_outline, title: s.t('no_starred'))
          : ListView.builder(
              itemCount: msgs.length,
              itemBuilder: (_, i) {
                final m = msgs[i];
                final t = store.threads.firstWhere((x) => x.messages.contains(m), orElse: () => store.threads.first);
                return ListTile(
                  leading: const Icon(Icons.star, color: G.gold),
                  title: Text(m.text.isEmpty ? (m.attachmentName ?? '📎') : m.text, maxLines: 2, overflow: TextOverflow.ellipsis),
                  subtitle: Text('${t.title} • ${TimeFmt.ago(m.time, isAr: store.isAr)}'),
                  onTap: () => openChat(context, store, t),
                );
              },
            ),
    );
  }
}
