import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'strings.dart';

/// Central state holder (ChangeNotifier) persisted with SharedPreferences.
/// Username + password (SHA-256 hashed) is the identity system:
/// the username is how people find and message each other.
class ShadowStore extends ChangeNotifier {
  static const String ownerUsername = 'king_shadow1';

  // --- persisted settings ---
  String languageCode = 'ar';
  String themeMode = 'dark'; // dark | light | system
  bool notificationsOn = true;
  bool hidePhone = true;
  bool readReceipts = true;
  String? aiApiKey;
  String aiModel = 'gpt-4o-mini';

  // --- session ---
  AppUser? currentUser;
  String? _sessionUsername;

  // --- data ---
  final Map<String, AppUser> users = {}; // by username (lowercase, no @)
  final List<ChatThread> threads = [];
  final List<Channel> channels = [];
  final List<AiTask> aiTasks = [];

  bool _loaded = false;
  bool get loaded => _loaded;

  AppStrings get strings => AppStrings.of(languageCode);
  bool get isAr => languageCode == 'ar';
  bool get isOwner => currentUser?.isOwner ?? false;
  bool get isLoggedIn => currentUser != null && _sessionUsername != null;

  ThemeMode get materialThemeMode => switch (themeMode) {
        'light' => ThemeMode.light,
        'system' => ThemeMode.system,
        _ => ThemeMode.dark,
      };

  String hashPassword(String password) =>
      sha256.convert(utf8.encode('shadow_chat::${password.trim()}')).toString();

  // ---------------------------------------------------------------------------
  // Loading / saving
  // ---------------------------------------------------------------------------
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    languageCode = prefs.getString('lang') ?? 'ar';
    themeMode = prefs.getString('theme') ?? 'dark';
    notificationsOn = prefs.getBool('notifications') ?? true;
    hidePhone = prefs.getBool('hidePhone') ?? true;
    readReceipts = prefs.getBool('readReceipts') ?? true;
    aiApiKey = prefs.getString('aiApiKey');
    aiModel = prefs.getString('aiModel') ?? 'gpt-4o-mini';
    _sessionUsername = prefs.getString('sessionUser');

    _seedDemoData();

    final usersJson = prefs.getString('users');
    if (usersJson != null) {
      try {
        final list = jsonDecode(usersJson) as List;
        users.clear();
        for (final e in list) {
          final u = AppUser.fromJson(Map<String, dynamic>.from(e as Map));
          users[u.username] = u;
        }
        // Re-seed demo users if the saved set lost them.
        _seedDemoData(onlyMissing: true);
      } catch (_) {
        _seedDemoData();
      }
    }

    final threadsJson = prefs.getString('threads');
    if (threadsJson != null) {
      try {
        final list = jsonDecode(threadsJson) as List;
        threads
          ..clear()
          ..addAll(list.map((e) => ChatThread.fromJson(Map<String, dynamic>.from(e as Map))));
      } catch (_) {}
    }
    final channelsJson = prefs.getString('channels');
    if (channelsJson != null) {
      try {
        final list = jsonDecode(channelsJson) as List;
        channels
          ..clear()
          ..addAll(list.map((e) => Channel.fromJson(Map<String, dynamic>.from(e as Map))));
      } catch (_) {}
    }
    final tasksJson = prefs.getString('aiTasks');
    if (tasksJson != null) {
      try {
        final list = jsonDecode(tasksJson) as List;
        aiTasks
          ..clear()
          ..addAll(list.map((e) => AiTask.fromJson(Map<String, dynamic>.from(e as Map))));
      } catch (_) {}
    }

    if (_sessionUsername != null && users.containsKey(_sessionUsername)) {
      currentUser = users[_sessionUsername];
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', languageCode);
    await prefs.setString('theme', themeMode);
    await prefs.setBool('notifications', notificationsOn);
    await prefs.setBool('hidePhone', hidePhone);
    await prefs.setBool('readReceipts', readReceipts);
    if (aiApiKey != null) {
      await prefs.setString('aiApiKey', aiApiKey!);
    } else {
      await prefs.remove('aiApiKey');
    }
    await prefs.setString('aiModel', aiModel);
    if (_sessionUsername != null) {
      await prefs.setString('sessionUser', _sessionUsername!);
    } else {
      await prefs.remove('sessionUser');
    }
    await prefs.setString(
        'users', jsonEncode(users.values.map((u) => u.toJson()).toList()));
    await prefs.setString(
        'threads', jsonEncode(threads.map((t) => t.toJson()).toList()));
    await prefs.setString(
        'channels', jsonEncode(channels.map((c) => c.toJson()).toList()));
    await prefs.setString(
        'aiTasks', jsonEncode(aiTasks.map((t) => t.toJson()).toList()));
  }

  Future<void> saveNow() async {
    await _save();
    notifyListeners();
  }

  Future<void> _saveUsersOnly() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'users', jsonEncode(users.values.map((u) => u.toJson()).toList()));
  }

  // ---------------------------------------------------------------------------
  // Demo seed data (people you can message; owner verification works on them)
  // ---------------------------------------------------------------------------
  void _seedDemoData({bool onlyMissing = false}) {
    void put(AppUser u) {
      if (!onlyMissing || !users.containsKey(u.username)) {
        users[u.username] = u;
      }
    }

    put(AppUser(
        username: 'ahmed_m',
        displayName: 'أحمد محمود',
        bio: 'مصمم واجهات مهتم بالتجربة البصرية',
        verified: true));
    put(AppUser(
        username: 'sara_design',
        displayName: 'سارة خالد',
        bio: 'مصممة جرافيك • هوية بصرية',
        verified: false));
    put(AppUser(
        username: 'karim_dev',
        displayName: 'كريم سامي',
        bio: 'مطور تطبيقات Flutter',
        verified: false));
    put(AppUser(
        username: 'shadow_team',
        displayName: 'فريق الظل',
        bio: 'فريق عمل Shadow Chat',
        verified: true));
    put(AppUser(
        username: 'nour_h',
        displayName: 'نور الهدى',
        bio: 'كاتبة محتوى ومترجمة',
        verified: false));
    put(AppUser(
        username: 'support',
        displayName: 'دعم Shadow',
        bio: 'الدعم الفني الرسمي',
        verified: true));

    if (threads.isEmpty && !onlyMissing) {
      threads.addAll([
        ChatThread(
          id: 'ai_lumen',
          kind: 'ai',
          title: 'LUMEN AI',
          username: 'lumen_ai',
          subtitle: 'مساعد ذكي: تلخيص، صياغة، ترجمة، مهام',
          isOnline: true,
          lastSeenLabel: 'متصل الآن',
          verified: true,
          messages: [
            ChatMessage(
              id: 'ai_welcome',
              senderUsername: 'lumen_ai',
              senderName: 'LUMEN AI',
              text:
                  'أهلاً بك في Shadow Chat 👋 أنا LUMEN، مساعدك الذكي.\n\nأقدر ألخصلك أي نص، أترجم، أصيغ رسالة رسمية، أحسب، أرتب خطة يومك، وأحفظ تذكيراتك.\n\nجرّب تكتب: لخص: … أو ذكّرني بـ …',
              time: DateTime.now(),
            ),
          ],
        ),
        ChatThread(
          id: 'direct_ahmed',
          kind: 'direct',
          title: 'أحمد محمود',
          username: 'ahmed_m',
          subtitle: 'محادثة خاصة',
          memberUsernames: const ['ahmed_m'],
          isOnline: true,
          lastSeenLabel: 'متصل الآن',
          verified: true,
          messages: [
            ChatMessage(
              id: 'a1',
              senderUsername: 'ahmed_m',
              senderName: 'أحمد محمود',
              text: 'أهلاً! وصلتني نسخة التطبيق الجديدة، الشكل بقى أرقى بكتير.',
              time: DateTime.now().subtract(const Duration(minutes: 32)),
            ),
          ],
        ),
        ChatThread(
          id: 'direct_sara',
          kind: 'direct',
          title: 'سارة خالد',
          username: 'sara_design',
          subtitle: 'محادثة خاصة',
          memberUsernames: const ['sara_design'],
          isOnline: false,
          lastSeenLabel: 'آخر ظهور منذ ساعة',
          messages: [
            ChatMessage(
              id: 's1',
              senderUsername: 'sara_design',
              senderName: 'سارة خالد',
              text: 'بعتلك ملف الهوية الجديدة، شوفه وقولي رأيك.',
              time: DateTime.now().subtract(const Duration(hours: 2)),
            ),
          ],
        ),
        ChatThread(
          id: 'group_team',
          kind: 'group',
          title: 'فريق العمل',
          username: 'shadow_team',
          subtitle: 'مجموعة عمل وتنسيق',
          memberUsernames: const ['ahmed_m', 'sara_design', 'karim_dev'],
          isOnline: true,
          lastSeenLabel: '3 أعضاء نشطون',
          verified: true,
          messages: [
            ChatMessage(
              id: 'g1',
              senderUsername: 'karim_dev',
              senderName: 'كريم سامي',
              text: 'اتفقنا نراجع تسجيل الدخول باليوزر واللغات والتوثيق قبل أي نشر.',
              time: DateTime.now().subtract(const Duration(minutes: 12)),
            ),
          ],
        ),
      ]);
    }

    if (channels.isEmpty && !onlyMissing) {
      channels.addAll([
        Channel(
          id: 'ch_official',
          name: 'Shadow الرسمية',
          username: 'shadow_official',
          description: 'القناة الرسمية لتطبيق Shadow Chat — أخبار وتحديثات',
          ownerUsername: ownerUsername,
          verified: true,
          subscribers: 12840,
          subscribed: false,
          posts: [
            ChannelPost(
              id: 'p1',
              text: '🎉 إطلاق Shadow Chat 2.0 — دخول باليوزر وكلمة السر، مساعد ذكاء اصطناعي LUMEN، قنوات موثقة، وميزة القريبون. جرّبها الآن!',
              time: DateTime.now().subtract(const Duration(hours: 3)),
              views: 8420,
            ),
            ChannelPost(
              id: 'p2',
              text: 'تنبيه أمان: علامة التوثيق تُمنح فقط من مالك التطبيق يدوياً. لا يوجد توثيق تلقائي أو مدفوع.',
              time: DateTime.now().subtract(const Duration(hours: 20)),
              views: 5210,
            ),
          ],
        ),
        Channel(
          id: 'ch_design',
          name: 'أخبار التصميم',
          username: 'design_news',
          description: 'آخر اتجاهات التصميم وتجربة المستخدم يومياً',
          ownerUsername: 'sara_design',
          verified: false,
          subscribers: 3240,
          subscribed: true,
          posts: [
            ChannelPost(
              id: 'p3',
              text: 'اتجاه 2026: الوضع الداكن الهادئ + خطوط عربية واضحة + مساحات مريحة. التصميم الرسمي يبني ثقة.',
              time: DateTime.now().subtract(const Duration(days: 1)),
              views: 1980,
            ),
          ],
        ),
      ]);
    }
  }

  // ---------------------------------------------------------------------------
  // Auth: username + password
  // ---------------------------------------------------------------------------
  String? validateUsername(String raw) {
    final u = normalizeUsername(raw);
    if (!RegExp(r'^[a-z0-9_]{3,20}$').hasMatch(u)) return 'invalid';
    return null;
  }

  bool usernameExists(String raw) =>
      users.containsKey(normalizeUsername(raw));

  /// Registers a new account. Returns error key or null on success.
  String? register({
    required String username,
    required String password,
    required String displayName,
    String bio = '',
    String status = 'available',
    String? avatarPath,
  }) {
    final u = normalizeUsername(username);
    if (validateUsername(u) != null) return 'username_invalid';
    if (password.length < 6) return 'password_short';
    if (displayName.trim().isEmpty) return 'name_required';
    if (users.containsKey(u)) return 'username_taken';
    final user = AppUser(
      username: u,
      displayName: displayName.trim(),
      passwordHash: hashPassword(password),
      bio: bio.trim(),
      status: status,
      avatarPath: avatarPath,
      verified: u == ownerUsername, // the owner account is verified by definition
    );
    users[u] = user;
    currentUser = user;
    _sessionUsername = u;
    _save();
    notifyListeners();
    return null;
  }

  /// Logs in. Returns error key or null on success.
  String? login({required String username, required String password}) {
    final u = normalizeUsername(username);
    final user = users[u];
    if (user == null) return 'account_not_found';
    if (user.isDemo || user.passwordHash.isEmpty) return 'demo_no_password';
    if (user.passwordHash != hashPassword(password)) return 'wrong_credentials';
    currentUser = user;
    _sessionUsername = u;
    _save();
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    currentUser = null;
    _sessionUsername = null;
    await _save();
    notifyListeners();
  }

  Future<void> updateProfile({
    String? displayName,
    String? bio,
    String? status,
    String? avatarPath,
    bool clearAvatar = false,
  }) async {
    final u = currentUser;
    if (u == null) return;
    if (displayName != null && displayName.trim().isNotEmpty) {
      u.displayName = displayName.trim();
    }
    if (bio != null) u.bio = bio.trim();
    if (status != null) u.status = status;
    if (clearAvatar) {
      u.avatarPath = null;
    } else if (avatarPath != null) {
      u.avatarPath = avatarPath;
    }
    await _saveUsersOnly();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Settings
  // ---------------------------------------------------------------------------
  Future<void> setLanguage(String code) async {
    languageCode = code == 'en' ? 'en' : 'ar';
    await _save();
    notifyListeners();
  }

  Future<void> setThemeMode(String mode) async {
    themeMode = mode;
    await _save();
    notifyListeners();
  }

  Future<void> setNotifications(bool v) async {
    notificationsOn = v;
    await _save();
    notifyListeners();
  }

  Future<void> setHidePhone(bool v) async {
    hidePhone = v;
    await _save();
    notifyListeners();
  }

  Future<void> setReadReceipts(bool v) async {
    readReceipts = v;
    await _save();
    notifyListeners();
  }

  Future<void> saveAiSettings(String? key, String model) async {
    aiApiKey = (key != null && key.trim().isNotEmpty) ? key.trim() : null;
    aiModel = model.trim().isEmpty ? 'gpt-4o-mini' : model.trim();
    await _save();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Verification (owner-only)
  // ---------------------------------------------------------------------------
  Future<void> setUserVerified(String username, bool value) async {
    if (!isOwner) return;
    final u = users[normalizeUsername(username)];
    if (u == null) return;
    u.verified = value;
    // Keep the matching direct thread badge in sync.
    for (final t in threads) {
      if (t.username == u.username) t.verified = value;
    }
    await _save();
    notifyListeners();
  }

  Future<void> setChannelVerified(String channelId, bool value) async {
    if (!isOwner) return;
    final ch = channels.where((c) => c.id == channelId).firstOrNull;
    if (ch == null) return;
    ch.verified = value;
    await _save();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Chats
  // ---------------------------------------------------------------------------
  ChatThread? threadById(String id) {
    for (final t in threads) {
      if (t.id == id) return t;
    }
    return null;
  }

  ChatThread? directThreadWith(String username) {
    final u = normalizeUsername(username);
    for (final t in threads) {
      if (t.kind == 'direct' && t.username == u) return t;
    }
    return null;
  }

  ChatThread getOrCreateDirect(String username) {
    final existing = directThreadWith(username);
    if (existing != null) return existing;
    final u = users[normalizeUsername(username)];
    final t = ChatThread(
      id: 'direct_${u?.username ?? normalizeUsername(username)}_${DateTime.now().millisecondsSinceEpoch}',
      kind: 'direct',
      title: u?.displayName ?? username,
      username: u?.username ?? normalizeUsername(username),
      subtitle: strings.t('start_chat'),
      memberUsernames: [u?.username ?? normalizeUsername(username)],
      isOnline: false,
      lastSeenLabel: strings.t('last_seen'),
      verified: u?.verified ?? false,
      messages: [],
    );
    threads.insert(0, t);
    _save();
    notifyListeners();
    return t;
  }

  ChatThread createGroup({required String name, required List<String> members}) {
    final t = ChatThread(
      id: 'group_${DateTime.now().millisecondsSinceEpoch}',
      kind: 'group',
      title: name.trim(),
      username: 'group_${DateTime.now().millisecondsSinceEpoch % 100000}',
      subtitle: '${members.length + 1} ${strings.t('members_count')}',
      memberUsernames: members,
      isOnline: true,
      lastSeenLabel: '${members.length + 1} ${strings.t('members_count')}',
      messages: [],
    );
    threads.insert(0, t);
    _save();
    notifyListeners();
    return t;
  }

  Channel createChannel({
    required String name,
    required String username,
    required String description,
  }) {
    final uname = normalizeUsername(username);
    final ch = Channel(
      id: 'ch_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      username: uname.isEmpty ? 'channel_${DateTime.now().millisecondsSinceEpoch % 10000}' : uname,
      description: description.trim(),
      ownerUsername: currentUser?.username ?? '',
      verified: false, // owner verifies later from the panel
      subscribers: 1,
      subscribed: true,
      posts: [],
    );
    channels.insert(0, ch);
    _save();
    notifyListeners();
    return ch;
  }

  Future<void> sendMessage(String threadId, String text,
      {String? attachmentName, String? attachmentKind, String? attachmentPath, bool isVoice = false, int voiceSeconds = 0, String? replyToText, String? replyToSender, String? replyTo}) async {
    final t = threadById(threadId);
    final me = currentUser;
    if (t == null || me == null) return;
    final msg = ChatMessage(
      id: 'm_${DateTime.now().millisecondsSinceEpoch}_${math.Random().nextInt(9999)}',
      senderUsername: me.username,
      senderName: me.displayName,
      text: text,
      time: DateTime.now(),
      attachmentName: attachmentName,
      attachmentKind: attachmentKind ?? (isVoice ? 'voice' : null),
      attachmentPath: attachmentPath,
      voiceSeconds: voiceSeconds,
      replyToText: replyToText ?? replyTo,
      replyToSender: replyToSender,
    );
    t.messages.add(msg);
    await _save();
    notifyListeners();

    // Demo interlocutor auto-reply (not for AI thread — handled by AI screen).
    if (t.kind != 'ai') {
      Future.delayed(const Duration(seconds: 2), () {
        if (!threads.contains(t)) return;
        final replies = isAr
            ? [
                'تمام، وصلتني رسالتك 👍',
                'أهلاً بيك! شكراً لتواصلك.',
                'ممتاز، هرد عليك بالتفصيل دلوقتي.',
                'تمام اتفقنا ✅',
              ]
            : [
                'Got it, thanks for your message 👍',
                'Hello! Great to hear from you.',
                'Perfect, I will reply in detail now.',
                'Agreed ✅',
              ];
        final reply = ChatMessage(
          id: 'r_${DateTime.now().millisecondsSinceEpoch}',
          senderUsername: t.kind == 'group' ? 'karim_dev' : t.username,
          senderName: t.kind == 'group' ? 'كريم سامي' : t.title,
          text: replies[math.Random().nextInt(replies.length)],
          time: DateTime.now(),
        );
        t.messages.add(reply);
        _save();
        notifyListeners();
      });
    }
  }

  Future<void> editMessage(String threadId, String messageId, String newText) async {
    final t = threadById(threadId);
    if (t == null) return;
    for (final m in t.messages) {
      if (m.id == messageId) {
        m.text = newText;
        m.edited = true;
        break;
      }
    }
    await _save();
    notifyListeners();
  }

  Future<void> deleteMessage(String threadId, String messageId) async {
    final t = threadById(threadId);
    if (t == null) return;
    t.messages.removeWhere((m) => m.id == messageId);
    await _save();
    notifyListeners();
  }

  Future<void> setReaction(String threadId, String messageId, String? emoji) async {
    final t = threadById(threadId);
    if (t == null) return;
    for (final m in t.messages) {
      if (m.id == messageId) {
        m.reaction = emoji;
        break;
      }
    }
    await _save();
    notifyListeners();
  }

  Future<void> togglePin(String threadId) async {
    final t = threadById(threadId);
    if (t == null) return;
    t.pinned = !t.pinned;
    await _save();
    notifyListeners();
  }

  Future<void> toggleMute(String threadId) async {
    final t = threadById(threadId);
    if (t == null) return;
    t.muted = !t.muted;
    await _save();
    notifyListeners();
  }

  Future<void> clearThread(String threadId) async {
    final t = threadById(threadId);
    if (t == null) return;
    t.messages.clear();
    t.unread = 0;
    await _save();
    notifyListeners();
  }

  Future<void> markRead(String threadId) async {
    final t = threadById(threadId);
    if (t == null || t.unread == 0) return;
    t.unread = 0;
    // my messages become read
    final me = currentUser?.username;
    if (me != null) {
      for (final m in t.messages) {
        if (m.senderUsername == me && m.status == 'sent') m.status = 'delivered';
      }
    }
    await _save();
    notifyListeners();
  }

  /// Multi-emoji reactions (Telegram/WhatsApp style): my emoji per message,
  /// stored by username; toggling same emoji removes it.
  Future<void> toggleReaction(String threadId, String messageId, String emoji) async {
    final t = threadById(threadId);
    final me = currentUser;
    if (t == null || me == null) return;
    for (final m in t.messages) {
      if (m.id == messageId) {
        if (m.reactions[me.username] == emoji) {
          m.reactions.remove(me.username);
          if (m.reaction == emoji) m.reaction = null;
        } else {
          m.reactions[me.username] = emoji;
          m.reaction = emoji;
        }
        break;
      }
    }
    await _save();
    notifyListeners();
  }

  Future<void> toggleStar(String threadId, String messageId) async {
    final t = threadById(threadId);
    if (t == null) return;
    for (final m in t.messages) {
      if (m.id == messageId) { m.starred = !m.starred; break; }
    }
    await _save();
    notifyListeners();
  }

  List<ChatMessage> starredMessages() {
    final out = <ChatMessage>[];
    for (final t in threads) {
      for (final m in t.messages) {
        if (m.starred) out.add(m);
      }
    }
    out.sort((a, b) => b.time.compareTo(a.time));
    return out;
  }

  Future<void> forwardMessage(String fromThreadId, String messageId, String toThreadId) async {
    final from = threadById(fromThreadId);
    final to = threadById(toThreadId);
    final me = currentUser;
    if (from == null || to == null || me == null) return;
    ChatMessage? src;
    for (final m in from.messages) { if (m.id == messageId) { src = m; break; } }
    if (src == null) return;
    to.messages.add(ChatMessage(
      id: 'f_${DateTime.now().millisecondsSinceEpoch}_${src.id.hashCode.abs()}',
      senderUsername: me.username,
      senderName: me.displayName,
      text: src.text,
      time: DateTime.now(),
      attachmentName: src.attachmentName,
      attachmentKind: src.attachmentKind,
      attachmentPath: src.attachmentPath,
      voiceSeconds: src.voiceSeconds,
      forwarded: true,
      forwardedFrom: src.senderName,
      pollQuestion: src.pollQuestion,
      pollOptions: src.pollOptions.map((o) => PollOption(text: o.text, votes: o.votes, votedByMe: false)).toList(),
      pollMultiple: src.pollMultiple,
    ));
    to.unread += 1;
    await _save();
    notifyListeners();
  }

  Future<void> pinMessage(String threadId, String messageId) async {
    final t = threadById(threadId);
    if (t == null) return;
    t.pinnedMessageId = t.pinnedMessageId == messageId ? null : messageId;
    await _save();
    notifyListeners();
  }

  Future<void> setDisappear(String threadId, int hours) async {
    final t = threadById(threadId);
    if (t == null) return;
    t.disappearHours = hours;
    if (hours > 0) {
      final cutoff = DateTime.now().subtract(Duration(hours: hours));
      t.messages.removeWhere((m) => m.time.isBefore(cutoff));
    }
    await _save();
    notifyListeners();
  }

  void setTyping(String threadId, bool v) {
    final t = threadById(threadId);
    if (t == null || t.typing == v) return;
    t.typing = v;
    notifyListeners();
  }

  /// Search messages across all threads (Telegram global search).
  List<({ChatThread thread, ChatMessage message})> searchMessages(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final out = <({ChatThread thread, ChatMessage message})>[];
    for (final t in threads) {
      for (final m in t.messages) {
        if (m.text.toLowerCase().contains(q) || (m.pollQuestion ?? '').toLowerCase().contains(q)) {
          out.add((thread: t, message: m));
        }
      }
    }
    out.sort((a, b) => b.message.time.compareTo(a.message.time));
    return out.take(60).toList();
  }

  Future<void> reactToPost(String channelId, String postId, String emoji) async {
    final ch = channels.where((c) => c.id == channelId).firstOrNull;
    final me = currentUser;
    if (ch == null || me == null) return;
    for (final p in ch.posts) {
      if (p.id == postId) {
        if (p.reactions[me.username] == emoji) {
          p.reactions.remove(me.username);
        } else {
          p.reactions[me.username] = emoji;
        }
        break;
      }
    }
    await _save();
    notifyListeners();
  }

  Future<void> incrementPostViews(String channelId) async {
    final ch = channels.where((c) => c.id == channelId).firstOrNull;
    if (ch == null) return;
    for (final p in ch.posts) { p.views += 1; }
    await _save();
    notifyListeners();
  }

  Future<void> sendPoll(String threadId, String question, List<PollOption> options) async {
    final t = threadById(threadId);
    final me = currentUser;
    if (t == null || me == null) return;
    t.messages.add(ChatMessage(
      id: 'poll_${DateTime.now().millisecondsSinceEpoch}',
      senderUsername: me.username,
      senderName: me.displayName,
      text: '',
      time: DateTime.now(),
      pollQuestion: question,
      pollOptions: options,
      pollMultiple: false,
    ));
    await _save();
    notifyListeners();
  }

  Future<void> votePoll(String threadId, String messageId, int optionIndex) async {
    final t = threadById(threadId);
    if (t == null) return;
    for (final m in t.messages) {
      if (m.id == messageId && m.isPoll && optionIndex >= 0 && optionIndex < m.pollOptions.length) {
        final opt = m.pollOptions[optionIndex];
        if (opt.votedByMe) {
          opt.votedByMe = false;
          opt.votes = (opt.votes - 1).clamp(0, 1 << 30);
        } else {
          // single-choice: clear others
          for (final o in m.pollOptions) {
            if (o.votedByMe) { o.votedByMe = false; o.votes = (o.votes - 1).clamp(0, 1 << 30); }
          }
          opt.votedByMe = true;
          opt.votes += 1;
        }
        break;
      }
    }
    await _save();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Channels
  // ---------------------------------------------------------------------------
  Future<void> toggleSubscribe(String channelId) async {
    final ch = channels.where((c) => c.id == channelId).firstOrNull;
    if (ch == null) return;
    ch.subscribed = !ch.subscribed;
    ch.subscribers += ch.subscribed ? 1 : -1;
    if (ch.subscribers < 0) ch.subscribers = 0;
    await _save();
    notifyListeners();
  }

  Future<void> addChannelPost(String channelId, String text,
      {String? attachmentPath, String? attachmentKind, String? attachmentName}) async {
    final ch = channels.where((c) => c.id == channelId).firstOrNull;
    if (ch == null) return;
    if (text.trim().isEmpty && attachmentPath == null) return;
    ch.posts.insert(
      0,
      ChannelPost(
        id: 'p_${DateTime.now().millisecondsSinceEpoch}',
        text: text.trim(),
        time: DateTime.now(),
        views: 0,
        attachmentName: attachmentName,
        attachmentKind: attachmentKind,
        attachmentPath: attachmentPath,
      ),
    );
    await _save();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // AI tasks
  // ---------------------------------------------------------------------------
  Future<void> addAiTask(String text) async {
    aiTasks.insert(
      0,
      AiTask(
        id: 't_${DateTime.now().millisecondsSinceEpoch}',
        text: text.trim(),
        createdAt: DateTime.now(),
      ),
    );
    await _save();
    notifyListeners();
  }

  Future<void> toggleAiTask(String id) async {
    for (final t in aiTasks) {
      if (t.id == id) t.done = !t.done;
    }
    await _save();
    notifyListeners();
  }

  Future<void> deleteAiTask(String id) async {
    aiTasks.removeWhere((t) => t.id == id);
    await _save();
    notifyListeners();
  }
}
