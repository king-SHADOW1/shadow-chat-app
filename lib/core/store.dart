import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'strings.dart';

/// Central store v4: accounts (username = identity), threads, channels,
/// stories, AI tasks. Local-first; verified badge is OWNER-controlled only.
class ShadowStore extends ChangeNotifier {
  String languageCode = 'ar';
  String themeMode = 'dark'; // dark | light | system
  bool notificationsOn = true;
  bool hidePhone = true;
  bool readReceipts = true;
  bool soundOn = true;
  bool hapticsOn = true;
  String? aiApiKey;
  String aiModel = 'gpt-4o-mini';
  int myPoints = 0;

  final Map<String, AppUser> users = {};
  final List<ChatThread> threads = [];
  final List<Channel> channels = [];
  final List<StoryItem> stories = [];
  final List<AiTask> aiTasks = [];

  String? _sessionUsername;
  bool _loaded = false;
  bool get loaded => _loaded;
  bool get isAr => languageCode == 'ar';
  AppUser? get currentUser => _sessionUsername == null ? null : users[_sessionUsername];
  bool get isOwner => currentUser?.isOwner ?? false;
  bool get isLoggedIn => currentUser != null && _sessionUsername != null;
  Strings get strings => Strings(languageCode);

  ThemeMode get materialThemeMode => switch (themeMode) {
        'light' => ThemeMode.light,
        'system' => ThemeMode.system,
        _ => ThemeMode.dark,
      };

  String hashPassword(String password) => sha256.convert(utf8.encode('shadow::$password')).toString();

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    languageCode = prefs.getString('lang') ?? 'ar';
    themeMode = prefs.getString('theme') ?? 'dark';
    notificationsOn = prefs.getBool('notifications') ?? true;
    hidePhone = prefs.getBool('hidePhone') ?? true;
    readReceipts = prefs.getBool('readReceipts') ?? true;
    soundOn = prefs.getBool('soundOn') ?? true;
    hapticsOn = prefs.getBool('hapticsOn') ?? true;
    aiApiKey = prefs.getString('aiApiKey');
    aiModel = prefs.getString('aiModel') ?? 'gpt-4o-mini';
    myPoints = prefs.getInt('myPoints') ?? 0;
    _sessionUsername = prefs.getString('sessionUser');

    void loadList(String key, void Function(Map<String, dynamic>) add) {
      final raw = prefs.getString(key);
      if (raw == null) return;
      try {
        for (final e in jsonDecode(raw) as List) {
          add(Map<String, dynamic>.from(e as Map));
        }
      } catch (_) {}
    }

    loadList('users', (j) { final u = AppUser.fromJson(j); users[u.username] = u; });
    loadList('threads', (j) => threads.add(ChatThread.fromJson(j)));
    loadList('channels', (j) => channels.add(Channel.fromJson(j)));
    loadList('stories', (j) => stories.add(StoryItem.fromJson(j)));
    loadList('aiTasks', (j) => aiTasks.add(AiTask.fromJson(j)));

    if (_sessionUsername != null && !users.containsKey(_sessionUsername)) {
      _sessionUsername = null;
    }
    _seedDemoData(onlyMissing: users.isNotEmpty);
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
    await prefs.setBool('soundOn', soundOn);
    await prefs.setBool('hapticsOn', hapticsOn);
    if (aiApiKey != null) { await prefs.setString('aiApiKey', aiApiKey!); } else { await prefs.remove('aiApiKey'); }
    await prefs.setString('aiModel', aiModel);
    await prefs.setInt('myPoints', myPoints);
    if (_sessionUsername != null) { await prefs.setString('sessionUser', _sessionUsername!); } else { await prefs.remove('sessionUser'); }
    await prefs.setString('users', jsonEncode(users.values.map((u) => u.toJson()).toList()));
    await prefs.setString('threads', jsonEncode(threads.map((t) => t.toJson()).toList()));
    await prefs.setString('channels', jsonEncode(channels.map((c) => c.toJson()).toList()));
    await prefs.setString('stories', jsonEncode(stories.map((s) => s.toJson()).toList()));
    await prefs.setString('aiTasks', jsonEncode(aiTasks.map((t) => t.toJson()).toList()));
  }

  Future<void> saveNow() async { await _save(); notifyListeners(); }

  void _seedDemoData({bool onlyMissing = false}) {
    void put(AppUser u) { if (!onlyMissing || !users.containsKey(u.username)) users[u.username] = u; }
    put(AppUser(username: 'ahmed_m', displayName: 'أحمد محمود', bio: 'مصمم واجهات', verified: true, isDemo: true, profileViews: 1280));
    put(AppUser(username: 'sara_design', displayName: 'سارة خالد', bio: 'مصممة جرافيك • هوية بصرية', isDemo: true, profileViews: 842));
    put(AppUser(username: 'karim_dev', displayName: 'كريم سامي', bio: 'مطور Flutter', isDemo: true, profileViews: 2310));
    put(AppUser(username: 'nour_h', displayName: 'نور الهدى', bio: 'كاتبة ومترجمة', isDemo: true, profileViews: 519));
    put(AppUser(username: 'omar_f', displayName: 'عمر فاروق', bio: 'مهندس صوت', isDemo: true, profileViews: 330));
    put(AppUser(username: 'layla_k', displayName: 'ليلى كمال', bio: 'مدربة لياقة', isDemo: true, profileViews: 2044));

    if (threads.isEmpty && !onlyMissing) {
      final now = DateTime.now();
      ChatThread direct(String un, String title, bool online, String lastSeen, bool verified, List<ChatMessage> msgs) =>
          ChatThread(id: 't_$un', kind: 'direct', title: title, username: un, isOnline: online, lastSeenLabel: lastSeen, verified: verified, messages: msgs);
      ChatMessage m(String id, String su, String sn, String text, int minsAgo) =>
          ChatMessage(id: id, senderUsername: su, senderName: sn, text: text, time: now.subtract(Duration(minutes: minsAgo)));
      threads.addAll([
        direct('ahmed_m', 'أحمد محمود', true, '', true, [
          m('m1', 'ahmed_m', 'أحمد محمود', 'أهلاً! شفت التصميم الجديد؟', 65),
          m('m2', 'ahmed_m', 'أحمد محمود', 'الزجاجي بقى أخف بكتير من النسخ اللي فاتت', 64),
        ]),
        direct('sara_design', 'سارة خالد', false, 'آخر ظهور اليوم ٩:٤٠ ص', false, [
          m('m3', 'sara_design', 'سارة خالد', 'بعتّلك ملفات الهوية النهاردة', 300),
        ]),
        direct('karim_dev', 'كريم سامي', true, '', false, [
          m('m4', 'karim_dev', 'كريم سامي', 'الشغل على النسخة الجديدة شغال تمام', 12),
        ]),
        ChatThread(
          id: 't_group', kind: 'group', title: 'فريق Shadow',
          username: 'group_shadow', subtitle: '٥ أعضاء',
          memberUsernames: ['ahmed_m', 'sara_design', 'karim_dev', 'nour_h', 'omar_f'],
          messages: [
            m('g1', 'nour_h', 'نور الهدى', 'الاجتماع بكرة الساعة ١٠', 1440),
            m('g2', 'omar_f', 'عمر فاروق', 'تمام، هجهز التسجيلات', 1400),
          ],
        ),
      ]);
      threads[0].unread = 2;
    }
    if (channels.isEmpty && !onlyMissing) {
      channels.addAll([
        Channel(
          id: 'c1', name: 'Shadow الرسمية', username: 'shadow_official',
          description: 'أخبار وتحديثات Shadow Chat أول بأول', ownerUsername: 'king_shadow1',
          verified: true, subscribers: 128400, subscribed: false,
          posts: [
            ChannelPost(id: 'p1', text: 'إطلاق النسخة الزجاجية الجديدة من Shadow Chat — أخف وأسرع وأجمل. جرّبها وقولنا رأيك!', time: DateTime.now().subtract(const Duration(hours: 3)), views: 45200),
            ChannelPost(id: 'p2', text: 'مسابقة الأسبوع: استطلاع رأي قصير واربح نقاط. التفاصيل في المنشور المثبت.', time: DateTime.now().subtract(const Duration(days: 1)), views: 31800),
          ],
        ),
        Channel(
          id: 'c2', name: 'أخبار التقنية', username: 'tech_news_ar',
          description: 'آخر أخبار التكنولوجيا بالعربية', ownerUsername: 'karim_dev',
          verified: false, subscribers: 86200, subscribed: true,
          posts: [
            ChannelPost(id: 'p3', text: 'أحدث أدوات الذكاء الاصطناعي لهذا الأسبوع وصلت.', time: DateTime.now().subtract(const Duration(hours: 8)), views: 12400),
          ],
        ),
      ]);
    }
    if (stories.isEmpty && !onlyMissing) {
      final now = DateTime.now();
      stories.addAll([
        StoryItem(id: 's1', ownerUsername: 'ahmed_m', ownerName: 'أحمد محمود', text: 'يوم جديد في الاستوديو ✨', time: now.subtract(const Duration(hours: 2))),
        StoryItem(id: 's2', ownerUsername: 'sara_design', ownerName: 'سارة خالد', text: 'معرض الهوية البصرية الجديد', time: now.subtract(const Duration(hours: 5))),
        StoryItem(id: 's3', ownerUsername: 'karim_dev', ownerName: 'كريم سامي', text: 'بناء النسخة الجديدة انتهى تقريبًا 🚀', time: now.subtract(const Duration(hours: 9))),
      ]);
    }
  }

  // ---- auth ----
  String? validateUsername(String raw) {
    final u = normalizeUsername(raw);
    if (u.length < 3) return 'username_invalid';
    if (!RegExp(r'^[a-z0-9_.]+$').hasMatch(u)) return 'username_invalid';
    return null;
  }

  bool usernameExists(String raw) => users.containsKey(normalizeUsername(raw));

  String? register({required String username, required String password, required String displayName, String bio = '', String status = 'available', String? avatarPath}) {
    final u = normalizeUsername(username);
    final err = validateUsername(u);
    if (err != null) return err;
    if (users.containsKey(u)) return 'username_taken';
    if (password.length < 6) return 'password_short';
    if (displayName.trim().isEmpty) return 'name_required';
    users[u] = AppUser(
      username: u, displayName: displayName.trim(), passwordHash: hashPassword(password),
      bio: bio.trim(), status: status, avatarPath: avatarPath,
      verified: u == 'king_shadow1',
    );
    _sessionUsername = u;
    _save();
    notifyListeners();
    return null;
  }

  String? login({required String username, required String password}) {
    final u = normalizeUsername(username);
    final user = users[u];
    if (user == null || user.passwordHash.isEmpty) return 'account_not_found';
    if (user.passwordHash != hashPassword(password)) return 'password_wrong';
    _sessionUsername = u;
    _save();
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    _sessionUsername = null;
    await _save();
    notifyListeners();
  }

  Future<void> updateProfile({String? displayName, String? bio, String? status, String? avatarPath, bool clearAvatar = false}) async {
    final me = currentUser;
    if (me == null) return;
    if (displayName != null) me.displayName = displayName;
    if (bio != null) me.bio = bio;
    if (status != null) me.status = status;
    if (clearAvatar) me.avatarPath = null;
    if (avatarPath != null) me.avatarPath = avatarPath;
    await _save();
    notifyListeners();
  }

  Future<void> viewProfile(String username) async {
    final u = users[username];
    if (u == null || u.username == _sessionUsername) return;
    u.profileViews += 1;
    await _save();
    notifyListeners();
  }

  // ---- settings ----
  Future<void> setLanguage(String code) async { languageCode = code; await _save(); notifyListeners(); }
  Future<void> setThemeMode(String mode) async { themeMode = mode; await _save(); notifyListeners(); }
  Future<void> setNotifications(bool v) async { notificationsOn = v; await _save(); notifyListeners(); }
  Future<void> setHidePhone(bool v) async { hidePhone = v; await _save(); notifyListeners(); }
  Future<void> setReadReceipts(bool v) async { readReceipts = v; await _save(); notifyListeners(); }
  Future<void> setSound(bool v) async { soundOn = v; await _save(); notifyListeners(); }
  Future<void> setHaptics(bool v) async { hapticsOn = v; await _save(); notifyListeners(); }
  Future<void> saveAiSettings(String? key, String model) async {
    aiApiKey = (key != null && key.trim().isNotEmpty) ? key.trim() : null;
    aiModel = model.trim().isEmpty ? 'gpt-4o-mini' : model.trim();
    await _save();
    notifyListeners();
  }

  // ---- owner verification (manual only) ----
  Future<void> setUserVerified(String username, bool value) async {
    if (!isOwner) return;
    final u = users[username];
    if (u == null || u.isOwner) return;
    u.verified = value;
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

  // ---- threads ----
  ChatThread? threadById(String id) {
    for (final t in threads) { if (t.id == id) return t; }
    return null;
  }

  ChatThread? directThreadWith(String username) {
    final u = normalizeUsername(username);
    for (final t in threads) { if (t.kind == 'direct' && t.username == u) return t; }
    return null;
  }

  ChatThread getOrCreateDirect(String username) {
    final existing = directThreadWith(username);
    if (existing != null) return existing;
    final u = users[normalizeUsername(username)];
    final t = ChatThread(
      id: 't_${normalizeUsername(username)}', kind: 'direct',
      title: u?.displayName ?? username, username: normalizeUsername(username),
      verified: u?.verified ?? false,
    );
    threads.insert(0, t);
    _save();
    notifyListeners();
    return t;
  }

  ChatThread createGroup({required String name, required List<String> members}) {
    final me = currentUser;
    final t = ChatThread(
      id: 'g_${DateTime.now().millisecondsSinceEpoch}',
      kind: 'group', title: name.trim(), username: 'group_${DateTime.now().millisecondsSinceEpoch}',
      subtitle: '${members.length + 1} ${strings.t('members')}',
      memberUsernames: [if (me != null) me.username, ...members.map(normalizeUsername)],
    );
    threads.insert(0, t);
    _save();
    notifyListeners();
    return t;
  }

  Future<void> sendMessage(String threadId, String text, {
    String? attachmentName, String? attachmentKind, String? attachmentPath,
    String? replyToText, String? replyToSender,
    bool forwarded = false, String? forwardedFrom, String? locationName,
  }) async {
    final t = threadById(threadId);
    final me = currentUser;
    if (t == null || me == null) return;
    final msg = ChatMessage(
      id: 'm_${DateTime.now().millisecondsSinceEpoch}_${math.Random().nextInt(9999)}',
      senderUsername: me.username, senderName: me.displayName,
      text: text, time: DateTime.now(),
      attachmentName: attachmentName, attachmentKind: attachmentKind, attachmentPath: attachmentPath,
      replyToText: replyToText, replyToSender: replyToSender,
      forwarded: forwarded, forwardedFrom: forwardedFrom, locationName: locationName,
      disappearing: t.disappearHours > 0,
    );
    t.messages.add(msg);
    await _save();
    notifyListeners();

    if (t.kind != 'ai' && !t.blocked) {
      t.typing = true;
      notifyListeners();
      Future.delayed(const Duration(seconds: 2), () async {
        t.typing = false;
        if (!threads.contains(t)) return;
        final replies = isAr
            ? ['تمام، وصلتني رسالتك 👍', 'أهلاً بيك! شكراً لتواصلك.', 'ممتاز، هرد عليك بالتفصيل دلوقتي.', 'تمام اتفقنا ✅']
            : ['Got it, thanks! 👍', 'Hello! Great to hear from you.', 'Perfect, I will reply in detail.', 'Agreed ✅'];
        t.messages.add(ChatMessage(
          id: 'r_${DateTime.now().millisecondsSinceEpoch}',
          senderUsername: t.kind == 'group' ? 'karim_dev' : t.username,
          senderName: t.kind == 'group' ? 'كريم سامي' : t.title,
          text: replies[math.Random().nextInt(replies.length)],
          time: DateTime.now(),
        ));
        if (t.muted == false) t.unread += 1;
        await _save();
        notifyListeners();
      });
    }
  }

  Future<void> sendPoll(String threadId, String question, List<PollOption> options, {bool multiple = false, String? quizCorrect, int? quizDeadlineSec, int? quizPoints}) async {
    final t = threadById(threadId);
    final me = currentUser;
    if (t == null || me == null) return;
    t.messages.add(ChatMessage(
      id: 'poll_${DateTime.now().millisecondsSinceEpoch}',
      senderUsername: me.username, senderName: me.displayName, text: '',
      time: DateTime.now(), pollQuestion: question, pollOptions: options,
      pollMultiple: multiple, quizCorrect: quizCorrect,
      quizDeadlineSec: quizDeadlineSec, quizPoints: quizPoints,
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
        if (m.pollMultiple) {
          opt.votedByMe = !opt.votedByMe;
          opt.votes += opt.votedByMe ? 1 : -1;
          if (opt.votes < 0) opt.votes = 0;
        } else if (opt.votedByMe) {
          opt.votedByMe = false;
          opt.votes = (opt.votes - 1).clamp(0, 1 << 30);
        } else {
          for (final o in m.pollOptions) {
            if (o.votedByMe) { o.votedByMe = false; o.votes = (o.votes - 1).clamp(0, 1 << 30); }
          }
          opt.votedByMe = true;
          opt.votes += 1;
        }
        // quiz scoring
        if (m.isQuiz && opt.votedByMe && opt.text == m.quizCorrect) {
          myPoints += (m.quizPoints ?? 10);
        }
        break;
      }
    }
    await _save();
    notifyListeners();
  }

  Future<void> editMessage(String threadId, String messageId, String newText) async {
    final t = threadById(threadId);
    if (t == null) return;
    for (final m in t.messages) { if (m.id == messageId) { m.text = newText; m.edited = true; break; } }
    await _save(); notifyListeners();
  }

  Future<void> deleteMessage(String threadId, String messageId) async {
    final t = threadById(threadId);
    if (t == null) return;
    t.messages.removeWhere((m) => m.id == messageId);
    if (t.pinnedMessageId == messageId) t.pinnedMessageId = null;
    await _save(); notifyListeners();
  }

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
    await _save(); notifyListeners();
  }

  Future<void> toggleStar(String threadId, String messageId) async {
    final t = threadById(threadId);
    if (t == null) return;
    for (final m in t.messages) { if (m.id == messageId) { m.starred = !m.starred; break; } }
    await _save(); notifyListeners();
  }

  List<ChatMessage> starredMessages() {
    final out = <ChatMessage>[];
    for (final t in threads) { for (final m in t.messages) { if (m.starred) out.add(m); } }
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
      senderUsername: me.username, senderName: me.displayName,
      text: src.text, time: DateTime.now(),
      attachmentName: src.attachmentName, attachmentKind: src.attachmentKind, attachmentPath: src.attachmentPath,
      forwarded: true, forwardedFrom: src.senderName,
      pollQuestion: src.pollQuestion,
      pollOptions: src.pollOptions.map((o) => PollOption(text: o.text, votes: o.votes)).toList(),
      pollMultiple: src.pollMultiple,
    ));
    await _save(); notifyListeners();
  }

  Future<void> pinMessage(String threadId, String messageId) async {
    final t = threadById(threadId);
    if (t == null) return;
    t.pinnedMessageId = t.pinnedMessageId == messageId ? null : messageId;
    await _save(); notifyListeners();
  }

  Future<void> togglePin(String threadId) async {
    final t = threadById(threadId); if (t == null) return;
    t.pinned = !t.pinned; await _save(); notifyListeners();
  }

  Future<void> toggleMute(String threadId) async {
    final t = threadById(threadId); if (t == null) return;
    t.muted = !t.muted; await _save(); notifyListeners();
  }

  Future<void> toggleBlock(String threadId) async {
    final t = threadById(threadId); if (t == null) return;
    t.blocked = !t.blocked; await _save(); notifyListeners();
  }

  Future<void> clearThread(String threadId) async {
    final t = threadById(threadId); if (t == null) return;
    t.messages.clear(); t.unread = 0; t.pinnedMessageId = null;
    await _save(); notifyListeners();
  }

  Future<void> markRead(String threadId) async {
    final t = threadById(threadId);
    if (t == null) return;
    final me = currentUser?.username;
    var changed = false;
    if (t.unread != 0) { t.unread = 0; changed = true; }
    if (me != null) {
      for (final m in t.messages) {
        if (m.senderUsername == me && m.status == 'sent') { m.status = 'delivered'; changed = true; }
      }
    }
    if (!changed) return;
    await _save(); notifyListeners();
  }

  Future<void> setDisappear(String threadId, int hours) async {
    final t = threadById(threadId); if (t == null) return;
    t.disappearHours = hours;
    if (hours > 0) {
      final cutoff = DateTime.now().subtract(Duration(hours: hours));
      t.messages.removeWhere((m) => m.time.isBefore(cutoff));
    }
    await _save(); notifyListeners();
  }

  void setTyping(String threadId, bool v) {
    final t = threadById(threadId);
    if (t == null || t.typing == v) return;
    t.typing = v; notifyListeners();
  }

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

  List<ChatMessage> searchInThread(String threadId, String query) {
    final q = query.trim().toLowerCase();
    final t = threadById(threadId);
    if (t == null || q.isEmpty) return const [];
    return t.messages.where((m) => m.text.toLowerCase().contains(q)).toList();
  }

  // ---- channels ----
  Channel createChannel({required String name, required String username, String description = ''}) {
    final me = currentUser;
    final ch = Channel(
      id: 'c_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(), username: normalizeUsername(username),
      description: description.trim(), ownerUsername: me?.username ?? '',
      subscribers: 1, subscribed: true,
    );
    channels.insert(0, ch);
    _save(); notifyListeners();
    return ch;
  }

  Future<void> toggleSubscribe(String channelId) async {
    final ch = channels.where((c) => c.id == channelId).firstOrNull;
    if (ch == null) return;
    ch.subscribed = !ch.subscribed;
    ch.subscribers += ch.subscribed ? 1 : -1;
    if (ch.subscribers < 0) ch.subscribers = 0;
    await _save(); notifyListeners();
  }

  Future<void> toggleChannelMute(String channelId) async {
    final ch = channels.where((c) => c.id == channelId).firstOrNull;
    if (ch == null) return;
    ch.muted = !ch.muted;
    await _save(); notifyListeners();
  }

  Future<void> addChannelPost(String channelId, String text, {String? attachmentPath, String? attachmentKind, String? attachmentName}) async {
    final ch = channels.where((c) => c.id == channelId).firstOrNull;
    if (ch == null) return;
    if (text.trim().isEmpty && attachmentPath == null) return;
    ch.posts.insert(0, ChannelPost(
      id: 'p_${DateTime.now().millisecondsSinceEpoch}',
      text: text.trim(), time: DateTime.now(), views: 0,
      attachmentName: attachmentName, attachmentKind: attachmentKind, attachmentPath: attachmentPath,
    ));
    await _save(); notifyListeners();
  }

  Future<void> reactToPost(String channelId, String postId, String emoji) async {
    final ch = channels.where((c) => c.id == channelId).firstOrNull;
    final me = currentUser;
    if (ch == null || me == null) return;
    for (final p in ch.posts) {
      if (p.id == postId) {
        if (p.reactions[me.username] == emoji) { p.reactions.remove(me.username); } else { p.reactions[me.username] = emoji; }
        break;
      }
    }
    await _save(); notifyListeners();
  }

  Future<void> incrementPostViews(String channelId) async {
    final ch = channels.where((c) => c.id == channelId).firstOrNull;
    if (ch == null) return;
    for (final p in ch.posts) { p.views += 1; }
    await _save(); notifyListeners();
  }

  // ---- stories ----
  Future<void> addStory({String? text, String? imagePath}) async {
    final me = currentUser;
    if (me == null) return;
    stories.insert(0, StoryItem(
      id: 's_${DateTime.now().millisecondsSinceEpoch}',
      ownerUsername: me.username, ownerName: me.displayName,
      text: text, imagePath: imagePath, time: DateTime.now(),
    ));
    await _save(); notifyListeners();
  }

  Future<void> viewStory(String storyId) async {
    final me = currentUser;
    if (me == null) return;
    for (final s in stories) {
      if (s.id == storyId && !s.viewers.contains(me.username)) {
        s.viewers = [...s.viewers, me.username];
        break;
      }
    }
    await _save(); notifyListeners();
  }

  List<StoryItem> get activeStories => stories.where((s) => !s.isExpired).toList();

  // ---- AI tasks ----
  Future<void> addAiTask(String text) async {
    aiTasks.insert(0, AiTask(id: 't_${DateTime.now().millisecondsSinceEpoch}', text: text.trim(), createdAt: DateTime.now()));
    await _save(); notifyListeners();
  }

  Future<void> toggleAiTask(String id) async {
    for (final t in aiTasks) { if (t.id == id) { t.done = !t.done; break; } }
    await _save(); notifyListeners();
  }

  Future<void> deleteAiTask(String id) async {
    aiTasks.removeWhere((t) => t.id == id);
    await _save(); notifyListeners();
  }
}
