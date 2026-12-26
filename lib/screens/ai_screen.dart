import 'package:flutter/material.dart';

import '../core/ai_engine.dart';
import '../core/models.dart';
import '../core/store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

/// LUMEN AI assistant screen: smart local engine (works offline) with
/// optional OpenAI key, quick chips, and persistent tasks/reminders.
class AiScreen extends StatefulWidget {
  final ShadowStore store;
  const AiScreen({super.key, required this.store});

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _thinking = false;

  ShadowStore get store => widget.store;

  ChatThread get _aiThread {
    var t = store.threadById('ai_lumen');
    if (t == null) {
      t = ChatThread(
        id: 'ai_lumen',
        kind: 'ai',
        title: 'LUMEN AI',
        username: 'lumen_ai',
        subtitle: store.strings.t('ai_assistant'),
        isOnline: true,
        lastSeenLabel: store.strings.t('online_now'),
        verified: true,
        messages: [],
      );
      store.threads.insert(0, t);
    }
    return t;
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _ask(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || _thinking) return;
    final thread = _aiThread;
    final me = store.currentUser;
    if (me == null) return;

    thread.messages.add(ChatMessage(
      id: 'ai_u_${DateTime.now().millisecondsSinceEpoch}',
      senderUsername: me.username,
      senderName: me.displayName,
      text: text,
      time: DateTime.now(),
    ));
    setState(() => _thinking = true);
    _inputCtrl.clear();
    _scrollDown();

    // Task capture: "ذكّرني بـ …" / "Remind me to …" also saves a task.
    final remind = RegExp(r'(?:ذكّرني|ذكرني|remind me)\s*(?:بـ|ب|to)?\s*(.+)',
            caseSensitive: false, dotAll: true)
        .firstMatch(text);
    if (remind != null) {
      await store.addAiTask(remind.group(1)!.trim());
    }

    final engine = AiEngine(store.isAr);
    final answer = await engine.reply(text,
        apiKey: store.aiApiKey, model: store.aiModel);

    thread.messages.add(ChatMessage(
      id: 'ai_a_${DateTime.now().millisecondsSinceEpoch}',
      senderUsername: 'lumen_ai',
      senderName: 'LUMEN AI',
      text: answer,
      time: DateTime.now(),
    ));
    if (!mounted) return;
    setState(() => _thinking = false);
    _scrollDown();
  }

  Future<void> _clearAi() async {
    final s = store.strings;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('clear_ai_chat')),
        content: Text(s.t('clear_chat_confirm')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(s.t('cancel'))),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(s.t('delete'))),
        ],
      ),
    );
    if (ok == true) {
      await store.clearThread('ai_lumen');
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final theme = Theme.of(context);
    final thread = _aiThread;
    final chips = <String>[
      s.t('chip_summarize'),
      s.t('chip_formal'),
      s.t('chip_translate'),
      s.t('chip_math'),
      s.t('chip_plan'),
      s.t('chip_joke'),
      s.t('chip_ideas'),
    ];

    String chipPrompt(String chip) {
      if (chip == s.t('chip_summarize')) {
        return store.isAr ? 'لخص: ' : 'Summarize: ';
      }
      if (chip == s.t('chip_formal')) {
        return store.isAr ? 'اكتب لي رسالة رسمية عن ' : 'Write a formal message about ';
      }
      if (chip == s.t('chip_translate')) {
        return store.isAr ? 'ترجم: ' : 'Translate: ';
      }
      if (chip == s.t('chip_math')) {
        return store.isAr ? 'احسب 25 × 4 + 10' : 'Calculate 25 × 4 + 10';
      }
      return chip;
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [ShadowPalette.teal, Color(0xFF0F766E)],
                ),
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const NameWithBadge('LUMEN AI', verified: true),
                  Text(s.t('ai_sub'),
                      style: theme.textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: s.t('clear_ai_chat'),
            onPressed: _clearAi,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: thread.messages.isEmpty && !_thinking
                ? EmptyState(
                    icon: Icons.auto_awesome_outlined,
                    title: s.t('ai_empty_title'),
                    subtitle: s.t('ai_empty_sub'),
                  )
                : ListView.builder(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 16),
                    itemCount: thread.messages.length + (_thinking ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (i >= thread.messages.length) {
                        return Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 11),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                  color: theme.dividerColor
                                      .withValues(alpha: 0.6)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: ShadowPalette.teal),
                                ),
                                const SizedBox(width: 10),
                                Text(s.t('ai_typing'),
                                    style: theme.textTheme.bodySmall),
                              ],
                            ),
                          ),
                        );
                      }
                      final m = thread.messages[i];
                      final mine = m.senderUsername != 'lumen_ai';
                      return Align(
                        alignment: mine
                            ? AlignmentDirectional.centerEnd
                            : AlignmentDirectional.centerStart,
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth:
                                MediaQuery.of(context).size.width * 0.82,
                          ),
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.fromLTRB(13, 10, 13, 10),
                          decoration: BoxDecoration(
                            color: mine
                                ? ShadowPalette.teal
                                : theme.colorScheme.surface,
                            borderRadius: BorderRadiusDirectional.only(
                              topStart: const Radius.circular(18),
                              topEnd: const Radius.circular(18),
                              bottomStart: Radius.circular(mine ? 18 : 4),
                              bottomEnd: Radius.circular(mine ? 4 : 18),
                            ),
                            border: mine
                                ? null
                                : Border.all(
                                    color: theme.dividerColor
                                        .withValues(alpha: 0.6)),
                          ),
                          child: Text(
                            m.text,
                            style: TextStyle(
                              color: mine
                                  ? Colors.white
                                  : theme.colorScheme.onSurface,
                              fontSize: 15,
                              height: 1.4,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          // Quick chips
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: chips.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ActionChip(
                avatar: const Icon(Icons.auto_awesome, size: 15),
                label: Text(chips[i]),
                onPressed: () {
                  final p = chipPrompt(chips[i]);
                  if (p.endsWith(': ') || p.endsWith(' ')) {
                    _inputCtrl.text = p;
                    _inputCtrl.selection = TextSelection.fromPosition(
                        TextPosition(offset: p.length));
                  } else {
                    _ask(p);
                  }
                },
              ),
            ),
          ),
          // Tasks & reminders
          if (store.aiTasks.isNotEmpty)
            Container(
              margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.task_alt,
                          size: 18, color: ShadowPalette.teal),
                      const SizedBox(width: 7),
                      Text(s.t('my_tasks'),
                          style: theme.textTheme.titleSmall),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ...store.aiTasks.take(4).map(
                        (t) => Row(
                          children: [
                            Checkbox(
                              value: t.done,
                              onChanged: (_) => store.toggleAiTask(t.id),
                            ),
                            Expanded(
                              child: Text(
                                t.text,
                                style: TextStyle(
                                  decoration: t.done
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: t.done ? 0.5 : 1),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () => store.deleteAiTask(t.id),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputCtrl,
                      minLines: 1,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: s.t('ai_placeholder'),
                        prefixIcon: const Icon(Icons.auto_awesome_outlined),
                      ),
                      onSubmitted: _ask,
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(52, 52),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: _thinking ? null : () => _ask(_inputCtrl.text),
                    child: const Icon(Icons.send, size: 20),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
