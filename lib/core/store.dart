import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'firebase_service.dart';
import 'models.dart';
import 'strings.dart';

/// Central store v5 — WhatsApp/Telegram hybrid.
/// Local-first (SharedPreferences) with optional Firebase sync.
/// No fake demo users: chats start empty, contacts are real accounts.
class ShadowStore extends ChangeNotifier {
  String languageCode = 'ar';
  String themeMode = 'dark'; // dark | light | system
  bool notificationsOn = true;
  bool hidePhone = true;
  bool readReceipts = true;
  bool soundOn = true;
  bool hapticsOn = true;
  bool shareLocation = false;
  String? aiApiKey;
  String aiModel = 'gpt-4o-mini';
  int myPoints = 0;

  final Map<String, AppUser> users = {}; // keyed by uid (or username in local mode)
  final List<ChatThread> threads = [];
  final List<Channel> channels = [];
  final List<StoryItem> stories = [];
  final List<AiTask> aiTasks = [];

  /// Per-user chat preferences keyed by uid: {uid: {threadId: {pinned, muted, archived}}}
  final Map<String, Map<String, Map<String, bool>>> _prefs = {};

  String? _sessionUsername;
  String? _sessionUid;
  bool _loaded = false;
  bool firebaseEnabled = false;

  final Map<String, StreamSubscription> _subs = {};

  bool get loaded => _loaded;
  bool get isAr => languageCode == 'ar';
  AppUser? get currentUser {
    if (_sessionUid != null && users.containsKey(_sessionUid)) return users[_sessionUid];
    if (_sessionUsername != null) return userByUsername(_sessionUsername!);
    return null;
  }

  String get myUid => currentUser?.id ?? _sessionUid ?? _sessionUsername ?? '';
  String get myUsername => currentUser?.username ?? _sessionUsername ?? '';
  bool get isOwner => currentUser?.isOwner ?? false;
  bool get isLoggedIn => currentUser != null && (myUid.isNotEmpty);
  Strings get strings => Strings(languageCode);

  ThemeMode get materialThemeMode => switch (themeMode) {
        'light' => ThemeMode.light,
        'system' => ThemeMode.system,
        _ => ThemeMode.dark,
      };

  String hashPassword(String password) => sha256.convert(utf8.encode('shadow::$password')).toString();

  AppUser? userById(String uid) => users[uid];
  AppUser? userByUsername(String username) {
    final u = normalizeUsername(username);
    for (final x in users.values) {
      if (x.username == u) return x;
    }
    return null;
  }

  // ---------------- load / save ----------------
  Future<void> load() async {
    firebaseEnabled = DefaultFirebaseOptions.isFirebaseConfigured;
    final prefs = await SharedPreferences.getInstance();
    languageCode = prefs.getString('lang') ?? 'ar';
    themeMode = prefs.getString('theme') ?? 'dark';
    notificationsOn = prefs.getBool('notifications') ?? true;
    hidePhone = prefs.getBool('hidePhone') ?? true;
    readReceipts = prefs.getBool('readReceipts') ?? true;
    soundOn = prefs.getBool('soundOn') ?? true;
    hapticsOn = prefs.getBool('hapticsOn') ?? true;
    shareLocation = prefs.getBool('shareLocation') ?? false;
    aiApiKey = prefs.getString('aiApiKey');
    aiModel = prefs.getString('aiModel') ?? 'gpt-4o-mini';
    myPoints = prefs.getInt('myPoints') ?? 0;
    _sessionUsername = prefs.getString('sessionUser');
    _sessionUid = prefs.getString('sessionUid');

    void loadList(String key, void Function(Map<String, dynamic>) add) {
      final raw = prefs.getString(key);
      if (raw == null) return;
      try {
        for (final e in jsonDecode(raw) as List) {
          add(Map<String, dynamic>.from(e as Map));
        }
      } catch (_) {}
    }

    loadList('users', (j) { final u = AppUser.fromJson(j); users[u.id.isEmpty ? u.username : u.id] = u; });
    loadList('threads', (j) => threads.add(ChatThread.fromJson(j)));
    loadList('channels', (j) => channels.add(Channel.fromJson(j)));
    loadList('stories', (j) => stories.add(StoryItem.fromJson(j)));
    loadList('aiTasks', (j) => aiTasks.add(AiTask.fromJson(j)));

    final rawPrefs = prefs.getString('chatPrefs');
    if (rawPrefs != null) {
      try {
        final decoded = jsonDecode(rawPrefs) as Map<String, dynamic>;
        decoded.forEach((uid, v) {
          final m = <String, Map<String, bool>>{};
          (v as Map).forEach((tid, p) {
            final pm = <String, bool>{};
            (p as Map).forEach((k, val) => pm[k.toString()] = val == true);
            m[tid.toString()] = pm;
          });
          _prefs[uid] = m;
        });
      } catch (_) {}
    }

    if (_sessionUsername != null && userByUsername(_sessionUsername!) == null && _sessionUid == null) {
      _sessionUsername = null;
    }
    // Clean start: NO seeded demo users/chats/stories.
    _pruneExpired();
    _loaded = true;
    notifyListeners();
    if (firebaseEnabled && isLoggedIn) {
      unawaited(_startFirebaseSync());
    }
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
    await prefs.setBool('shareLocation', shareLocation);
    if (aiApiKey != null) { await prefs.setString('aiApiKey', aiApiKey!); } else { await prefs.remove('aiApiKey'); }
    await prefs.setString('aiModel', aiModel);
    await prefs.setInt('myPoints', myPoints);
    if (_sessionUsername != null) { await prefs.setString('sessionUser', _sessionUsername!); } else { await prefs.remove('sessionUser'); }
    if (_sessionUid != null) { await prefs.setString('sessionUid', _sessionUid!); } else { await prefs.remove('sessionUid'); }
    await prefs.setString('users', jsonEncode(users.values.map((u) => u.toJson()).toList()));
    await prefs.setString('threads', jsonEncode(threads.map((t) => t.toJson()).toList()));
    await prefs.setString('channels', jsonEncode(channels.map((c) => c.toJson()).toList()));
    await prefs.setString('stories', jsonEncode(stories.map((s) => s.toJson()).toList()));
    await prefs.setString('aiTasks', jsonEncode(aiTasks.map((t) => t.toJson()).toList()));
    await prefs.setString('chatPrefs', jsonEncode(_prefs));
  }

  Future<void> saveNow() async { await _save(); notifyListeners(); }

  void _pruneExpired() {
    for (final t in threads) {
      t.messages.removeWhere((m) => m.isExpired);
    }
    stories.removeWhere((s) => s.isExpired);
  }

  // ---------------- Firebase sync ----------------
  Future<void> _startFirebaseSync() async {
    final fb = FirebaseService.instance;
    if (!fb.isSignedIn) return;
    try {
      await fb.registerPushToken();
      final me = currentUser;
      if (me != null) await fb.upsertUser(me);

      _subs['users']?.cancel();
      _subs['users'] = fb.watchUsers().listen((list) {
        for (final u in list) {
          users[u.id] = u;
        }
        // refresh thread titles/avatars from user docs
        for (final t in threads) {
          if (t.kind == 'direct' && t.otherUid != null) {
            final peer = users[t.otherUid];
            if (peer != null) {
              t.title = peer.displayName;
              t.avatarUrl = peer.avatarUrl;
              t.verified = peer.verified;
              t.isOnline = peer.isOnline;
            }
          }
        }
        notifyListeners();
      });

      _subs['chats']?.cancel();
      _subs['chats'] = fb.watchMyChats(myUid).listen((rows) {
        // Lightweight merge: ensure threads exist; messages sync per-open-thread.
        for (final r in rows) {
          final id = r['id'] as String;
          if (threadById(id) == null) {
            threads.add(ChatThread(
              id: id,
              kind: r['kind'] as String? ?? 'direct',
              title: r['title'] as String? ?? '',
              username: '',
              memberUids: ((r['members'] as List?) ?? []).map((e) => e.toString()).toList(),
            ));
          }
        }
        notifyListeners();
      });

      _subs['channels']?.cancel();
      _subs['channels'] = fb.watchChannels().listen((list) {
        channels
          ..clear()
          ..addAll(list.map((c) {
            final mine = c.ownerUid == myUid;
            c.subscribed = c.subscribed || mine;
            return c;
          }));
        notifyListeners();
      });

      _subs['stories']?.cancel();
      _subs['stories'] = fb.watchStories().listen((list) {
        stories
          ..clear()
          ..addAll(list.where((s) => !s.isExpired));
        notifyListeners();
      });
    } catch (_) {}
  }

  void subscribeMessages(String threadId) {
    if (!firebaseEnabled) return;
    final fb = FirebaseService.instance;
    if (!fb.isSignedIn) return;
    _subs['msgs_$threadId']?.cancel();
    _subs['msgs_$threadId'] = fb.watchMessages(threadId).listen((msgs) {
      final t = threadById(threadId);
      if (t == null) return;
      t.messages
        ..clear()
        ..addAll(msgs.where((m) => !m.isExpired));
      notifyListeners();
    });
  }

  // ---------------- auth ----------------
  String? validateUsername(String raw) {
    final u = normalizeUsername(raw);
    if (u.length < 3) return 'username_invalid';
    if (!RegExp(r'^[a-z0-9_.]+$').hasMatch(u)) return 'username_invalid';
    return null;
  }

  bool usernameExists(String raw) => userByUsername(raw) != null;

  Future<String?> register({required String username, required String password, required String displayName, String bio = '', String status = 'available', String? avatarPath}) async {
    final u = normalizeUsername(username);
    final err = validateUsername(u);
    if (err != null) return err;
    if (password.length < 6) return 'password_short';
    if (displayName.trim().isEmpty) return 'name_required';

    if (firebaseEnabled) {
      try {
        final taken = await FirebaseService.instance.fetchUserByUsername(u);
        if (taken != null) return 'username_taken';
        final cred = await FirebaseService.instance.register(u, password);
        final user = AppUser(
          id: cred.user!.uid, username: u, displayName: displayName.trim(),
          bio: bio.trim(), status: status, avatarPath: avatarPath,
          verified: u == 'king_shadow1',
        );
        users[user.id] = user;
        _sessionUid = user.id;
        _sessionUsername = u;
        await FirebaseService.instance.upsertUser(user);
        await _save();
        notifyListeners();
        unawaited(_startFirebaseSync());
        return null;
      } catch (e) {
        final s = e.toString();
        if (s.contains('email-already-in-use')) return 'username_taken';
        if (s.contains('weak-password')) return 'password_short';
        return 'network_error';
      }
    }

    // Local mode
    if (users.values.any((x) => x.username == u)) return 'username_taken';
    final user = AppUser(
      username: u, displayName: displayName.trim(), passwordHash: hashPassword(password),
      bio: bio.trim(), status: status, avatarPath: avatarPath,
      verified: u == 'king_shadow1',
    );
    users[user.id] = user;
    _sessionUid = user.id;
    _sessionUsername = u;
    await _save();
    notifyListeners();
    return null;
  }

  Future<String?> login({required String username, required String password}) async {
    final u = normalizeUsername(username);
    if (firebaseEnabled) {
      try {
        final cred = await FirebaseService.instance.login(u, password);
        var user = users[cred.user!.uid];
        user ??= await FirebaseService.instance.fetchUserByUsername(u);
        if (user == null) {
          user = AppUser(id: cred.user!.uid, username: u, displayName: u);
        }
        users[user.id] = user;
        _sessionUid = user.id;
        _sessionUsername = u;
        await _save();
        notifyListeners();
        unawaited(_startFirebaseSync());
        return null;
      } catch (e) {
        final s = e.toString();
        if (s.contains('user-not-found')) return 'account_not_found';
        if (s.contains('wrong-password') || s.contains('invalid-credential')) return 'password_wrong';
        return 'network_error';
      }
    }
    final user = userByUsername(u);
    if (user == null || user.passwordHash.isEmpty) return 'account_not_found';
    if (user.passwordHash != hashPassword(password)) return 'password_wrong';
    _sessionUid = user.id;
    _sessionUsername = u;
    await _save();
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    for (final s in _subs.values) {
      await s.cancel();
    }
    _subs.clear();
    if (firebaseEnabled) {
      try { await FirebaseService.instance.setPresence(online: false); } catch (_) {}
      try { await FirebaseService.instance.signOut(); } catch (_) {}
    }
    _sessionUsername = null;
    _sessionUid = null;
    await _save();
    notifyListeners();
  }

  Future<void> updateProfile({String? displayName, String? bio, String? status, String? avatarPath, String? avatarUrl, bool clearAvatar = false}) async {
    final me = currentUser;
    if (me == null) return;
    if (displayName != null) me.displayName = displayName;
    if (bio != null) me.bio = bio;
    if (status != null) me.status = status;
    if (clearAvatar) { me.avatarPath = null; me.avatarUrl = null; }
    if (avatarPath != null) me.avatarPath = avatarPath;
    if (avatarUrl != null) me.avatarUrl = avatarUrl;
    await _save();
    notifyListeners();
    if (firebaseEnabled) {
      try { await FirebaseService.instance.upsertUser(me); } catch (_) {}
    }
  }

  Future<void> viewProfile(String usernameOrUid) async {
    final u = users[usernameOrUid] ?? userByUsername(usernameOrUid);
    if (u == null || u.id == myUid) return;
    u.profileViews += 1;
    await _save();
    notifyListeners();
  }

  // ---------------- settings ----------------
  Future<void> setLanguage(String code) async { languageCode = code; await _save(); notifyListeners(); }
  Future<void> setThemeMode(String mode) async { themeMode = mode; await _save(); notifyListeners(); }
  Future<void> setNotifications(bool v) async { notificationsOn = v; await _save(); notifyListeners(); }
  Future<void> setHidePhone(bool v) async { hidePhone = v; await _save(); notifyListeners(); }
  Future<void> setReadReceipts(bool v) async { readReceipts = v; await _save(); notifyListeners(); }
  Future<void> setSound(bool v) async { soundOn = v; await _save(); notifyListeners(); }
  Future<void> setHaptics(bool v) async { hapticsOn = v; await _save(); notifyListeners(); }
  Future<void> setShareLocation(bool v) async { shareLocation = v; await _save(); notifyListeners(); }
  Future<void> saveAiSettings(String? key, String model) async {
    aiApiKey = (key != null && key.trim().isNotEmpty) ? key.trim() : null;
    aiModel = model.trim().isEmpty ? 'gpt-4o-mini' : model.trim();
    await _save();
    notifyListeners();
  }

  // ---------------- owner verification ----------------
  Future<void> setUserVerified(String uidOrUsername, bool value) async {
    if (!isOwner) return;
    final u = users[uidOrUsername] ?? userByUsername(uidOrUsername);
    if (u == null || u.isOwner) return;
    u.verified = value;
    await _save();
    notifyListeners();
    if (firebaseEnabled) {
      try {
        await FirebaseService.instance.db.collection('users').doc(u.id).set({'verified': value}, SetOptions(merge: true));
      } catch (_) {}
    }
  }

  Future<void> setChannelVerified(String channelId, bool value) async {
    if (!isOwner) return;
    final ch = channels.where((c) => c.id == channelId).firstOrNull;
    if (ch == null) return;
    ch.verified = value;
    await _save();
    notifyListeners();
    if (firebaseEnabled) {
      try {
        await FirebaseService.instance.db.collection('channels').doc(ch.id).set({'verified': value}, SetOptions(merge: true));
      } catch (_) {}
    }
  }

  // ---------------- per-user chat prefs (pin/mute/archive) ----------------
  Map<String, bool> prefOf(String threadId) => _prefs[myUid]?[threadId] ?? const {};
  bool isPinned(String threadId) => prefOf(threadId)['pinned'] ?? false;
  bool isMuted(String threadId) => prefOf(threadId)['muted'] ?? false;
  bool isArchived(String threadId) => prefOf(threadId)['archived'] ?? false;

  Future<void> _setPref(String threadId, String key, bool v) async {
    _prefs.putIfAbsent(myUid, () => {});
    _prefs[myUid]!.putIfAbsent(threadId, () => {});
    _prefs[myUid]![threadId]![key] = v;
    await _save();
    notifyListeners();
  }

  Future<void> togglePin(String threadId) async => _setPref(threadId, 'pinned', !isPinned(threadId));
  Future<void> toggleMute(String threadId) async => _setPref(threadId, 'muted', !isMuted(threadId));
  Future<void> toggleArchive(String threadId) async => _setPref(threadId, 'archived', !isArchived(threadId));

  // ---------------- threads ----------------
  ChatThread? threadById(String id) {
    for (final t in threads) { if (t.id == id) return t; }
    return null;
  }

  ChatThread? directThreadWith(String uidOrUsername) {
    final peer = users[uidOrUsername] ?? userByUsername(uidOrUsername);
    final uid = peer?.id ?? uidOrUsername;
    final uname = peer?.username ?? uidOrUsername;
    for (final t in threads) {
      if (t.kind == 'direct' && (t.otherUid == uid || t.username == uname)) return t;
    }
    return null;
  }

  ChatThread getOrCreateDirect(String uidOrUsername) {
    final existing = directThreadWith(uidOrUsername);
    if (existing != null) return existing;
    final peer = users[uidOrUsername] ?? userByUsername(uidOrUsername);
    final peerUid = peer?.id ?? uidOrUsername;
    final peerName = peer?.username ?? uidOrUsername;
    final id = firebaseEnabled && myUid.isNotEmpty && peerUid.isNotEmpty
        ? directChatId(myUid, peerUid)
        : 't_$peerName';
    final t = ChatThread(
      id: id, kind: 'direct',
      title: peer?.displayName ?? uidOrUsername, username: peerName,
      otherUid: peerUid, avatarUrl: peer?.avatarUrl, avatarPath: peer?.avatarPath,
      verified: peer?.verified ?? false, isOnline: peer?.isOnline ?? false,
      memberUids: [myUid, peerUid],
      lastSeenLabel: '',
    );
    threads.insert(0, t);
    _save();
    notifyListeners();
    if (firebaseEnabled) {
      unawaited(FirebaseService.instance.ensureDirectChat(id, myUid, peerUid, t.title).catchError((_) {}));
      subscribeMessages(id);
    }
    return t;
  }

  ChatThread createGroup({required String name, required List<String> memberUids, String? description, String? avatarPath}) {
    final me = currentUser;
    final members = <String>{if (me != null) me.id, ...memberUids}.toList();
    final names = members.map((id) => users[id]?.username ?? id).toList();
    final t = ChatThread(
      id: 'g_${DateTime.now().millisecondsSinceEpoch}',
      kind: 'group', title: name.trim(), username: 'group_${DateTime.now().millisecondsSinceEpoch}',
      subtitle: '${members.length} ${strings.t('members')}',
      description: description, avatarPath: avatarPath,
      memberUids: members, memberUsernames: names,
      adminUids: [if (me != null) me.id], createdBy: me?.id,
    );
    threads.insert(0, t);
    _save();
    notifyListeners();
    if (firebaseEnabled) {
      unawaited(FirebaseService.instance.ensureGroupChat(t, myUid).catchError((_) {}));
      subscribeMessages(t.id);
    }
    return t;
  }

  Future<void> leaveGroup(String threadId) async {
    final t = threadById(threadId);
    if (t == null) return;
    t.memberUids.remove(myUid);
    threads.remove(t);
    await _save();
    notifyListeners();
  }

  Future<void> addMembers(String threadId, List<String> uids) async {
    final t = threadById(threadId);
    if (t == null) return;
    for (final id in uids) {
      if (!t.memberUids.contains(id)) t.memberUids.add(id);
      final un = users[id]?.username ?? id;
      if (!t.memberUsernames.contains(un)) t.memberUsernames.add(un);
    }
    t.subtitle = '${t.memberUids.length} ${strings.t('members')}';
    await _save();
    notifyListeners();
    if (firebaseEnabled) {
      try {
        await FirebaseService.instance.chatDoc(threadId).set({
          'members': t.memberUids, 'memberUsernames': t.memberUsernames,
        }, SetOptions(merge: true));
      } catch (_) {}
    }
  }

  Future<void> removeMember(String threadId, String uid) async {
    final t = threadById(threadId);
    if (t == null) return;
    t.memberUids.remove(uid);
    t.adminUids.remove(uid);
    final un = users[uid]?.username;
    if (un != null) t.memberUsernames.remove(un);
    t.subtitle = '${t.memberUids.length} ${strings.t('members')}';
    await _save();
    notifyListeners();
    if (firebaseEnabled) {
      try {
        await FirebaseService.instance.chatDoc(threadId).set({
          'members': t.memberUids, 'memberUsernames': t.memberUsernames, 'admins': t.adminUids,
        }, SetOptions(merge: true));
      } catch (_) {}
    }
  }

  Future<void> renameGroup(String threadId, String name) async {
    final t = threadById(threadId);
    if (t == null) return;
    t.title = name.trim();
    await _save();
    notifyListeners();
    if (firebaseEnabled) {
      try { await FirebaseService.instance.chatDoc(threadId).set({'title': t.title}, SetOptions(merge: true)); } catch (_) {}
    }
  }

  // ---------------- messages ----------------
  Future<void> sendMessage(String threadId, String text, {
    String? attachmentName, String? attachmentKind, String? attachmentPath, String? attachmentUrl,
    String? replyToId, String? replyToText, String? replyToSender,
    bool forwarded = false, String? forwardedFrom, String? locationName,
    double? locationLat, double? locationLng,
    int voiceSeconds = 0, List<double>? waveform,
    bool viewedOnce = false,
  }) async {
    final t = threadById(threadId);
    final me = currentUser;
    if (t == null || me == null) return;
    DateTime? expires;
    if (t.disappearHours > 0) {
      expires = DateTime.now().add(Duration(hours: t.disappearHours));
    }
    final msg = ChatMessage(
      id: 'm_${DateTime.now().millisecondsSinceEpoch}_${DateTime.now().microsecond}',
      senderUid: me.id, senderUsername: me.username, senderName: me.displayName,
      text: text, time: DateTime.now(),
      attachmentName: attachmentName, attachmentKind: attachmentKind,
      attachmentPath: attachmentPath, attachmentUrl: attachmentUrl,
      replyToId: replyToId, replyToText: replyToText, replyToSender: replyToSender,
      forwarded: forwarded, forwardedFrom: forwardedFrom,
      locationName: locationName, locationLat: locationLat, locationLng: locationLng,
      voiceSeconds: voiceSeconds, waveform: waveform,
      viewedOnce: viewedOnce,
      disappearing: t.disappearHours > 0, expiresAt: expires,
      status: 'sent',
    );
    t.messages.add(msg);
    await _save();
    notifyListeners();
    if (firebaseEnabled) {
      unawaited(FirebaseService.instance.sendMessage(threadId, msg).catchError((_) {}));
    }
  }

  Future<void> sendPoll(String threadId, String question, List<PollOption> options, {bool multiple = false, String? quizCorrect, int? quizDeadlineSec, int? quizPoints}) async {
    final t = threadById(threadId);
    final me = currentUser;
    if (t == null || me == null) return;
    final msg = ChatMessage(
      id: 'poll_${DateTime.now().millisecondsSinceEpoch}',
      senderUid: me.id, senderUsername: me.username, senderName: me.displayName, text: '',
      time: DateTime.now(), pollQuestion: question, pollOptions: options,
      pollMultiple: multiple, quizCorrect: quizCorrect,
      quizDeadlineSec: quizDeadlineSec, quizPoints: quizPoints,
    );
    t.messages.add(msg);
    await _save();
    notifyListeners();
    if (firebaseEnabled) {
      unawaited(FirebaseService.instance.sendMessage(threadId, msg).catchError((_) {}));
    }
  }

  Future<void> votePoll(String threadId, String messageId, int optionIndex) async {
    final t = threadById(threadId);
    if (t == null) return;
    for (final m in t.messages) {
      if (m.id == messageId && m.isPoll && optionIndex >= 0 && optionIndex < m.pollOptions.length) {
        final opt = m.pollOptions[optionIndex];
        final meId = myUid;
        if (m.pollMultiple) {
          final has = opt.voters.contains(meId);
          if (has) { opt.voters.remove(meId); opt.votes = (opt.votes - 1).clamp(0, 1 << 30); opt.votedByMe = false; }
          else { opt.voters.add(meId); opt.votes += 1; opt.votedByMe = true; }
        } else if (opt.voters.contains(meId)) {
          opt.voters.remove(meId); opt.votes = (opt.votes - 1).clamp(0, 1 << 30); opt.votedByMe = false;
        } else {
          for (final o in m.pollOptions) {
            if (o.voters.remove(meId)) { o.votes = (o.votes - 1).clamp(0, 1 << 30); o.votedByMe = false; }
          }
          opt.voters.add(meId);
          opt.votedByMe = true;
          opt.votes += 1;
        }
        if (m.isQuiz && opt.votedByMe && opt.text == m.quizCorrect) {
          myPoints += (m.quizPoints ?? 10);
        }
        if (firebaseEnabled) {
          unawaited(FirebaseService.instance.updateMessage(threadId, m).catchError((_) {}));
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
    for (final m in t.messages) {
      if (m.id == messageId) {
        m.text = newText;
        m.edited = true;
        if (firebaseEnabled) unawaited(FirebaseService.instance.updateMessage(threadId, m).catchError((_) {}));
        break;
      }
    }
    await _save(); notifyListeners();
  }

  Future<void> deleteMessage(String threadId, String messageId) async {
    final t = threadById(threadId);
    if (t == null) return;
    t.messages.removeWhere((m) => m.id == messageId);
    if (t.pinnedMessageId == messageId) t.pinnedMessageId = null;
    await _save(); notifyListeners();
    if (firebaseEnabled) {
      unawaited(FirebaseService.instance.deleteMessage(threadId, messageId).catchError((_) {}));
    }
  }

  Future<void> toggleReaction(String threadId, String messageId, String emoji) async {
    final t = threadById(threadId);
    if (t == null || myUid.isEmpty) return;
    for (final m in t.messages) {
      if (m.id == messageId) {
        if (m.reactions[myUid] == emoji) {
          m.reactions.remove(myUid);
          if (m.reaction == emoji) m.reaction = null;
        } else {
          m.reactions[myUid] = emoji;
          m.reaction = emoji;
        }
        if (firebaseEnabled) unawaited(FirebaseService.instance.updateMessage(threadId, m).catchError((_) {}));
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
    final copy = ChatMessage(
      id: 'f_${DateTime.now().millisecondsSinceEpoch}_${src.id.hashCode.abs()}',
      senderUid: me.id, senderUsername: me.username, senderName: me.displayName,
      text: src.text, time: DateTime.now(),
      attachmentName: src.attachmentName, attachmentKind: src.attachmentKind,
      attachmentPath: src.attachmentPath, attachmentUrl: src.attachmentUrl,
      voiceSeconds: src.voiceSeconds, waveform: List.from(src.waveform),
      forwarded: true, forwardedFrom: src.senderName,
      locationName: src.locationName, locationLat: src.locationLat, locationLng: src.locationLng,
      pollQuestion: src.pollQuestion,
      pollOptions: src.pollOptions.map((o) => PollOption(text: o.text, votes: o.votes)).toList(),
      pollMultiple: src.pollMultiple,
    );
    to.messages.add(copy);
    await _save(); notifyListeners();
    if (firebaseEnabled) {
      unawaited(FirebaseService.instance.sendMessage(toThreadId, copy).catchError((_) {}));
    }
  }

  Future<void> pinMessage(String threadId, String messageId) async {
    final t = threadById(threadId);
    if (t == null) return;
    t.pinnedMessageId = t.pinnedMessageId == messageId ? null : messageId;
    await _save(); notifyListeners();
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

  /// Marks incoming messages read; own messages advance sent -> delivered -> read
  /// when the peer has readReceipts on. Never marks read for others' privacy
  /// if readReceipts is off (still clears local unread).
  Future<void> markRead(String threadId) async {
    final t = threadById(threadId);
    if (t == null) return;
    final meId = myUid;
    var changed = false;
    if (t.unread != 0) { t.unread = 0; changed = true; }
    for (final m in t.messages) {
      if (m.senderUid != meId && !m.readBy.contains(meId)) {
        m.readBy.add(meId);
        if (m.status == 'sent') m.status = 'delivered';
        changed = true;
        if (firebaseEnabled) unawaited(FirebaseService.instance.updateMessage(threadId, m).catchError((_) {}));
      }
      if (m.senderUid == meId && readReceipts) {
        final peerRead = t.kind == 'direct'
            ? m.readBy.any((id) => id != meId)
            : m.readBy.length > 1;
        if (peerRead && m.status != 'read') { m.status = 'read'; changed = true; }
        else if (m.status == 'sent') { m.status = 'delivered'; changed = true; }
      }
    }
    if (!changed) return;
    await _save(); notifyListeners();
  }

  Future<void> markViewedOnce(String threadId, String messageId) async {
    final t = threadById(threadId);
    if (t == null) return;
    for (final m in t.messages) {
      if (m.id == messageId) {
        m.viewed = true;
        if (firebaseEnabled) unawaited(FirebaseService.instance.updateMessage(threadId, m).catchError((_) {}));
        break;
      }
    }
    await _save(); notifyListeners();
  }

  Future<void> setDisappear(String threadId, int hours) async {
    final t = threadById(threadId); if (t == null) return;
    t.disappearHours = hours;
    if (hours > 0) {
      final cutoff = DateTime.now().subtract(Duration(hours: hours));
      t.messages.removeWhere((m) => m.time.isBefore(cutoff));
      for (final m in t.messages) {
        m.disappearing = true;
        m.expiresAt ??= m.time.add(Duration(hours: hours));
      }
    } else {
      for (final m in t.messages) {
        m.disappearing = false;
        m.expiresAt = null;
      }
    }
    await _save(); notifyListeners();
  }

  /// Enforces disappearing messages + viewed-once cleanup. Call on open.
  Future<void> pruneThread(String threadId) async {
    final t = threadById(threadId);
    if (t == null) return;
    final before = t.messages.length;
    t.messages.removeWhere((m) => m.isExpired);
    if (t.messages.length != before) {
      await _save(); notifyListeners();
    }
  }

  void setTyping(String threadId, bool v) {
    final t = threadById(threadId);
    if (t == null || t.typing == v) return;
    t.typing = v; notifyListeners();
  }

  void setPeerTyping(String threadId, bool v) {
    // Remote typing comes via Firestore typing map in Firebase mode.
    setTyping(threadId, v);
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
    return out.take(80).toList();
  }

  List<ChatMessage> searchInThread(String threadId, String query) {
    final q = query.trim().toLowerCase();
    final t = threadById(threadId);
    if (t == null || q.isEmpty) return const [];
    return t.messages.where((m) => m.text.toLowerCase().contains(q)).toList();
  }

  // ---------------- channels ----------------
  Channel createChannel({required String name, required String username, String description = '', String? avatarPath, String? avatarUrl}) {
    final me = currentUser;
    final ch = Channel(
      id: 'c_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(), username: normalizeUsername(username),
      description: description.trim(), ownerUsername: me?.username ?? '',
      ownerUid: me?.id, avatarPath: avatarPath, avatarUrl: avatarUrl,
      subscribers: 1, subscribed: true,
    );
    channels.insert(0, ch);
    _save(); notifyListeners();
    if (firebaseEnabled) {
      unawaited(FirebaseService.instance.upsertChannel(ch).catchError((_) {}));
    }
    return ch;
  }

  Future<void> toggleSubscribe(String channelId) async {
    final ch = channels.where((c) => c.id == channelId).firstOrNull;
    if (ch == null) return;
    ch.subscribed = !ch.subscribed;
    ch.subscribers += ch.subscribed ? 1 : -1;
    if (ch.subscribers < 0) ch.subscribers = 0;
    await _save(); notifyListeners();
    if (firebaseEnabled) {
      unawaited(FirebaseService.instance.upsertChannel(ch).catchError((_) {}));
    }
  }

  Future<void> toggleChannelMute(String channelId) async {
    final ch = channels.where((c) => c.id == channelId).firstOrNull;
    if (ch == null) return;
    ch.muted = !ch.muted;
    await _save(); notifyListeners();
  }

  Future<void> addChannelPost(String channelId, String text, {String? attachmentPath, String? attachmentUrl, String? attachmentKind, String? attachmentName}) async {
    final ch = channels.where((c) => c.id == channelId).firstOrNull;
    if (ch == null) return;
    if (text.trim().isEmpty && attachmentPath == null && attachmentUrl == null) return;
    final post = ChannelPost(
      id: 'p_${DateTime.now().millisecondsSinceEpoch}',
      text: text.trim(), time: DateTime.now(), views: 0,
      attachmentName: attachmentName, attachmentKind: attachmentKind,
      attachmentPath: attachmentPath, attachmentUrl: attachmentUrl,
    );
    ch.posts.insert(0, post);
    await _save(); notifyListeners();
    if (firebaseEnabled) {
      unawaited(FirebaseService.instance.addChannelPostRemote(channelId, post).catchError((_) {}));
    }
  }

  Future<void> reactToPost(String channelId, String postId, String emoji) async {
    final ch = channels.where((c) => c.id == channelId).firstOrNull;
    if (ch == null || myUid.isEmpty) return;
    for (final p in ch.posts) {
      if (p.id == postId) {
        if (p.reactions[myUid] == emoji) { p.reactions.remove(myUid); } else { p.reactions[myUid] = emoji; }
        break;
      }
    }
    await _save(); notifyListeners();
  }

  /// Called when a post becomes visible (channel detail open) — real counting.
  Future<void> incrementPostViews(String channelId) async {
    final ch = channels.where((c) => c.id == channelId).firstOrNull;
    if (ch == null) return;
    for (final p in ch.posts) { p.views += 1; }
    await _save(); notifyListeners();
  }

  void subscribePosts(String channelId) {
    if (!firebaseEnabled) return;
    final fb = FirebaseService.instance;
    if (!fb.isSignedIn) return;
    _subs['posts_$channelId']?.cancel();
    _subs['posts_$channelId'] = fb.watchPosts(channelId).listen((posts) {
      final ch = channels.where((c) => c.id == channelId).firstOrNull;
      if (ch == null) return;
      ch.posts
        ..clear()
        ..addAll(posts);
      notifyListeners();
    });
  }

  // ---------------- stories ----------------
  Future<void> addStory({String? text, String? imagePath, String? imageUrl}) async {
    final me = currentUser;
    if (me == null) return;
    final s = StoryItem(
      id: 's_${DateTime.now().millisecondsSinceEpoch}',
      ownerUid: me.id, ownerUsername: me.username, ownerName: me.displayName,
      text: text, imagePath: imagePath, imageUrl: imageUrl, time: DateTime.now(),
    );
    stories.insert(0, s);
    await _save(); notifyListeners();
    if (firebaseEnabled) {
      unawaited(FirebaseService.instance.addStoryRemote(s).catchError((_) {}));
    }
  }

  Future<void> viewStory(String storyId) async {
    if (myUid.isEmpty) return;
    for (final s in stories) {
      if (s.id == storyId && !s.viewers.contains(myUid)) {
        s.viewers = [...s.viewers, myUid];
        break;
      }
    }
    await _save(); notifyListeners();
  }

  List<StoryItem> get activeStories => stories.where((s) => !s.isExpired).toList();

  // ---------------- AI tasks ----------------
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

  // ---------------- presence helpers ----------------
  Future<void> updateMyLocation(double? lat, double? lng) async {
    final me = currentUser;
    if (me == null) return;
    me.lat = lat;
    me.lng = lng;
    await _save();
    notifyListeners();
    if (firebaseEnabled) {
      unawaited(FirebaseService.instance.setPresence(online: true, lat: lat, lng: lng).catchError((_) {}));
    }
  }

  Future<void> setOnline(bool online) async {
    final me = currentUser;
    if (me != null) {
      me.isOnline = online;
      me.lastSeen = DateTime.now();
      await _save();
      notifyListeners();
    }
    if (firebaseEnabled) {
      unawaited(FirebaseService.instance.setPresence(online: online).catchError((_) {}));
    }
  }
}
