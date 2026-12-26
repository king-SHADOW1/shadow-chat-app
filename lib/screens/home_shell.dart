import 'package:flutter/material.dart';

import '../core/models.dart';
import '../core/store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'ai_screen.dart';
import 'channels_screen.dart';
import 'chat_screen.dart';
import 'nearby_screen.dart';
import 'settings_screen.dart';

/// Main shell: fixed bottom navigation (WhatsApp-style) + floating action
/// button + quick-access shortcuts. Direction follows the app language.
class HomeShell extends StatefulWidget {
  final ShadowStore store;
  const HomeShell({super.key, required this.store});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  ShadowStore get store => widget.store;

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final pages = <Widget>[
      ChatsTab(store: store),
      const ChannelsScreenPlaceholder(),
      AiScreen(store: store),
      NearbyScreen(store: store),
      SettingsScreen(store: store),
    ];
    // Replace placeholder with the real channels screen (needs store).
    pages[1] = ChannelsScreen(store: store);

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      floatingActionButton: _index == 0
          ? FloatingActionButton(
              onPressed: () => _newChatSheet(context),
              tooltip: s.t('new_chat'),
              child: const Icon(Icons.add),
            )
          : _index == 1
              ? FloatingActionButton(
                  onPressed: () => _newChannelHint(context),
                  tooltip: s.t('new_channel'),
                  child: const Icon(Icons.add),
                )
              : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.chat_bubble_outline),
            selectedIcon: const Icon(Icons.chat_bubble),
            label: s.t('chats'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.campaign_outlined),
            selectedIcon: const Icon(Icons.campaign),
            label: s.t('channels'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.auto_awesome_outlined),
            selectedIcon: const Icon(Icons.auto_awesome),
            label: s.t('ai_assistant'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.radar_outlined),
            selectedIcon: const Icon(Icons.radar),
            label: s.t('nearby'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: s.t('settings'),
          ),
        ],
      ),
    );
  }

  void _newChannelHint(BuildContext context) {
    // ChannelsScreen has its own + button; this FAB scrolls focus there.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(store.strings.t('new_channel'))),
    );
  }

  void _newChatSheet(BuildContext context) {
    final s = store.strings;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _NewChatSheet(store: store),
    );
  }
}

/// Placeholder widget replaced at runtime (kept to satisfy const list).
class ChannelsScreenPlaceholder extends StatelessWidget {
  const ChannelsScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Chats tab: search + filters + pinned first + swipe-free long-press menu.
class ChatsTab extends StatefulWidget {
  final ShadowStore store;
  const ChatsTab({super.key, required this.store});

  @override
  State<ChatsTab> createState() => _ChatsTabState();
}

class _ChatsTabState extends State<ChatsTab> {
  String _query = '';
  String _filter = 'all'; // all | unread | groups | pinned

  ShadowStore get store => widget.store;

  String _timeLabel(DateTime t) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(t.year, t.month, t.day);
    final diff = today.difference(day).inDays;
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    if (diff == 0) return '$hh:$mm';
    if (diff == 1) return store.strings.t('yesterday');
    return '${t.day}/${t.month}';
  }

  List<ChatThread> _visible() {
    final q = _query.trim().toLowerCase();
    var list = store.threads.where((t) => !t.archived).toList();
    if (_filter == 'unread') {
      list = list.where((t) => t.unread > 0).toList();
    } else if (_filter == 'groups') {
      list = list.where((t) => t.kind == 'group').toList();
    } else if (_filter == 'pinned') {
      list = list.where((t) => t.pinned).toList();
    }
    if (q.isNotEmpty) {
      list = list
          .where((t) =>
              t.title.toLowerCase().contains(q) ||
              t.username.toLowerCase().contains(q))
          .toList();
    }
    list.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      final at = a.lastMessage?.time ?? DateTime(2000);
      final bt = b.lastMessage?.time ?? DateTime(2000);
      return bt.compareTo(at);
    });
    return list;
  }

  void _openThread(ChatThread t) {
    store.markRead(t.id);
    Navigator.of(context).push(
      MaterialPageRoute(
          builder: (_) => ChatScreen(store: store, threadId: t.id)),
    );
  }

  void _threadMenu(ChatThread t) {
    final s = store.strings;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(t.pinned ? Icons.push_pin : Icons.push_pin_outlined),
              title: Text(t.pinned ? s.t('unpin') : s.t('pin')),
              onTap: () {
                Navigator.pop(ctx);
                store.togglePin(t.id);
              },
            ),
            ListTile(
              leading: Icon(t.muted
                  ? Icons.volume_up_outlined
                  : Icons.volume_off_outlined),
              title: Text(t.muted ? s.t('unmute') : s.t('mute')),
              onTap: () {
                Navigator.pop(ctx);
                store.toggleMute(t.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
              title: Text(s.t('clear_chat'),
                  style: const TextStyle(color: Colors.redAccent)),
              onTap: () async {
                Navigator.pop(ctx);
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (c2) => AlertDialog(
                    title: Text(s.t('clear_chat')),
                    content: Text(s.t('clear_chat_confirm')),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(c2, false),
                          child: Text(s.t('cancel'))),
                      FilledButton(
                          onPressed: () => Navigator.pop(c2, true),
                          child: Text(s.t('delete'))),
                    ],
                  ),
                );
                if (ok == true) store.clearThread(t.id);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final theme = Theme.of(context);
    final list = _visible();
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('chats')),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_outlined),
            tooltip: s.t('new_chat'),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => _NewChatSheet(store: store),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: TextField(
              decoration: InputDecoration(
                hintText: s.t('search_hint'),
                prefixIcon: const Icon(Icons.search),
                filled: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _FilterChip(
                  label: s.t('all_filter'),
                  selected: _filter == 'all',
                  onTap: () => setState(() => _filter = 'all'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: s.t('unread_filter'),
                  selected: _filter == 'unread',
                  onTap: () => setState(() => _filter = 'unread'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: s.t('groups_filter'),
                  selected: _filter == 'groups',
                  onTap: () => setState(() => _filter = 'groups'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: s.t('pinned_filter'),
                  selected: _filter == 'pinned',
                  onTap: () => setState(() => _filter = 'pinned'),
                ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? EmptyState(
                    icon: Icons.chat_bubble_outline,
                    title: s.t('no_chats'),
                    subtitle: s.t('no_chats_sub'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 90),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final t = list[i];
                      final last = t.lastMessage;
                      final me = store.currentUser?.username ?? '';
                      final mine = last?.senderUsername == me;
                      final preview = last == null
                          ? t.subtitle
                          : (mine ? '${s.t('you')}: ' : '') +
                              (last.text.isEmpty
                                  ? (last.attachmentKind == 'photo'
                                      ? s.t('photo_attached')
                                      : s.t('file_attached'))
                                  : last.text);
                      return Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          leading: Stack(
                            children: [
                              UserAvatar(
                                name: t.title,
                                imagePath:
                                    store.users[t.username]?.avatarPath,
                                radius: 26,
                              ),
                              if (t.isOnline)
                                PositionedDirectional(
                                  bottom: 1,
                                  end: 1,
                                  child: Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: const Color(0xFF12B76A),
                                      border: Border.all(
                                          color: theme.colorScheme.surface,
                                          width: 2),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: NameWithBadge(t.title,
                                    verified: t.verified,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontSize: 15.5)),
                              ),
                              if (t.muted)
                                const Icon(Icons.volume_off,
                                    size: 16, color: Colors.grey),
                              if (t.pinned)
                                const Icon(Icons.push_pin,
                                    size: 15, color: ShadowPalette.teal),
                              if (last != null)
                                Text(_timeLabel(last.time),
                                    style: theme.textTheme.bodySmall),
                            ],
                          ),
                          subtitle: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  preview,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: t.unread > 0
                                        ? FontWeight.w800
                                        : FontWeight.w400,
                                    color: t.unread > 0
                                        ? theme.colorScheme.onSurface
                                        : null,
                                  ),
                                ),
                              ),
                              if (t.unread > 0)
                                Container(
                                  margin: const EdgeInsetsDirectional.only(start: 8),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: ShadowPalette.teal,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${t.unread}',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800),
                                  ),
                                ),
                            ],
                          ),
                          onTap: () => _openThread(t),
                          onLongPress: () => _threadMenu(t),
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

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

/// New chat / new group sheet: search people by username or name.
class _NewChatSheet extends StatefulWidget {
  final ShadowStore store;
  const _NewChatSheet({super.key, required this.store});

  @override
  State<_NewChatSheet> createState() => _NewChatSheetState();
}

class _NewChatSheetState extends State<_NewChatSheet> {
  String _query = '';
  bool _groupMode = false;
  final _groupNameCtrl = TextEditingController();
  final Set<String> _selected = {};

  ShadowStore get store => widget.store;

  @override
  void dispose() {
    _groupNameCtrl.dispose();
    super.dispose();
  }

  List<AppUser> _matches() {
    final q = _query.trim().toLowerCase();
    final me = store.currentUser?.username ?? '';
    var list = store.users.values.where((u) => u.username != me).toList();
    if (q.isNotEmpty) {
      list = list
          .where((u) =>
              u.displayName.toLowerCase().contains(q) ||
              u.username.toLowerCase().contains(q))
          .toList();
    }
    list.sort((a, b) => a.displayName.compareTo(b.displayName));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final theme = Theme.of(context);
    final matches = _matches();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.72,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _groupMode ? s.t('new_group') : s.t('new_chat'),
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                      value: false,
                      label: Text(s.t('new_chat')),
                      icon: const Icon(Icons.person_outline)),
                  ButtonSegment(
                      value: true,
                      label: Text(s.t('new_group')),
                      icon: const Icon(Icons.group_outlined)),
                ],
                selected: {_groupMode},
                onSelectionChanged: (v) => setState(() {
                  _groupMode = v.first;
                  _selected.clear();
                }),
              ),
              const SizedBox(height: 12),
              if (_groupMode) ...[
                TextField(
                  controller: _groupNameCtrl,
                  decoration: InputDecoration(
                    labelText: s.t('group_name'),
                    hintText: s.t('group_name_hint'),
                  ),
                ),
                const SizedBox(height: 6),
                Text(s.t('select_members'),
                    style: theme.textTheme.bodySmall),
                const SizedBox(height: 8),
              ],
              TextField(
                decoration: InputDecoration(
                  hintText: s.t('search_users'),
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: matches.isEmpty
                    ? EmptyState(
                        icon: Icons.person_search_outlined,
                        title: s.t('no_users_found'),
                      )
                    : ListView.builder(
                        itemCount: matches.length,
                        itemBuilder: (context, i) {
                          final u = matches[i];
                          final checked = _selected.contains(u.username);
                          return ListTile(
                            leading: UserAvatar(
                              imagePath: u.avatarPath,
                              name: u.displayName,
                              radius: 24,
                            ),
                            title: NameWithBadge(u.displayName,
                                verified: u.verified),
                            subtitle: Text(u.handle,
                                textDirection: TextDirection.ltr),
                            trailing: _groupMode
                                ? Checkbox(
                                    value: checked,
                                    onChanged: (v) => setState(() {
                                      if (v == true) {
                                        _selected.add(u.username);
                                      } else {
                                        _selected.remove(u.username);
                                      }
                                    }),
                                  )
                                : const Icon(Icons.arrow_forward_ios,
                                    size: 16),
                            onTap: () {
                              if (_groupMode) {
                                setState(() {
                                  if (checked) {
                                    _selected.remove(u.username);
                                  } else {
                                    _selected.add(u.username);
                                  }
                                });
                              } else {
                                final t = store.getOrCreateDirect(u.username);
                                Navigator.pop(context);
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                      builder: (_) => ChatScreen(
                                          store: store, threadId: t.id)),
                                );
                              }
                            },
                          );
                        },
                      ),
              ),
              if (_groupMode)
                FilledButton(
                  onPressed: _selected.isEmpty ||
                          _groupNameCtrl.text.trim().isEmpty
                      ? null
                      : () {
                          final t = store.createGroup(
                            name: _groupNameCtrl.text.trim(),
                            members: _selected.toList(),
                          );
                          Navigator.pop(context);
                          Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => ChatScreen(
                                    store: store, threadId: t.id)),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content:
                                    Text(store.strings.t('group_created'))),
                          );
                        },
                  child: Text(s.t('create_group_btn')),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
