import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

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
  final VoiceRecorder _recorder = VoiceRecorder();
  ChatMessage? _replyTo;
  ChatMessage? _editing;
  bool _recording = false;
  bool _viewOnce = false;
  List<double> _liveWave = [];
  Timer? _waveTimer;
  bool _showScrollBtn = false;

  ShadowStore get store => widget.store;
  ChatThread? get thread => store.threadById(widget.threadId);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      store.subscribeMessages(widget.threadId);
      store.pruneThread(widget.threadId);
      store.markRead(widget.threadId);
      _scrollToBottom(animate: false);
    });
    _scroll.addListener(() {
      if (!_scroll.hasClients) return;
      final show = _scroll.position.pixels < _scroll.position.maxScrollExtent - 400;
      if (show != _showScrollBtn) setState(() => _showScrollBtn = show);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    _waveTimer?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool animate = true}) {
    if (!_scroll.hasClients) return;
    final target = _scroll.position.maxScrollExtent;
    if (animate) {
      _scroll.animateTo(target, duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
    } else {
      _scroll.jumpTo(target);
    }
  }

  void _send() {
    final t = thread;
    if (t == null) return;
    final text = _ctrl.text.trim();
    if (_editing != null) {
      if (text.isNotEmpty) store.editMessage(t.id, _editing!.id, text);
      setState(() { _editing = null; _ctrl.clear(); });
      return;
    }
    if (text.isEmpty) return;
    Pulse.send();
    store.sendMessage(
      t.id, text,
      replyToId: _replyTo?.id, replyToText: _replyTo?.text, replyToSender: _replyTo?.senderName,
    );
    setState(() { _ctrl.clear(); _replyTo = null; });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  Future<void> _toggleRecord() async {
    final s = store.strings;
    if (_recording) {
      final path = await _recorder.stop();
      _waveTimer?.cancel();
      setState(() { _recording = false; _liveWave = []; });
      final t = thread;
      if (path != null && t != null) {
        final secs = _recorder.seconds > 0 ? _recorder.seconds : 1;
        final wave = List<double>.from(_recorder.waveform);
        await store.sendMessage(t.id, '', attachmentKind: 'voice', attachmentPath: path,
            attachmentName: 'voice.m4a', voiceSeconds: secs, waveform: wave);
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
      return;
    }
    final ok = await Perms.microphone(context,
        title: s.t('mic_permission_title'), body: s.t('mic_permission_body'),
        open: s.t('open_settings'), cancel: s.t('cancel'));
    if (!ok || !mounted) return;
    final path = await _recorder.start();
    if (path == null) return;
    setState(() => _recording = true);
    _waveTimer?.cancel();
    _waveTimer = Timer.periodic(const Duration(milliseconds: 150), (_) {
      if (mounted) setState(() => _liveWave = List<double>.from(_recorder.waveform));
    });
  }

  Future<void> _cancelRecord() async {
    _waveTimer?.cancel();
    await _recorder.cancel();
    if (mounted) setState(() { _recording = false; _liveWave = []; });
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final s = store.strings;
    final t = thread;
    if (t == null) return;
    if (source == ImageSource.camera) {
      final ok = await Perms.camera(context,
          title: s.t('camera'), body: s.t('camera'), open: s.t('open_settings'), cancel: s.t('cancel'));
      if (!ok) return;
    }
    final raw = await MediaTools.pickRaw(source);
    if (raw == null || !mounted) return;
    final edited = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => PhotoEditorScreen(store: store, imagePath: raw)),
    );
    if (edited == null || !mounted) return;
    await store.sendMessage(t.id, '', attachmentKind: 'photo', attachmentPath: edited,
        attachmentName: File(edited).uri.pathSegments.last, viewedOnce: _viewOnce);
    if (mounted) setState(() => _viewOnce = false);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  Future<void> _pickFile() async {
    final t = thread;
    if (t == null) return;
    final res = await FilePicker.platform.pickFiles();
    final f = res?.files.single;
    if (f == null || f.path == null) return;
    final copied = await MediaTools.copyToApp(f.path!);
    await store.sendMessage(t.id, '', attachmentKind: 'file', attachmentPath: copied, attachmentName: f.name);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  Future<void> _sendLocation() async {
    final s = store.strings;
    final t = thread;
    if (t == null) return;
    final ok = await Perms.location(context,
        title: s.t('location_permission_title'), body: s.t('location_permission_body'),
        open: s.t('open_settings'), cancel: s.t('cancel'));
    if (!ok || !mounted) return;
    try {
      final pos = await Geolocator.getCurrentPosition();
      await store.sendMessage(t.id, '', attachmentKind: 'location',
          locationLat: pos.latitude, locationLng: pos.longitude,
          locationName: '${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}');
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('network_error'))));
    }
  }

  void _attachMenu() {
    final s = store.strings;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                _attachItem(ctx, Icons.photo_library_outlined, G.teal, s.t('gallery'), () => _pickPhoto(ImageSource.gallery)),
                _attachItem(ctx, Icons.photo_camera_outlined, G.violet, s.t('camera'), () => _pickPhoto(ImageSource.camera)),
                _attachItem(ctx, Icons.insert_drive_file_outlined, G.gold, s.t('send_file'), _pickFile),
                _attachItem(ctx, Icons.location_on_outlined, G.pink, s.t('location_label'), _sendLocation),
              ]),
              const SizedBox(height: 6),
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                _attachItem(ctx, Icons.bar_chart_outlined, G.blue, s.t('create_poll'), () => _pollSheet(isQuiz: false)),
                _attachItem(ctx, Icons.quiz_outlined, G.danger, s.t('create_quiz'), () => _pollSheet(isQuiz: true)),
                _attachItem(ctx, Icons.visibility_outlined, _viewOnce ? G.teal : G.muted(context), s.t('view_once'), () {
                  setState(() => _viewOnce = !_viewOnce);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${s.t('view_once')}: ${_viewOnce ? '✓' : '✗'}')));
                }),
                _attachItem(ctx, Icons.timer_outlined, G.tealDark, s.t('disappear'), _disappearSheet),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _attachItem(BuildContext ctx, IconData icon, Color color, String label, VoidCallback onTap) {
    return TapScale(
      onTap: () { Navigator.pop(ctx); onTap(); },
      child: SizedBox(
        width: 74,
        child: Column(children: [
          Container(
            width: 54, height: 54,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.14)),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 5),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
        ]),
      ),
    );
  }

  void _pollSheet({required bool isQuiz}) {
    final s = store.strings;
    final q = TextEditingController();
    final opts = [TextEditingController(), TextEditingController(), TextEditingController(), TextEditingController()];
    bool multiple = false;
    final correctCtrl = TextEditingController(text: '1');
    final secsCtrl = TextEditingController(text: '30');
    final pointsCtrl = TextEditingController(text: '10');
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setLocal) => Container(
          decoration: BoxDecoration(color: G.surface(context), borderRadius: const BorderRadius.vertical(top: Radius.circular(26))),
          padding: EdgeInsets.fromLTRB(18, 12, 18, 18 + MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: G.muted(context).withValues(alpha: 0.4), borderRadius: BorderRadius.circular(4)))),
              const SizedBox(height: 12),
              Text(isQuiz ? s.t('quiz_title') : s.t('poll_title'), style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 14),
              TextField(controller: q, decoration: InputDecoration(labelText: isQuiz ? s.t('quiz_question') : s.t('poll_question'), hintText: s.t('poll_question_hint'))),
              const SizedBox(height: 10),
              for (var i = 0; i < opts.length; i++) ...[
                TextField(controller: opts[i], decoration: InputDecoration(labelText: '${s.t('poll_option')} ${i + 1}')),
                const SizedBox(height: 8),
              ],
              if (!isQuiz)
                SwitchListTile(value: multiple, activeColor: G.teal, title: Text(s.t('poll_multiple')), onChanged: (v) => setLocal(() => multiple = v)),
              if (isQuiz) ...[
                TextField(controller: correctCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: s.t('quiz_correct_hint'))),
                const SizedBox(height: 8),
                TextField(controller: secsCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: s.t('quiz_seconds'))),
                const SizedBox(height: 8),
                TextField(controller: pointsCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: s.t('quiz_points'))),
              ],
              const SizedBox(height: 14),
              GButton(
                label: isQuiz ? s.t('create_quiz_btn') : s.t('create_poll_btn'),
                icon: isQuiz ? Icons.quiz_outlined : Icons.bar_chart_outlined,
                onPressed: () {
                  final values = opts.map((c) => c.text.trim()).where((v) => v.isNotEmpty).toList();
                  if (q.text.trim().isEmpty || values.length < 2) return;
                  final t = thread;
                  if (t == null) return;
                  Navigator.pop(ctx);
                  if (isQuiz) {
                    final idx = (int.tryParse(correctCtrl.text) ?? 1) - 1;
                    final correct = (idx >= 0 && idx < values.length) ? values[idx] : values.first;
                    store.sendPoll(t.id, q.text.trim(), values.map((v) => PollOption(text: v)).toList(),
                        multiple: false, quizCorrect: correct,
                        quizDeadlineSec: int.tryParse(secsCtrl.text) ?? 30,
                        quizPoints: int.tryParse(pointsCtrl.text) ?? 10);
                  } else {
                    store.sendPoll(t.id, q.text.trim(), values.map((v) => PollOption(text: v)).toList(), multiple: multiple);
                  }
                  WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
                },
              ),
            ]),
          ),
        ),
      ),
    );
  }

  void _disappearSheet() {
    final s = store.strings;
    final t = thread;
    if (t == null) return;
    final options = [0, 24, 168, 672];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(children: [const Icon(Icons.timer_outlined, color: G.teal), const SizedBox(width: 10), Text(s.t('disappear'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))]),
              ),
              for (final h in options)
                ListTile(
                  title: Text(h == 0 ? s.t('disappear_off') : (h == 24 ? '24 س' : h == 168 ? '7 أيام' : '28 يوم')),
                  trailing: t.disappearHours == h ? const Icon(Icons.check, color: G.teal) : null,
                  onTap: () { Navigator.pop(ctx); store.setDisappear(t.id, h); },
                ),
            ]),
          ),
        ),
      ),
    );
  }

  void _forwardSheet(ChatMessage m) {
    final s = store.strings;
    final t = thread;
    if (t == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
        decoration: BoxDecoration(color: G.surface(context), borderRadius: const BorderRadius.vertical(top: Radius.circular(26))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(padding: const EdgeInsets.all(16), child: Row(children: [Text(s.t('forward_to'), style: Theme.of(context).textTheme.titleMedium), const Spacer(), IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx))])),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: store.threads.length,
              itemBuilder: (_, i) {
                final dest = store.threads[i];
                return ListTile(
                  leading: UserAvatar(imagePath: dest.avatarPath, imageUrl: dest.avatarUrl, name: dest.title),
                  title: Text(dest.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  onTap: () {
                    Navigator.pop(ctx);
                    store.forwardMessage(t.id, m.id, dest.id);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('forwarded'))));
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 10),
        ]),
      ),
    );
  }

  void _messageMenu(ChatMessage m) {
    final s = store.strings;
    final t = thread;
    if (t == null) return;
    final mine = m.senderUid == store.myUid;
    const emojis = ['❤️', '😂', '😮', '😢', '👍', '🔥'];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final e in emojis)
                    TapScale(
                      onTap: () { Navigator.pop(ctx); store.toggleReaction(t.id, m.id, e); },
                      child: Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: m.reactions[store.myUid] == e ? G.teal.withValues(alpha: 0.18) : G.inputFill(context)),
                        alignment: Alignment.center,
                        child: Text(e, style: const TextStyle(fontSize: 21)),
                      ),
                    ),
                ],
              ),
              const Divider(height: 20),
              ListTile(leading: const Icon(Icons.reply_outlined, color: G.teal), title: Text(s.t('reply')), onTap: () { Navigator.pop(ctx); setState(() { _replyTo = m; _editing = null; }); }),
              ListTile(leading: const Icon(Icons.copy_outlined, color: G.teal), title: Text(s.t('copy')), onTap: () { Navigator.pop(ctx); Clipboard.setData(ClipboardData(text: m.text)); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('copied')))); }),
              ListTile(leading: const Icon(Icons.forward_outlined, color: G.teal), title: Text(s.t('forward')), onTap: () { Navigator.pop(ctx); _forwardSheet(m); }),
              ListTile(leading: Icon(m.starred ? Icons.star : Icons.star_outline, color: G.gold), title: Text(m.starred ? s.t('unstar') : s.t('star')), onTap: () { Navigator.pop(ctx); store.toggleStar(t.id, m.id); }),
              ListTile(leading: const Icon(Icons.push_pin_outlined, color: G.teal), title: Text(s.t('pin_message')), onTap: () { Navigator.pop(ctx); store.pinMessage(t.id, m.id); }),
              if (mine && m.text.isNotEmpty)
                ListTile(leading: const Icon(Icons.edit_outlined, color: G.teal), title: Text(s.t('edit_message')), onTap: () {
                  Navigator.pop(ctx);
                  setState(() { _editing = m; _replyTo = null; _ctrl.text = m.text; _ctrl.selection = TextSelection.fromPosition(TextPosition(offset: m.text.length)); });
                }),
              ListTile(leading: const Icon(Icons.delete_outline, color: G.danger), title: Text(s.t('delete_message'), style: const TextStyle(color: G.danger)), onTap: () { Navigator.pop(ctx); store.deleteMessage(t.id, m.id); }),
            ]),
          ),
        ),
      ),
    );
  }

  void _searchInThread() {
    final s = store.strings;
    final t = thread;
    if (t == null) return;
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final c = TextEditingController();
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(s.t('search_messages')),
          content: TextField(controller: c, autofocus: true, decoration: InputDecoration(hintText: s.t('search_messages'))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.t('cancel'))),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: G.teal),
              onPressed: () {
                final results = store.searchInThread(t.id, c.text);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${results.length}')));
                if (results.isNotEmpty) {
                  final idx = t.messages.indexOf(results.first);
                  if (idx >= 0) _scroll.animateTo(_scroll.position.maxScrollExtent * idx / t.messages.length, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
                }
              },
              child: Text(s.t('search_everywhere')),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final t = thread;
    if (t == null) {
      return Scaffold(appBar: AppBar(), body: EmptyState(icon: Icons.forum_outlined, title: s.t('no_chats')));
    }
    final pinnedMsg = t.pinnedMessageId != null ? t.messages.where((m) => m.id == t.pinnedMessageId).firstOrNull : null;
    final subtitle = t.typing
        ? s.t('typing')
        : t.kind == 'group'
            ? '${t.memberUids.length} ${s.t('members_count')}'
            : t.isOnline
                ? s.t('online_status')
                : (t.lastSeenLabel.isNotEmpty ? t.lastSeenLabel : '@${t.username}');

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TapScale(
          onTap: () => _openInfo(t),
          child: Row(children: [
            UserAvatar(imagePath: t.avatarPath, imageUrl: t.avatarUrl, name: t.title, radius: 19, online: t.isOnline),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                NameWithBadge(t.title, verified: t.verified, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                Text(subtitle, style: TextStyle(fontSize: 12, color: t.typing ? G.teal : G.muted(context))),
              ]),
            ),
          ]),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.call_outlined),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('call_soon')))),
          ),
          IconButton(
            icon: const Icon(Icons.videocam_outlined),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('call_soon')))),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'info') _openInfo(t);
              if (v == 'search') _searchInThread();
              if (v == 'disappear') _disappearSheet();
              if (v == 'clear') store.clearThread(t.id);
              if (v == 'block') store.toggleBlock(t.id);
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'info', child: Text(t.kind == 'group' ? s.t('group_info') : s.t('profile'))),
              const PopupMenuItem(value: 'search', child: Text('بحث في المحادثة')),
              PopupMenuItem(value: 'disappear', child: Text(s.t('disappear'))),
              PopupMenuItem(value: 'clear', child: Text(s.t('clear_chat'))),
              if (t.kind == 'direct') PopupMenuItem(value: 'block', child: Text(t.blocked ? s.t('unblock') : s.t('block'))),
            ],
          ),
        ],
      ),
      body: ChatBackdrop(
        child: Column(children: [
          if (pinnedMsg != null)
            Container(
              margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: G.surface(context).withValues(alpha: 0.92), borderRadius: BorderRadius.circular(14), border: BorderDirectional(start: BorderSide(color: G.teal, width: 3))),
              child: Row(children: [
                const Icon(Icons.push_pin, size: 16, color: G.teal),
                const SizedBox(width: 8),
                Expanded(child: Text(pinnedMsg.text.isEmpty ? (pinnedMsg.attachmentName ?? s.t('pinned_message')) : pinnedMsg.text, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13))),
              ]),
            ),
          Expanded(
            child: Stack(children: [
              ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 16),
                itemCount: t.messages.length,
                itemBuilder: (_, i) => _bubble(t, t.messages[i], i == 0 || !_sameDay(t.messages[i - 1].time, t.messages[i].time)),
              ),
              if (_showScrollBtn)
                PositionedDirectional(
                  bottom: 10, end: 12,
                  child: TapScale(
                    onTap: () => _scrollToBottom(),
                    child: Container(width: 42, height: 42, decoration: BoxDecoration(shape: BoxShape.circle, color: G.surface(context), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 10)]), child: const Icon(Icons.keyboard_arrow_down, color: G.teal)),
                  ),
                ),
            ]),
          ),
          if (t.blocked)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              color: G.surface(context),
              child: Text(s.t('blocked_note'), textAlign: TextAlign.center, style: TextStyle(color: G.muted(context))),
            )
          else
            _inputBar(t),
        ]),
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  String _dayLabel(DateTime dt) {
    final s = store.strings;
    final now = DateTime.now();
    if (_sameDay(dt, now)) return s.t('today');
    if (_sameDay(dt, now.subtract(const Duration(days: 1)))) return s.t('yesterday');
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  Widget _inputBar(ChatThread t) {
    final s = store.strings;
    final hasText = _ctrl.text.trim().isNotEmpty || _editing != null;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
      decoration: BoxDecoration(color: Colors.transparent),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (_replyTo != null || _editing != null)
          Container(
            margin: const EdgeInsetsDirectional.only(start: 8, end: 8, bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: G.surface(context), borderRadius: BorderRadius.circular(14), border: BorderDirectional(start: BorderSide(color: _editing != null ? G.gold : G.teal, width: 3))),
            child: Row(children: [
              Icon(_editing != null ? Icons.edit_outlined : Icons.reply, size: 16, color: _editing != null ? G.gold : G.teal),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _editing != null ? s.t('edit_message') : '${_replyTo!.senderName}: ${_replyTo!.text}',
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13),
                ),
              ),
              IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () => setState(() { _replyTo = null; _editing = null; _ctrl.clear(); })),
            ]),
          ),
        if (_recording)
          Container(
            margin: const EdgeInsetsDirectional.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(color: G.danger.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
            child: Row(children: [
              const Icon(Icons.circle, size: 10, color: G.danger),
              const SizedBox(width: 8),
              Text(s.t('recording_now'), style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(width: 10),
              Expanded(child: WaveformBars(values: _liveWave, color: G.danger, height: 26)),
              Text(TimeFmt.duration(_recorder.seconds), style: TextStyle(color: G.muted(context), fontWeight: FontWeight.w700)),
              const SizedBox(width: 6),
              IconButton(icon: const Icon(Icons.delete_outline, color: G.danger), onPressed: _cancelRecord),
            ]),
          ),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          if (_viewOnce)
            Container(
              margin: const EdgeInsetsDirectional.only(end: 6, bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(color: G.teal.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.visibility_outlined, size: 14, color: G.teal), const SizedBox(width: 4), Text(s.t('view_once'), style: const TextStyle(fontSize: 11, color: G.teal, fontWeight: FontWeight.w700))]),
            ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(color: G.surface(context), borderRadius: BorderRadius.circular(26), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2))]),
              child: Row(children: [
                IconButton(icon: const Icon(Icons.attach_file, color: G.teal), onPressed: _recording ? null : _attachMenu),
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    maxLines: 5,
                    minLines: 1,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(hintText: s.t('message_hint'), border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, filled: false),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(width: 8),
          TapScale(
            onTap: hasText ? _send : _toggleRecord,
            child: Container(
              width: 50, height: 50,
              decoration: BoxDecoration(shape: BoxShape.circle, color: _recording ? G.danger : G.teal, boxShadow: [BoxShadow(color: G.teal.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))]),
              child: Icon(hasText ? Icons.send : (_recording ? Icons.stop : Icons.mic_outlined), color: Colors.white, size: 23),
            ),
          ),
        ]),
      ]),
    );
  }

  Widget _bubble(ChatThread t, ChatMessage m, bool showDay) {
    final s = store.strings;
    final mine = m.senderUid == store.myUid;
    final showSender = t.kind == 'group' && !mine;
    final bg = G.receivedBubble(context);
    final fg = mine ? Colors.white : G.ink(context);

    Widget content = _messageContent(t, m, fg);
    if (m.viewedOnce && !mine && !m.viewed && m.attachmentKind == 'photo') {
      content = _viewOncePlaceholder(t, m, fg);
    } else if (m.viewedOnce && !mine && !m.viewed) {
      content = _viewOncePlaceholder(t, m, fg);
    }

    final bubble = GestureDetector(
      onLongPress: () => _messageMenu(m),
      onDoubleTap: () => store.toggleReaction(t.id, m.id, '❤️'),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            color: mine ? null : bg,
            gradient: mine ? G.sentBubbleGradient(context) : null,
            borderRadius: BorderRadiusDirectional.only(
              topStart: const Radius.circular(16), topEnd: const Radius.circular(16),
              bottomStart: Radius.circular(mine ? 16 : 4), bottomEnd: Radius.circular(mine ? 4 : 16),
            ),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 4, offset: const Offset(0, 1))],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            if (m.forwarded)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(children: [const Icon(Icons.forward, size: 13, color: G.teal), const SizedBox(width: 4), Text(s.t('forwarded'), style: const TextStyle(fontSize: 11.5, color: G.teal, fontStyle: FontStyle.italic))]),
              ),
            if (showSender)
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(m.senderName, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: G.telegram)),
              ),
            if (m.replyToText != null && m.replyToText!.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(color: fg.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10), border: BorderDirectional(start: BorderSide(color: G.teal, width: 3))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (m.replyToSender != null) Text(m.replyToSender!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: G.teal)),
                  Text(m.replyToText!, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: fg.withValues(alpha: 0.85))),
                ]),
              ),
            content,
            const SizedBox(height: 3),
            Row(mainAxisSize: MainAxisSize.min, children: [
              if (m.starred) const Icon(Icons.star, size: 13, color: G.gold),
              if (m.starred) const SizedBox(width: 3),
              if (m.edited) Text('${s.t('edited')} • ', style: TextStyle(fontSize: 11, color: fg.withValues(alpha: 0.65))),
              Text(TimeFmt.clock(m.time), style: TextStyle(fontSize: 11, color: fg.withValues(alpha: 0.65))),
              if (mine) ...[const SizedBox(width: 4), _ticks(m.status)],
            ]),
          ]),
        ),
      ),
    );

    final reactions = m.reactions.values;
    final grouped = <String, int>{};
    for (final e in reactions) { grouped[e] = (grouped[e] ?? 0) + 1; }

    return Column(children: [
      if (showDay)
        Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(color: G.surface(context).withValues(alpha: 0.9), borderRadius: BorderRadius.circular(14)),
          child: Text(_dayLabel(m.time), style: TextStyle(fontSize: 12, color: G.muted(context), fontWeight: FontWeight.w700)),
        ),
      Align(
        alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, end: 4, bottom: 5),
          child: Stack(clipBehavior: Clip.none, children: [
            bubble,
            if (grouped.isNotEmpty)
              PositionedDirectional(
                bottom: -10, start: mine ? null : 8, end: mine ? 8 : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(color: G.surface(context), borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 6)]),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    for (final e in grouped.entries) Text('${e.key}${grouped.length > 1 || e.value > 1 ? ' ${e.value}' : ''} ', style: const TextStyle(fontSize: 13)),
                  ]),
                ),
              ),
          ]),
        ),
      ),
      if (grouped.isNotEmpty) const SizedBox(height: 8),
    ]);
  }

  Widget _ticks(String status) {
    final color = status == 'read' ? G.telegram : G.muted(context);
    return Icon(status == 'sent' ? Icons.check : Icons.done_all, size: 15, color: color);
  }

  Widget _viewOncePlaceholder(ChatThread t, ChatMessage m, Color fg) {
    final s = store.strings;
    final done = m.viewed;
    return TapScale(
      onTap: done ? null : () async {
        if (m.attachmentKind == 'photo') {
          await _openPhoto(m, 0, [m]);
        }
        await store.markViewedOnce(t.id, m.id);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: fg.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          Icon(done ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: G.teal),
          const SizedBox(width: 10),
          Text(done ? s.t('viewed_once_done') : s.t('tap_to_view'), style: TextStyle(color: fg, fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }

  Widget _messageContent(ChatThread t, ChatMessage m, Color fg) {
    final s = store.strings;
    if (m.isPoll) return _pollContent(t, m, fg);
    final children = <Widget>[];
    if (m.isPhoto && (m.attachmentPath != null || m.attachmentUrl != null)) {
      children.add(GestureDetector(
        onTap: () {
          final photos = t.messages.where((x) => x.isPhoto && !x.viewedOnce).toList();
          final idx = photos.indexOf(m);
          _openPhoto(m, idx < 0 ? 0 : idx, photos.isEmpty ? [m] : photos);
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: _photoImage(m.attachmentPath, m.attachmentUrl, width: 240, height: 200),
        ),
      ));
      children.add(const SizedBox(height: 6));
    } else if (m.isVoice) {
      children.add(_VoiceBubble(message: m, color: fg));
    } else if (m.attachmentKind == 'file' || m.attachmentName != null) {
      children.add(TapScale(
        onTap: () => MediaOpener.openFile(m.attachmentPath, m.attachmentUrl),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: fg.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            const Icon(Icons.insert_drive_file_outlined, color: G.teal, size: 30),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(m.attachmentName ?? s.t('file_attached'), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, color: fg)),
              Text(s.t('open_file'), style: const TextStyle(fontSize: 12, color: G.teal)),
            ])),
          ]),
        ),
      ));
    } else if (m.attachmentKind == 'location') {
      children.add(TapScale(
        onTap: () => MediaOpener.openLocation(m.locationLat, m.locationLng, m.locationName),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: fg.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            const Icon(Icons.location_on, color: G.danger, size: 32),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.t('location_label'), style: TextStyle(fontWeight: FontWeight.w800, color: fg)),
              Text(m.locationName ?? '', style: TextStyle(fontSize: 12.5, color: fg.withValues(alpha: 0.75))),
              const Text('Google Maps ↗', style: TextStyle(fontSize: 12, color: G.teal, fontWeight: FontWeight.w700)),
            ])),
          ]),
        ),
      ));
    }
    if (m.text.isNotEmpty) {
      children.add(LinkText(m.text, style: TextStyle(fontSize: 15, height: 1.35, color: fg)));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: children);
  }

  Widget _photoImage(String? path, String? url, {double? width, double? height}) {
    if (url != null && url.isNotEmpty) {
      return CachedNetworkImage(imageUrl: url, width: width, height: height, fit: BoxFit.cover,
          placeholder: (_, __) => Container(width: width, height: height, color: G.divider(context), child: const Center(child: CircularProgressIndicator(strokeWidth: 2))),
          errorWidget: (_, __, ___) => Container(width: width, height: height, color: G.divider(context), child: const Icon(Icons.broken_image_outlined)));
    }
    if (path != null && File(path).existsSync()) {
      return Image.file(File(path), width: width, height: height, fit: BoxFit.cover);
    }
    return Container(width: width, height: height, color: G.divider(context), child: const Icon(Icons.image_outlined));
  }

  Future<void> _openPhoto(ChatMessage m, int index, List<ChatMessage> photos) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white, title: Text('${index + 1}/${photos.length}')),
        body: PhotoViewGallery.builder(
          itemCount: photos.length,
          pageController: PageController(initialPage: index),
          builder: (ctx, i) {
            final p = photos[i];
            ImageProvider provider;
            if (p.attachmentUrl != null && p.attachmentUrl!.isNotEmpty) {
              provider = CachedNetworkImageProvider(p.attachmentUrl!);
            } else {
              provider = FileImage(File(p.attachmentPath ?? ''));
            }
            return PhotoViewGalleryPageOptions(imageProvider: provider, minScale: PhotoViewComputedScale.contained, maxScale: PhotoViewComputedScale.covered * 2);
          },
        ),
      ),
    ));
  }

  Widget _pollContent(ChatThread t, ChatMessage m, Color fg) {
    final s = store.strings;
    final total = m.pollTotal;
    return SizedBox(
      width: 250,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Icon(m.isQuiz ? Icons.quiz_outlined : Icons.bar_chart, size: 18, color: G.teal),
          const SizedBox(width: 6),
          Expanded(child: Text(m.pollQuestion ?? '', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: fg))),
        ]),
        if (m.isQuiz && m.quizDeadlineSec != null)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text('⏱ ${m.quizDeadlineSec}s • ${m.quizPoints ?? 10} ${s.t('quiz_points')}', style: const TextStyle(fontSize: 12, color: G.teal, fontWeight: FontWeight.w700)),
          ),
        const SizedBox(height: 8),
        for (var i = 0; i < m.pollOptions.length; i++) ...[
          TapScale(
            onTap: () => store.votePoll(t.id, m.id, i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: m.pollOptions[i].votedByMe ? G.teal.withValues(alpha: 0.16) : fg.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: m.pollOptions[i].votedByMe ? G.teal : fg.withValues(alpha: 0.12)),
              ),
              child: Row(children: [
                Icon(m.pollOptions[i].votedByMe ? Icons.check_circle : Icons.radio_button_unchecked, size: 18, color: m.pollOptions[i].votedByMe ? G.teal : fg.withValues(alpha: 0.6)),
                const SizedBox(width: 8),
                Expanded(child: Text(m.pollOptions[i].text, style: TextStyle(color: fg, fontWeight: FontWeight.w600))),
                Text('${m.pollOptions[i].votes}', style: TextStyle(color: fg.withValues(alpha: 0.7), fontWeight: FontWeight.w700)),
              ]),
            ),
          ),
          const SizedBox(height: 6),
        ],
        Text('$total ${s.t('poll_votes')}', style: TextStyle(fontSize: 12, color: fg.withValues(alpha: 0.65))),
      ]),
    );
  }

  void _openInfo(ChatThread t) {
    if (t.kind == 'group') {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => _GroupInfoPage(store: store, threadId: t.id)));
    } else {
      final peer = t.otherUid != null ? store.userById(t.otherUid!) : store.userByUsername(t.username);
      if (peer != null) store.viewProfile(peer.username);
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => _PeerProfilePage(store: store, thread: t)));
    }
  }
}

class _VoiceBubble extends StatefulWidget {
  final ChatMessage message;
  final Color color;
  const _VoiceBubble({required this.message, required this.color});
  @override
  State<_VoiceBubble> createState() => _VoiceBubbleState();
}

class _VoiceBubbleState extends State<_VoiceBubble> {
  final AudioPlayer _player = AudioPlayer();
  bool _playing = false;
  StreamSubscription? _sub;

  @override
  void initState() {
    super.initState();
    _sub = _player.onPlayerStateChanged.listen((st) {
      if (mounted) setState(() => _playing = st == PlayerState.playing);
    });
  }

  @override
  void dispose() { _sub?.cancel(); _player.dispose(); super.dispose(); }

  Future<void> _toggle() async {
    try {
      if (_playing) {
        await _player.pause();
      } else {
        final url = widget.message.attachmentUrl;
        final path = widget.message.attachmentPath;
        if (url != null && url.isNotEmpty) {
          await _player.play(UrlSource(url));
        } else if (path != null && path.isNotEmpty) {
          await _player.play(DeviceFileSource(path));
        }
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      TapScale(
        onTap: _toggle,
        child: Container(width: 42, height: 42, decoration: const BoxDecoration(shape: BoxShape.circle, color: G.teal), child: Icon(_playing ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 24)),
      ),
      const SizedBox(width: 10),
      WaveformBars(values: widget.message.waveform, color: widget.color.withValues(alpha: 0.75), height: 28),
      const SizedBox(width: 8),
      Text(TimeFmt.duration(widget.message.voiceSeconds), style: TextStyle(fontSize: 12.5, color: widget.color.withValues(alpha: 0.8), fontWeight: FontWeight.w600)),
    ]);
  }
}

class _PeerProfilePage extends StatelessWidget {
  final ShadowStore store;
  final ChatThread thread;
  const _PeerProfilePage({required this.store, required this.thread});

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final peer = thread.otherUid != null ? store.userById(thread.otherUid!) : store.userByUsername(thread.username);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('profile'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Center(child: UserAvatar(imagePath: thread.avatarPath ?? peer?.avatarPath, imageUrl: thread.avatarUrl ?? peer?.avatarUrl, name: thread.title, radius: 52, online: thread.isOnline)),
          const SizedBox(height: 14),
          NameWithBadge(thread.title, verified: thread.verified, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900), badgeSize: 19),
          Text('@${thread.username}', style: TextStyle(color: G.muted(context))),
          const SizedBox(height: 6),
          Text(thread.isOnline ? s.t('online_now') : (peer != null ? TimeFmt.lastSeenLabel(peer.lastSeen, isAr: store.isAr) : ''), style: TextStyle(color: thread.isOnline ? G.green : G.muted(context), fontWeight: FontWeight.w700)),
          if (peer != null && peer.bio.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(peer.bio, textAlign: TextAlign.center),
          ],
          if (peer != null) ...[
            const SizedBox(height: 14),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.visibility_outlined, size: 17, color: G.teal),
              const SizedBox(width: 6),
              AnimatedCounter(value: peer.profileViews, style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(width: 4),
              Text(s.t('profile_views'), style: TextStyle(color: G.muted(context))),
            ]),
          ],
          const SizedBox(height: 22),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _action(context, Icons.message_outlined, s.t('message'), () => Navigator.pop(context)),
            _action(context, Icons.call_outlined, s.t('call_now'), () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('call_soon'))))),
            _action(context, Icons.share_outlined, s.t('share_profile'), () => shareText('Shadow Chat: @${thread.username}')),
            _action(context, Icons.copy_outlined, s.t('copy_link'), () {
              Clipboard.setData(ClipboardData(text: '@${thread.username}'));
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('copied'))));
            }),
          ]),
          const SizedBox(height: 24),
          GlassBox(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.t('status_label'), style: TextStyle(color: G.muted(context), fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(peer?.status ?? 'available'),
              const Divider(height: 22),
              Text(s.t('blocked_note'), style: TextStyle(color: G.muted(context))),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _action(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return TapScale(
      onTap: onTap,
      child: Column(children: [
        Container(width: 56, height: 56, decoration: BoxDecoration(shape: BoxShape.circle, color: G.teal.withValues(alpha: 0.12)), child: Icon(icon, color: G.teal, size: 26)),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

class _GroupInfoPage extends StatefulWidget {
  final ShadowStore store;
  final String threadId;
  const _GroupInfoPage({required this.store, required this.threadId});
  @override
  State<_GroupInfoPage> createState() => _GroupInfoPageState();
}

class _GroupInfoPageState extends State<_GroupInfoPage> {
  ShadowStore get store => widget.store;

  void _addMembers(ChatThread t) {
    final s = store.strings;
    final candidates = store.users.values.where((u) => u.id != store.myUid && !t.memberUids.contains(u.id)).toList();
    final selected = <String>{};
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setLocal) => Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
          decoration: BoxDecoration(color: G.surface(context), borderRadius: const BorderRadius.vertical(top: Radius.circular(26))),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(padding: const EdgeInsets.all(16), child: Row(children: [Text(s.t('add_members'), style: Theme.of(context).textTheme.titleMedium), const Spacer(), IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx))])),
            Flexible(
              child: candidates.isEmpty
                  ? Padding(padding: const EdgeInsets.all(24), child: Text(s.t('no_results')))
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: candidates.length,
                      itemBuilder: (_, i) {
                        final u = candidates[i];
                        return CheckboxListTile(
                          value: selected.contains(u.id),
                          activeColor: G.teal,
                          secondary: UserAvatar(imagePath: u.avatarPath, imageUrl: u.avatarUrl, name: u.displayName, radius: 20),
                          title: Text(u.displayName),
                          subtitle: Text('@${u.username}'),
                          onChanged: (v) => setLocal(() => v == true ? selected.add(u.id) : selected.remove(u.id)),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: GButton(label: s.t('add_members'), icon: Icons.person_add_outlined, onPressed: () {
                Navigator.pop(ctx);
                store.addMembers(t.id, selected.toList());
                setState(() {});
              }),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final t = store.threadById(widget.threadId);
    if (t == null) return Scaffold(appBar: AppBar(), body: EmptyState(icon: Icons.group_outlined, title: s.t('no_chats')));
    final amAdmin = t.isAdmin(store.myUid);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('group_info'))),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Center(child: UserAvatar(imagePath: t.avatarPath, imageUrl: t.avatarUrl, name: t.title, radius: 46)),
          const SizedBox(height: 12),
          Center(child: Text(t.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900))),
          Center(child: Text('${t.memberUids.length} ${s.t('members_count')}', style: TextStyle(color: G.muted(context)))),
          if (t.description != null && t.description!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Center(child: Text(t.description!, textAlign: TextAlign.center)),
          ],
          if (amAdmin) ...[
            const SizedBox(height: 16),
            Center(child: Text(s.t('you_admin'), style: const TextStyle(color: G.teal, fontWeight: FontWeight.w800))),
            const SizedBox(height: 10),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              OutlinedButton.icon(
                onPressed: () => _addMembers(t),
                icon: const Icon(Icons.person_add_outlined, size: 18),
                label: Text(s.t('add_members')),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  final c = TextEditingController(text: t.title);
                  final name = await showDialog<String>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      title: Text(s.t('group_name')),
                      content: TextField(controller: c),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.t('cancel'))),
                        FilledButton(style: FilledButton.styleFrom(backgroundColor: G.teal), onPressed: () => Navigator.pop(ctx, c.text), child: Text(s.t('done'))),
                      ],
                    ),
                  );
                  if (name != null && name.trim().isNotEmpty) { await store.renameGroup(t.id, name); if (mounted) setState(() {}); }
                },
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(s.t('group_name')),
              ),
            ]),
          ],
          const SizedBox(height: 18),
          Text(s.t('members'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(children: [
              for (final uid in t.memberUids)
                Builder(builder: (ctx) {
                  final u = store.userById(uid);
                  final name = u?.displayName ?? uid;
                  final isMe = uid == store.myUid;
                  final isAdm = t.isAdmin(uid);
                  return ListTile(
                    leading: UserAvatar(imagePath: u?.avatarPath, imageUrl: u?.avatarUrl, name: name, radius: 21),
                    title: Text(isMe ? '${s.t('you')} ($name)' : name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(u != null ? '@${u.username}' : ''),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (isAdm) Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: G.teal.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(10)), child: Text(s.t('admin'), style: const TextStyle(fontSize: 11, color: G.teal, fontWeight: FontWeight.w800))),
                      if (amAdmin && !isMe)
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline, color: G.danger),
                          tooltip: s.t('remove_member'),
                          onPressed: () async { await store.removeMember(t.id, uid); if (mounted) setState(() {}); },
                        ),
                    ]),
                  );
                }),
            ]),
          ),
          const SizedBox(height: 18),
          ListTile(
            leading: const Icon(Icons.logout, color: G.danger),
            title: Text(s.t('exit_group'), style: const TextStyle(color: G.danger, fontWeight: FontWeight.w700)),
            onTap: () async {
              final go = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  title: Text(s.t('leave_group_confirm')),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.t('cancel'))),
                    FilledButton(style: FilledButton.styleFrom(backgroundColor: G.danger), onPressed: () => Navigator.pop(ctx, true), child: Text(s.t('exit_group'))),
                  ],
                ),
              );
              if (go == true && mounted) {
                await store.leaveGroup(t.id);
                if (mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }
}
