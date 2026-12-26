import 'package:flutter/material.dart';

import '../core/models.dart';
import '../core/store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';

/// Global search (Telegram style): search every chat by message text,
/// then jump straight into that conversation.
class GlobalSearchScreen extends StatefulWidget {
  final ShadowStore store;
  const GlobalSearchScreen({super.key, required this.store});
  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final _ctrl = TextEditingController();
  String _q = '';

  ShadowStore get store => widget.store;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final theme = Theme.of(context);
    final results = _q.trim().isEmpty
        ? const <({ChatThread thread, ChatMessage message})>[]
        : store.searchMessages(_q);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _ctrl,
          autofocus: true,
          onChanged: (v) => setState(() => _q = v),
          decoration: InputDecoration(
            hintText: s.t('search_everywhere'),
            border: InputBorder.none,
            prefixIcon: const Icon(Icons.search),
          ),
        ),
      ),
      body: _q.trim().isEmpty
          ? EmptyState(
              icon: Icons.search_outlined,
              title: s.t('search_everywhere'),
              subtitle: s.t('search_hint'))
          : results.isEmpty
              ? EmptyState(
                  icon: Icons.search_off_outlined,
                  title: s.t('no_results'),
                  subtitle: _q)
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: results.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final r = results[i];
                    final m = r.message;
                    final preview = m.isPoll
                        ? '📊 ${m.pollQuestion ?? ''}'
                        : m.isVoice
                            ? '🎤 ${s.t('voice_message')} • ${m.voiceSeconds}s'
                            : m.text;
                    return Card(
                      child: ListTile(
                        leading: UserAvatar(
                            name: r.thread.title, radius: 24),
                        title: Text(r.thread.title,
                            style: theme.textTheme.titleSmall),
                        subtitle: Text(
                          '${m.senderName}: $preview',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Text(_fmtTime(m.time),
                            style: theme.textTheme.bodySmall),
                        onTap: () {
                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => ChatScreen(
                                  store: store, threadId: r.thread.id)));
                        },
                      ),
                    );
                  },
                ),
    );
  }

  String _fmtTime(DateTime t) {
    final now = DateTime.now();
    final d = now.difference(t);
    if (d.inMinutes < 1) return store.strings.t('today');
    if (d.inDays == 0) return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    if (d.inDays == 1) return store.strings.t('yesterday');
    return '${t.day}/${t.month}/${t.year}';
  }
}

/// Starred messages across all chats (WhatsApp "Starred messages").
class StarredScreen extends StatelessWidget {
  final ShadowStore store;
  const StarredScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final theme = Theme.of(context);
    final items = store.starredMessages();
    return Scaffold(
      appBar: AppBar(title: Text(s.t('starred'))),
      body: items.isEmpty
          ? EmptyState(
              icon: Icons.star_outline, title: s.t('no_starred'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final m = items[i];
                ChatThread? thread;
                for (final t in store.threads) {
                  if (t.messages.any((x) => x.id == m.id)) {
                    thread = t;
                    break;
                  }
                }
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.star,
                        color: ShadowPalette.gold),
                    title: Text(m.text.isEmpty
                        ? (m.pollQuestion ?? m.attachmentName ?? '')
                        : m.text),
                    subtitle: Text(
                        '${thread?.title ?? ''} • ${m.senderName}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.open_in_new_outlined),
                      onPressed: thread == null
                          ? null
                          : () => Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) => ChatScreen(
                                        store: store,
                                        threadId: thread!.id)),
                              ),
                    ),
                    onLongPress: () => ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(s.t('created_ok')))),
                  ),
                );
              },
            ),
    );
  }
}
