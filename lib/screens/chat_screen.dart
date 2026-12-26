import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:geolocator/geolocator.dart';

import '../core/media_tools.dart';
import '../core/models.dart';
import '../core/permissions.dart';
import '../core/pulse.dart';
import '../core/store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

/// Real messenger chat screen (v3):
/// WhatsApp-style bubbles on a wallpaper, reply bar, reactions,
/// edit/delete, polls, photo attach with preview, and REAL voice notes
/// (microphone permission asked only when you tap the mic).
class ChatScreen extends StatefulWidget {
  final ShadowStore store;
  final String threadId;
  const ChatScreen({super.key, required this.store, required this.threadId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  ChatMessage? _replyTo;
  String? _pendingPhotoPath;
  String? _pendingPhotoName;

  final VoiceRecorder _voice = VoiceRecorder();
  bool _recording = false;
  int _recordSeconds = 0;
  Timer? _recordTimer;

  ShadowStore get store => widget.store;

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    _recordTimer?.cancel();
    _voice.dispose();
    super.dispose();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _sendText() async {
    final text = _inputCtrl.text.trim();
    final photo = _pendingPhotoPath;
    if (text.isEmpty && photo == null) return;
    final replyText = _replyTo?.text;
    final replySender = _replyTo?.senderName;
    _inputCtrl.clear();
    setState(() {
      _replyTo = null;
      _pendingPhotoPath = null;
      _pendingPhotoName = null;
    });
    Pulse.send();
    store.setTyping(widget.threadId, true);
    await store.sendMessage(
      widget.threadId,
      text,
      attachmentName: photo != null ? _pendingPhotoName : null,
      attachmentKind: photo != null ? 'photo' : null,
      attachmentPath: photo,
      replyToText: replyText,
      replyToSender: replySender,
    );
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) store.setTyping(widget.threadId, false);
    });
    _scrollDown();
  }

  Future<void> _attachPhoto() async {
    final path = await MediaTools.pickFromSheet(context);
    if (path == null || !mounted) return;
    setState(() {
      _pendingPhotoPath = path;
      _pendingPhotoName = path.split('/').last;
    });
  }

  Future<void> _toggleVoice() async {
    final s = store.strings;
    if (_recording) {
      await _stopAndSendVoice();
      return;
    }
    final ok = await PermissionService.ensureMicrophone(
      context,
      title: s.t('mic_permission_title'),
      body: s.t('mic_permission_body'),
      openSettingsLabel: s.t('open_settings'),
      cancelLabel: s.t('cancel'),
    );
    if (!ok || !mounted) return;
    final path = await _voice.start();
    if (path == null || !mounted) return;
    setState(() {
      _recording = true;
      _recordSeconds = 0;
    });
    _recordTimer?.cancel();
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _recordSeconds++);
    });
  }

  Future<void> _stopAndSendVoice() async {
    _recordTimer?.cancel();
    final path = await _voice.stop();
    final secs = _recordSeconds == 0 ? 1 : _recordSeconds;
    if (!mounted) return;
    setState(() {
      _recording = false;
      _recordSeconds = 0;
    });
    if (path == null) return;
    await store.sendMessage(widget.threadId, '',
        attachmentKind: 'voice', attachmentPath: path, voiceSeconds: secs);
    _scrollDown();
  }

  Future<void> _cancelVoice() async {
    _recordTimer?.cancel();
    await _voice.cancel();
    if (!mounted) return;
    setState(() {
      _recording = false;
      _recordSeconds = 0;
    });
  }

  void _createPoll() {
    final s = store.strings;
    final qCtrl = TextEditingController();
    final opts = [TextEditingController(), TextEditingController()];
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('poll_title')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: qCtrl,
                decoration: InputDecoration(
                  labelText: s.t('poll_question'),
                  hintText: s.t('poll_question_hint'),
                ),
              ),
              const SizedBox(height: 12),
              ...opts.asMap().entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TextField(
                        controller: e.value,
                        decoration: InputDecoration(
                          labelText: '${s.t('poll_option')} ${e.key + 1}',
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.t('cancel'))),
          FilledButton(
            onPressed: () async {
              final q = qCtrl.text.trim();
              final list = opts
                  .map((c) => c.text.trim())
                  .where((t) => t.isNotEmpty)
                  .map((t) => PollOption(text: t))
                  .toList();
              Navigator.pop(ctx);
              if (q.isEmpty || list.length < 2) return;
              await store.sendPoll(widget.threadId, q, list);
              _scrollDown();
            },
            child: Text(s.t('create_poll_btn')),
          ),
        ],
      ),
    );
  }

  void _attachSheet() {
    final s = store.strings;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(s.t('send_photo')),
              onTap: () {
                Navigator.pop(ctx);
                _attachPhoto();
              },
            ),
            ListTile(
              leading: const Icon(Icons.poll_outlined),
              title: Text(s.t('create_poll')),
              onTap: () {
                Navigator.pop(ctx);
                _createPoll();
              },
            ),
            ListTile(
              leading: const Icon(Icons.insert_drive_file_outlined),
              title: Text(s.t('send_file')),
              onTap: () async {
                Navigator.pop(ctx);
                final picked = await FilePicker.pickFiles(type: FileType.any);
                if (picked.isEmpty || !mounted) return;
                final f = picked.first;
                await store.sendMessage(widget.threadId, s.t('file_attached'),
                    attachmentName: f.name, attachmentKind: 'file', attachmentPath: f.path);
                _scrollDown();
              },
            ),
            ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: Text(s.t('send_location')),
              onTap: () async {
                Navigator.pop(ctx);
                final s2 = store.strings;
                final ok = await PermissionService.ensureLocation(
                  context,
                  title: s2.t('location_permission_title'),
                  body: s2.t('location_permission_body'),
                  openSettingsLabel: s2.t('open_settings'),
                  cancelLabel: s2.t('cancel'),
                );
                if (!ok || !mounted) return;
                try {
                  final pos = await Geolocator.getCurrentPosition(
                      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
                  if (!mounted) return;
                  await store.sendMessage(widget.threadId, '',
                      attachmentKind: 'location',
                      attachmentName: '${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)}');
                  _scrollDown();
                } catch (_) {}
              },
            ),
          ],
        ),
      ),
    );
  }

  void _messageActions(ChatMessage msg, bool mine) {
    final s = store.strings;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.reply_outlined),
              title: Text(s.t('reply')),
              onTap: () {
                Navigator.pop(ctx);
                setState(() => _replyTo = msg);
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy_outlined),
              title: Text(s.t('copy')),
              onTap: () {
                Navigator.pop(ctx);
                Clipboard.setData(ClipboardData(text: msg.text));
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.t('copied'))));
              },
            ),
            if (mine && msg.text.isNotEmpty && !msg.isPoll)
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(s.t('edit_message')),
                onTap: () {
                  Navigator.pop(ctx);
                  _editDialog(msg);
                },
              ),
            ListTile(
              leading: Icon(msg.starred ? Icons.star : Icons.star_outline, color: ShadowPalette.gold),
              title: Text(msg.starred ? s.t('unstar') : s.t('star')),
              onTap: () {
                Navigator.pop(ctx);
                store.toggleStar(widget.threadId, msg.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.forward_outlined),
              title: Text(s.t('forward')),
              onTap: () {
                Navigator.pop(ctx);
                _forwardSheet(msg);
              },
            ),
            ListTile(
              leading: const Icon(Icons.push_pin_outlined),
              title: Text(s.t('pin_message')),
              onTap: () {
                Navigator.pop(ctx);
                store.pinMessage(widget.threadId, msg.id);
              },
            ),
            if (mine)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
                title: Text(s.t('delete_message'),
                    style: const TextStyle(color: Colors.redAccent)),
                onTap: () {
                  Navigator.pop(ctx);
                  store.deleteMessage(widget.threadId, msg.id);
                },
              ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: ['❤️', '😂', '👍', '🔥', '😮']
                    .map(
                      (e) => IconButton(
                        icon: Text(e, style: const TextStyle(fontSize: 25)),
                        onPressed: () {
                          Navigator.pop(ctx);
                          Pulse.tap();
                          store.toggleReaction(widget.threadId, msg.id, e);
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _forwardSheet(ChatMessage msg) {
    final s = store.strings;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(s.t('forward_to'),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            ),
            ...store.threads
                .where((th) => th.id != widget.threadId)
                .take(12)
                .map((th) => ListTile(
                      leading: UserAvatar(name: th.title, radius: 22),
                      title: Text(th.title),
                      onTap: () {
                        Navigator.pop(ctx);
                        store.forwardMessage(widget.threadId, msg.id, th.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(s.t('forwarded'))));
                      },
                    )),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _editDialog(ChatMessage msg) {
    final s = store.strings;
    final ctrl = TextEditingController(text: msg.text);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('edit_message')),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          autofocus: true,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.t('cancel'))),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              store.editMessage(widget.threadId, msg.id, ctrl.text.trim());
            },
            child: Text(s.t('done')),
          ),
        ],
      ),
    );
  }

  String _fmtTime(DateTime t) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(t.year, t.month, t.day);
    final diff = today.difference(day).inDays;
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    final time = '$hh:$mm';
    if (diff == 0) return time;
    if (diff == 1) return '${store.strings.t('yesterday')} • $time';
    return '${t.day}/${t.month}/${t.year} • $time';
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final theme = Theme.of(context);
    final thread = store.threadById(widget.threadId);
    if (thread == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
            icon: Icons.chat_bubble_outline, title: s.t('no_chats'), subtitle: s.t('no_chats_sub')),
      );
    }
    final me = store.currentUser?.username ?? '';

    return Scaffold(
      backgroundColor: chatWallpaper(theme.brightness),
      appBar: AppBar(
        title: Row(
          children: [
            UserAvatar(
              name: thread.title,
              imagePath: store.users[thread.username]?.avatarPath,
              radius: 21,
              online: thread.isOnline,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  NameWithBadge(thread.title,
                      verified: thread.verified,
                      style: const TextStyle(color: Colors.white, fontSize: 16.5, fontWeight: FontWeight.w800)),
                  Text(
                    thread.typing
                        ? s.t('typing')
                        : thread.isOnline
                            ? s.t('online_now')
                            : (thread.lastSeenLabel.isEmpty ? s.t('last_seen') : thread.lastSeenLabel),
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12.5),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.videocam_outlined),
            tooltip: s.t('video_call'),
            onPressed: () => ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(s.t('call_soon')))),
          ),
          IconButton(
            icon: const Icon(Icons.call_outlined),
            tooltip: s.t('call'),
            onPressed: () => ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(s.t('call_soon')))),
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'groupinfo') {
                await showDialog<void>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(s.t('group_info')),
                    content: SizedBox(
                      width: 320,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${s.t('group_name_label')}: ${thread.title}',
                              style: const TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 10),
                          Text('${s.t('members')} (${thread.memberUsernames.length})',
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          ...thread.memberUsernames.take(12).map((un) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 3),
                                child: Row(
                                  children: [
                                    UserAvatar(name: store.users[un]?.displayName ?? un, imagePath: store.users[un]?.avatarPath, radius: 16),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(store.users[un]?.displayName ?? un)),
                                    Text('@$un', textDirection: TextDirection.ltr, style: theme.textTheme.bodySmall),
                                  ],
                                ),
                              )),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.t('done'))),
                    ],
                  ),
                );
                return;
              }
              if (v == 'disappear') {
                await showModalBottomSheet<void>(
                  context: context,
                  builder: (ctx) => SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(title: Text(s.t('disappear_off')), onTap: () { Navigator.pop(ctx); store.setDisappear(thread.id, 0); }),
                        ListTile(title: const Text('24h'), onTap: () { Navigator.pop(ctx); store.setDisappear(thread.id, 24); }),
                        ListTile(title: const Text('7d'), onTap: () { Navigator.pop(ctx); store.setDisappear(thread.id, 24 * 7); }),
                      ],
                    ),
                  ),
                );
                return;
              }
              if (v == 'pin') await store.togglePin(thread.id);
              if (v == 'mute') await store.toggleMute(thread.id);
              if (v == 'clear') {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(s.t('clear_chat')),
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
                if (ok == true) await store.clearThread(thread.id);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                  value: 'pin', child: Text(thread.pinned ? s.t('unpin') : s.t('pin'))),
              PopupMenuItem(
                  value: 'mute', child: Text(thread.muted ? s.t('unmute') : s.t('mute'))),
              if (thread.kind == 'group')
                PopupMenuItem(value: 'groupinfo', child: Text(s.t('group_info'))),
              PopupMenuItem(value: 'disappear', child: Text(s.t('disappear'))),
              PopupMenuItem(value: 'clear', child: Text(s.t('clear_chat'))),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (thread.pinnedMessageId != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              color: theme.colorScheme.surface,
              child: Row(
                children: [
                  const Icon(Icons.push_pin, size: 16, color: ShadowPalette.teal),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      () {
                        ChatMessage? pm;
                        for (final x in thread.messages) {
                          if (x.id == thread.pinnedMessageId) pm = x;
                        }
                        return pm == null
                            ? s.t('pinned_message')
                            : (pm!.text.isEmpty ? (pm!.pollQuestion ?? pm!.attachmentName ?? '') : pm!.text);
                      }(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: thread.messages.isEmpty
                ? EmptyState(
                    icon: Icons.forum_outlined,
                    title: s.t('no_chats'),
                    subtitle: s.t('no_chats_sub'))
                : Container(
                    decoration: BoxDecoration(gradient: chatWallpaperGradient(theme.brightness)),
                    child: ListView.builder(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    itemCount: thread.messages.length,
                    itemBuilder: (context, i) {
                      final m = thread.messages[i];
                      final mine = m.senderUsername == me;
                      return _Bubble(
                        msg: m,
                        mine: mine,
                        showSender: thread.kind == 'group' && !mine,
                        timeLabel: _fmtTime(m.time),
                        readReceipts: store.readReceipts,
                        editedLabel: s.t('edited'),
                        onLongPress: () => _messageActions(m, mine),
                        onVote: (idx) => store.votePoll(widget.threadId, m.id, idx),
                      );
                    },
                    ),
                  ),
          ),
          if (_replyTo != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              color: theme.colorScheme.surface,
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 34,
                    decoration: BoxDecoration(
                      color: ShadowPalette.teal,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_replyTo!.senderName,
                            style: const TextStyle(
                                color: ShadowPalette.teal,
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5)),
                        Text(
                          _replyTo!.text.isEmpty
                              ? (_replyTo!.attachmentName ?? s.t('photo_attached'))
                              : _replyTo!.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 19),
                    onPressed: () => setState(() => _replyTo = null),
                  ),
                ],
              ),
            ),
          if (_pendingPhotoPath != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: theme.colorScheme.surface,
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(File(_pendingPhotoPath!),
                        width: 52, height: 52, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(_pendingPhotoName ?? '',
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: s.t('remove_photo'),
                    onPressed: () => setState(() {
                      _pendingPhotoPath = null;
                      _pendingPhotoName = null;
                    }),
                  ),
                ],
              ),
            ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
              color: Colors.transparent,
              child: _recording
                  ? _RecordingBar(
                      seconds: _recordSeconds,
                      cancelLabel: s.t('cancel_recording'),
                      onCancel: _cancelVoice,
                      onSend: _stopAndSendVoice,
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.add),
                            tooltip: s.t('attach'),
                            onPressed: _attachSheet,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _inputCtrl,
                            minLines: 1,
                            maxLines: 5,
                            decoration: InputDecoration(
                              hintText: s.t('message_hint'),
                              filled: true,
                              fillColor: theme.colorScheme.surface,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 12),
                            ),
                            onSubmitted: (_) => _sendText(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _inputCtrl,
                          builder: (_, v, __) {
                            final hasContent =
                                v.text.trim().isNotEmpty || _pendingPhotoPath != null;
                            return hasContent
                                ? Container(
                                    decoration: const BoxDecoration(
                                      color: ShadowPalette.teal,
                                      shape: BoxShape.circle,
                                    ),
                                    child: IconButton(
                                      icon: const Icon(Icons.send, color: Colors.white),
                                      tooltip: s.t('send'),
                                      onPressed: _sendText,
                                    ),
                                  )
                                : Container(
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.surface,
                                      shape: BoxShape.circle,
                                    ),
                                    child: IconButton(
                                      icon: const Icon(Icons.mic_outlined),
                                      tooltip: s.t('voice_message'),
                                      onPressed: _toggleVoice,
                                    ),
                                  );
                          },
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

class _RecordingBar extends StatelessWidget {
  final int seconds;
  final String cancelLabel;
  final VoidCallback onCancel;
  final VoidCallback onSend;
  const _RecordingBar({
    required this.seconds,
    required this.cancelLabel,
    required this.onCancel,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mm = (seconds ~/ 60).toString();
    final ss = (seconds % 60).toString().padLeft(2, '0');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            tooltip: cancelLabel,
            onPressed: onCancel,
          ),
          const Icon(Icons.mic, color: Colors.redAccent),
          const SizedBox(width: 8),
          Expanded(
            child: Text('$mm:$ss',
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w800,
                    fontSize: 16)),
          ),
          Container(
            decoration: const BoxDecoration(
              color: ShadowPalette.teal,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: onSend,
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final ChatMessage msg;
  final bool mine;
  final bool showSender;
  final String timeLabel;
  final bool readReceipts;
  final String editedLabel;
  final VoidCallback onLongPress;
  final void Function(int index) onVote;
  const _Bubble({
    required this.msg,
    required this.mine,
    required this.showSender,
    required this.timeLabel,
    required this.readReceipts,
    required this.editedLabel,
    required this.onLongPress,
    required this.onVote,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = mine ? bubbleOut(theme.brightness) : bubbleIn(theme.brightness);
    final fg = mine && isDark
        ? Colors.white
        : (mine && !isDark ? const Color(0xFF111B21) : theme.colorScheme.onSurface);
    final radius = BorderRadiusDirectional.only(
      topStart: const Radius.circular(14),
      topEnd: const Radius.circular(14),
      bottomStart: Radius.circular(mine ? 14 : 2),
      bottomEnd: Radius.circular(mine ? 2 : 14),
    );

    return Align(
      alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Container(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.fromLTRB(11, 8, 11, 7),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (msg.forwarded)
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.forward, size: 13, color: fg.withValues(alpha: 0.6)),
                      const SizedBox(width: 4),
                      Text(msg.forwardedFrom != null ? '${storeLabelForwarded(context)} ${msg.forwardedFrom}' : 'Forwarded',
                          style: TextStyle(fontSize: 11.5, color: fg.withValues(alpha: 0.6), fontStyle: FontStyle.italic)),
                    ],
                  ),
                ),
              if (showSender)
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(msg.senderName,
                      style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: ShadowPalette.teal)),
                ),
              if (msg.replyToText != null && msg.replyToText!.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  margin: const EdgeInsets.only(bottom: 6),
                  decoration: BoxDecoration(
                    color: fg.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: BorderDirectional(
                      start: const BorderSide(color: ShadowPalette.teal, width: 3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (msg.replyToSender != null)
                        Text(msg.replyToSender!,
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: ShadowPalette.teal)),
                      Text(msg.replyToText!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13, color: fg.withValues(alpha: 0.75))),
                    ],
                  ),
                ),
              if (msg.isPoll)
                _PollBody(msg: msg, fg: fg, onVote: onVote)
              else if (msg.isVoice)
                _VoiceBody(msg: msg, fg: fg)
              else if (msg.attachmentKind == 'photo' &&
                  msg.attachmentPath != null &&
                  File(msg.attachmentPath!).existsSync())
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(File(msg.attachmentPath!),
                          width: 250, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Text(msg.text, style: TextStyle(color: fg))),
                    ),
                    if (msg.text.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(msg.text, style: TextStyle(color: fg, fontSize: 15, height: 1.35)),
                    ],
                  ],
                )
              else if (msg.attachmentKind == 'location')
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.location_on, color: ShadowPalette.teal, size: 30),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(msg.attachmentName ?? '',
                          textDirection: TextDirection.ltr,
                          style: TextStyle(color: fg, fontWeight: FontWeight.w700)),
                    ),
                  ],
                )
              else if (msg.attachmentKind == 'file')
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.insert_drive_file_outlined, color: fg),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(msg.attachmentName ?? msg.text,
                          style: TextStyle(color: fg), overflow: TextOverflow.ellipsis),
                    ),
                  ],
                )
              else if (msg.text.isNotEmpty)
                Text(msg.text, style: TextStyle(color: fg, fontSize: 15.5, height: 1.38)),
              const SizedBox(height: 3),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (msg.edited)
                    Text('$editedLabel • ',
                        style: TextStyle(fontSize: 11, color: fg.withValues(alpha: 0.6))),
                  Text(timeLabel,
                      style: TextStyle(fontSize: 11, color: fg.withValues(alpha: 0.6))),
                  if (mine && readReceipts) ...[
                    const SizedBox(width: 4),
                    Icon(Icons.done_all, size: 15, color: fg.withValues(alpha: 0.7)),
                  ],
                ],
              ),
              if (msg.starred)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(Icons.star, size: 14, color: ShadowPalette.gold),
                ),
              if (msg.reactions.isNotEmpty || msg.reaction != null)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 4),
                      ],
                    ),
                    child: Text(
                      msg.reactions.isNotEmpty
                          ? msg.reactions.values.toSet().join(' ')
                          : msg.reaction!,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VoiceBody extends StatefulWidget {
  final ChatMessage msg;
  final Color fg;
  const _VoiceBody({required this.msg, required this.fg});
  @override
  State<_VoiceBody> createState() => _VoiceBodyState();
}

class _VoiceBodyState extends State<_VoiceBody> {
  final AudioPlayer _player = AudioPlayer();
  bool _playing = false;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    final path = widget.msg.attachmentPath;
    if (path == null) return;
    if (_playing) {
      await _player.pause();
      if (mounted) setState(() => _playing = false);
      return;
    }
    try {
      await _player.play(DeviceFileSource(path));
      if (mounted) setState(() => _playing = true);
      _player.onPlayerComplete.listen((_) {
        if (mounted) setState(() => _playing = false);
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final msg = widget.msg;
    final fg = widget.fg;
    final mm = (msg.voiceSeconds ~/ 60).toString();
    final ss = (msg.voiceSeconds % 60).toString().padLeft(2, '0');
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: _toggle,
          child: Icon(_playing ? Icons.pause_circle_filled : Icons.play_circle_fill,
              color: fg, size: 38),
        ),
        const SizedBox(width: 8),
        Icon(Icons.graphic_eq, color: fg.withValues(alpha: 0.7), size: 24),
        const SizedBox(width: 8),
        Text('$mm:$ss',
            textDirection: TextDirection.ltr,
            style: TextStyle(color: fg, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

String storeLabelForwarded(BuildContext context) => 'Forwarded from';

class _PollBody extends StatelessWidget {
  final ChatMessage msg;
  final Color fg;
  final void Function(int index) onVote;
  const _PollBody({required this.msg, required this.fg, required this.onVote});

  @override
  Widget build(BuildContext context) {
    final total = msg.pollTotal;
    return SizedBox(
      width: 260,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(msg.pollQuestion ?? '',
              style: TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: 15.5)),
          const SizedBox(height: 8),
          ...msg.pollOptions.asMap().entries.map((e) {
            final opt = e.value;
            final pct = total == 0 ? 0 : (opt.votes * 100 ~/ total);
            return InkWell(
              onTap: () => onVote(e.key),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: fg.withValues(alpha: opt.votedByMe ? 0.16 : 0.07),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: opt.votedByMe ? ShadowPalette.teal : Colors.transparent,
                      width: 1.4),
                ),
                child: Row(
                  children: [
                    Icon(opt.votedByMe ? Icons.check_circle : Icons.radio_button_unchecked,
                        size: 18, color: ShadowPalette.teal),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(opt.text,
                          style: TextStyle(color: fg, fontWeight: FontWeight.w600)),
                    ),
                    Text('$pct%',
                        textDirection: TextDirection.ltr,
                        style: TextStyle(color: fg.withValues(alpha: 0.7), fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
