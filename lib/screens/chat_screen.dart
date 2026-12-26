import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../core/models.dart';
import '../core/store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

/// Chat detail: bubbles flip correctly with RTL/LTR, long-press actions,
/// reply, reactions, photo/file attach, and a voice-note style bar.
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
  bool _recording = false;
  int _recordSeconds = 0;

  ShadowStore get store => widget.store;

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendText() async {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty) return;
    final replyText = _replyTo?.text;
    _inputCtrl.clear();
    setState(() => _replyTo = null);
    await store.sendMessage(widget.threadId, text, replyTo: replyText);
    _scrollToBottom();
  }

  Future<void> _sendPhoto(ImageSource source) async {
    final s = store.strings;
    final file = await ImagePicker()
        .pickImage(source: source, maxWidth: 1024, maxHeight: 1024);
    if (file == null || !mounted) return;
    await store.sendMessage(
      widget.threadId,
      '',
      attachmentName: file.name,
      attachmentKind: 'photo',
      attachmentPath: file.path,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.t('photo_attached'))),
    );
    _scrollToBottom();
  }

  void _toggleRecording() {
    setState(() {
      _recording = !_recording;
      if (_recording) {
        _recordSeconds = 0;
        Future.delayed(const Duration(seconds: 1), () {
          if (_recording && mounted) {
            setState(() => _recordSeconds++);
            _toggleRecordingTick();
          }
        });
      } else {
        _recordSeconds = 0;
      }
    });
  }

  void _toggleRecordingTick() {
    Future.delayed(const Duration(seconds: 1), () {
      if (_recording && mounted) {
        setState(() => _recordSeconds++);
        _toggleRecordingTick();
      }
    });
  }

  Future<void> _sendVoice() async {
    final secs = _recordSeconds == 0 ? 1 : _recordSeconds;
    setState(() {
      _recording = false;
      _recordSeconds = 0;
    });
    await store.sendMessage(widget.threadId, '',
        isVoice: true, voiceSeconds: secs);
    _scrollToBottom();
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
                _sendPhoto(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(s.t('take_photo')),
              onTap: () {
                Navigator.pop(ctx);
                _sendPhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.insert_drive_file_outlined),
              title: Text(s.t('send_file')),
              onTap: () async {
                Navigator.pop(ctx);
                await store.sendMessage(
                  widget.threadId,
                  s.t('file_attached'),
                  attachmentName: 'document.pdf',
                  attachmentKind: 'file',
                );
                _scrollToBottom();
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
                  SnackBar(content: Text(s.t('copied'))),
                );
              },
            ),
            if (mine && msg.text.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(s.t('edit_message')),
                onTap: () {
                  Navigator.pop(ctx);
                  _editMessageDialog(msg);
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
                        icon: Text(e, style: const TextStyle(fontSize: 24)),
                        onPressed: () {
                          Navigator.pop(ctx);
                          store.setReaction(widget.threadId, msg.id,
                              msg.reaction == e ? null : e);
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void _editMessageDialog(ChatMessage msg) {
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
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(s.t('cancel'))),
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

  String _formatTime(DateTime t) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final msgDay = DateTime(t.year, t.month, t.day);
    final diff = today.difference(msgDay).inDays;
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    final time = '$hh:$mm';
    if (diff == 0) return '${store.strings.t('today')} • $time';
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
            icon: Icons.chat_bubble_outline,
            title: s.t('no_chats'),
            subtitle: s.t('no_chats_sub')),
      );
    }
    final me = store.currentUser?.username ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            UserAvatar(
              name: thread.title,
              imagePath: store.users[thread.username]?.avatarPath,
              radius: 21,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  NameWithBadge(thread.title,
                      verified: thread.verified,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontSize: 16)),
                  Text(
                    thread.isOnline
                        ? s.t('online_now')
                        : (thread.lastSeenLabel.isEmpty
                            ? s.t('last_seen')
                            : thread.lastSeenLabel),
                    style: theme.textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.call_outlined),
            tooltip: s.t('call'),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(s.t('call'))),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.videocam_outlined),
            tooltip: s.t('video_call'),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(s.t('video_call'))),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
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
                  value: 'pin',
                  child: Text(thread.pinned ? s.t('unpin') : s.t('pin'))),
              PopupMenuItem(
                  value: 'mute',
                  child: Text(thread.muted ? s.t('unmute') : s.t('mute'))),
              PopupMenuItem(value: 'clear', child: Text(s.t('clear_chat'))),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: thread.messages.isEmpty
                ? EmptyState(
                    icon: Icons.forum_outlined,
                    title: s.t('no_chats'),
                    subtitle: s.t('no_chats_sub'))
                : ListView.builder(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 16),
                    itemCount: thread.messages.length,
                    itemBuilder: (context, i) {
                      final m = thread.messages[i];
                      final mine = m.senderUsername == me;
                      return _Bubble(
                        msg: m,
                        mine: mine,
                        showSender: thread.kind == 'group' && !mine,
                        timeLabel: _formatTime(m.time),
                        readReceipts: store.readReceipts,
                        onLongPress: () => _messageActions(m, mine),
                      );
                    },
                  ),
          ),
          if (_replyTo != null)
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(
                    top: BorderSide(color: theme.dividerColor)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.reply, size: 18, color: ShadowPalette.teal),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _replyTo!.text.isEmpty
                          ? (_replyTo!.attachmentName ??
                              s.t('photo_attached'))
                          : _replyTo!.text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => setState(() => _replyTo = null),
                  ),
                ],
              ),
            ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(top: BorderSide(color: theme.dividerColor)),
              ),
              child: _recording
                  ? Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.redAccent),
                          tooltip: s.t('cancel_recording'),
                          onPressed: () => setState(() {
                            _recording = false;
                            _recordSeconds = 0;
                          }),
                        ),
                        const Icon(Icons.mic, color: Colors.redAccent),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${s.t('recording')} 0:${_recordSeconds.toString().padLeft(2, '0')}',
                            style: const TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                        FilledButton(
                          onPressed: _sendVoice,
                          child: const Icon(Icons.send, size: 18),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.attach_file_outlined),
                          tooltip: s.t('attach'),
                          onPressed: _attachSheet,
                        ),
                        Expanded(
                          child: TextField(
                            controller: _inputCtrl,
                            minLines: 1,
                            maxLines: 4,
                            decoration: InputDecoration(
                              hintText: s.t('message_hint'),
                              filled: true,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                            ),
                            onSubmitted: (_) => _sendText(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _inputCtrl,
                          builder: (_, v, __) {
                            final hasText = v.text.trim().isNotEmpty;
                            return hasText
                                ? FilledButton(
                                    style: FilledButton.styleFrom(
                                      minimumSize: const Size(48, 48),
                                      padding: EdgeInsets.zero,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14)),
                                    ),
                                    onPressed: _sendText,
                                    child: const Icon(Icons.send, size: 20),
                                  )
                                : IconButton(
                                    icon: const Icon(Icons.mic_outlined),
                                    tooltip: s.t('voice_message'),
                                    onPressed: _toggleRecording,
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

class _Bubble extends StatelessWidget {
  final ChatMessage msg;
  final bool mine;
  final bool showSender;
  final String timeLabel;
  final bool readReceipts;
  final VoidCallback onLongPress;
  const _Bubble({
    required this.msg,
    required this.mine,
    required this.showSender,
    required this.timeLabel,
    required this.readReceipts,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bubbleColor = mine
        ? ShadowPalette.teal
        : (isDark ? ShadowPalette.navy800 : Colors.white);
    final textColor = mine
        ? Colors.white
        : theme.colorScheme.onSurface;
    final radius = BorderRadiusDirectional.only(
      topStart: const Radius.circular(18),
      topEnd: const Radius.circular(18),
      bottomStart: Radius.circular(mine ? 18 : 4),
      bottomEnd: Radius.circular(mine ? 4 : 18),
    );

    return Align(
      alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78,
          ),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.fromLTRB(13, 10, 13, 8),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: radius,
            border: mine
                ? null
                : Border.all(color: theme.dividerColor.withValues(alpha: 0.6)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showSender)
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(
                    msg.senderName,
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: ShadowPalette.teal),
                  ),
                ),
              if (msg.replyTo != null && msg.replyTo!.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  margin: const EdgeInsets.only(bottom: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: mine ? 0.14 : 0.05),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    msg.replyTo!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12.5,
                        color: textColor.withValues(alpha: 0.85)),
                  ),
                ),
              if (msg.isVoice)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.play_circle_fill,
                        color: textColor, size: 30),
                    const SizedBox(width: 8),
                    Icon(Icons.graphic_eq, color: textColor, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      '0:${msg.voiceSeconds.toString().padLeft(2, '0')}',
                      style: TextStyle(
                          color: textColor, fontWeight: FontWeight.w700),
                      textDirection: TextDirection.ltr,
                    ),
                  ],
                )
              else if (msg.attachmentKind == 'photo' &&
                  msg.attachmentPath != null &&
                  File(msg.attachmentPath!).existsSync())
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(msg.attachmentPath!),
                    width: 230,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Text(msg.text,
                        style: TextStyle(color: textColor)),
                  ),
                )
              else if (msg.attachmentKind == 'photo' ||
                  msg.attachmentKind == 'file')
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                        msg.attachmentKind == 'photo'
                            ? Icons.image_outlined
                            : Icons.insert_drive_file_outlined,
                        color: textColor),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        msg.attachmentName ?? msg.text,
                        style: TextStyle(color: textColor),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                )
              else if (msg.text.isNotEmpty)
                Text(msg.text,
                    style: TextStyle(color: textColor, fontSize: 15, height: 1.35)),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    timeLabel,
                    style: TextStyle(
                        fontSize: 11,
                        color: textColor.withValues(alpha: 0.75)),
                  ),
                  if (msg.edited) ...[
                    const SizedBox(width: 4),
                    Text('•',
                        style: TextStyle(
                            color: textColor.withValues(alpha: 0.75))),
                  ],
                  if (mine && readReceipts) ...[
                    const SizedBox(width: 4),
                    Icon(Icons.done_all,
                        size: 14,
                        color: textColor.withValues(alpha: 0.85)),
                  ],
                ],
              ),
              if (msg.reaction != null)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(msg.reaction!,
                        style: const TextStyle(fontSize: 14)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
