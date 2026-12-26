/// Domain models for Shadow Chat v2.

String normalizeUsername(String raw) =>
    raw.trim().replaceAll('@', '').toLowerCase();

class AppUser {
  String username; // without @, lowercase — the communication identity
  String displayName;
  String passwordHash; // sha256 hex; empty for demo accounts
  String bio;
  String status; // available | busy | dnd | offline
  String? avatarPath;
  bool verified;
  bool isDemo;

  AppUser({
    required this.username,
    required this.displayName,
    this.passwordHash = '',
    this.bio = '',
    this.status = 'available',
    this.avatarPath,
    this.verified = false,
    this.isDemo = false,
  });

  bool get isOwner => username == 'king_shadow1';
  String get handle => '@$username';

  Map<String, dynamic> toJson() => {
        'username': username,
        'displayName': displayName,
        'passwordHash': passwordHash,
        'bio': bio,
        'status': status,
        'avatarPath': avatarPath,
        'verified': verified,
        'isDemo': isDemo,
      };

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        username: j['username'] as String,
        displayName: j['displayName'] as String? ?? '',
        passwordHash: j['passwordHash'] as String? ?? '',
        bio: j['bio'] as String? ?? '',
        status: j['status'] as String? ?? 'available',
        avatarPath: j['avatarPath'] as String?,
        verified: j['verified'] as bool? ?? false,
        isDemo: j['isDemo'] as bool? ?? false,
      );
}

class ChatMessage {
  String id;
  String senderUsername;
  String senderName;
  String text;
  DateTime time;
  bool edited;
  String? replyTo;
  String? attachmentName;
  String? attachmentKind; // photo | file
  String? attachmentPath;
  bool isVoice;
  int voiceSeconds;
  String? reaction; // my reaction emoji

  ChatMessage({
    required this.id,
    required this.senderUsername,
    required this.senderName,
    required this.text,
    required this.time,
    this.edited = false,
    this.replyTo,
    this.attachmentName,
    this.attachmentKind,
    this.attachmentPath,
    this.isVoice = false,
    this.voiceSeconds = 0,
    this.reaction,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'senderUsername': senderUsername,
        'senderName': senderName,
        'text': text,
        'time': time.toIso8601String(),
        'edited': edited,
        'replyTo': replyTo,
        'attachmentName': attachmentName,
        'attachmentKind': attachmentKind,
        'attachmentPath': attachmentPath,
        'isVoice': isVoice,
        'voiceSeconds': voiceSeconds,
        'reaction': reaction,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        id: j['id'] as String,
        senderUsername: j['senderUsername'] as String,
        senderName: j['senderName'] as String? ?? '',
        text: j['text'] as String? ?? '',
        time: DateTime.tryParse(j['time'] as String? ?? '') ?? DateTime.now(),
        edited: j['edited'] as bool? ?? false,
        replyTo: j['replyTo'] as String?,
        attachmentName: j['attachmentName'] as String?,
        attachmentKind: j['attachmentKind'] as String?,
        attachmentPath: j['attachmentPath'] as String?,
        isVoice: j['isVoice'] as bool? ?? false,
        voiceSeconds: (j['voiceSeconds'] as num?)?.toInt() ?? 0,
        reaction: j['reaction'] as String?,
      );
}

class ChatThread {
  String id;
  String kind; // direct | group | ai
  String title;
  String username; // handle without @ (for direct/ai) or group handle
  String subtitle;
  List<String> memberUsernames;
  List<ChatMessage> messages;
  int unread;
  bool pinned;
  bool muted;
  bool archived;
  bool isOnline;
  String lastSeenLabel;
  bool verified;

  ChatThread({
    required this.id,
    required this.kind,
    required this.title,
    required this.username,
    this.subtitle = '',
    this.memberUsernames = const [],
    this.messages = const [],
    this.unread = 0,
    this.pinned = false,
    this.muted = false,
    this.archived = false,
    this.isOnline = false,
    this.lastSeenLabel = '',
    this.verified = false,
  });

  ChatMessage? get lastMessage => messages.isEmpty ? null : messages.last;

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind,
        'title': title,
        'username': username,
        'subtitle': subtitle,
        'memberUsernames': memberUsernames,
        'messages': messages.map((m) => m.toJson()).toList(),
        'unread': unread,
        'pinned': pinned,
        'muted': muted,
        'archived': archived,
        'isOnline': isOnline,
        'lastSeenLabel': lastSeenLabel,
        'verified': verified,
      };

  factory ChatThread.fromJson(Map<String, dynamic> j) => ChatThread(
        id: j['id'] as String,
        kind: j['kind'] as String? ?? 'direct',
        title: j['title'] as String? ?? '',
        username: j['username'] as String? ?? '',
        subtitle: j['subtitle'] as String? ?? '',
        memberUsernames:
            (j['memberUsernames'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        messages: (j['messages'] as List?)
                ?.map((e) => ChatMessage.fromJson(Map<String, dynamic>.from(e as Map)))
                .toList() ??
            const [],
        unread: (j['unread'] as num?)?.toInt() ?? 0,
        pinned: j['pinned'] as bool? ?? false,
        muted: j['muted'] as bool? ?? false,
        archived: j['archived'] as bool? ?? false,
        isOnline: j['isOnline'] as bool? ?? false,
        lastSeenLabel: j['lastSeenLabel'] as String? ?? '',
        verified: j['verified'] as bool? ?? false,
      );
}

class ChannelPost {
  String id;
  String text;
  DateTime time;
  int views;
  String? attachmentName;
  String? attachmentKind;

  ChannelPost({
    required this.id,
    required this.text,
    required this.time,
    this.views = 0,
    this.attachmentName,
    this.attachmentKind,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'time': time.toIso8601String(),
        'views': views,
        'attachmentName': attachmentName,
        'attachmentKind': attachmentKind,
      };

  factory ChannelPost.fromJson(Map<String, dynamic> j) => ChannelPost(
        id: j['id'] as String,
        text: j['text'] as String? ?? '',
        time: DateTime.tryParse(j['time'] as String? ?? '') ?? DateTime.now(),
        views: (j['views'] as num?)?.toInt() ?? 0,
        attachmentName: j['attachmentName'] as String?,
        attachmentKind: j['attachmentKind'] as String?,
      );
}

class Channel {
  String id;
  String name;
  String username; // without @
  String description;
  String ownerUsername;
  bool verified;
  int subscribers;
  bool subscribed;
  List<ChannelPost> posts;

  Channel({
    required this.id,
    required this.name,
    required this.username,
    this.description = '',
    required this.ownerUsername,
    this.verified = false,
    this.subscribers = 0,
    this.subscribed = false,
    this.posts = const [],
  });

  String get handle => '@$username';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'username': username,
        'description': description,
        'ownerUsername': ownerUsername,
        'verified': verified,
        'subscribers': subscribers,
        'subscribed': subscribed,
        'posts': posts.map((p) => p.toJson()).toList(),
      };

  factory Channel.fromJson(Map<String, dynamic> j) => Channel(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        username: j['username'] as String? ?? '',
        description: j['description'] as String? ?? '',
        ownerUsername: j['ownerUsername'] as String? ?? '',
        verified: j['verified'] as bool? ?? false,
        subscribers: (j['subscribers'] as num?)?.toInt() ?? 0,
        subscribed: j['subscribed'] as bool? ?? false,
        posts: (j['posts'] as List?)
                ?.map((e) => ChannelPost.fromJson(Map<String, dynamic>.from(e as Map)))
                .toList() ??
            const [],
      );
}

class AiTask {
  String id;
  String text;
  bool done;
  DateTime createdAt;

  AiTask({required this.id, required this.text, this.done = false, required this.createdAt});

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'done': done,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AiTask.fromJson(Map<String, dynamic> j) => AiTask(
        id: j['id'] as String,
        text: j['text'] as String? ?? '',
        done: j['done'] as bool? ?? false,
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}

/// A nearby person (demo positions are generated around the real GPS fix).
class NearbyPerson {
  final String username;
  final String displayName;
  final String bio;
  final bool online;
  final bool verified;
  final double distanceMeters;
  final String? avatarPath;

  const NearbyPerson({
    required this.username,
    required this.displayName,
    this.bio = '',
    this.online = false,
    this.verified = false,
    required this.distanceMeters,
    this.avatarPath,
  });

  String get handle => '@$username';
}
