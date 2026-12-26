/// Domain models v5 — WhatsApp/Telegram hybrid, Firebase-ready.
/// Local persistence (SharedPreferences) and Firestore share the same shapes.
String normalizeUsername(String raw) => raw.trim().replaceAll('@', '').toLowerCase();

/// Deterministic 1:1 chat id from two uids (sorted, stable across devices).
String directChatId(String a, String b) {
  final pair = [a, b]..sort();
  return '${pair[0]}_${pair[1]}';
}

class AppUser {
  String id; // Firebase uid, or local username in local mode
  String username, displayName, bio, status, passwordHash;
  String? avatarPath; // local file (local mode)
  String? avatarUrl; // network URL (Firebase mode)
  bool verified, isDemo;
  bool isOnline;
  DateTime? lastSeen;
  double? lat, lng; // shared location for Nearby (opt-in)
  int profileViews;
  AppUser({
    String? id,
    required this.username, required this.displayName,
    this.passwordHash = '', this.bio = '', this.status = 'available',
    this.avatarPath, this.avatarUrl,
    this.verified = false, this.isDemo = false, this.profileViews = 0,
    this.isOnline = false, this.lastSeen, this.lat, this.lng,
  }) : id = id ?? username;
  bool get isOwner => username == 'king_shadow1';
  String get handle => '@$username';
  String? get avatar => (avatarUrl != null && avatarUrl!.isNotEmpty) ? avatarUrl : avatarPath;
  Map<String, dynamic> toJson() => {
        'id': id, 'username': username, 'displayName': displayName, 'passwordHash': passwordHash,
        'bio': bio, 'status': status, 'avatarPath': avatarPath, 'avatarUrl': avatarUrl,
        'verified': verified, 'isDemo': isDemo, 'profileViews': profileViews,
        'isOnline': isOnline,
        'lastSeen': lastSeen?.toIso8601String(),
        'lat': lat, 'lng': lng,
      };
  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'] as String? ?? j['username'] as String? ?? '',
        username: j['username'] as String? ?? '',
        displayName: j['displayName'] as String? ?? '',
        passwordHash: j['passwordHash'] as String? ?? '',
        bio: j['bio'] as String? ?? '',
        status: j['status'] as String? ?? 'available',
        avatarPath: j['avatarPath'] as String?,
        avatarUrl: j['avatarUrl'] as String?,
        verified: j['verified'] as bool? ?? false,
        isDemo: j['isDemo'] as bool? ?? false,
        profileViews: (j['profileViews'] as num?)?.toInt() ?? 0,
        isOnline: j['isOnline'] as bool? ?? false,
        lastSeen: j['lastSeen'] is String ? DateTime.tryParse(j['lastSeen'] as String) : null,
        lat: (j['lat'] as num?)?.toDouble(),
        lng: (j['lng'] as num?)?.toDouble(),
      );
}

class PollOption {
  String text; int votes; bool votedByMe;
  List<String> voters;
  PollOption({required this.text, this.votes = 0, this.votedByMe = false, List<String>? voters})
      : voters = voters ?? [];
  Map<String, dynamic> toJson() => {'text': text, 'votes': votes, 'votedByMe': votedByMe, 'voters': voters};
  factory PollOption.fromJson(Map<String, dynamic> j) => PollOption(
        text: j['text'] as String? ?? '',
        votes: (j['votes'] as num?)?.toInt() ?? 0,
        votedByMe: j['votedByMe'] as bool? ?? false,
        voters: (j['voters'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      );
}

class ChatMessage {
  String id, senderUid, senderUsername, senderName, text;
  DateTime time;
  bool edited, starred, forwarded, disappearing, viewedOnce, viewed;
  String? replyToId, replyToText, replyToSender, attachmentName, attachmentKind,
      attachmentPath, attachmentUrl, forwardedFrom, locationName;
  double? locationLat, locationLng;
  int voiceSeconds;
  List<double> waveform; // 0..1 amplitudes recorded live
  String? reaction;
  Map<String, String> reactions; // uid -> emoji
  String status; // sent | delivered | read
  List<String> readBy;
  String? pollQuestion;
  List<PollOption> pollOptions;
  bool pollMultiple;
  String? quizCorrect;
  int? quizDeadlineSec;
  int? quizPoints;
  DateTime? expiresAt; // disappearing messages

  ChatMessage({
    required this.id, required this.senderUid, required this.senderUsername, required this.senderName,
    required this.text, required this.time,
    this.edited = false, this.starred = false, this.forwarded = false,
    this.disappearing = false, this.viewedOnce = false, this.viewed = false,
    this.replyToId, this.replyToText, this.replyToSender, this.attachmentName,
    this.attachmentKind, this.attachmentPath, this.attachmentUrl, this.forwardedFrom, this.locationName,
    this.locationLat, this.locationLng,
    this.voiceSeconds = 0, List<double>? waveform,
    this.reaction,
    Map<String, String>? reactions,
    this.status = 'sent', List<String>? readBy,
    this.pollQuestion,
    this.pollOptions = const [], this.pollMultiple = false,
    this.quizCorrect, this.quizDeadlineSec, this.quizPoints, this.expiresAt,
  })  : reactions = reactions ?? {},
        readBy = readBy ?? [],
        waveform = waveform ?? [];

  bool get isVoice => attachmentKind == 'voice';
  bool get isPhoto => attachmentKind == 'photo';
  bool get isPoll => pollQuestion != null && pollOptions.isNotEmpty;
  bool get isQuiz => quizCorrect != null;
  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);
  int get pollTotal => pollOptions.fold(0, (a, o) => a + o.votes);

  Map<String, dynamic> toJson() => {
        'id': id, 'senderUid': senderUid, 'senderUsername': senderUsername, 'senderName': senderName,
        'text': text, 'time': time.toIso8601String(), 'edited': edited,
        'starred': starred, 'forwarded': forwarded, 'forwardedFrom': forwardedFrom,
        'replyToId': replyToId, 'replyToText': replyToText, 'replyToSender': replyToSender,
        'attachmentName': attachmentName, 'attachmentKind': attachmentKind,
        'attachmentPath': attachmentPath, 'attachmentUrl': attachmentUrl,
        'voiceSeconds': voiceSeconds, 'waveform': waveform,
        'reaction': reaction, 'reactions': reactions, 'status': status, 'readBy': readBy,
        'disappearing': disappearing, 'viewedOnce': viewedOnce, 'viewed': viewed,
        'locationName': locationName, 'locationLat': locationLat, 'locationLng': locationLng,
        'pollQuestion': pollQuestion,
        'pollOptions': pollOptions.map((o) => o.toJson()).toList(),
        'pollMultiple': pollMultiple,
        'quizCorrect': quizCorrect, 'quizDeadlineSec': quizDeadlineSec, 'quizPoints': quizPoints,
        'expiresAt': expiresAt?.toIso8601String(),
      };
  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        id: j['id'] as String? ?? '',
        senderUid: j['senderUid'] as String? ?? j['senderUsername'] as String? ?? '',
        senderUsername: j['senderUsername'] as String? ?? '',
        senderName: j['senderName'] as String? ?? '',
        text: j['text'] as String? ?? '',
        time: DateTime.tryParse(j['time'] as String? ?? '') ?? DateTime.now(),
        edited: j['edited'] as bool? ?? false,
        starred: j['starred'] as bool? ?? false,
        forwarded: j['forwarded'] as bool? ?? false,
        forwardedFrom: j['forwardedFrom'] as String?,
        replyToId: j['replyToId'] as String?,
        replyToText: j['replyToText'] as String?,
        replyToSender: j['replyToSender'] as String?,
        attachmentName: j['attachmentName'] as String?,
        attachmentKind: j['attachmentKind'] as String?,
        attachmentPath: j['attachmentPath'] as String?,
        attachmentUrl: j['attachmentUrl'] as String?,
        voiceSeconds: (j['voiceSeconds'] as num?)?.toInt() ?? 0,
        waveform: (j['waveform'] as List?)?.map((e) => (e as num).toDouble()).toList() ?? const [],
        reaction: j['reaction'] as String?,
        reactions: (j['reactions'] as Map?)?.map((k, v) => MapEntry(k.toString(), v.toString())) ?? const {},
        status: j['status'] as String? ?? 'sent',
        readBy: (j['readBy'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        disappearing: j['disappearing'] as bool? ?? false,
        viewedOnce: j['viewedOnce'] as bool? ?? false,
        viewed: j['viewed'] as bool? ?? false,
        locationName: j['locationName'] as String?,
        locationLat: (j['locationLat'] as num?)?.toDouble(),
        locationLng: (j['locationLng'] as num?)?.toDouble(),
        pollQuestion: j['pollQuestion'] as String?,
        pollOptions: (j['pollOptions'] as List?)?.map((e) => PollOption.fromJson(Map<String, dynamic>.from(e as Map))).toList() ?? const [],
        pollMultiple: j['pollMultiple'] as bool? ?? false,
        quizCorrect: j['quizCorrect'] as String?,
        quizDeadlineSec: (j['quizDeadlineSec'] as num?)?.toInt(),
        quizPoints: (j['quizPoints'] as num?)?.toInt(),
        expiresAt: j['expiresAt'] is String ? DateTime.tryParse(j['expiresAt'] as String) : null,
      );
}

class ChatThread {
  String id, kind, title, username, subtitle; // kind: direct | group | ai
  String? otherUid; // direct peer uid
  String? avatarUrl, avatarPath, description;
  List<String> memberUids;
  List<String> memberUsernames;
  List<String> adminUids;
  String? createdBy;
  List<ChatMessage> messages;
  int unread;
  bool pinned, muted, archived, isOnline, verified, typing, blocked;
  String lastSeenLabel;
  String? pinnedMessageId;
  int disappearHours;
  ChatThread({
    required this.id, required this.kind, required this.title, required this.username,
    this.subtitle = '', this.otherUid, this.avatarUrl, this.avatarPath, this.description,
    List<String>? memberUids, this.memberUsernames = const [], List<String>? adminUids, this.createdBy,
    List<ChatMessage>? messages,
    this.unread = 0, this.pinned = false, this.muted = false, this.archived = false,
    this.isOnline = false, this.lastSeenLabel = '', this.verified = false,
    this.typing = false, this.blocked = false, this.pinnedMessageId, this.disappearHours = 0,
  })  : memberUids = memberUids ?? [],
        adminUids = adminUids ?? [],
        messages = messages ?? [];
  ChatMessage? get lastMessage => messages.isEmpty ? null : messages.last;
  bool isAdmin(String uid) => adminUids.contains(uid) || createdBy == uid;
  Map<String, dynamic> toJson() => {
        'id': id, 'kind': kind, 'title': title, 'username': username, 'subtitle': subtitle,
        'otherUid': otherUid, 'avatarUrl': avatarUrl, 'avatarPath': avatarPath, 'description': description,
        'memberUids': memberUids, 'memberUsernames': memberUsernames, 'adminUids': adminUids,
        'createdBy': createdBy,
        'messages': messages.map((m) => m.toJson()).toList(),
        'unread': unread, 'pinned': pinned, 'muted': muted, 'archived': archived,
        'isOnline': isOnline, 'lastSeenLabel': lastSeenLabel, 'verified': verified,
        'typing': typing, 'blocked': blocked, 'pinnedMessageId': pinnedMessageId,
        'disappearHours': disappearHours,
      };
  factory ChatThread.fromJson(Map<String, dynamic> j) => ChatThread(
        id: j['id'] as String? ?? '',
        kind: j['kind'] as String? ?? 'direct',
        title: j['title'] as String? ?? '',
        username: j['username'] as String? ?? '',
        subtitle: j['subtitle'] as String? ?? '',
        otherUid: j['otherUid'] as String?,
        avatarUrl: j['avatarUrl'] as String?,
        avatarPath: j['avatarPath'] as String?,
        description: j['description'] as String?,
        memberUids: (j['memberUids'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        memberUsernames: (j['memberUsernames'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        adminUids: (j['adminUids'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        createdBy: j['createdBy'] as String?,
        messages: (j['messages'] as List?)?.map((e) => ChatMessage.fromJson(Map<String, dynamic>.from(e as Map))).toList() ?? const [],
        unread: (j['unread'] as num?)?.toInt() ?? 0,
        pinned: j['pinned'] as bool? ?? false,
        muted: j['muted'] as bool? ?? false,
        archived: j['archived'] as bool? ?? false,
        isOnline: j['isOnline'] as bool? ?? false,
        lastSeenLabel: j['lastSeenLabel'] as String? ?? '',
        verified: j['verified'] as bool? ?? false,
        typing: j['typing'] as bool? ?? false,
        blocked: j['blocked'] as bool? ?? false,
        pinnedMessageId: j['pinnedMessageId'] as String?,
        disappearHours: (j['disappearHours'] as num?)?.toInt() ?? 0,
      );
}

class ChannelPost {
  String id, text;
  DateTime time;
  int views, forwards;
  String? attachmentName, attachmentKind, attachmentPath, attachmentUrl;
  Map<String, String> reactions;
  ChannelPost({
    required this.id, required this.text, required this.time,
    this.views = 0, this.forwards = 0,
    this.attachmentName, this.attachmentKind, this.attachmentPath, this.attachmentUrl,
    Map<String, String>? reactions,
  }) : reactions = reactions ?? {};
  Map<String, dynamic> toJson() => {
        'id': id, 'text': text, 'time': time.toIso8601String(), 'views': views, 'forwards': forwards,
        'attachmentName': attachmentName, 'attachmentKind': attachmentKind,
        'attachmentPath': attachmentPath, 'attachmentUrl': attachmentUrl, 'reactions': reactions,
      };
  factory ChannelPost.fromJson(Map<String, dynamic> j) => ChannelPost(
        id: j['id'] as String? ?? '',
        text: j['text'] as String? ?? '',
        time: DateTime.tryParse(j['time'] as String? ?? '') ?? DateTime.now(),
        views: (j['views'] as num?)?.toInt() ?? 0,
        forwards: (j['forwards'] as num?)?.toInt() ?? 0,
        attachmentName: j['attachmentName'] as String?,
        attachmentKind: j['attachmentKind'] as String?,
        attachmentPath: j['attachmentPath'] as String?,
        attachmentUrl: j['attachmentUrl'] as String?,
        reactions: (j['reactions'] as Map?)?.map((k, v) => MapEntry(k.toString(), v.toString())) ?? const {},
      );
}

class Channel {
  String id, name, username, description, ownerUsername;
  String? ownerUid, avatarUrl, avatarPath;
  bool verified, subscribed, muted;
  int subscribers;
  List<ChannelPost> posts;
  Channel({
    required this.id, required this.name, required this.username,
    this.description = '', required this.ownerUsername, this.ownerUid,
    this.avatarUrl, this.avatarPath,
    this.verified = false, this.subscribers = 0, this.subscribed = false,
    this.muted = false, List<ChannelPost>? posts,
  }) : posts = posts ?? [];
  String get handle => '@$username';
  Map<String, dynamic> toJson() => {
        'id': id, 'name': name, 'username': username, 'description': description,
        'ownerUsername': ownerUsername, 'ownerUid': ownerUid,
        'avatarUrl': avatarUrl, 'avatarPath': avatarPath,
        'verified': verified, 'subscribers': subscribers,
        'subscribed': subscribed, 'muted': muted, 'posts': posts.map((p) => p.toJson()).toList(),
      };
  factory Channel.fromJson(Map<String, dynamic> j) => Channel(
        id: j['id'] as String? ?? '',
        name: j['name'] as String? ?? '',
        username: j['username'] as String? ?? '',
        description: j['description'] as String? ?? '',
        ownerUsername: j['ownerUsername'] as String? ?? '',
        ownerUid: j['ownerUid'] as String?,
        avatarUrl: j['avatarUrl'] as String?,
        avatarPath: j['avatarPath'] as String?,
        verified: j['verified'] as bool? ?? false,
        subscribers: (j['subscribers'] as num?)?.toInt() ?? 0,
        subscribed: j['subscribed'] as bool? ?? false,
        muted: j['muted'] as bool? ?? false,
        posts: (j['posts'] as List?)?.map((e) => ChannelPost.fromJson(Map<String, dynamic>.from(e as Map))).toList() ?? const [],
      );
}

class StoryItem {
  String id, ownerUid, ownerUsername, ownerName;
  String? text, imagePath, imageUrl;
  DateTime time;
  List<String> viewers;
  StoryItem({
    required this.id, required this.ownerUid, required this.ownerUsername, required this.ownerName,
    this.text, this.imagePath, this.imageUrl, required this.time, List<String>? viewers,
  }) : viewers = viewers ?? [];
  bool get isExpired => DateTime.now().difference(time).inHours >= 24;
  Map<String, dynamic> toJson() => {
        'id': id, 'ownerUid': ownerUid, 'ownerUsername': ownerUsername, 'ownerName': ownerName,
        'text': text, 'imagePath': imagePath, 'imageUrl': imageUrl,
        'time': time.toIso8601String(), 'viewers': viewers,
      };
  factory StoryItem.fromJson(Map<String, dynamic> j) => StoryItem(
        id: j['id'] as String? ?? '',
        ownerUid: j['ownerUid'] as String? ?? j['ownerUsername'] as String? ?? '',
        ownerUsername: j['ownerUsername'] as String? ?? '',
        ownerName: j['ownerName'] as String? ?? '',
        text: j['text'] as String?,
        imagePath: j['imagePath'] as String?,
        imageUrl: j['imageUrl'] as String?,
        time: DateTime.tryParse(j['time'] as String? ?? '') ?? DateTime.now(),
        viewers: (j['viewers'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      );
}

class AiTask {
  String id, text; bool done; DateTime createdAt;
  AiTask({required this.id, required this.text, this.done = false, required this.createdAt});
  Map<String, dynamic> toJson() => {'id': id, 'text': text, 'done': done, 'createdAt': createdAt.toIso8601String()};
  factory AiTask.fromJson(Map<String, dynamic> j) => AiTask(
        id: j['id'] as String? ?? '',
        text: j['text'] as String? ?? '',
        done: j['done'] as bool? ?? false,
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}

class NearbyPerson {
  final String uid, username, displayName, bio;
  final bool online, verified;
  final double distanceMeters;
  final String? avatarPath, avatarUrl;
  const NearbyPerson({
    required this.uid, required this.username, required this.displayName, this.bio = '',
    this.online = false, this.verified = false, required this.distanceMeters,
    this.avatarPath, this.avatarUrl,
  });
  String get handle => '@$username';
}
