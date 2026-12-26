import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

import '../core/design.dart';
import '../core/models.dart';
import '../core/pulse.dart';
import '../core/services.dart';
import '../core/store.dart';
import '../widgets/common.dart';
import 'photo_editor_screen.dart';

class ChatScreen extends StatefulWidget {
  final ShadowStore store;
  final String threadId;
  const ChatScreen({super.key, required this.store, required this.threadId});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final _focus = FocusNode();
  final _recorder = VoiceRecorder();
  final _player = AudioPlayer();
  ChatMessage? _replyTo;
  bool _recording = false;
  String? _playingId;
  StreamSubscription<void>? _playerDone;

  ShadowStore get store => widget.store;
  ChatThread? get thread => store.threadById(widget.threadId);

  @override
  void initState() {
    super.initState();
    _playerDone = _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playingId = null);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      store.markRead(widget.threadId);
      _scrollToBottom(animate: false);
      final t = thread;
      if (t != null && t.kind == 'direct') store.viewProfile(t.username);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose(); _scroll.dispose(); _focus.dispose();
    _recorder.dispose(); _player.dispose(); _playerDone?.cancel();
    super.dispose();
  }

  void _scrollToBottom({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final target = _scroll.position.maxScrollExtent;
      if (animate) {
        _scroll.animateTo(target, duration: const Duration(milliseconds: 320), curve: Curves.easeOut);
      } else {
        _scroll.jumpTo(target);
      }
    });
  }

  String _time(DateTime dt) => '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  String _dayLabel(DateTime dt) {
    final s = store.strings;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(dt.year, dt.month, dt.day);
    if (d == today) return s.t('today');
    if (d == today.subtract(const Duration(days: 1))) return s.t('yesterday');
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  Future<void> _sendText() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    final replyText = _replyTo?.text;
    final replySender = _replyTo?.senderName;
    _ctrl.clear();
    setState(() => _replyTo = null);
    Pulse.send();
    await store.sendMessage(widget.threadId, text, replyToText: replyText, replyToSender: replySender);
    _scrollToBottom();
  }

  Future<void> _toggleRecord() async {
    final s = store.strings;
    if (_recording) {
      final path = await _recorder.stop();
      if (!mounted) return;
      setState(() => _recording = false);
      if (path != null) {
        Pulse.send();
        await store.sendMessage(widget.threadId, '', attachmentKind: 'voice', attachmentPath: path, attachmentName: s.t('voice_message'));
        _scrollToBottom();
      }
      return;
    }
    final ok = await Perms.microphone(context,
        title: s.t('mic_permission_title'), body: s.t('mic_permission_body'),
        open: s.t('open_settings'), cancel: s.t('cancel'));
    if (!ok || !mounted) return;
    final path = await _recorder.start();
    if (path != null && mounted) setState(() => _recording = true);
  }

  Future<void> _sendPhoto() async {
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
    await store.sendMessage(widget.threadId, '', attachmentKind: 'photo', attachmentPath: edited, attachmentName: s.t('photo_attached'));
    _scrollToBottom();
  }

  Future<void> _sendFile() async {
    final files = await FilePicker.pickFiles();
    final f = files.isEmpty ? null : files.first;
    if (f == null || !mounted) return;
    Pulse.send();
    await store.sendMessage(widget.threadId, '', attachmentKind: 'file', attachmentPath: f.path, attachmentName: f.name);
    _scrollToBottom();
  }

  Future<void> _sendLocation() async {
    final s = store.strings;
    final ok = await Perms.location(context,
        title: s.t('location_permission_title'), body: s.t('location_permission_body'),
        open: s.t('open_settings'), cancel: s.t('cancel'));
    if (!ok || !mounted) return;
    try {
      final pos = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 12)));
      if (!mounted) return;
      Pulse.send();
      await store.sendMessage(widget.threadId, '', attachmentKind: 'location',
          locationName: '${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)}');
      _scrollToBottom();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('permission_denied'))));
    }
  }

  Future<void> _togglePlay(ChatMessage m) async {
    final path = m.attachmentPath;
    if (path == null) return;
    if (_playingId == m.id) {
      await _player.pause();
      if (mounted) setState(() => _playingId = null);
      return;
    }
    await _player.stop();
    await _player.play(DeviceFileSource(path));
    if (mounted) setState(() => _playingId = m.id);
  }

  void _showEmojiPicker(ChatMessage m) {
    showModalBottomSheet<void>(
      context: context, backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
            child: Wrap(
              spacing: 6, runSpacing: 8, alignment: WrapAlignment.center,
              children: [
                for (final e in ['❤️', '😂', '👍', '🔥', '😮', '😢', '🙏', '🎉'])
                  TapScale(
                    onTap: () {
                      Navigator.pop(ctx);
                      store.toggleReaction(widget.threadId, m.id, e);
                    },
                    child: Container(
                      width: 46, height: 46,
                      decoration: BoxDecoration(color: G.glass(context, a: 0.10), borderRadius: BorderRadius.circular(15)),
                      alignment: Alignment.center,
                      child: Text(e, style: const TextStyle(fontSize: 22)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showForwardPicker(ChatMessage m) {
    final s = store.strings;
    showModalBottomSheet<void>(
      context: context, backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 4), child: Text(s.t('forward_to'), style: const TextStyle(fontWeight: FontWeight.w800))),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final t in store.threads.where((x) => x.id != widget.threadId))
                      ListTile(
                        leading: UserAvatar(name: t.title, radius: 19),
                        title: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                        onTap: () async {
                          Navigator.pop(ctx);
                          await store.forwardMessage(widget.threadId, m.id, t.id);
                          if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('forwarded'))));
                        },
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

  void _messageMenu(ChatMessage m, bool mine) {
    final s = store.strings;
    showModalBottomSheet<void>(
      context: context, backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              ListTile(leading: const Icon(Icons.reply_outlined, color: G.teal, size: 20), title: Text(s.t('reply')), onTap: () { Navigator.pop(ctx); setState(() => _replyTo = m); _focus.requestFocus(); }),
              ListTile(leading: const Icon(Icons.add_reaction_outlined, color: G.pink, size: 20), title: const Text('React'), onTap: () { Navigator.pop(ctx); _showEmojiPicker(m); }),
              ListTile(leading: Icon(m.starred ? Icons.star : Icons.star_outline, color: G.gold, size: 20), title: Text(m.starred ? s.t('unstar') : s.t('star')), onTap: () { Navigator.pop(ctx); store.toggleStar(widget.threadId, m.id); }),
              ListTile(leading: const Icon(Icons.forward_outlined, color: G.violet, size: 20), title: Text(s.t('forward')), onTap: () { Navigator.pop(ctx); _showForwardPicker(m); }),
              ListTile(leading: const Icon(Icons.push_pin_outlined, color: G.blue, size: 20), title: Text(s.t('pin_message')), onTap: () { Navigator.pop(ctx); store.pinMessage(widget.threadId, m.id); }),
              ListTile(leading: const Icon(Icons.copy_outlined, color: G.teal, size: 20), title: Text(s.t('copy')), onTap: () { Navigator.pop(ctx); Clipboard.setData(ClipboardData(text: m.text)); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('copied')))); }),
              if (mine && m.text.isNotEmpty)
                ListTile(leading: const Icon(Icons.edit_outlined, color: G.violet, size: 20), title: Text(s.t('edit_message')), onTap: () { Navigator.pop(ctx); _editMessage(m); }),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: G.danger, size: 20),
                title: Text(s.t('delete_message'), style: const TextStyle(color: G.danger)),
                onTap: () { Navigator.pop(ctx); store.deleteMessage(widget.threadId, m.id); },
              ),
            ]),
          ),
        ),
      ),
    );
  }

  void _editMessage(ChatMessage m) {
    final s = store.strings;
    final c = TextEditingController(text: m.text);
    showModalBottomSheet<void>(
      context: context, backgroundColor: Colors.transparent, isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + MediaQuery.of(ctx).viewInsets.bottom),
          child: GlassBox(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: c, autofocus: true, maxLines: 3, decoration: InputDecoration(labelText: s.t('edit_message'))),
              const SizedBox(height: 12),
              GButton(label: s.t('done'), onPressed: () { Navigator.pop(ctx); store.editMessage(widget.threadId, m.id, c.text.trim()); }),
            ]),
          ),
        ),
      ),
    );
  }

  void _chatMenu() {
    final s = store.strings;
    final t = thread;
    if (t == null) return;
    showModalBottomSheet<void>(
      context: context, backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              ListTile(leading: Icon(t.pinned ? Icons.push_pin : Icons.push_pin_outlined, color: G.blue, size: 20), title: Text(t.pinned ? s.t('unpin') : s.t('pin')), onTap: () { Navigator.pop(ctx); store.togglePin(widget.threadId); }),
              ListTile(leading: Icon(t.muted ? Icons.volume_up_outlined : Icons.volume_off_outlined, color: G.violet, size: 20), title: Text(t.muted ? s.t('unmute') : s.t('mute')), onTap: () { Navigator.pop(ctx); store.toggleMute(widget.threadId); }),
              ListTile(leading: const Icon(Icons.timer_outlined, color: G.gold, size: 20), title: Text(s.t('disappear')), onTap: () { Navigator.pop(ctx); _disappearMenu(); }),
              ListTile(leading: const Icon(Icons.poll_outlined, color: G.teal, size: 20), title: Text(s.t('create_poll')), onTap: () { Navigator.pop(ctx); _pollSheet(quiz: false); }),
              ListTile(leading: const Icon(Icons.emoji_events_outlined, color: G.pink, size: 20), title: Text(s.t('create_quiz')), onTap: () { Navigator.pop(ctx); _pollSheet(quiz: true); }),
              ListTile(leading: Icon(t.blocked ? Icons.block : Icons.block_outlined, color: G.danger, size: 20), title: Text(t.blocked ? s.t('unblock') : s.t('block')), onTap: () { Navigator.pop(ctx); store.toggleBlock(widget.threadId); }),
              ListTile(leading: const Icon(Icons.delete_outline, color: G.danger, size: 20), title: Text(s.t('clear_chat'), style: const TextStyle(color: G.danger)), onTap: () { Navigator.pop(ctx); _confirmClear(); }),
            ]),
          ),
        ),
      ),
    );
  }

  void _confirmClear() {
    final s = store.strings;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(s.t('clear_chat')),
        content: Text(s.t('clear_chat_confirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.t('cancel'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: G.danger, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
            onPressed: () { Navigator.pop(ctx); store.clearThread(widget.threadId); },
            child: Text(s.t('delete')),
          ),
        ],
      ),
    );
  }

  void _disappearMenu() {
    final s = store.strings;
    final t = thread;
    showModalBottomSheet<void>(
      context: context, backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              for (final h in [0, 24, 24 * 7, 24 * 30])
                ListTile(
                  leading: Icon(t?.disappearHours == h ? Icons.check_circle : Icons.circle_outlined, color: G.teal, size: 20),
                  title: Text(h == 0 ? s.t('disappear_off') : (h == 24 ? '24h' : (h == 168 ? '7d' : '30d')), textDirection: TextDirection.ltr),
                  onTap: () { Navigator.pop(ctx); store.setDisappear(widget.threadId, h); },
                ),
            ]),
          ),
        ),
      ),
    );
  }

  void _pollSheet({required bool quiz}) {
    final s = store.strings;
    final q = TextEditingController();
    final opts = [TextEditingController(), TextEditingController()];
    var multiple = false;
    final correct = TextEditingController(text: '1');
    final secs = TextEditingController(text: '60');
    final points = TextEditingController(text: '10');
    showModalBottomSheet<void>(
      context: context, backgroundColor: Colors.transparent, isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + MediaQuery.of(ctx).viewInsets.bottom),
          child: GlassBox(
            padding: const EdgeInsets.all(16),
            child: StatefulBuilder(
              builder: (ctx2, setLocal) => SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    Icon(quiz ? Icons.emoji_events_outlined : Icons.poll_outlined, color: quiz ? G.pink : G.teal, size: 21),
                    const SizedBox(width: 8),
                    Text(quiz ? s.t('quiz_title') : s.t('poll_title'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  ]),
                  const SizedBox(height: 14),
                  TextField(controller: q, decoration: InputDecoration(labelText: quiz ? s.t('quiz_question') : s.t('poll_question'), hintText: s.t('poll_question_hint'))),
                  const SizedBox(height: 10),
                  for (var i = 0; i < opts.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TextField(controller: opts[i], decoration: InputDecoration(labelText: '${s.t('poll_option')} ${i + 1}')),
                    ),
                  if (!quiz)
                    Row(children: [
                      Switch(value: multiple, activeThumbColor: G.teal, onChanged: (v) => setLocal(() => multiple = v)),
                      Text(s.t('poll_multiple')),
                    ]),
                  if (quiz) ...[
                    const SizedBox(height: 4),
                    TextField(controller: correct, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: s.t('quiz_correct_hint'))),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(child: TextField(controller: secs, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: s.t('quiz_seconds')))),
                      const SizedBox(width: 10),
                      Expanded(child: TextField(controller: points, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: s.t('quiz_points')))),
                    ]),
                  ],
                  const SizedBox(height: 16),
                  Center(
                    child: GButton(
                      label: quiz ? s.t('create_quiz_btn') : s.t('create_poll_btn'),
                      icon: quiz ? Icons.emoji_events_outlined : Icons.poll_outlined,
                      onPressed: () async {
                        final question = q.text.trim();
                        final options = opts.map((c) => PollOption(text: c.text.trim())).where((o) => o.text.isNotEmpty).toList();
                        if (question.isEmpty || options.length < 2) return;
                        Navigator.pop(ctx);
                        Pulse.send();
                        if (quiz) {
                          final idx = (int.tryParse(correct.text.trim()) ?? 1) - 1;
                          final correctText = (idx >= 0 && idx < options.length) ? options[idx].text : options.first.text;
                          await store.sendPoll(widget.threadId, question, options,
                              quizCorrect: correctText,
                              quizDeadlineSec: int.tryParse(secs.text.trim()) ?? 60,
                              quizPoints: int.tryParse(points.text.trim()) ?? 10);
                        } else {
                          await store.sendPoll(widget.threadId, question, options, multiple: multiple);
                        }
                        _scrollToBottom();
                      },
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _attachMenu() {
    final s = store.strings;
    showModalBottomSheet<void>(
      context: context, backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              ListTile(leading: const Icon(Icons.photo_outlined, color: G.teal, size: 21), title: Text(s.t('send_photo')), subtitle: Text(s.t('photo_editor_title'), style: TextStyle(fontSize: 11.5, color: G.muted(context))), onTap: () { Navigator.pop(ctx); _sendPhoto(); }),
              ListTile(leading: const Icon(Icons.insert_drive_file_outlined, color: G.violet, size: 21), title: Text(s.t('send_file')), onTap: () { Navigator.pop(ctx); _sendFile(); }),
              ListTile(leading: const Icon(Icons.location_on_outlined, color: G.pink, size: 21), title: Text(s.t('send_location')), onTap: () { Navigator.pop(ctx); _sendLocation(); }),
              ListTile(leading: const Icon(Icons.poll_outlined, color: G.blue, size: 21), title: Text(s.t('create_poll')), onTap: () { Navigator.pop(ctx); _pollSheet(quiz: false); }),
              ListTile(leading: const Icon(Icons.emoji_events_outlined, color: G.gold, size: 21), title: Text(s.t('create_quiz')), onTap: () { Navigator.pop(ctx); _pollSheet(quiz: true); }),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final t = thread;
    if (t == null) return Scaffold(appBar: AppBar(), body: EmptyState(icon: Icons.chat_bubble_outline, title: s.t('no_chats')));
    final me = store.currentUser?.username ?? '';
    final pinnedMsg = t.pinnedMessageId == null ? null : t.messages.where((m) => m.id == t.pinnedMessageId).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 2,
        title: Row(children: [
          UserAvatar(imagePath: store.users[t.username]?.avatarPath, name: t.title, radius: 19, online: t.isOnline),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              NameWithBadge(t.title, verified: t.verified, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
              Text(
                t.typing ? s.t('typing') : (t.isOnline ? s.t('online_now') : (t.lastSeenLabel.isEmpty ? s.t('last_seen') : '${s.t('last_seen')} ${t.lastSeenLabel}')),
                style: TextStyle(fontSize: 11.5, color: t.typing ? G.teal : G.muted(context), fontWeight: t.typing ? FontWeight.w700 : FontWeight.w400),
                maxLines: 1, overflow: TextOverflow.ellipsis,
              ),
            ]),
          ),
        ]),
        actions: [
          IconButton(icon: const Icon(Icons.call_outlined, size: 21), onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('call_soon'))))),
          IconButton(icon: const Icon(Icons.more_vert, size: 21), onPressed: _chatMenu),
        ],
      ),
      body: MeshBackground(
        child: SafeArea(
          child: Column(children: [
            if (pinnedMsg != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: GlassBox(
                  a: 0.13,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(children: [
                    const Icon(Icons.push_pin_outlined, size: 16, color: G.blue),
                    const SizedBox(width: 8),
                    Expanded(child: Text(pinnedMsg.text.isEmpty ? s.t('pinned_message') : pinnedMsg.text, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600))),
                    TapScale(onTap: () => store.pinMessage(widget.threadId, pinnedMsg.id), child: const Icon(Icons.close, size: 16)),
                  ]),
                ),
              ),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                itemCount: t.messages.length,
                itemBuilder: (ctx, i) {
                  final m = t.messages[i];
                  final showDay = i == 0 || _dayLabel(m.time) != _dayLabel(t.messages[i - 1].time);
                  return Column(children: [
                    if (showDay)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(color: G.glass(context, a: 0.12), borderRadius: BorderRadius.circular(14)),
                          child: Text(_dayLabel(m.time), style: TextStyle(fontSize: 11.5, color: G.muted(context), fontWeight: FontWeight.w700)),
                        ),
                      ),
                    _bubble(m, m.senderUsername == me, t.kind == 'group'),
                  ]);
                },
              ),
            ),
            if (t.blocked)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                  decoration: BoxDecoration(color: G.danger.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14), border: Border.all(color: G.danger.withValues(alpha: 0.3))),
                  child: Row(children: [
                    const Icon(Icons.block_outlined, size: 17, color: G.danger),
                    const SizedBox(width: 8),
                    Expanded(child: Text(s.t('blocked_note'), style: const TextStyle(color: G.danger, fontSize: 12.5, fontWeight: FontWeight.w700))),
                  ]),
                ),
              ),
            if (_replyTo != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                child: GlassBox(
                  a: 0.13,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(children: [
                    Container(width: 3.5, height: 30, decoration: BoxDecoration(color: G.teal, borderRadius: BorderRadius.circular(3))),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(_replyTo!.senderName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: G.teal)),
                        Text(_replyTo!.text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: G.muted(context))),
                      ]),
                    ),
                    TapScale(onTap: () => setState(() => _replyTo = null), child: const Icon(Icons.close, size: 18)),
                  ]),
                ),
              ),
            _composer(s, t),
          ]),
        ),
      ),
    );
  }

  Widget _composer(dynamic s, ChatThread t) {
    final hasText = _ctrl.text.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        TapScale(
          onTap: _attachMenu,
          child: Container(
            width: 44, height: 44,
            decoration: BoxDecoration(shape: BoxShape.circle, color: G.glass(context, a: 0.14), border: Border.all(color: G.glass(context, a: 0.16))),
            child: const Icon(Icons.add, size: 22, color: G.teal),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: G.glass(context, a: 0.14),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: G.glass(context, a: 0.16)),
            ),
            child: TextField(
              controller: _ctrl,
              focusNode: _focus,
              minLines: 1, maxLines: 4,
              textInputAction: TextInputAction.newline,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _sendText(),
              decoration: InputDecoration(
                hintText: _recording ? s.t('cancel_recording') : s.t('message_hint'),
                border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none,
                filled: false, contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        TapScale(
          onTap: hasText ? _sendText : _toggleRecord,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 44, height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [_recording ? G.danger : G.teal, _recording ? G.danger : G.tealDark]),
              boxShadow: [BoxShadow(color: (_recording ? G.danger : G.teal).withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 5))],
            ),
            child: Icon(hasText ? Icons.send_outlined : (_recording ? Icons.stop : Icons.mic_outlined), size: 20, color: Colors.white),
          ),
        ),
      ]),
    );
  }

  Widget _bubble(ChatMessage m, bool mine, bool isGroup) {
    final s = store.strings;
    final align = mine ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final bubbleColor = mine ? G.teal.withValues(alpha: 0.92) : G.glass(context, a: 0.14);
    final textColor = mine ? Colors.white : null;
    final mutedColor = mine ? Colors.white.withValues(alpha: 0.75) : G.muted(context);
    final reactionCounts = <String, int>{};
    for (final e in m.reactions.values) { reactionCounts[e] = (reactionCounts[e] ?? 0) + 1; }

    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Column(crossAxisAlignment: align, children: [
        GestureDetector(
          onLongPress: () => _messageMenu(m, mine),
          onDoubleTap: () => _showEmojiPicker(m),
          child: Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
            padding: const EdgeInsets.fromLTRB(12, 9, 12, 8),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadiusDirectional.only(
                topStart: const Radius.circular(19), topEnd: const Radius.circular(19),
                bottomStart: Radius.circular(mine ? 19 : 6), bottomEnd: Radius.circular(mine ? 6 : 19),
              ),
              border: mine ? null : Border.all(color: G.glass(context, a: 0.14)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              if (isGroup && !mine)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(m.senderName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: G.teal)),
                ),
              if (m.forwarded)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.forward_outlined, size: 13, color: mutedColor),
                    const SizedBox(width: 4),
                    Text('${s.t('forwarded')}${m.forwardedFrom != null ? ' • ${m.forwardedFrom}' : ''}', style: TextStyle(fontSize: 11, color: mutedColor, fontStyle: FontStyle.italic)),
                  ]),
                ),
              if (m.replyToText != null && m.replyToText!.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 7),
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                  decoration: BoxDecoration(color: (mine ? Colors.white : G.teal).withValues(alpha: 0.16), borderRadius: BorderRadius.circular(10)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if (m.replyToSender != null) Text(m.replyToSender!, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: G.teal)),
                    Text(m.replyToText!, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: mutedColor)),
                  ]),
                ),
              _messageBody(m, textColor, mutedColor),
              const SizedBox(height: 5),
              Row(mainAxisSize: MainAxisSize.min, children: [
                if (m.edited) ...[Text('${s.t('edited')} • ', style: TextStyle(fontSize: 10.5, color: mutedColor)), const SizedBox(width: 2)],
                if (m.disappearing) ...[Icon(Icons.timer_outlined, size: 12, color: mutedColor), const SizedBox(width: 3)],
                if (m.starred) ...[const Icon(Icons.star, size: 12, color: G.gold), const SizedBox(width: 4)],
                Text(_time(m.time), style: TextStyle(fontSize: 10.5, color: mutedColor)),
                if (mine) ...[
                  const SizedBox(width: 4),
                  Icon(m.status == 'read' ? Icons.done_all : Icons.done, size: 14, color: m.status == 'read' ? G.blue : mutedColor),
                ],
              ]),
            ]),
          ),
        ),
        if (reactionCounts.isNotEmpty)
          Padding(
            padding: EdgeInsetsDirectional.only(top: 4, start: mine ? 0 : 6, end: mine ? 6 : 0),
            child: Wrap(spacing: 5, children: [
              for (final entry in reactionCounts.entries)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: G.glass(context, a: 0.14), borderRadius: BorderRadius.circular(12), border: Border.all(color: G.glass(context, a: 0.15))),
                  child: Text('${entry.key} ${entry.value}', style: const TextStyle(fontSize: 12)),
                ),
            ]),
          ),
      ]),
    );
  }

  Widget _messageBody(ChatMessage m, Color? textColor, Color mutedColor) {
    final s = store.strings;
    final parts = <Widget>[];

    if (m.isPoll) {
      final total = m.pollTotal;
      parts.add(Text(m.pollQuestion!, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: textColor)));
      const SizedBox(height: 8);
      parts.add(const SizedBox(height: 8));
      for (var i = 0; i < m.pollOptions.length; i++) {
        final o = m.pollOptions[i];
        final pct = total == 0 ? 0.0 : o.votes / total;
        parts.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TapScale(
              onTap: () => store.votePoll(widget.threadId, m.id, i),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  color: (textColor == Colors.white ? Colors.white : G.teal).withValues(alpha: o.votedByMe ? 0.22 : 0.10),
                  border: Border.all(color: (textColor == Colors.white ? Colors.white : G.teal).withValues(alpha: 0.25)),
                ),
                child: Column(children: [
                  Row(children: [
                    Icon(o.votedByMe ? Icons.check_circle : Icons.circle_outlined, size: 17, color: textColor == Colors.white ? Colors.white : G.teal),
                    const SizedBox(width: 8),
                    Expanded(child: Text(o.text, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: textColor))),
                    Text('${o.votes} ${s.t('poll_votes')}', style: TextStyle(fontSize: 11.5, color: mutedColor)),
                  ]),
                  if (total > 0) ...[
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(value: pct, minHeight: 5, color: textColor == Colors.white ? Colors.white : G.teal, backgroundColor: (textColor == Colors.white ? Colors.white : G.teal).withValues(alpha: 0.18)),
                    ),
                  ],
                ]),
              ),
            ),
          ),
        );
      }
      if (m.isQuiz) {
        final votedCorrect = m.pollOptions.any((o) => o.votedByMe && o.text == m.quizCorrect);
        final votedWrong = m.pollOptions.any((o) => o.votedByMe && o.text != m.quizCorrect);
        if (votedCorrect) {
          parts.add(Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.emoji_events_outlined, size: 15, color: G.gold),
            const SizedBox(width: 5),
            Text('${s.t('quiz_correct')} +${m.quizPoints ?? 10}', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: textColor == Colors.white ? Colors.white : G.teal)),
          ]));
        } else if (votedWrong) {
          parts.add(Text(s.t('quiz_wrong'), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: G.danger)));
        }
      }
    }

    if (m.attachmentKind == 'photo' && m.attachmentPath != null && File(m.attachmentPath!).existsSync()) {
      parts.add(
        ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Image.file(File(m.attachmentPath!), fit: BoxFit.cover, width: 230, height: 180,
              errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined, size: 30)),
        ),
      );
      if (m.text.isNotEmpty) parts.add(const SizedBox(height: 8));
    } else if (m.isVoice) {
      final playing = _playingId == m.id;
      parts.add(
        Row(mainAxisSize: MainAxisSize.min, children: [
          TapScale(
            onTap: () => _togglePlay(m),
            child: Container(
              width: 38, height: 38,
              decoration: BoxDecoration(shape: BoxShape.circle, color: (textColor == Colors.white ? Colors.white : G.teal).withValues(alpha: 0.2)),
              child: Icon(playing ? Icons.pause : Icons.play_arrow, size: 20, color: textColor == Colors.white ? Colors.white : G.teal),
            ),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [for (var i = 0; i < 7; i++) Container(width: 3, height: 8 + (i % 3) * 5, margin: const EdgeInsetsDirectional.only(end: 3), decoration: BoxDecoration(color: mutedColor, borderRadius: BorderRadius.circular(2)))]),
            const SizedBox(height: 3),
            Text('${m.voiceSeconds}s • ${s.t('voice_message')}', style: TextStyle(fontSize: 11, color: mutedColor)),
          ]),
        ]),
      );
    } else if (m.attachmentKind == 'location') {
      parts.add(
        Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.location_on_outlined, color: G.pink, size: 22),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.t('send_location'), style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: textColor)),
            Text(m.locationName ?? '', style: TextStyle(fontSize: 11.5, color: mutedColor), textDirection: TextDirection.ltr),
          ]),
        ]),
      );
    } else if (m.attachmentKind == 'file') {
      parts.add(
        Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(color: (textColor == Colors.white ? Colors.white : G.teal).withValues(alpha: 0.16), borderRadius: BorderRadius.circular(11)),
            child: const Icon(Icons.insert_drive_file_outlined, size: 19, color: G.violet),
          ),
          const SizedBox(width: 9),
          Flexible(child: Text(m.attachmentName ?? s.t('file_attached'), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: textColor), maxLines: 2, overflow: TextOverflow.ellipsis)),
        ]),
      );
    }

    if (m.text.isNotEmpty) {
      parts.add(LinkText(m.text, style: TextStyle(fontSize: 14.5, color: textColor, height: 1.35), linkColor: textColor == Colors.white ? Colors.white : G.teal));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: parts);
  }
}
