import 'dart:typed_data';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'models.dart';

/// Thin Firebase layer. The app works fully in local mode; when Firebase
/// options are filled (FIREBASE_SETUP.md) this takes over sync:
/// Auth (username@shadow.chat), Firestore chats/messages, Storage media,
/// presence + typing, and FCM push tokens.
class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore db = FirebaseFirestore.instance;
  final FirebaseStorage storage = FirebaseStorage.instance;
  final FirebaseMessaging messaging = FirebaseMessaging.instance;

  User? get currentUser => auth.currentUser;
  String? get uid => currentUser?.uid;
  bool get isSignedIn => currentUser != null;

  static String emailFor(String username) => '${normalizeUsername(username)}@shadow.chat';

  // ---------- Auth ----------
  Future<UserCredential> register(String username, String password) =>
      auth.createUserWithEmailAndPassword(email: emailFor(username), password: password);

  Future<UserCredential> login(String username, String password) =>
      auth.signInWithEmailAndPassword(email: emailFor(username), password: password);

  Future<void> signOut() => auth.signOut();

  // ---------- Users ----------
  DocumentReference<Map<String, dynamic>> userDoc(String uid) => db.collection('users').doc(uid);

  Future<void> upsertUser(AppUser u) async {
    final id = uid;
    if (id == null) return;
    await userDoc(id).set({
      'uid': id,
      'username': u.username,
      'displayName': u.displayName,
      'bio': u.bio,
      'status': u.status,
      'avatarUrl': u.avatarUrl ?? '',
      'verified': u.verified,
      'profileViews': u.profileViews,
      'isOnline': true,
      'lastSeen': FieldValue.serverTimestamp(),
      'lat': u.lat,
      'lng': u.lng,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<AppUser?> fetchUserByUsername(String username) async {
    final q = await db.collection('users').where('username', isEqualTo: normalizeUsername(username)).limit(1).get();
    if (q.docs.isEmpty) return null;
    return _userFromDoc(q.docs.first);
  }

  Future<List<AppUser>> searchUsers(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    final snap = await db.collection('users').where('username', isGreaterThanOrEqualTo: q).where('username', isLessThan: '${q}￿').limit(30).get();
    return snap.docs.map(_userFromDoc).toList();
  }

  AppUser _userFromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final j = Map<String, dynamic>.from(d.data() ?? {});
    j['id'] = d.id;
    final u = AppUser.fromJson(j);
    final ts = j['lastSeen'];
    if (ts is Timestamp) u.lastSeen = ts.toDate();
    return u;
  }

  Stream<List<AppUser>> watchUsers() => db.collection('users').snapshots().map(
        (s) => s.docs.map(_userFromDoc).toList(),
      );

  // ---------- Presence / typing ----------
  Future<void> setPresence({required bool online, double? lat, double? lng}) async {
    final id = uid;
    if (id == null) return;
    await userDoc(id).set({
      'isOnline': online,
      'lastSeen': FieldValue.serverTimestamp(),
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
    }, SetOptions(merge: true));
  }

  Future<void> setTyping(String chatId, bool typing) async {
    final id = uid;
    if (id == null) return;
    await db.collection('chats').doc(chatId).set({
      'typing.$id': typing,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // ---------- Chats & messages ----------
  DocumentReference<Map<String, dynamic>> chatDoc(String chatId) => db.collection('chats').doc(chatId);
  CollectionReference<Map<String, dynamic>> messagesOf(String chatId) => chatDoc(chatId).collection('messages');

  Future<void> ensureDirectChat(String chatId, String myUid, String otherUid, String title) async {
    final ref = chatDoc(chatId);
    final snap = await ref.get();
    if (!snap.exists) {
      await ref.set({
        'kind': 'direct',
        'title': title,
        'members': [myUid, otherUid],
        'createdBy': myUid,
        'admins': [myUid],
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> ensureGroupChat(ChatThread t, String myUid) async {
    await chatDoc(t.id).set({
      'kind': 'group',
      'title': t.title,
      'description': t.description ?? '',
      'members': t.memberUids,
      'memberUsernames': t.memberUsernames,
      'admins': t.adminUids,
      'createdBy': myUid,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> sendMessage(String chatId, ChatMessage m) async {
    await messagesOf(chatId).doc(m.id).set(m.toJson());
    await chatDoc(chatId).set({
      'lastMessage': m.text.isNotEmpty ? m.text : (m.attachmentKind ?? ''),
      'lastMessageTime': Timestamp.fromDate(m.time),
      'lastSenderUid': m.senderUid,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> updateMessage(String chatId, ChatMessage m) async {
    await messagesOf(chatId).doc(m.id).set(m.toJson(), SetOptions(merge: true));
  }

  Future<void> deleteMessage(String chatId, String messageId) async {
    await messagesOf(chatId).doc(messageId).delete();
  }

  Stream<List<ChatMessage>> watchMessages(String chatId) => messagesOf(chatId)
      .orderBy('time')
      .snapshots()
      .map((s) => s.docs.map((d) => ChatMessage.fromJson(d.data())).toList());

  Stream<List<Map<String, dynamic>>> watchMyChats(String myUid) => db
      .collection('chats')
      .where('members', arrayContains: myUid)
      .orderBy('updatedAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());

  // ---------- Storage ----------
  Future<String> uploadFile(String path, String kind) async {
    final id = uid ?? 'anon';
    final name = '${DateTime.now().millisecondsSinceEpoch}_${path.split('/').last}';
    final ref = storage.ref().child('media/$id/$kind/$name');
    await ref.putFile(File(path));
    return ref.getDownloadURL();
  }

  Future<String> uploadBytes(List<int> bytes, String folder, String ext) async {
    final id = uid ?? 'anon';
    final name = '${DateTime.now().millisecondsSinceEpoch}.$ext';
    final ref = storage.ref().child('$folder/$id/$name');
    await ref.putData(Uint8List.fromList(bytes));
    return ref.getDownloadURL();
  }

  // ---------- Channels & stories ----------
  Future<void> upsertChannel(Channel c) async {
    await db.collection('channels').doc(c.id).set({
      'id': c.id, 'name': c.name, 'username': c.username, 'description': c.description,
      'ownerUid': c.ownerUid, 'ownerUsername': c.ownerUsername,
      'avatarUrl': c.avatarUrl ?? '', 'verified': c.verified,
      'subscribers': c.subscribers,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<List<Channel>> watchChannels() => db.collection('channels').snapshots().map(
        (s) => s.docs.map((d) {
          final j = Map<String, dynamic>.from(d.data());
          j['id'] = d.id;
          return Channel.fromJson(j);
        }).toList(),
      );

  Future<void> addChannelPostRemote(String channelId, ChannelPost p) async {
    await db.collection('channels').doc(channelId).collection('posts').doc(p.id).set(p.toJson());
  }

  Stream<List<ChannelPost>> watchPosts(String channelId) => db
      .collection('channels').doc(channelId).collection('posts')
      .orderBy('time', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => ChannelPost.fromJson(d.data())).toList());

  Future<void> addStoryRemote(StoryItem s) async {
    await db.collection('stories').doc(s.id).set(s.toJson());
  }

  Stream<List<StoryItem>> watchStories() => db.collection('stories').snapshots().map(
        (s) => s.docs.map((d) => StoryItem.fromJson(d.data())).toList(),
      );

  // ---------- Calls (signaling only; media is WebRTC P2P) ----------
  Future<void> signalCall(String callId, Map<String, dynamic> data) async {
    await db.collection('calls').doc(callId).set(data, SetOptions(merge: true));
  }

  Stream<Map<String, dynamic>?> watchCall(String callId) =>
      db.collection('calls').doc(callId).snapshots().map((d) => d.data());

  // ---------- Push ----------
  Future<String?> registerPushToken() async {
    try {
      final settings = await messaging.requestPermission(alert: true, badge: true, sound: true);
      if (settings.authorizationStatus == AuthorizationStatus.denied) return null;
      final token = await messaging.getToken();
      final id = uid;
      if (token != null && id != null) {
        await userDoc(id).set({'fcmToken': token, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      }
      // Keep the stored token fresh for the whole session.
      messaging.onTokenRefresh.listen((fresh) {
        final me = uid;
        if (me != null) {
          userDoc(me).set({'fcmToken': fresh, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true)).catchError((_) {});
        }
      });
      return token;
    } catch (_) {
      return null;
    }
  }
}
