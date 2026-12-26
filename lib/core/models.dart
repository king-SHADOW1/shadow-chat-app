/// Domain models v4 (glass rebuild) — compact, messenger-grade.
String normalizeUsername(String raw) => raw.trim().replaceAll('@', '').toLowerCase();

class AppUser {
  String username, displayName, passwordHash, bio, status;
  String? avatarPath;
  bool verified, isDemo;
  int profileViews;
  AppUser({
    required this.username, required this.displayName,
    this.passwordHash = '', this.bio = '', this.status = 'available',
    this.avatarPath, this.verified = false, this.isDemo = false, this.profileViews = 0,
  });
  bool get isOwner => username == 'king_shadow1';
  String get handle => '@$username';
  Map<String, dynamic> toJson() => {
        'username': username, 'displayName': displayName, 'passwordHash': passwordHash,
        'bio': bio, 'status': status, 'avatarPath': avatarPath,
        'verified': verified, 'isDemo': isDemo, 'profileViews': profileViews,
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
        profileViews: (j['profileViews'] as num?)?.toInt() ?? 0,
      );
}

class PollOption {
  String text; int votes; bool votedByMe;
  PollOption({required this.text, this.votes = 0, this.votedByMe = false});
  Map<String, dynamic> toJson() => {'text': text, 'votes': votes, 'votedByMe': votedByMe};
  factory PollOption.fromJson(Map<String, dynamic> j) => PollOption(
        text: j['text'] as String? ?? '',
        votes: (j['votes'] as num?)?.toInt() ?? 0,
        votedByMe: j['votedByMe'] as bool? ?? false,
      );
}

class ChatMessage {
  String id, senderUsername, senderName, text;
  DateTime time;
  bool edited, starred, forwarded, disappearing, viewedOnce;
  String? replyToText, replyToSender, attachmentName, attachmentKind, attachmentPath, forwardedFrom, locationName;
  int voiceSeconds;
  String? reaction;
  Map<String, String> reactions;
  String status; // sent | delivered | read
  String? pollQuestion;
  List<PollOption> pollOptions;
  bool pollMultiple;
  // quiz
  String? quizCorrect; // correct option text
  int? quizDeadlineSec;
  int? quizPoints;

  ChatMessage({
    required this.id, required this.senderUsername, required this.senderName,
    required this.text, required this.time,
    this.edited = false, this.starred = false, this.forwarded = false,
    this.disappearing = false, this.viewedOnce = false,
    this.replyToText, this.replyToSender, this.attachmentName,
    this.attachmentKind, this.attachmentPath, this.forwardedFrom, this.locationName,
    this.voiceSeconds = 0, this.reaction,
    Map<String, String>? reactions,
    this.status = 'sent', this.pollQuestion,
    this.pollOptions = const [], this.pollMultiple = false,
    this.quizCorrect, this.quizDeadlineSec, this.quizPoints,
  }) : reactions = reactions ?? {};

  bool get isVoice => attachmentKind == 'voice';
  bool get isPoll => pollQuestion != null && pollOptions.isNotEmpty;
  bool get isQuiz => quizCorrect != null;
  int get pollTotal => pollOptions.fold(0, (a, o) => a + o.votes);

  Map<String, dynamic> toJson() => {
        'id': id, 'senderUsername': senderUsername, 'senderName': senderName,
        'text': text, 'time': time.toIso8601String(), 'edited': edited,
        'replyToText': replyToText, 'replyToSender': replyToSender,
        'attachmentName': attachmentName, 'attachmentKind': attachmentKind,
        'attachmentPath': attachmentPath, 'voiceSeconds': voiceSeconds,
        'reaction': reaction, 'reactions': reactions, 'starred': starred,
        'forwarded': forwarded, 'forwardedFrom': forwardedFrom, 'status': status,
        'disappearing': disappearing, 'viewedOnce': viewedOnce, 'locationName': locationName,
        'pollQuestion': pollQuestion,
        'pollOptions': pollOptions.map((o) => o.toJson()).toList(),
        'pollMultiple': pollMultiple,
        'quizCorrect': quizCorrect, 'quizDeadlineSec': quizDeadlineSec, 'quizPoints': quizPoints,
      };
  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        id: j['id'] as String,
        senderUsername: j['senderUsername'] as String,
        senderName: j['senderName'] as String? ?? '',
        text: j['text'] as String? ?? '',
        time: DateTime.tryParse(j['time'] as String? ?? '') ?? DateTime.now(),
        edited: j['edited'] as bool? ?? false,
        replyToText: j['replyToText'] as String?,
        replyToSender: j['replyToSender'] as String?,
        attachmentName: j['attachmentName'] as String?,
        attachmentKind: j['attachmentKind'] as String?,
        attachmentPath: j['attachmentPath'] as String?,
        voiceSeconds: (j['voiceSeconds'] as num?)?.toInt() ?? 0,
        reaction: j['reaction'] as String?,
        reactions: (j['reactions'] as Map?)?.map((k, v) => MapEntry(k.toString(), v.toString())),
        starred: j['starred'] as bool? ?? false,
        forwarded: j['forwarded'] as bool? ?? false,
        forwardedFrom: j['forwardedFrom'] as String?,
        status: j['status'] as String? ?? 'sent',
        disappearing: j['disappearing'] as bool? ?? false,
        viewedOnce: j['viewedOnce'] as bool? ?? false,
        locationName: j['locationName'] as String?,
        pollQuestion: j['pollQuestion'] as String?,
        pollOptions: (j['pollOptions'] as List?)?.map((e) => PollOption.fromJson(Map<String, dynamic>.from(e as Map))).toList() ?? const [],
        pollMultiple: j['pollMultiple'] as bool? ?? false,
        quizCorrect: j['quizCorrect'] as String?,
        quizDeadlineSec: (j['quizDeadlineSec'] as num?)?.toInt(),
        quizPoints: (j['quizPoints'] as num?)?.toInt(),
      );
}

class ChatThread {
  String id, kind, title, username, subtitle;
  List<String> memberUsernames;
  List<ChatMessage> messages;
  int unread;
  bool pinned, muted, archived, isOnline, verified, typing, blocked;
  String lastSeenLabel;
  String? pinnedMessageId;
  int disappearHours;
  ChatThread({
    required this.id, required this.kind, required this.title, required this.username,
    this.subtitle = '', this.memberUsernames = const [], this.messages = const [],
    this.unread = 0, this.pinned = false, this.muted = false, this.archived = false,
    this.isOnline = false, this.lastSeenLabel = '', this.verified = false,
    this.typing = false, this.blocked = false, this.pinnedMessageId, this.disappearHours = 0,
  });
  ChatMessage? get lastMessage => messages.isEmpty ? null : messages.last;
  Map<String, dynamic> toJson() => {
        'id': id, 'kind': kind, 'title': title, 'username': username, 'subtitle': subtitle,
        'memberUsernames': memberUsernames, 'messages': messages.map((m) => m.toJson()).toList(),
        'unread': unread, 'pinned': pinned, 'muted': muted, 'archived': archived,
        'isOnline': isOnline, 'lastSeenLabel': lastSeenLabel, 'verified': verified,
        'typing': typing, 'blocked': blocked, 'pinnedMessageId': pinnedMessageId,
        'disappearHours': disappearHours,
      };
  factory ChatThread.fromJson(Map<String, dynamic> j) => ChatThread(
        id: j['id'] as String,
        kind: j['kind'] as String? ?? 'direct',
        title: j['title'] as String? ?? '',
        username: j['username'] as String? ?? '',
        subtitle: j['subtitle'] as String? ?? '',
        memberUsernames: (j['memberUsernames'] as List?)?.map((e) => e.toString()).toList() ?? const [],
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
  String? attachmentName, attachmentKind, attachmentPath;
  Map<String, String> reactions;
  ChannelPost({
    required this.id, required this.text, required this.time,
    this.views = 0, this.forwards = 0,
    this.attachmentName, this.attachmentKind, this.attachmentPath,
    Map<String, String>? reactions,
  }) : reactions = reactions ?? {};
  Map<String, dynamic> toJson() => {
        'id': id, 'text': text, 'time': time.toIso8601String(), 'views': views,
        'attachmentName': attachmentName, 'attachmentKind': attachmentKind,
        'attachmentPath': attachmentPath, 'reactions': reactions, 'forwards': forwards,
      };
  factory ChannelPost.fromJson(Map<String, dynamic> j) => ChannelPost(
        id: j['id'] as String,
        text: j['text'] as String? ?? '',
        time: DateTime.tryParse(j['time'] as String? ?? '') ?? DateTime.now(),
        views: (j['views'] as num?)?.toInt() ?? 0,
        attachmentName: j['attachmentName'] as String?,
        attachmentKind: j['attachmentKind'] as String?,
        attachmentPath: j['attachmentPath'] as String?,
        reactions: (j['reactions'] as Map?)?.map((k, v) => MapEntry(k.toString(), v.toString())),
        forwards: (j['forwards'] as num?)?.toInt() ?? 0,
      );
}

class Channel {
  String id, name, username, description, ownerUsername;
  bool verified, subscribed, muted;
  int subscribers;
  List<ChannelPost> posts;
  Channel({
    required this.id, required this.name, required this.username,
    this.description = '', required this.ownerUsername,
    this.verified = false, this.subscribers = 0, this.subscribed = false,
    this.muted = false, this.posts = const [],
  });
  String get handle => '@$username';
  Map<String, dynamic> toJson() => {
        'id': id, 'name': name, 'username': username, 'description': description,
        'ownerUsername': ownerUsername, 'verified': verified, 'subscribers': subscribers,
        'subscribed': subscribed, 'muted': muted, 'posts': posts.map((p) => p.toJson()).toList(),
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
        muted: j['muted'] as bool? ?? false,
        posts: (j['posts'] as List?)?.map((e) => ChannelPost.fromJson(Map<String, dynamic>.from(e as Map))).toList() ?? const [],
      );
}

class StoryItem {
  String id, ownerUsername, ownerName;
  String? text, imagePath;
  DateTime time;
  List<String> viewers;
  StoryItem({
    required this.id, required this.ownerUsername, required this.ownerName,
    this.text, this.imagePath, required this.time, this.viewers = const [],
  });
  bool get isExpired => DateTime.now().difference(time).inHours >= 24;
  Map<String, dynamic> toJson() => {
        'id': id, 'ownerUsername': ownerUsername, 'ownerName': ownerName,
        'text': text, 'imagePath': imagePath, 'time': time.toIso8601String(), 'viewers': viewers,
      };
  factory StoryItem.fromJson(Map<String, dynamic> j) => StoryItem(
        id: j['id'] as String,
        ownerUsername: j['ownerUsername'] as String? ?? '',
        ownerName: j['ownerName'] as String? ?? '',
        text: j['text'] as String?,
        imagePath: j['imagePath'] as String?,
        time: DateTime.tryParse(j['time'] as String? ?? '') ?? DateTime.now(),
        viewers: (j['viewers'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      );
}

class AiTask {
  String id, text; bool done; DateTime createdAt;
  AiTask({required this.id, required this.text, this.done = false, required this.createdAt});
  Map<String, dynamic> toJson() => {'id': id, 'text': text, 'done': done, 'createdAt': createdAt.toIso8601String()};
  factory AiTask.fromJson(Map<String, dynamic> j) => AiTask(
        id: j['id'] as String, text: j['text'] as String? ?? '',
        done: j['done'] as bool? ?? false,
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}

class NearbyPerson {
  final String username, displayName, bio;
  final bool online, verified;
  final double distanceMeters;
  final String? avatarPath;
  const NearbyPerson({
    required this.username, required this.displayName, this.bio = '',
    this.online = false, this.verified = false, required this.distanceMeters, this.avatarPath,
  });
  String get handle => '@$username';
}
