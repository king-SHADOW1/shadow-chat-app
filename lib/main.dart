import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ShadowApp());
}

// ==========================================
// 1. الثيمات والحالة العامة للتطبيق
// ==========================================

const appThemes = <(String, Color, Color)>[
  ('بنفسجي', Color(0xFF6366F1), Color(0xFF818CF8)),
  ('أزرق', Color(0xFF2563EB), Color(0xFF60A5FA)),
  ('أخضر', Color(0xFF059669), Color(0xFF34D399)),
  ('ذهبي', Color(0xFFD97706), Color(0xFFFBBF24)),
  ('وردي', Color(0xFFDB2777), Color(0xFFF472B6)),
  ('سماوي', Color(0xFF0284C7), Color(0xFF38BDF8)),
  ('نيلي', Color(0xFF4F46E5), Color(0xFF818CF8)),
  ('ياقوتي', Color(0xFFDC2626), Color(0xFFF87171)),
  ('زمردي', Color(0xFF0D9488), Color(0xFF2DD4BF)),
  ('رمادي', Color(0xFF475569), Color(0xFF94A3B8)),
];

final themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.dark);
final themeColorNotifier = ValueNotifier<int>(0);
final langNotifier = ValueNotifier<String>('ar');
final appRefresh = ValueNotifier<int>(0);

Color get primary => appThemes[themeColorNotifier.value].$2;
Color get accentSoft => appThemes[themeColorNotifier.value].$3;
const green = Color(0xFF22C55E);

const languages = <(String, String)>[
  ('ar', 'العربية'),
  ('en', 'English'),
  ('fr', 'Français'),
];

String tr(String key) {
  final en = langNotifier.value == 'en';
  switch (key) {
    case 'chats':
      return en ? 'Chats' : 'المحادثات';
    case 'channels':
      return en ? 'Channels' : 'القنوات';
    case 'nearby':
      return en ? 'Nearby' : 'القريبون';
    case 'settings':
      return en ? 'Settings' : 'الإعدادات';
    case 'search':
      return en ? 'Search chats or @username' : 'ابحث في المحادثات أو @اسم_المستخدم';
    default:
      return key;
  }
}

TextDirection smartDir(String text) {
  final clean = text.trim();
  if (clean.isEmpty) {
    return langNotifier.value == 'ar' ? TextDirection.rtl : TextDirection.ltr;
  }
  final hasArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(clean);
  return hasArabic ? TextDirection.rtl : TextDirection.ltr;
}

Widget arText(
  String text, {
  TextStyle? style,
  TextAlign? textAlign,
  int? maxLines,
  TextOverflow? overflow,
}) {
  return Text(
    text,
    style: style,
    textAlign: textAlign,
    maxLines: maxLines,
    overflow: overflow,
    textDirection: smartDir(text),
  );
}

extension ThemeCtx on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get bg => isDark ? const Color(0xFF07090F) : const Color(0xFFF4F6FB);
  Color get card => isDark ? const Color(0xFF101422) : Colors.white;
  Color get fill => isDark ? const Color(0xFF171C2E) : const Color(0xFFE9EEF7);
  Color get line => isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.07);
  Color get fg => isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
  Color get sub => isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
}

// ==========================================
// 2. البيانات المشتركة والنماذج (Models)
// ==========================================

final takenNames = <String>{'admin', 'shadow', 'support', 'kira', 'lumen_ai'};

String randomCode() {
  const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
  final r = Random();
  return List.generate(8, (_) => chars[r.nextInt(chars.length)]).join();
}

String initialOf(String s) {
  final t = s.trim();
  if (t.isEmpty) return '?';
  return t.characters.first.toUpperCase();
}

class UserAccount {
  String name;
  String username;
  String phone;
  String bio;
  String bioDuration;
  bool hasPhoto;
  bool hasBanner;
  int usernameChangesThisMonth;

  UserAccount({
    required this.name,
    required this.username,
    required this.phone,
    this.bio = 'مرحبًا، أنا أستخدم Shadow Chat',
    this.bioDuration = 'دائمة',
    this.hasPhoto = false,
    this.hasBanner = true,
    this.usernameChangesThisMonth = 0,
  });

  bool get canChangeUsername => usernameChangesThisMonth < 2;
}

enum StoryMediaType { text, image, video }

class StoryItem {
  final StoryMediaType type;
  final String content;
  final Color bgColor;
  final int durationSeconds;
  final DateTime createdAt;

  StoryItem({
    required this.type,
    required this.content,
    this.bgColor = const Color(0xFF1E1B4B),
    this.durationSeconds = 10,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

class Story {
  final String name;
  final bool mine;
  final List<StoryItem> items;
  int viewers;

  Story({
    required this.name,
    this.mine = false,
    List<StoryItem>? items,
    this.viewers = 0,
  }) : items = items ?? [];
}

final List<Story> stories = [
  Story(name: 'حالتي', mine: true, viewers: 0, items: []),
];

enum InteractiveType { question, poll, quiz }

class InteractivePost {
  final InteractiveType type;
  final String title;
  final List<String> options;
  final List<int> votes;
  final int? correctOptionIndex;
  final String? explanation;
  int? mySelectedIndex;
  final List<String> answers;

  InteractivePost({
    required this.type,
    required this.title,
    this.options = const [],
    List<int>? votes,
    this.correctOptionIndex,
    this.explanation,
    this.mySelectedIndex,
    List<String>? answers,
  })  : votes = votes ?? List.filled(options.length, 0),
        answers = answers ?? [];

  int get totalVotes => votes.fold(0, (a, b) => a + b);
}

enum ChatType { direct, group, channel }

class ChatItem {
  String name, last, time, slug, members, createdAt, myRole, smartLevel, inviteCode;
  final ChatType type;
  final bool verified, ai, isPublic;
  bool online, pinned, muted, blocked, joined, leftGroup, owner;
  bool linkEnabled, smartMod, adminsOnly, reactionsEnabled;
  int unread, bgIndex;
  List<(String, String)> memberList;
  List<Msg> messages;

  ChatItem(
    this.name,
    this.last,
    this.time, {
    this.slug = '',
    this.type = ChatType.direct,
    this.verified = false,
    this.ai = false,
    this.isPublic = true,
    this.online = false,
    this.pinned = false,
    this.muted = false,
    this.blocked = false,
    this.joined = true,
    this.leftGroup = false,
    this.owner = false,
    this.linkEnabled = true,
    this.smartMod = false,
    this.adminsOnly = false,
    this.reactionsEnabled = true,
    this.unread = 0,
    this.bgIndex = 0,
    this.members = 'عضو واحد',
    this.createdAt = '2026',
    this.myRole = 'عضو',
    this.smartLevel = 'متوسط',
    String? inviteCode,
    List<(String, String)>? memberList,
    List<Msg>? messages,
  })  : inviteCode = inviteCode ?? randomCode(),
        memberList = memberList ?? [],
        messages = messages ?? [];

  bool get isStaff => owner || myRole == 'المالك' || myRole == 'مشرف';
  bool get canPostInChannel => type == ChatType.channel && isStaff;

  String get link {
    final prefix = type == ChatType.channel ? 'c' : 'g';
    return isPublic
        ? 'https://shadow.chat/$prefix/$slug'
        : 'https://shadow.chat/join/$inviteCode';
  }
}

class SavedMessageEntry {
  final String chatName;
  final Msg message;
  SavedMessageEntry({required this.chatName, required this.message});
}

final List<SavedMessageEntry> globalSavedMessages = [];

class StickerItem {
  final String label;
  final IconData icon;
  final bool withSound;
  final int seconds;
  StickerItem(this.label, this.icon, {this.withSound = false, this.seconds = 0});
}

class Msg {
  int reposts = 0;
  String? adminNote;
  String text;
  final bool mine, sticker, system, voice;
  final String time;
  final IconData? icon;
  final int voiceSeconds;
  final bool stickerWithSound;
  final InteractivePost? interactive;
  String? replyTo, reaction, sender;
  bool deletedForAll, saved, soundOn, forwarded;
  int aiFeedback;

  Msg(
    this.text,
    this.mine,
    this.time, {
    this.icon,
    this.sticker = false,
    this.system = false,
    this.voice = false,
    this.voiceSeconds = 0,
    this.stickerWithSound = false,
    this.interactive,
    this.replyTo,
    this.sender,
    this.deletedForAll = false,
    this.saved = false,
    this.soundOn = false,
    this.forwarded = false,
    this.aiFeedback = 0,
  });
}

const chatBackgrounds = <(String, List<Color>, IconData)>[
  ('ليلي هادئ', [Color(0xFF07090F), Color(0xFF111827)], Icons.nights_stay_outlined),
  ('بنفسجي داكن', [Color(0xFF0E0B1E), Color(0xFF1E1B4B)], Icons.auto_awesome_outlined),
  ('محيطي', [Color(0xFF061621), Color(0xFF0F2940)], Icons.water_outlined),
  ('زمردي', [Color(0xFF061B16), Color(0xFF0F3329)], Icons.eco_outlined),
  ('رمادي أنيق', [Color(0xFF0F1115), Color(0xFF1F242D)], Icons.blur_on_outlined),
];

// ==========================================
// 3. عناصر الواجهة المساعدة
// ==========================================

void toast(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: arText(msg, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white)),
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF1E293B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      duration: const Duration(seconds: 2),
    ),
  );
}

Widget verifiedBadge({bool owner = false, bool ai = false, double size = 16}) {
  final color = ai
      ? const Color(0xFF38BDF8)
      : owner
          ? const Color(0xFFF59E0B)
          : primary;
  return Icon(Icons.verified_rounded, size: size, color: color);
}

Widget modernIcon(IconData icon, {double size = 38, Color? color}) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: (color ?? primary).withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      child: Icon(icon, color: color ?? primary, size: size * 0.54),
    );

Widget roundAvatar(BuildContext context, {double size = 46, required Widget child}) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.fill,
        border: Border.all(color: context.line),
      ),
      alignment: Alignment.center,
      child: child,
    );

InputDecoration fieldDec(
  BuildContext context,
  String hint, {
  IconData? icon,
  String? prefixText,
  Widget? suffixIcon,
}) =>
    InputDecoration(
      hintText: hint,
      prefixText: prefixText,
      suffixIcon: suffixIcon,
      hintStyle: TextStyle(color: context.sub, fontSize: 13.5),
      prefixIcon: icon == null ? null : Icon(icon, color: primary, size: 20),
      filled: true,
      fillColor: context.fill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: context.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: context.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: primary, width: 1.5),
      ),
    );

Widget primaryButton(String text, VoidCallback onTap) => SizedBox(
      width: double.infinity,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [primary, accentSoft]),
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: primary.withValues(alpha: 0.32),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
          ),
          child: arText(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );

Widget ghostButton(BuildContext context, String text, VoidCallback onTap) => SizedBox(
      width: double.infinity,
      height: 46,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: context.line),
          backgroundColor: context.fill,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: arText(text, style: TextStyle(color: context.fg, fontSize: 14)),
      ),
    );

class Glass extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  const Glass({super.key, required this.child, this.radius = 20, this.padding});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: context.card.withValues(alpha: context.isDark ? 0.80 : 0.94),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: context.line),
          ),
          child: child,
        ),
      );
}

class Bg extends StatelessWidget {
  const Bg({super.key});
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.0, -0.55),
            radius: 1.35,
            colors: context.isDark
                ? [primary.withValues(alpha: 0.22), const Color(0xFF090C18), const Color(0xFF060811)]
                : [primary.withValues(alpha: 0.12), const Color(0xFFF4F6FB)],
          ),
        ),
      );
}

class PlaneLogo extends StatelessWidget {
  final double size;
  const PlaneLogo({super.key, this.size = 110});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primary.withValues(alpha: 0.12),
                border: Border.all(color: primary.withValues(alpha: 0.35), width: 1.2),
              ),
            ),
            Transform.rotate(
              angle: -0.22,
              child: Container(
                width: size * 0.86,
                height: size * 0.62,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(size),
                  border: Border.all(color: accentSoft.withValues(alpha: 0.45), width: 1.4),
                ),
              ),
            ),
            Icon(Icons.send_rounded, size: size * 0.42, color: Colors.white),
          ],
        ),
      );
}

class UsernameField extends StatefulWidget {
  final TextEditingController controller;
  const UsernameField({super.key, required this.controller});
  @override
  State<UsernameField> createState() => _UsernameFieldState();
}

class _UsernameFieldState extends State<UsernameField> {
  @override
  Widget build(BuildContext context) {
    final s = widget.controller.text.trim().toLowerCase();
    final valid = s.isEmpty || RegExp(r'^[a-z][a-z0-9_]{3,19}$').hasMatch(s);
    final taken = takenNames.contains(s);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(
        controller: widget.controller,
        textDirection: TextDirection.ltr,
        onChanged: (_) => setState(() {}),
        style: TextStyle(color: context.fg),
        decoration: fieldDec(
          context,
          'username',
          icon: Icons.alternate_email_rounded,
        ),
      ),
      if (s.isNotEmpty) ...[
        const SizedBox(height: 5),
        arText(
          !valid
              ? 'يبدأ بحرف إنجليزي، من 4 إلى 20 حرف/رقم'
              : taken
                  ? 'هذا الاسم مستخدم بالفعل'
                  : 'متاح للاستخدام',
          style: TextStyle(
            fontSize: 12,
            color: !valid || taken ? Colors.redAccent : green,
          ),
        ),
      ],
    ]);
  }
}

void reportSheet(BuildContext context, String target) {
  showModalBottomSheet(
    context: context,
    backgroundColor: context.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (_) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(height: 14),
        arText(
          'إبلاغ عن $target',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.fg),
        ),
        for (final r in ['محتوى مزعج', 'احتيال أو انتحال', 'محتوى غير لائق', 'سبب آخر'])
          ListTile(
            title: arText(r, style: TextStyle(color: context.fg)),
            onTap: () {
              Navigator.pop(context);
              toast(context, 'تم إرسال البلاغ للمراجعة');
            },
          ),
        const SizedBox(height: 10),
      ]),
    ),
  );
}

// ==========================================
// 4. التطبيق وشاشات الدخول والتأكيد
// ==========================================

class ShadowApp extends StatelessWidget {
  const ShadowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([themeNotifier, themeColorNotifier, langNotifier, appRefresh]),
      builder: (_, __) => Directionality(
        textDirection: TextDirection.rtl,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Shadow Chat',
          themeMode: themeNotifier.value,
          theme: ThemeData(
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF4F6FB),
            colorScheme: ColorScheme.fromSeed(seedColor: primary, brightness: Brightness.light),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF07090F),
            colorScheme: ColorScheme.fromSeed(seedColor: primary, brightness: Brightness.dark),
          ),
          home: const AuthScreen(),
        ),
      ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthState();
}

class _AuthState extends State<AuthScreen> {
  bool isLogin = true;
  final name = TextEditingController();
  final username = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();
  bool obscure = true;

  void submit() {
    if (!isLogin && name.text.trim().isEmpty) {
      return toast(context, 'اكتب اسمك أولًا');
    }
    if (phone.text.trim().isEmpty) {
      return toast(context, 'اكتب رقم الهاتف');
    }
    if (password.text.length < 6) {
      return toast(context, 'كلمة السر يجب ألا تقل عن 6 أحرف');
    }
    final userObj = UserAccount(
      name: isLogin ? (name.text.trim().isEmpty ? 'مستخدم Shadow' : name.text.trim()) : name.text.trim(),
      username: username.text.trim().replaceAll('@', '').isEmpty
          ? 'shadow_user'
          : username.text.trim().replaceAll('@', ''),
      phone: phone.text.trim(),
    );
    if (isLogin) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => HomeScreen(initialAccount: userObj)),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => OtpScreen(account: userObj)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: Bg()),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(children: [
                const PlaneLogo(size: 112),
                const SizedBox(height: 18),
                const Text(
                  'Shadow Chat',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 6),
                arText(
                  isLogin ? 'سجّل الدخول للمتابعة' : 'أنشئ حسابك الجديد',
                  style: TextStyle(color: context.sub, fontSize: 14),
                ),
                const SizedBox(height: 24),
                Glass(
                  radius: 26,
                  padding: const EdgeInsets.all(20),
                  child: Column(children: [
                    if (!isLogin) ...[
                      TextField(
                        controller: name,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(color: context.fg),
                        decoration: fieldDec(context, 'الاسم الكامل', icon: Icons.person_outline_rounded),
                      ),
                      const SizedBox(height: 12),
                      UsernameField(controller: username),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: phone,
                      keyboardType: TextInputType.phone,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(color: context.fg),
                      decoration: fieldDec(context, '+2010...', icon: Icons.phone_outlined),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: password,
                      obscureText: obscure,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(color: context.fg),
                      decoration: fieldDec(
                        context,
                        'كلمة السر',
                        icon: Icons.lock_outline_rounded,
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => obscure = !obscure),
                          icon: Icon(
                            obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            color: context.sub,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    primaryButton(isLogin ? 'دخول' : 'إنشاء حساب', submit),
                    if (isLogin) ...[
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () => showForgotPasswordDialog(context),
                        child: arText('نسيت كلمة السر؟', style: TextStyle(color: accentSoft, fontSize: 13.5)),
                      ),
                    ],
                  ]),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => setState(() => isLogin = !isLogin),
                  child: arText(
                    isLogin ? 'ليس لديك حساب؟ أنشئ حسابًا' : 'لديك حساب بالفعل؟ سجّل الدخول',
                    style: TextStyle(color: accentSoft, fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

class OtpScreen extends StatefulWidget {
  final UserAccount account;
  const OtpScreen({super.key, required this.account});
  @override
  State<OtpScreen> createState() => _OtpState();
}

class _OtpState extends State<OtpScreen> {
  final List<TextEditingController> ctrls = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> nodes = List.generate(6, (_) => FocusNode());
  int secondsLeft = 59;
  Timer? countdown;

  @override
  void initState() {
    super.initState();
    countdown = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (secondsLeft > 0) {
        setState(() => secondsLeft--);
      } else {
        countdown?.cancel();
      }
    });
  }

  @override
  void dispose() {
    countdown?.cancel();
    for (final c in ctrls) {
      c.dispose();
    }
    for (final n in nodes) {
      n.dispose();
    }
    super.dispose();
  }

  String get joinedCode => ctrls.map((c) => c.text.trim()).join();

  void verify() {
    if (joinedCode.length < 6) return toast(context, 'أدخل رمز التأكيد المكون من 6 أرقام');
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => HomeScreen(initialAccount: widget.account)),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(children: [
          const Positioned.fill(child: Bg()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 18),
                const PlaneLogo(size: 108),
                const SizedBox(height: 22),
                arText(
                  'أرسل الرمز عبر تيليجرام',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.account.phone,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(color: context.sub, fontSize: 15),
                ),
                const SizedBox(height: 28),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(6, (i) {
                      final focused = nodes[i].hasFocus;
                      return SizedBox(
                        width: 48,
                        height: 58,
                        child: TextField(
                          controller: ctrls[i],
                          focusNode: nodes[i],
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          maxLength: 1,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            filled: true,
                            fillColor: context.card.withValues(alpha: 0.78),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: context.line),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: focused ? accentSoft : primary, width: 1.8),
                            ),
                          ),
                          onChanged: (val) {
                            setState(() {});
                            if (val.isNotEmpty && i < 5) {
                              nodes[i + 1].requestFocus();
                            } else if (val.isEmpty && i > 0) {
                              nodes[i - 1].requestFocus();
                            }
                          },
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 26),
                primaryButton('تأكيد', verify),
                const SizedBox(height: 18),
                arText(
                  secondsLeft > 0 ? 'إعادة الإرسال بعد $secondsLeft ثانية' : 'يمكنك إعادة إرسال الرمز الآن',
                  style: TextStyle(color: context.sub, fontSize: 13.5),
                ),
              ]),
            ),
          ),
        ]),
      );
}
// ==========================================
// 5. الشاشة الرئيسية وتعدد الحسابات والإعدادات
// ==========================================

class HomeScreen extends StatefulWidget {
  final UserAccount initialAccount;
  const HomeScreen({super.key, required this.initialAccount});
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> {
  int tab = 0, filter = 0;
  String query = '';
  bool offlineMode = false, notifications = true, readReceipts = true;
  bool myLinkEnabled = true, searchByUsername = true;
  bool searchByPhone = true, hidePhone = false;
  bool aiEnabled = true, appLock = false;
  String lockType = 'رقم سري';
  String myCode = randomCode();
  String lastSeenWho = 'الكل', photoWho = 'الكل', addMeWho = 'جهات اتصالي';

  late final List<UserAccount> accounts;
  int activeAccountIndex = 0;
  UserAccount get me => accounts[activeAccountIndex];

  final chats = <ChatItem>[];

  @override
  void initState() {
    super.initState();
    accounts = [widget.initialAccount];
  }

  List<ChatItem> get visibleChats {
    var list = chats.where((c) => c.type != ChatType.channel && c.name.contains(query)).toList();
    if (filter == 1) list = list.where((c) => c.type == ChatType.direct).toList();
    if (filter == 2) list = list.where((c) => c.type == ChatType.group).toList();
    list.sort((a, b) => (b.pinned ? 1 : 0).compareTo(a.pinned ? 1 : 0));
    return list;
  }

  List<ChatItem> get channels => chats.where((c) => c.type == ChatType.channel).toList();

  void openChat(ChatItem c) => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => ChatScreen(item: c, senderName: me.name)))
      .then((_) => setState(() {}));

  void sheet(Widget child) => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: context.card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        builder: (_) => SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            child: child,
          ),
        ),
      );

  void _addSecondAccountSheet() {
    final nCtrl = TextEditingController();
    final uCtrl = TextEditingController();
    final pCtrl = TextEditingController();
    sheet(Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          arText(
            'إضافة حساب آخر',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: nCtrl,
            textDirection: TextDirection.rtl,
            style: TextStyle(color: context.fg),
            decoration: fieldDec(context, 'الاسم الكامل', icon: Icons.person_outline_rounded),
          ),
          const SizedBox(height: 10),
          UsernameField(controller: uCtrl),
          const SizedBox(height: 10),
          TextField(
            controller: pCtrl,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            style: TextStyle(color: context.fg),
            decoration: fieldDec(context, '+2010...', icon: Icons.phone_outlined),
          ),
          const SizedBox(height: 16),
          primaryButton('إضافة والتبديل للحساب', () {
            if (nCtrl.text.trim().isEmpty || pCtrl.text.trim().isEmpty) {
              return toast(context, 'أدخل الاسم ورقم الهاتف');
            }
            setState(() {
              accounts.add(UserAccount(
                name: nCtrl.text.trim(),
                username: uCtrl.text.trim().replaceAll('@', '').isEmpty
                    ? 'account_${accounts.length + 1}'
                    : uCtrl.text.trim().replaceAll('@', ''),
                phone: pCtrl.text.trim(),
              ));
              activeAccountIndex = accounts.length - 1;
            });
            Navigator.pop(context);
            toast(context, 'تم التبديل إلى ${me.name}');
          }),
        ],
      ),
    ));
  }

  void _switchAccountSheet() {
    sheet(Column(mainAxisSize: MainAxisSize.min, children: [
      const SizedBox(height: 14),
      arText(
        'الحسابات على الجهاز',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.fg),
      ),
      const SizedBox(height: 8),
      for (int i = 0; i < accounts.length; i++)
        ListTile(
          leading: roundAvatar(
            context,
            size: 42,
            child: Text(
              initialOf(accounts[i].name),
              style: TextStyle(color: primary, fontWeight: FontWeight.bold),
            ),
          ),
          title: arText(accounts[i].name, style: TextStyle(color: context.fg)),
          subtitle: Text(
            '@${accounts[i].username} · ${accounts[i].phone}',
            textDirection: TextDirection.ltr,
            style: TextStyle(color: context.sub, fontSize: 12),
          ),
          trailing: i == activeAccountIndex ? Icon(Icons.check_circle_rounded, color: primary) : null,
          onTap: () {
            setState(() => activeAccountIndex = i);
            Navigator.pop(context);
            toast(context, 'تم التبديل إلى ${me.name}');
          },
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: ghostButton(context, 'إضافة حساب آخر', () {
          Navigator.pop(context);
          _addSecondAccountSheet();
        }),
      ),
    ]));
  }

  void _openSavedMessagesPage() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => StatefulBuilder(
        builder: (context, setLocal) => Scaffold(
          body: Stack(children: [
            const Positioned.fill(child: Bg()),
            SafeArea(
              child: Column(children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                  child: Row(children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.arrow_forward_rounded, color: context.fg),
                    ),
                    arText(
                      'الرسائل المحفوظة',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg),
                    ),
                  ]),
                ),
                Expanded(
                  child: globalSavedMessages.isEmpty
                      ? Center(
                          child: arText(
                            'لا توجد رسائل محفوظة بعد',
                            style: TextStyle(color: context.sub, fontSize: 14),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(14),
                          itemCount: globalSavedMessages.length,
                          itemBuilder: (_, i) {
                            final entry = globalSavedMessages[i];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Glass(
                                radius: 18,
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(children: [
                                      arText(
                                        entry.chatName,
                                        style: TextStyle(
                                          color: primary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const Spacer(),
                                      arText(
                                        entry.message.time,
                                        style: TextStyle(color: context.sub, fontSize: 11),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline_rounded, size: 18),
                                        color: Colors.redAccent,
                                        onPressed: () {
                                          entry.message.saved = false;
                                          globalSavedMessages.removeAt(i);
                                          setLocal(() {});
                                          setState(() {});
                                        },
                                      ),
                                    ]),
                                    arText(
                                      entry.message.text,
                                      style: TextStyle(color: context.fg, fontSize: 14.5),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ]),
            ),
          ]),
        ),
      ),
    ));
  }

  void _openBlockedUsersPage() {
    final blockedChats = chats.where((c) => c.blocked).toList();
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => StatefulBuilder(
        builder: (context, setLocal) => Scaffold(
          body: Stack(children: [
            const Positioned.fill(child: Bg()),
            SafeArea(
              child: Column(children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                  child: Row(children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.arrow_forward_rounded, color: context.fg),
                    ),
                    arText(
                      'المحظورون',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg),
                    ),
                  ]),
                ),
                Expanded(
                  child: blockedChats.isEmpty
                      ? Center(
                          child: arText(
                            'لا يوجد مستخدمون محظورون',
                            style: TextStyle(color: context.sub, fontSize: 14),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(14),
                          itemCount: blockedChats.length,
                          itemBuilder: (_, i) {
                            final b = blockedChats[i];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Glass(
                                radius: 18,
                                child: ListTile(
                                  leading: roundAvatar(
                                    context,
                                    size: 42,
                                    child: Text(
                                      initialOf(b.name),
                                      style: TextStyle(color: primary, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  title: arText(b.name, style: TextStyle(color: context.fg)),
                                  subtitle: Text(
                                    '@${b.slug}',
                                    textDirection: TextDirection.ltr,
                                    style: TextStyle(color: context.sub, fontSize: 12),
                                  ),
                                  trailing: TextButton(
                                    onPressed: () {
                                      b.blocked = false;
                                      blockedChats.removeAt(i);
                                      setLocal(() {});
                                      setState(() {});
                                      toast(context, 'تم إلغاء الحظر');
                                    },
                                    child: arText('إلغاء الحظر', style: TextStyle(color: primary)),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ]),
            ),
          ]),
        ),
      ),
    ));
  }

  void _openStorageAndHelpSheet({required bool isStorage}) {
    sheet(Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          arText(
            isStorage ? 'التخزين والبيانات' : 'المساعدة والدعم',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg),
          ),
          const SizedBox(height: 14),
          if (isStorage) ...[
            arText('عدد المحادثات والقنوات: ${chats.length}', style: TextStyle(color: context.fg)),
            const SizedBox(height: 6),
            arText(
              'الرسائل المحفوظة: ${globalSavedMessages.length}',
              style: TextStyle(color: context.fg),
            ),
            const SizedBox(height: 6),
            arText(
              'الحالات الحالية: ${stories.fold<int>(0, (acc, s) => acc + s.items.length)}',
              style: TextStyle(color: context.fg),
            ),
            const SizedBox(height: 16),
            ghostButton(context, 'مسح الرسائل المحفوظة', () {
              setState(() {
                for (final e in globalSavedMessages) {
                  e.message.saved = false;
                }
                globalSavedMessages.clear();
              });
              Navigator.pop(context);
              toast(context, 'تم مسح الرسائل المحفوظة');
            }),
          ] else ...[
            arText(
              'لنشر استطلاع رأي أو اختبار أو سؤال، افتح قناة أو مجموعة تكون فيها مالكًا أو مشرفًا ثم اضغط على (+).',
              style: TextStyle(color: context.fg, fontSize: 13.5),
            ),
            const SizedBox(height: 8),
            arText(
              'من قسم حالتي في القنوات يمكنك نشر حالة نصية أو صورة أو فيديو.',
              style: TextStyle(color: context.fg, fontSize: 13.5),
            ),
            const SizedBox(height: 8),
            arText(
              'ربط السيرفر الحقيقي والوسائط والبصمة متاح كخطوة لاحقة عند الرغبة.',
              style: TextStyle(color: context.sub, fontSize: 12.5),
            ),
            const SizedBox(height: 16),
            primaryButton('حسنًا', () => Navigator.pop(context)),
          ],
        ],
      ),
    ));
  }

  void _addStorySheet() {
    StoryMediaType mediaType = StoryMediaType.text;
    Color selectedBg = const Color(0xFF1E1B4B);
    int duration = 10;
    final contentCtrl = TextEditingController();
    const palette = [
      Color(0xFF1E1B4B),
      Color(0xFF0F2940),
      Color(0xFF0F3329),
      Color(0xFF3B1228),
      Color(0xFF272013),
    ];

    sheet(StatefulBuilder(
      builder: (context, setLocal) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            arText(
              'إضافة حالة جديدة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg),
            ),
            const SizedBox(height: 12),
            Row(children: [
              for (final item in [
                (StoryMediaType.text, 'نص', Icons.text_fields_rounded),
                (StoryMediaType.image, 'صورة', Icons.image_outlined),
                (StoryMediaType.video, 'فيديو', Icons.videocam_outlined),
              ])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GestureDetector(
                      onTap: () => setLocal(() => mediaType = item.$1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          gradient: mediaType == item.$1 ? LinearGradient(colors: [primary, accentSoft]) : null,
                          color: mediaType == item.$1 ? null : context.fill,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: mediaType == item.$1 ? Colors.transparent : context.line,
                          ),
                        ),
                        child: Column(children: [
                          Icon(
                            item.$3,
                            size: 20,
                            color: mediaType == item.$1 ? Colors.white : context.sub,
                          ),
                          const SizedBox(height: 4),
                          arText(
                            item.$2,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: mediaType == item.$1 ? Colors.white : context.fg,
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 12),
            TextField(
              controller: contentCtrl,
              maxLines: 2,
              textDirection: TextDirection.rtl,
              style: TextStyle(color: context.fg),
              decoration: fieldDec(
                context,
                mediaType == StoryMediaType.text
                    ? 'اكتب نص الحالة'
                    : mediaType == StoryMediaType.image
                        ? 'اكتب عنوان أو وصف الصورة'
                        : 'اكتب عنوان أو وصف الفيديو',
              ),
            ),
            if (mediaType == StoryMediaType.video) ...[
              const SizedBox(height: 8),
              Row(children: [
                arText('مدة الفيديو: $duration ثانية', style: TextStyle(color: context.sub, fontSize: 12.5)),
                Expanded(
                  child: Slider(
                    value: duration.toDouble(),
                    min: 3,
                    max: 60,
                    activeColor: primary,
                    onChanged: (v) => setLocal(() => duration = v.round()),
                  ),
                ),
              ]),
            ],
            const SizedBox(height: 8),
            arText('لون الخلفية', style: TextStyle(color: context.sub, fontSize: 12.5)),
            const SizedBox(height: 8),
            Row(children: [
              for (final col in palette)
                GestureDetector(
                  onTap: () => setLocal(() => selectedBg = col),
                  child: Container(
                    width: 32,
                    height: 32,
                    margin: const EdgeInsets.only(left: 10),
                    decoration: BoxDecoration(
                      color: col,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selectedBg == col ? Colors.white : Colors.white24,
                        width: selectedBg == col ? 2.5 : 1,
                      ),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 16),
            primaryButton('نشر الحالة', () {
              final text = contentCtrl.text.trim();
              if (text.isEmpty) return toast(context, 'أدخل محتوى الحالة أولًا');
              setState(() {
                stories.first.items.add(StoryItem(
                  type: mediaType,
                  content: text,
                  bgColor: selectedBg,
                  durationSeconds: duration,
                ));
              });
              Navigator.pop(context);
              toast(context, 'تم نشر الحالة');
            }),
          ],
        ),
      ),
    ));
  }

  void createMenu() {
    sheet(Column(mainAxisSize: MainAxisSize.min, children: [
      const SizedBox(height: 14),
      ListTile(
        leading: modernIcon(Icons.chat_bubble_outline_rounded, size: 36),
        title: arText('محادثة جديدة', style: TextStyle(color: context.fg)),
        onTap: () {
          Navigator.pop(context);
          _contactsSheet();
        },
      ),
      ListTile(
        leading: modernIcon(Icons.groups_2_outlined, size: 36),
        title: arText('مجموعة جديدة', style: TextStyle(color: context.fg)),
        onTap: () {
          Navigator.pop(context);
          createGroupOrChannel(ChatType.group);
        },
      ),
      ListTile(
        leading: modernIcon(Icons.campaign_outlined, size: 36),
        title: arText('قناة جديدة', style: TextStyle(color: context.fg)),
        onTap: () {
          Navigator.pop(context);
          createGroupOrChannel(ChatType.channel);
        },
      ),
      const SizedBox(height: 12),
    ]));
  }

  Future<void> createGroupOrChannel(ChatType type) async {
    final created = await Navigator.of(context)
        .push<ChatItem>(MaterialPageRoute(builder: (_) => CreateScreen(type: type)));
    if (created != null) {
      setState(() {
        chats.insert(0, created);
        tab = type == ChatType.channel ? 1 : 0;
      });
      toast(context, 'تم الإنشاء');
    }
  }

  void chatOptions(ChatItem c) {
    sheet(Column(mainAxisSize: MainAxisSize.min, children: [
      const SizedBox(height: 12),
      arText(c.name, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.fg)),
      const SizedBox(height: 8),
      ListTile(
        leading: modernIcon(
          c.muted ? Icons.notifications_none_rounded : Icons.notifications_off_outlined,
          size: 36,
        ),
        title: arText(c.muted ? 'إلغاء الكتم' : 'كتم الإشعارات', style: TextStyle(color: context.fg)),
        onTap: () {
          setState(() => c.muted = !c.muted);
          Navigator.pop(context);
          toast(context, c.muted ? 'تم الكتم' : 'تم إلغاء الكتم');
        },
      ),
      ListTile(
        leading: modernIcon(c.pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined, size: 36),
        title: arText(c.pinned ? 'إلغاء التثبيت' : 'تثبيت في الأعلى', style: TextStyle(color: context.fg)),
        onTap: () {
          setState(() => c.pinned = !c.pinned);
          Navigator.pop(context);
        },
      ),
      if (c.type == ChatType.direct)
        ListTile(
          leading: modernIcon(
            Icons.block_outlined,
            size: 36,
            color: c.blocked ? primary : Colors.redAccent,
          ),
          title: arText(
            c.blocked ? 'إلغاء الحظر' : 'حظر',
            style: TextStyle(color: c.blocked ? context.fg : Colors.redAccent),
          ),
          onTap: () {
            setState(() => c.blocked = !c.blocked);
            Navigator.pop(context);
            toast(context, c.blocked ? 'تم الحظر' : 'تم إلغاء الحظر');
          },
        ),
      ListTile(
        leading: modernIcon(Icons.flag_outlined, size: 36, color: Colors.redAccent),
        title: arText('إبلاغ', style: const TextStyle(color: Colors.redAccent)),
        onTap: () {
          Navigator.pop(context);
          reportSheet(context, c.name);
        },
      ),
      if (c.type != ChatType.direct)
        ListTile(
          leading: modernIcon(
            c.joined ? Icons.exit_to_app_rounded : Icons.group_add_outlined,
            size: 36,
            color: c.joined ? Colors.redAccent : primary,
          ),
          title: arText(
            c.type == ChatType.channel
                ? (c.joined ? 'إلغاء الاشتراك' : 'اشتراك')
                : (c.joined ? 'مغادرة المجموعة' : 'انضمام إلى المجموعة'),
            style: TextStyle(color: c.joined ? Colors.redAccent : context.fg),
          ),
          onTap: () {
            setState(() {
              c.joined = !c.joined;
              if (c.type == ChatType.group) c.leftGroup = !c.joined;
            });
            Navigator.pop(context);
            toast(
              context,
              c.joined ? 'تم الانضمام' : 'خرجت، المحادثة موجودة ولن تصلك الرسائل الجديدة',
            );
          },
        ),
      ListTile(
        leading: modernIcon(Icons.delete_outline_rounded, size: 36, color: Colors.redAccent),
        title: arText(
          c.type == ChatType.channel ? 'حذف القناة من عندي' : 'حذف المحادثة',
          style: const TextStyle(color: Colors.redAccent),
        ),
        onTap: () {
          setState(() => chats.remove(c));
          Navigator.pop(context);
          toast(context, 'تم حذف المحادثة');
        },
      ),
      const SizedBox(height: 12),
    ]));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_chatsPage(), _channelsPage(), _nearbyPage(), _settingsPage()];
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: Bg()),
        SafeArea(
          bottom: false,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, 0.02), end: Offset.zero).animate(anim),
                child: child,
              ),
            ),
            child: KeyedSubtree(key: ValueKey(tab), child: pages[tab]),
          ),
        ),
        if (tab == 0 || tab == 1) ...[
          if (aiEnabled)
            Positioned(
              left: 16,
              bottom: 154,
              child: GestureDetector(
                onTap: () => openChat(ChatItem(
                  'LUMEN AI',
                  '',
                  'الآن',
                  slug: 'lumen_ai',
                  verified: true,
                  ai: true,
                  online: true,
                )),
                child: Stack(clipBehavior: Clip.none, children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [primary, accentSoft]),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 24),
                  ),
                  Positioned(
                    bottom: -2,
                    left: -2,
                    child: verifiedBadge(ai: true, size: 16),
                  ),
                ]),
              ),
            ),
          Positioned(
            left: 16,
            bottom: 92,
            child: GestureDetector(
              onTap: createMenu,
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(17),
                  gradient: LinearGradient(colors: [primary, accentSoft]),
                ),
                child: const Icon(Icons.edit_outlined, color: Colors.white, size: 22),
              ),
            ),
          ),
        ],
        Positioned(left: 0, right: 0, bottom: 0, child: _nav()),
      ]),
    );
  }

  Widget _nav() {
    final items = [
      (Icons.forum_outlined, Icons.forum_rounded, tr('chats')),
      (Icons.campaign_outlined, Icons.campaign_rounded, tr('channels')),
      (Icons.radar_outlined, Icons.radar_rounded, tr('nearby')),
      (Icons.settings_outlined, Icons.settings_rounded, tr('settings')),
    ];
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
          decoration: BoxDecoration(
            color: context.card.withValues(alpha: 0.85),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: context.line)),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: List.generate(items.length, (i) {
                final selected = tab == i;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => tab = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 320),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        gradient: selected
                            ? LinearGradient(colors: [
                                primary.withValues(alpha: 0.25),
                                accentSoft.withValues(alpha: 0.25),
                              ])
                            : null,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(
                          selected ? items[i].$2 : items[i].$1,
                          size: selected ? 24 : 22,
                          color: selected ? primary : context.sub,
                        ),
                        const SizedBox(height: 3),
                        arText(
                          items[i].$3,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                            color: selected ? context.fg : context.sub,
                          ),
                        ),
                      ]),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Row(children: [
          arText(
            title,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: context.fg,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: accounts.length > 1 ? _switchAccountSheet : null,
            onLongPress: _switchAccountSheet,
            child: roundAvatar(
              context,
              size: 38,
              child: Text(
                initialOf(me.name),
                style: TextStyle(color: primary, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ]),
      );

  Widget _storiesRow() => SizedBox(
        height: 108,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          itemCount: stories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (_, i) {
            final s = stories[i];
            return GestureDetector(
              onTap: () {
                if (s.mine && s.items.isEmpty) {
                  _addStorySheet();
                  return;
                }
                Navigator.of(context)
                    .push(MaterialPageRoute(
                      builder: (_) => StoryViewer(
                        story: s,
                        onAddNew: s.mine ? _addStorySheet : null,
                      ),
                    ))
                    .then((_) => setState(() {}));
              },
              onLongPress: s.mine ? _addStorySheet : null,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [primary, accentSoft]),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(shape: BoxShape.circle, color: context.bg),
                    child: Stack(children: [
                      roundAvatar(
                        context,
                        size: 52,
                        child: Text(
                          initialOf(s.mine ? me.name : s.name),
                          style: TextStyle(
                            color: primary,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (s.mine)
                        Positioned(
                          bottom: 0,
                          left: 0,
                          child: GestureDetector(
                            onTap: _addStorySheet,
                            child: Container(
                              width: 19,
                              height: 19,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: [primary, accentSoft]),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.add_rounded, size: 13, color: Colors.white),
                            ),
                          ),
                        ),
                    ]),
                  ),
                ),
                const SizedBox(height: 5),
                arText(
                  s.mine ? (s.items.isEmpty ? 'أضف حالة' : 'حالتي') : s.name,
                  style: TextStyle(fontSize: 12, color: context.fg),
                ),
              ]),
            );
          },
        ),
      );

  Widget _chatsPage() {
    final filters = ['الكل', 'محادثات', 'مجموعات'];
    return Column(children: [
      _header('Shadow Chat'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: SizedBox(
          height: 42,
          child: TextField(
            textDirection: TextDirection.rtl,
            onChanged: (v) => setState(() => query = v.trim()),
            style: TextStyle(color: context.fg, fontSize: 14),
            decoration: InputDecoration(
              hintText: tr('search'),
              hintStyle: TextStyle(color: context.sub, fontSize: 13),
              prefixIcon: Icon(Icons.search_rounded, size: 19, color: context.sub),
              filled: true,
              fillColor: context.fill,
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(21),
                borderSide: BorderSide(color: context.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(21),
                borderSide: BorderSide(color: context.line),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(21),
                borderSide: BorderSide(color: primary),
              ),
            ),
          ),
        ),
      ),
      SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          itemCount: filters.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final selected = filter == i;
            return GestureDetector(
              onTap: () => setState(() => filter = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                decoration: BoxDecoration(
                  gradient: selected ? LinearGradient(colors: [primary, accentSoft]) : null,
                  color: selected ? null : context.fill,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: selected ? Colors.transparent : context.line),
                ),
                child: arText(
                  filters[i],
                  style: TextStyle(fontSize: 13, color: selected ? Colors.white : context.sub),
                ),
              ),
            );
          },
        ),
      ),
      Expanded(
        child: visibleChats.isEmpty
            ? Center(
                child: arText(
                  'لا توجد محادثات بعد',
                  style: TextStyle(color: context.sub, fontSize: 14),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 104),
                itemCount: visibleChats.length,
                itemBuilder: (_, i) => _chatCard(visibleChats[i]),
              ),
      ),
    ]);
  }

  Widget _channelsPage() {
    Widget section(String title, List<ChatItem> list) => list.isEmpty
        ? const SizedBox.shrink()
        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 14, 6, 8),
              child: arText(
                title,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: context.fg),
              ),
            ),
            for (final c in list) _chatCard(c),
          ]);
    return Column(children: [
      _header(tr('channels')),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 104),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
              child: Row(children: [
                arText(
                  'الحالات',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: context.fg),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _addStorySheet,
                  icon: Icon(Icons.add_circle_outline_rounded, size: 17, color: primary),
                  label: arText('حالة جديدة', style: TextStyle(color: primary, fontSize: 12.5)),
                ),
              ]),
            ),
            _storiesRow(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(children: [
                section('قنواتي', channels.where((c) => c.joined).toList()),
                section('اكتشف قنوات', channels.where((c) => !c.joined).toList()),
              ]),
            ),
          ],
        ),
      ),
    ]);
  }

  Widget _chatCard(ChatItem c) {
    final icon = c.type == ChatType.group
        ? Icons.groups_2_outlined
        : c.type == ChatType.channel
            ? Icons.campaign_outlined
            : null;
    final showBadge = c.verified || c.owner || c.ai;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Glass(
        radius: 18,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => openChat(c),
          onLongPress: () => chatOptions(c),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(children: [
              Stack(children: [
                roundAvatar(
                  context,
                  size: 46,
                  child: icon != null
                      ? Icon(icon, color: primary, size: 22)
                      : Text(
                          initialOf(c.name),
                          style: TextStyle(
                            color: primary,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
                if (c.online)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    child: Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        color: green,
                        shape: BoxShape.circle,
                        border: Border.all(color: context.bg, width: 2),
                      ),
                    ),
                  ),
              ]),
              const SizedBox(width: 11),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Flexible(
                      child: arText(
                        c.name,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          color: context.fg,
                          fontWeight: c.unread > 0 && !c.muted ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (showBadge) ...[
                      const SizedBox(width: 4),
                      verifiedBadge(owner: c.owner, ai: c.ai, size: 14),
                    ],
                    if (c.pinned) ...[
                      const SizedBox(width: 5),
                      Icon(Icons.push_pin_outlined, size: 12, color: context.sub),
                    ],
                    if (c.muted) ...[
                      const SizedBox(width: 5),
                      Icon(Icons.notifications_off_outlined, size: 13, color: context.sub),
                    ],
                    if (c.blocked) ...[
                      const SizedBox(width: 5),
                      const Icon(Icons.block_outlined, size: 13, color: Colors.redAccent),
                    ],
                  ]),
                  const SizedBox(height: 2),
                  arText(
                    c.blocked
                        ? 'محظور'
                        : c.leftGroup
                            ? 'خرجت من المجموعة'
                            : c.type != ChatType.direct && !c.joined
                                ? '${c.members} · لم تنضم بعد'
                                : c.last,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: c.unread > 0 && !c.muted ? context.fg : context.sub,
                    ),
                  ),
                ]),
              ),
              const SizedBox(width: 8),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                arText(
                  c.time,
                  style: TextStyle(
                    fontSize: 11,
                    color: c.unread > 0 && !c.muted ? primary : context.sub,
                  ),
                ),
                const SizedBox(height: 5),
                if (c.unread > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                    decoration: BoxDecoration(
                      gradient: c.muted ? null : LinearGradient(colors: [primary, accentSoft]),
                      color: c.muted ? context.sub : null,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(
                      '${c.unread}',
                      style: const TextStyle(fontSize: 11, color: Colors.white),
                    ),
                  )
                else
                  const SizedBox(height: 16),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _nearbyPage() {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(20),
        child: Align(
          alignment: Alignment.centerRight,
          child: arText(
            'القريبون منك',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: context.fg),
          ),
        ),
      ),
      const PlaneLogo(size: 160),
      const SizedBox(height: 12),
      arText(
        offlineMode
            ? 'وضع عدم الاتصال مفعّل، جارٍ البحث عن الأجهزة القريبة'
            : 'فعّل وضع عدم الاتصال للبحث عن القريبين منك',
        textAlign: TextAlign.center,
        style: TextStyle(color: context.sub, fontSize: 13),
      ),
      const SizedBox(height: 18),
      Expanded(
        child: Center(
          child: arText(
            'لا يوجد مستخدمون قريبون ظاهرون الآن',
            style: TextStyle(color: context.sub, fontSize: 14),
          ),
        ),
      ),
    ]);
  }

  Widget _group(List<Widget> children) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.line),
        ),
        child: Column(children: [
          for (int i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1) Divider(height: 1, indent: 62, color: context.line),
          ],
        ]),
      );

  Widget _tile(
    IconData icon,
    String title, {
    String? sub,
    VoidCallback? onTap,
    Widget? trailing,
    Color? color,
  }) {
    return ListTile(
      dense: true,
      leading: modernIcon(icon, color: color),
      title: arText(title, style: TextStyle(fontSize: 15, color: color ?? context.fg)),
      subtitle: sub == null
          ? null
          : Text(
              sub,
              textDirection: sub.contains('shadow.chat') ? TextDirection.ltr : TextDirection.rtl,
              textAlign: TextAlign.start,
              style: TextStyle(color: context.sub, fontSize: 12),
            ),
      trailing: trailing ?? Icon(Icons.chevron_left_rounded, color: context.sub, size: 20),
      onTap: onTap,
    );
  }

  void _pickOption(
    String title,
    List<String> options,
    String current,
    ValueChanged<String> onPick,
  ) {
    sheet(Column(mainAxisSize: MainAxisSize.min, children: [
      const SizedBox(height: 16),
      arText(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.fg)),
      const SizedBox(height: 8),
      for (final o in options)
        ListTile(
          title: arText(o, style: TextStyle(color: context.fg)),
          trailing: o == current ? Icon(Icons.check_circle_outline_rounded, color: primary) : null,
          onTap: () {
            onPick(o);
            Navigator.pop(context);
          },
        ),
      const SizedBox(height: 12),
    ]));
  }

  void _privacyPage() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StatefulBuilder(
          builder: (context, setLocal) => Scaffold(
            body: Stack(children: [
              const Positioned.fill(child: Bg()),
              SafeArea(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 30),
                  children: [
                    Row(children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.arrow_forward_rounded, color: context.fg),
                      ),
                      arText(
                        'الخصوصية',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg),
                      ),
                    ]),
                    const SizedBox(height: 14),
                    _group([
                      _tile(
                        Icons.schedule_outlined,
                        'آخر ظهور',
                        sub: lastSeenWho,
                        onTap: () => _pickOption(
                          'آخر ظهور',
                          ['الكل', 'جهات اتصالي', 'لا أحد'],
                          lastSeenWho,
                          (v) => setState(() {
                            lastSeenWho = v;
                            setLocal(() {});
                          }),
                        ),
                      ),
                      _tile(
                        Icons.image_outlined,
                        'الصورة الشخصية',
                        sub: photoWho,
                        onTap: () => _pickOption(
                          'الصورة الشخصية',
                          ['الكل', 'جهات اتصالي', 'لا أحد'],
                          photoWho,
                          (v) => setState(() {
                            photoWho = v;
                            setLocal(() {});
                          }),
                        ),
                      ),
                      _tile(
                        Icons.panorama_outlined,
                        'صورة الغلاف',
                        sub: 'الكل',
                        trailing: Icon(Icons.lock_outline_rounded, color: context.sub, size: 18),
                      ),
                      _tile(
                        Icons.group_add_outlined,
                        'من يستطيع إضافتي إلى مجموعة',
                        sub: addMeWho,
                        onTap: () => _pickOption(
                          'من يستطيع إضافتي إلى مجموعة',
                          ['الكل', 'جهات اتصالي', 'لا أحد'],
                          addMeWho,
                          (v) => setState(() {
                            addMeWho = v;
                            setLocal(() {});
                          }),
                        ),
                      ),
                    ]),
                    _group([
                      _tile(
                        Icons.visibility_off_outlined,
                        'إخفاء رقم الهاتف',
                        sub: hidePhone ? 'رقمك لا يظهر لأحد' : 'رقمك ظاهر في ملفك',
                        trailing: Switch(
                          value: hidePhone,
                          activeThumbColor: primary,
                          onChanged: (v) => setState(() {
                            hidePhone = v;
                            if (v) searchByPhone = false;
                            setLocal(() {});
                          }),
                        ),
                      ),
                      _tile(
                        Icons.done_all_rounded,
                        'مؤشرات القراءة',
                        trailing: Switch(
                          value: readReceipts,
                          activeThumbColor: primary,
                          onChanged: (v) => setState(() {
                            readReceipts = v;
                            setLocal(() {});
                          }),
                        ),
                      ),
                    ]),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  void _editProfile() {
    final bioController = TextEditingController(text: me.bio);
    final nameController = TextEditingController(text: me.name);
    final userController = TextEditingController(text: me.username);
    String localDuration = me.bioDuration;
    bool localPhoto = me.hasPhoto;
    bool localBanner = me.hasBanner;

    sheet(StatefulBuilder(
      builder: (context, setLocal) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            arText(
              'تعديل الملف الشخصي',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: ghostButton(context, 'تغيير الصورة', () {
                  setLocal(() => localPhoto = true);
                  toast(context, 'تم تحديث صورة الملف الشخصي');
                }),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ghostButton(context, 'حذف الصورة', () => setLocal(() => localPhoto = false)),
              ),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: ghostButton(context, 'تغيير الغلاف', () {
                  setLocal(() => localBanner = true);
                  toast(context, 'تم تحديث صورة الغلاف');
                }),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ghostButton(context, 'حذف الغلاف', () => setLocal(() => localBanner = false)),
              ),
            ]),
            const SizedBox(height: 14),
            TextField(
              controller: nameController,
              textDirection: TextDirection.rtl,
              style: TextStyle(color: context.fg),
              decoration: fieldDec(context, 'الاسم', icon: Icons.person_outline_rounded),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: userController,
              enabled: me.canChangeUsername,
              textDirection: TextDirection.ltr,
              style: TextStyle(color: context.fg),
              decoration: fieldDec(
                context,
                'اسم المستخدم',
                icon: Icons.alternate_email_rounded,
                prefixText: '@',
              ),
            ),
            const SizedBox(height: 4),
            arText(
              me.canChangeUsername
                  ? 'تبقى لك ${2 - me.usernameChangesThisMonth} من التغييرات هذا الشهر'
                  : 'استنفدت تغييري هذا الشهر',
              style: TextStyle(color: context.sub, fontSize: 11.5),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: bioController,
              maxLength: 80,
              textDirection: TextDirection.rtl,
              style: TextStyle(color: context.fg),
              decoration: fieldDec(context, 'النبذة', icon: Icons.notes_outlined),
            ),
            const SizedBox(height: 6),
            arText('مدة ظهور النبذة', style: TextStyle(color: context.sub, fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              for (final d in ['يوم', 'أسبوع', 'شهر', 'دائمة'])
                GestureDetector(
                  onTap: () => setLocal(() => localDuration = d),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: localDuration == d ? LinearGradient(colors: [primary, accentSoft]) : null,
                      color: localDuration == d ? null : context.fill,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: localDuration == d ? Colors.transparent : context.line,
                      ),
                    ),
                    child: arText(
                      d,
                      style: TextStyle(
                        fontSize: 13,
                        color: localDuration == d ? Colors.white : context.sub,
                      ),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 18),
            primaryButton('حفظ', () {
              final newName = nameController.text.trim();
              final u = userController.text.trim().replaceAll('@', '');
              setState(() {
                if (newName.isNotEmpty) me.name = newName;
                me.bio = bioController.text.trim();
                me.bioDuration = localDuration;
                me.hasPhoto = localPhoto;
                me.hasBanner = localBanner;
                if (u.isNotEmpty && u != me.username && me.canChangeUsername) {
                  me.usernameChangesThisMonth++;
                  me.username = u;
                }
              });
              Navigator.pop(context);
              toast(context, 'تم حفظ الملف الشخصي');
            }),
          ],
        ),
      ),
    ));
  }

  void _languagePicker() {
    sheet(Column(mainAxisSize: MainAxisSize.min, children: [
      const SizedBox(height: 16),
      arText('اللغة', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.fg)),
      const SizedBox(height: 8),
      for (final l in languages)
        ListTile(
          title: arText(l.$2, style: TextStyle(color: context.fg)),
          trailing: langNotifier.value == l.$1 ? Icon(Icons.check_circle_outline_rounded, color: primary) : null,
          onTap: () {
            langNotifier.value = l.$1;
            Navigator.pop(context);
            setState(() {});
          },
        ),
      const SizedBox(height: 12),
    ]));
  }

  Future<void> deleteAccount() async {
    final pc = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: context.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: arText('حذف الحساب', style: TextStyle(color: context.fg)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          arText(
            'فترة السماح 30 يومًا قبل الحذف النهائي. إذا سجلت الدخول مرة أخرى خلال هذه الفترة، سيُلغى الحذف ويعود حسابك كما كان.',
            style: TextStyle(color: context.sub, fontSize: 13.5),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: pc,
            obscureText: true,
            textDirection: TextDirection.ltr,
            style: TextStyle(color: context.fg),
            decoration: fieldDec(context, 'كلمة السر للتأكيد', icon: Icons.lock_outline_rounded),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => showForgotPasswordDialog(context),
              child: arText('هل نسيت كلمة السر؟', style: TextStyle(color: primary)),
            ),
          ),
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: arText('إلغاء', style: TextStyle(color: context.sub)),
          ),
          TextButton(
            onPressed: () {
              if (pc.text.length < 6) return toast(context, 'كلمة السر غير صحيحة');
              Navigator.pop(context, true);
            },
            child: arText('حذف الحساب', style: const TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AuthScreen()),
        (_) => false,
      );
    }
  }

  void _contactsSheet() {
    final search = TextEditingController();
    sheet(StatefulBuilder(
      builder: (context, setLocal) {
        final q = search.text.trim().toLowerCase();
        final people = chats
            .where((c) =>
                c.type == ChatType.direct &&
                (q.isEmpty || c.name.toLowerCase().contains(q) || c.slug.toLowerCase().contains(q)))
            .toList();
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            arText(
              'جهات الاتصال',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: search,
              textDirection: smartDir(search.text),
              onChanged: (_) => setLocal(() {}),
              style: TextStyle(color: context.fg),
              decoration: fieldDec(
                context,
                'ابحث باسم المستخدم أو رقم الهاتف',
                icon: Icons.search_rounded,
              ),
            ),
            const SizedBox(height: 8),
            if (q.isNotEmpty)
              ListTile(
                leading: modernIcon(Icons.person_search_outlined, size: 36),
                title: arText('بدء محادثة مع $q', style: TextStyle(color: context.fg)),
                subtitle: arText(
                  q.startsWith(RegExp(r'[0-9+]'))
                      ? 'سيتم البحث برقم الهاتف، وإن أخفاه صاحبه فلن يظهر'
                      : 'فتح محادثة مباشرة مع @${q.replaceAll('@', '')}',
                  style: TextStyle(color: context.sub, fontSize: 12),
                ),
                onTap: () {
                  final cleanSlug = q.replaceAll('@', '');
                  final newDirect = ChatItem(
                    cleanSlug,
                    'بدء محادثة',
                    'الآن',
                    slug: cleanSlug,
                    type: ChatType.direct,
                    online: true,
                  );
                  setState(() => chats.insert(0, newDirect));
                  Navigator.pop(context);
                  openChat(newDirect);
                },
              ),
            if (people.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: arText(
                  'لا توجد جهات اتصال محفوظة بعد',
                  style: TextStyle(color: context.sub, fontSize: 13),
                ),
              )
            else
              for (final c in people)
                ListTile(
                  leading: roundAvatar(
                    context,
                    size: 42,
                    child: Text(
                      initialOf(c.name),
                      style: TextStyle(color: primary, fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: arText(c.name, style: TextStyle(color: context.fg)),
                  subtitle: Text(
                    '@${c.slug}',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(color: context.sub, fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    openChat(c);
                  },
                ),
            const SizedBox(height: 10),
            primaryButton(
              'إضافة جهة اتصال',
              () => toast(context, 'اكتب اسم المستخدم أو رقم الهاتف في الأعلى للبدء'),
            ),
          ]),
        );
      },
    ));
  }

  Widget _settingsPage() {
    final myLink = 'https://shadow.chat/u/$myCode';
    final langName = languages.where((l) => l.$1 == langNotifier.value).map((l) => l.$2).firstOrNull ?? '';
    final themeName = themeNotifier.value == ThemeMode.dark
        ? 'ليلي'
        : themeNotifier.value == ThemeMode.light
            ? 'نهاري'
            : 'حسب الهاتف';
    return ListView(
      padding: const EdgeInsets.only(bottom: 104),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: arText(
            tr('settings'),
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: context.fg),
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              height: 130,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: me.hasBanner
                      ? [const Color(0xFF050508), const Color(0xFF2A2F6B), primary, accentSoft]
                      : [context.fill, context.fill],
                ),
              ),
            ),
            Positioned(
              bottom: -40,
              child: roundAvatar(
                context,
                size: 80,
                child: me.hasPhoto
                    ? Text(
                        initialOf(me.name),
                        style: TextStyle(color: primary, fontSize: 34, fontWeight: FontWeight.bold),
                      )
                    : Icon(Icons.person_outline_rounded, color: context.sub, size: 38),
              ),
            ),
          ],
        ),
        const SizedBox(height: 50),
        Center(
          child: arText(
            me.name,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg),
          ),
        ),
        if (me.username.isNotEmpty)
          Center(
            child: Text(
              '@${me.username}',
              textDirection: TextDirection.ltr,
              style: TextStyle(color: primary, fontSize: 13),
            ),
          ),
        if (!hidePhone && me.phone.isNotEmpty)
          Center(
            child: Text(
              me.phone,
              textDirection: TextDirection.ltr,
              style: TextStyle(color: context.sub, fontSize: 12),
            ),
          ),
        if (me.bio.isNotEmpty) ...[
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: arText(
              me.bio,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.sub, fontSize: 13),
            ),
          ),
          Center(
            child: arText(
              'النبذة: ${me.bioDuration}',
              style: TextStyle(color: context.sub, fontSize: 11),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Column(children: [
            _group([
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    modernIcon(Icons.link_rounded),
                    const SizedBox(width: 12),
                    Expanded(
                      child: arText('رابطي الخاص', style: TextStyle(fontSize: 15, color: context.fg)),
                    ),
                    Switch(
                      value: myLinkEnabled,
                      activeThumbColor: primary,
                      onChanged: (v) {
                        setState(() => myLinkEnabled = v);
                        toast(context, v ? 'تم تفعيل الرابط' : 'تم إلغاء الرابط');
                      },
                    ),
                  ]),
                  const SizedBox(height: 6),
                  Text(
                    myLinkEnabled ? myLink : 'الرابط ملغي، من يفتحه يرى أنه أُلغي',
                    textDirection: myLinkEnabled ? TextDirection.ltr : TextDirection.rtl,
                    style: TextStyle(color: context.sub, fontSize: 12),
                  ),
                  Row(children: [
                    TextButton.icon(
                      onPressed: myLinkEnabled
                          ? () {
                              Clipboard.setData(ClipboardData(text: myLink));
                              toast(context, 'تم نسخ رابطك');
                            }
                          : null,
                      icon: Icon(Icons.copy_outlined, size: 18, color: primary),
                      label: arText('نسخ', style: TextStyle(color: primary)),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          myCode = randomCode();
                          myLinkEnabled = true;
                        });
                        toast(context, 'تم إنشاء رابط جديد وإلغاء القديم');
                      },
                      icon: Icon(Icons.refresh_rounded, size: 18, color: primary),
                      label: arText('رابط جديد', style: TextStyle(color: primary)),
                    ),
                  ]),
                ]),
              ),
            ]),
            _group([
              _tile(
                Icons.edit_outlined,
                'تعديل الملف الشخصي',
                sub: 'الصورة، الغلاف، الاسم، اسم المستخدم، النبذة',
                onTap: _editProfile,
              ),
              _tile(
                Icons.contacts_outlined,
                'جهات الاتصال',
                sub: 'جهاتك، إضافة جهة، بحث باسم المستخدم أو الهاتف',
                onTap: _contactsSheet,
              ),
              _tile(
                Icons.lock_outline_rounded,
                'الخصوصية',
                sub: 'آخر ظهور، الصورة، صورة الغلاف، من يضيفني',
                onTap: _privacyPage,
              ),
              _tile(
                Icons.auto_awesome_outlined,
                'LUMEN AI',
                sub: aiEnabled ? 'عند الطلب' : 'معطل تمامًا',
                trailing: Switch(
                  value: aiEnabled,
                  activeThumbColor: primary,
                  onChanged: (v) => setState(() => aiEnabled = v),
                ),
              ),
              _tile(
                Icons.person_add_alt_1_outlined,
                'إضافة حساب آخر',
                sub: accounts.length > 1
                    ? 'لديك ${accounts.length} حسابات · اضغط للتبديل أو الإضافة'
                    : 'أضف حسابًا آخر على الجهاز نفسه',
                onTap: accounts.length > 1 ? _switchAccountSheet : _addSecondAccountSheet,
              ),
              _tile(
                Icons.notifications_none_rounded,
                'الإشعارات',
                trailing: Switch(
                  value: notifications,
                  activeThumbColor: primary,
                  onChanged: (v) => setState(() => notifications = v),
                ),
              ),
              _tile(
                Icons.bluetooth_outlined,
                'وضع عدم الاتصال',
                sub: 'مراسلة القريبين عبر البلوتوث',
                trailing: Switch(
                  value: offlineMode,
                  activeThumbColor: primary,
                  onChanged: (v) => setState(() => offlineMode = v),
                ),
              ),
              _tile(
                Icons.block_outlined,
                'المحظورون',
                sub: '${chats.where((c) => c.blocked).length} محظور',
                onTap: _openBlockedUsersPage,
              ),
              _tile(
                Icons.bookmark_border_rounded,
                'الرسائل المحفوظة',
                sub: '${globalSavedMessages.length} رسالة محفوظة',
                onTap: _openSavedMessagesPage,
              ),
            ]),
            _group([
              _tile(
                Icons.fingerprint_rounded,
                'قفل التطبيق',
                sub: appLock ? lockType : 'مغلق',
                trailing: Switch(
                  value: appLock,
                  activeThumbColor: primary,
                  onChanged: (v) {
                    if (v) {
                      _pickOption('قفل التطبيق', ['نقش', 'رقم سري', 'بصمة'], lockType, (picked) {
                        setState(() {
                          lockType = picked;
                          appLock = true;
                        });
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => LockScreen(type: picked)),
                        );
                      });
                    } else {
                      setState(() => appLock = false);
                    }
                  },
                ),
              ),
              _tile(Icons.language_outlined, 'اللغة', sub: langName, onTap: _languagePicker),
              _tile(
                Icons.palette_outlined,
                'الثيمات',
                sub: themeName,
                onTap: () => _pickOption('الثيمات', ['ليلي', 'نهاري', 'حسب الهاتف'], themeName, (v) {
                  themeNotifier.value = v == 'ليلي'
                      ? ThemeMode.dark
                      : v == 'نهاري'
                          ? ThemeMode.light
                          : ThemeMode.system;
                  setState(() {});
                }),
              ),
              _tile(
                Icons.palette_outlined,
                'ثيمات التطبيق',
                sub: appThemes[themeColorNotifier.value].$1,
                onTap: () => showThemePicker(context),
              ),
              _tile(
                Icons.storage_outlined,
                'التخزين والبيانات',
                onTap: () => _openStorageAndHelpSheet(isStorage: true),
              ),
              _tile(
                Icons.help_outline_rounded,
                'المساعدة',
                onTap: () => _openStorageAndHelpSheet(isStorage: false),
              ),
            ]),
            _group([
              _tile(
                Icons.logout_rounded,
                'تسجيل الخروج',
                color: Colors.redAccent,
                trailing: const SizedBox.shrink(),
                onTap: () => Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                  (_) => false,
                ),
              ),
              _tile(
                Icons.lock_reset_rounded,
                'نسيت كلمة السر',
                sub: 'رمز تأكيد عبر واتساب أو تيليجرام',
                onTap: () => showForgotPasswordDialog(context),
              ),
              _tile(
                Icons.delete_outline_rounded,
                'حذف الحساب',
                sub: 'فترة سماح 30 يومًا قبل الحذف النهائي',
                color: Colors.redAccent,
                trailing: const SizedBox.shrink(),
                onTap: deleteAccount,
              ),
            ]),
          ]),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            '®𝑏𝑦 𝑑𝑒𝑣 𝗞𝗜𝗥𝗔',
            textDirection: TextDirection.ltr,
            style: TextStyle(color: context.sub, letterSpacing: 3, fontSize: 11),
          ),
        ),
      ],
    );
  }
}

void showThemePicker(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: context.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        arText(
          'ثيمات التطبيق',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: context.fg),
        ),
        const SizedBox(height: 18),
        GridView.count(
          crossAxisCount: 5,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          childAspectRatio: 0.78,
          children: [
            for (int i = 0; i < appThemes.length; i++)
              GestureDetector(
                onTap: () {
                  themeColorNotifier.value = i;
                  appRefresh.value++;
                  Navigator.pop(sheetContext);
                },
                child: Column(children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: appThemes[i].$2,
                    child: themeColorNotifier.value == i ? const Icon(Icons.check, color: Colors.white) : null,
                  ),
                  const SizedBox(height: 5),
                  arText(appThemes[i].$1, style: TextStyle(fontSize: 11, color: context.fg)),
                ]),
              ),
          ],
        ),
      ]),
    ),
  );
}

void showForgotPasswordDialog(BuildContext context) {
  String method = 'واتساب';
  final codeCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();
  int stage = 0;
  showDialog(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialog) => AlertDialog(
        backgroundColor: context.card,
        title: arText(
          'نسيت كلمة السر',
          style: TextStyle(color: context.fg, fontWeight: FontWeight.w800),
        ),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          if (stage == 0) ...[
            arText('إلى أين نرسل رمز التأكيد؟', style: TextStyle(color: context.fg)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: ChoiceChip(
                  label: arText('واتساب'),
                  selected: method == 'واتساب',
                  onSelected: (_) => setDialog(() => method = 'واتساب'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  label: arText('تيليجرام'),
                  selected: method == 'تيليجرام',
                  onSelected: (_) => setDialog(() => method = 'تيليجرام'),
                ),
              ),
            ]),
          ] else if (stage == 1) ...[
            arText('أرسلنا الرمز عبر $method، اكتبه هنا', style: TextStyle(color: context.fg)),
            const SizedBox(height: 12),
            TextField(
              controller: codeCtrl,
              keyboardType: TextInputType.number,
              textDirection: TextDirection.ltr,
              style: TextStyle(color: context.fg),
              decoration: const InputDecoration(labelText: 'رمز التأكيد'),
            ),
          ] else ...[
            arText('اكتب كلمة السر الجديدة وأعد كتابتها', style: TextStyle(color: context.fg)),
            const SizedBox(height: 12),
            TextField(
              controller: passCtrl,
              obscureText: true,
              textDirection: TextDirection.ltr,
              style: TextStyle(color: context.fg),
              decoration: const InputDecoration(labelText: 'كلمة السر الجديدة'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmCtrl,
              obscureText: true,
              textDirection: TextDirection.ltr,
              style: TextStyle(color: context.fg),
              decoration: const InputDecoration(labelText: 'إعادة كتابة كلمة السر'),
            ),
          ],
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: arText('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              if (stage == 0) {
                setDialog(() => stage = 1);
              } else if (stage == 1) {
                if (codeCtrl.text.trim().length < 6) return toast(context, 'الرمز ناقص');
                setDialog(() => stage = 2);
              } else {
                if (passCtrl.text.length < 6) return toast(context, 'كلمة السر قصيرة');
                if (passCtrl.text != confirmCtrl.text) {
                  return toast(context, 'كلمتا السر غير متطابقتين');
                }
                Navigator.pop(dialogContext);
                toast(context, 'تم تغيير كلمة السر');
              }
            },
            child: arText(stage == 0 ? 'إرسال الرمز' : stage == 1 ? 'تأكيد الرمز' : 'حفظ'),
          ),
        ],
      ),
    ),
  );
}

// ==========================================
// 6. القفل والحالات والإنشاء والمعلومات
// ==========================================

class RecordingWave extends StatefulWidget {
  const RecordingWave({super.key});
  @override
  State<RecordingWave> createState() => _RecordingWaveState();
}

class _RecordingWaveState extends State<RecordingWave> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const heights = [10.0, 22.0, 34.0, 18.0, 40.0, 26.0, 14.0, 32.0, 20.0, 38.0, 16.0, 28.0];
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (int i = 0; i < heights.length; i++)
            Container(
              width: 4,
              height: 8 + heights[i] * (0.35 + 0.65 * ((_c.value + i / heights.length) % 1)),
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(color: primary, borderRadius: BorderRadius.circular(4)),
            ),
        ],
      ),
    );
  }
}

class LockScreen extends StatefulWidget {
  final String type;
  const LockScreen({super.key, required this.type});
  @override
  State<LockScreen> createState() => _LockState();
}

class _LockState extends State<LockScreen> {
  String pin = '';
  bool scanningFingerprint = false;

  void press(String d) {
    if (widget.type == 'نقش' && pin.contains(d)) return;
    setState(() => pin += d);
    if (pin.length >= 4) {
      toast(context, 'تم فتح القفل');
      Navigator.pop(context, true);
    }
  }

  void simulateFingerprint() {
    setState(() => scanningFingerprint = true);
    Timer(const Duration(milliseconds: 850), () {
      if (!mounted) return;
      toast(context, 'تم التحقق بالبصمة');
      Navigator.pop(context, true);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(children: [
          const Positioned.fill(child: Bg()),
          SafeArea(
            child: Column(children: [
              const SizedBox(height: 44),
              const PlaneLogo(size: 100),
              const SizedBox(height: 16),
              arText(
                widget.type == 'نقش'
                    ? 'ارسم النقش'
                    : widget.type == 'بصمة'
                        ? 'قفل البصمة'
                        : 'أدخل الرقم السري',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg),
              ),
              const SizedBox(height: 22),
              if (widget.type == 'بصمة') ...[
                GestureDetector(
                  onTap: simulateFingerprint,
                  child: AnimatedScale(
                    scale: scanningFingerprint ? 1.12 : 1.0,
                    duration: const Duration(milliseconds: 250),
                    child: Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: [primary, accentSoft]),
                      ),
                      child: const Icon(Icons.fingerprint_rounded, size: 52, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                arText(
                  scanningFingerprint ? 'جارٍ قراءة البصمة' : 'اضغط على أيقونة البصمة للتحقق',
                  style: TextStyle(color: context.sub, fontSize: 13),
                ),
              ] else if (widget.type == 'نقش') ...[
                Wrap(
                  spacing: 34,
                  runSpacing: 34,
                  children: [
                    for (int i = 0; i < 9; i++)
                      GestureDetector(
                        onTap: () => press('$i'),
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: pin.contains('$i') ? primary : context.sub,
                          ),
                        ),
                      ),
                  ],
                ),
              ] else ...[
                Row(mainAxisSize: MainAxisSize.min, children: [
                  for (int i = 0; i < 4; i++)
                    Container(
                      width: 14,
                      height: 14,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < pin.length ? primary : Colors.transparent,
                        border: Border.all(color: primary),
                      ),
                    ),
                ]),
                const SizedBox(height: 26),
                for (final row in [
                  ['1', '2', '3'],
                  ['4', '5', '6'],
                  ['7', '8', '9'],
                  ['', '0', '⌫'],
                ])
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    for (final d in row)
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: GestureDetector(
                          onTap: d.isEmpty
                              ? null
                              : () => d == '⌫'
                                  ? setState(() => pin = pin.isEmpty ? pin : pin.substring(0, pin.length - 1))
                                  : press(d),
                          child: Container(
                            width: 66,
                            height: 66,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: d.isEmpty ? Colors.transparent : context.fill,
                              border: Border.all(color: d.isEmpty ? Colors.transparent : context.line),
                            ),
                            alignment: Alignment.center,
                            child: Text(d, style: TextStyle(fontSize: 24, color: context.fg)),
                          ),
                        ),
                      ),
                  ]),
              ],
              const Spacer(),
              TextButton(
                onPressed: () => toast(context, 'افتح بكلمة سر حسابك أو رمز يصلك'),
                child: arText('نسيت؟', style: TextStyle(color: primary)),
              ),
              const SizedBox(height: 20),
            ]),
          ),
        ]),
      );
}

class StoryViewer extends StatefulWidget {
  final Story story;
  final VoidCallback? onAddNew;
  const StoryViewer({super.key, required this.story, this.onAddNew});
  @override
  State<StoryViewer> createState() => _StoryViewerState();
}

class _StoryViewerState extends State<StoryViewer> {
  int index = 0;
  bool liked = false;

  void next() {
    if (index < widget.story.items.length - 1) {
      setState(() => index++);
    } else {
      Navigator.pop(context);
    }
  }

  void prev() {
    if (index > 0) setState(() => index--);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.story;
    if (s.items.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFF0B1220),
        body: SafeArea(
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              arText('لا توجد حالات منشورة بعد', style: const TextStyle(color: Colors.white70, fontSize: 16)),
              const SizedBox(height: 14),
              if (widget.onAddNew != null)
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    widget.onAddNew!.call();
                  },
                  child: arText('إضافة حالة الآن', style: TextStyle(color: primary)),
                ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: arText('رجوع', style: const TextStyle(color: Colors.white60)),
              ),
            ]),
          ),
        ),
      );
    }
    final current = s.items[index];
    return Scaffold(
      backgroundColor: current.bgColor,
      body: SafeArea(
        child: Stack(children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (current.type != StoryMediaType.text) ...[
                  Container(
                    width: 240,
                    height: 170,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(
                        current.type == StoryMediaType.video
                            ? Icons.play_circle_fill_rounded
                            : Icons.image_rounded,
                        size: 54,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 8),
                      arText(
                        current.type == StoryMediaType.video
                            ? 'حالة فيديو (${current.durationSeconds} ث)'
                            : 'حالة صورة',
                        style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 18),
                ],
                arText(
                  current.content,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: current.type == StoryMediaType.text ? 26 : 19,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ]),
            ),
          ),
          GestureDetector(
            onTapUp: (d) {
              final w = MediaQuery.of(context).size.width;
              if (d.globalPosition.dx < w / 3) {
                next();
              } else if (d.globalPosition.dx > w * 2 / 3) {
                prev();
              }
            },
            onHorizontalDragEnd: (d) {
              if ((d.primaryVelocity ?? 0) > 0) {
                next();
              } else {
                prev();
              }
            },
            child: const SizedBox.expand(),
          ),
          Positioned(
            top: 12,
            left: 14,
            right: 14,
            child: Column(children: [
              Row(children: [
                for (int i = 0; i < s.items.length; i++)
                  Expanded(
                    child: Container(
                      height: 3,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: i <= index ? Colors.white : Colors.white30,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                roundAvatar(
                  context,
                  size: 38,
                  child: Text(
                    initialOf(s.name),
                    style: TextStyle(color: primary, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 10),
                arText(s.name, style: const TextStyle(color: Colors.white, fontSize: 15)),
                const Spacer(),
                if (s.mine && widget.onAddNew != null)
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onAddNew!.call();
                    },
                    icon: const Icon(Icons.add_circle_outline_rounded, color: Colors.white),
                  ),
                if (s.mine)
                  IconButton(
                    onPressed: () {
                      setState(() => s.items.removeAt(index));
                      if (s.items.isEmpty) {
                        Navigator.pop(context);
                      } else if (index >= s.items.length) {
                        setState(() => index = s.items.length - 1);
                      }
                      toast(context, 'تم حذف الحالة');
                    },
                    icon: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                  )
                else
                  IconButton(
                    onPressed: () => reportSheet(context, 'الحالة'),
                    icon: const Icon(Icons.flag_outlined, color: Colors.white),
                  ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                ),
              ]),
            ]),
          ),
          Positioned(
            bottom: 18,
            left: 16,
            right: 16,
            child: Row(children: [
              if (s.mine) ...[
                const Icon(Icons.visibility_outlined, color: Colors.white70, size: 19),
                const SizedBox(width: 6),
                arText(
                  '${s.viewers} شاهدوا حالتك',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ] else ...[
                Expanded(
                  child: TextField(
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'رد على الحالة',
                      hintStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.08),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    ),
                    onSubmitted: (_) => toast(context, 'تم إرسال الرد'),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    setState(() => liked = !liked);
                    toast(context, liked ? 'أعجبت بالحالة' : 'تمت إزالة الإعجاب');
                  },
                  child: AnimatedScale(
                    scale: liked ? 1.25 : 1,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutBack,
                    child: Icon(
                      liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: liked ? Colors.redAccent : Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}

class CreateScreen extends StatefulWidget {
  final ChatType type;
  const CreateScreen({super.key, required this.type});
  @override
  State<CreateScreen> createState() => _CreateState();
}

class _CreateState extends State<CreateScreen> {
  final name = TextEditingController(), slug = TextEditingController(), description = TextEditingController();
  bool isPublic = true;
  bool customAvatar = false;
  bool get isChannel => widget.type == ChatType.channel;

  void create() {
    final s = slug.text.trim().toLowerCase();
    if (name.text.trim().isEmpty) return toast(context, 'أدخل الاسم');
    if (isPublic) {
      if (!RegExp(r'^[a-z][a-z0-9_]{3,19}$').hasMatch(s)) {
        return toast(context, 'الرابط غير صحيح');
      }
      if (takenNames.contains(s)) return toast(context, 'الرابط مستخدم');
    }
    Navigator.pop(
      context,
      ChatItem(
        name.text.trim(),
        description.text.trim().isEmpty
            ? (isChannel ? 'قناة جديدة' : 'مجموعة جديدة')
            : description.text.trim(),
        'الآن',
        slug: s,
        type: widget.type,
        isPublic: isPublic,
        owner: true,
        members: isChannel ? 'مشترك واحد' : 'عضو واحد',
        myRole: 'المالك',
        memberList: const [('أنت', 'المالك')],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(children: [
          const Positioned.fill(child: Bg()),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(children: [
                Row(children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_forward_rounded, color: context.fg),
                  ),
                  arText(
                    isChannel ? 'قناة جديدة' : 'مجموعة جديدة',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg),
                  ),
                ]),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: () {
                    setState(() => customAvatar = !customAvatar);
                    toast(
                      context,
                      customAvatar ? 'تم اختيار مظهر مخصص للصورة' : 'تمت العودة للأيقونة الافتراضية',
                    );
                  },
                  child: Stack(children: [
                    roundAvatar(
                      context,
                      size: 92,
                      child: customAvatar
                          ? Text(
                              initialOf(name.text.isEmpty ? (isChannel ? 'ق' : 'م') : name.text),
                              style: TextStyle(color: primary, fontSize: 34, fontWeight: FontWeight.bold),
                            )
                          : Icon(
                              isChannel ? Icons.campaign_outlined : Icons.groups_2_outlined,
                              color: primary,
                              size: 42,
                            ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [primary, accentSoft]),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt_outlined, size: 15, color: Colors.white),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 26),
                TextField(
                  controller: name,
                  textDirection: TextDirection.rtl,
                  onChanged: (_) => setState(() {}),
                  style: TextStyle(color: context.fg),
                  decoration: fieldDec(
                    context,
                    isChannel ? 'اسم القناة' : 'اسم المجموعة',
                    icon: isChannel ? Icons.campaign_outlined : Icons.groups_2_outlined,
                  ),
                ),
                const SizedBox(height: 12),
                Glass(
                  radius: 20,
                  child: ListTile(
                    dense: true,
                    leading: modernIcon(
                      isPublic ? Icons.public_outlined : Icons.lock_outline_rounded,
                      size: 34,
                    ),
                    title: arText(
                      isPublic ? 'عامة' : 'خاصة',
                      style: TextStyle(fontSize: 15, color: context.fg),
                    ),
                    subtitle: arText(
                      isPublic
                          ? 'لها رابط باسمها ويمكن لأي شخص العثور عليها'
                          : 'رابطها رمز عشوائي وبالدعوة فقط',
                      style: TextStyle(color: context.sub, fontSize: 12),
                    ),
                    trailing: Switch(
                      value: isPublic,
                      activeThumbColor: primary,
                      onChanged: (v) => setState(() => isPublic = v),
                    ),
                  ),
                ),
                if (isPublic) ...[
                  const SizedBox(height: 12),
                  UsernameField(controller: slug),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'https://shadow.chat/${isChannel ? 'c' : 'g'}/${slug.text.trim().isEmpty ? '...' : slug.text.trim().toLowerCase()}',
                      textDirection: TextDirection.ltr,
                      style: TextStyle(color: context.sub, fontSize: 12),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: description,
                  maxLines: 2,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(color: context.fg),
                  decoration: fieldDec(context, 'الوصف', icon: Icons.notes_outlined),
                ),
                const SizedBox(height: 22),
                primaryButton(isChannel ? 'إنشاء القناة' : 'إنشاء المجموعة', create),
                const SizedBox(height: 30),
              ]),
            ),
          ),
        ]),
      );
}

class CallScreen extends StatefulWidget {
  final String targetName;
  final bool isVideo;
  const CallScreen({super.key, required this.targetName, required this.isVideo});
  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  bool muted = false, speaker = false;
  int seconds = 0;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => seconds++);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mm = (seconds ~/ 60).toString().padLeft(2, '0');
    final ss = (seconds % 60).toString().padLeft(2, '0');
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: Bg()),
        SafeArea(
          child: Column(children: [
            const SizedBox(height: 56),
            roundAvatar(
              context,
              size: 104,
              child: Text(
                initialOf(widget.targetName),
                style: TextStyle(color: primary, fontSize: 40, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 18),
            arText(
              widget.targetName,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: context.fg),
            ),
            const SizedBox(height: 6),
            arText(
              '${widget.isVideo ? 'مكالمة فيديو' : 'مكالمة صوتية'} · $mm:$ss',
              style: TextStyle(color: context.sub, fontSize: 14),
            ),
            const Spacer(),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              IconButton(
                onPressed: () => setState(() => muted = !muted),
                icon: Icon(
                  muted ? Icons.mic_off_rounded : Icons.mic_rounded,
                  size: 28,
                  color: muted ? Colors.redAccent : context.fg,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                  child: const Icon(Icons.call_end_rounded, color: Colors.white, size: 30),
                ),
              ),
              IconButton(
                onPressed: () => setState(() => speaker = !speaker),
                icon: Icon(
                  speaker ? Icons.volume_up_rounded : Icons.volume_down_rounded,
                  size: 28,
                  color: speaker ? primary : context.fg,
                ),
              ),
            ]),
            const SizedBox(height: 44),
          ]),
        ),
      ]),
    );
  }
}

class InfoScreen extends StatefulWidget {
  final ChatItem item;
  const InfoScreen({super.key, required this.item});
  @override
  State<InfoScreen> createState() => _InfoState();
}

class _InfoState extends State<InfoScreen> {
  @override
  Widget build(BuildContext context) {
    final c = widget.item;
    final title = c.type == ChatType.group
        ? 'معلومات المجموعة'
        : c.type == ChatType.channel
            ? 'معلومات القناة'
            : 'الملف الشخصي';
    final showBadge = c.verified || c.owner || c.ai;
    Widget row(IconData icon, String text, {Color? color, VoidCallback? onTap}) => Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
          child: Glass(
            radius: 18,
            child: ListTile(
              dense: true,
              leading: modernIcon(icon, size: 34, color: color),
              title: arText(text, style: TextStyle(fontSize: 15, color: color ?? context.fg)),
              onTap: onTap,
            ),
          ),
        );

    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: Bg()),
        SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 30),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_forward_rounded, color: context.fg),
                  ),
                  arText(
                    title,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.fg),
                  ),
                ]),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(color: context.card),
                child: Column(children: [
                  Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      if (c.type == ChatType.direct && !c.ai)
                        Container(
                          height: 130,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [const Color(0xFF050508), const Color(0xFF2A2F6B), primary, accentSoft],
                            ),
                          ),
                        )
                      else
                        const SizedBox(height: 8),
                      Positioned(
                        bottom: c.type == ChatType.direct && !c.ai ? -40 : -64,
                        child: roundAvatar(
                          context,
                          size: c.type == ChatType.direct && !c.ai ? 80 : 72,
                          child: c.ai
                              ? Icon(Icons.auto_awesome_rounded, color: primary, size: 36)
                              : c.type == ChatType.direct
                                  ? Text(
                                      initialOf(c.name),
                                      style: TextStyle(
                                        color: primary,
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  : Icon(
                                      c.type == ChatType.group
                                          ? Icons.groups_2_outlined
                                          : Icons.campaign_outlined,
                                      color: primary,
                                      size: 36,
                                    ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: c.type == ChatType.direct && !c.ai ? 50 : 74),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    arText(
                      c.name,
                      style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: context.fg),
                    ),
                    if (showBadge) ...[
                      const SizedBox(width: 6),
                      verifiedBadge(owner: c.owner, ai: c.ai, size: 19),
                    ],
                  ]),
                  const SizedBox(height: 4),
                  Text(
                    c.type == ChatType.direct ? '@${c.slug}' : c.members,
                    textDirection: c.type == ChatType.direct ? TextDirection.ltr : TextDirection.rtl,
                    style: TextStyle(color: primary, fontSize: 14),
                  ),
                  if (c.type != ChatType.direct) ...[
                    const SizedBox(height: 4),
                    arText(
                      '${c.type == ChatType.group ? 'أُنشئت المجموعة' : 'أُنشئت القناة'} في ${c.createdAt}',
                      style: TextStyle(color: context.sub, fontSize: 12),
                    ),
                  ],
                  if (c.type == ChatType.direct && !c.ai) ...[
                    const SizedBox(height: 6),
                    arText('نبذة قصيرة تظهر هنا', style: TextStyle(color: context.sub, fontSize: 13)),
                  ],
                  const SizedBox(height: 16),
                ]),
              ),
              const SizedBox(height: 16),
              if (c.type != ChatType.direct)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                  child: Glass(
                    radius: 18,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        modernIcon(Icons.link_rounded),
                        const SizedBox(width: 12),
                        Expanded(
                          child: arText('رابط الدعوة', style: TextStyle(fontSize: 15, color: context.fg)),
                        ),
                        Switch(
                          value: c.linkEnabled,
                          activeThumbColor: primary,
                          onChanged: (v) {
                            setState(() => c.linkEnabled = v);
                            toast(context, v ? 'تم تفعيل الرابط' : 'تم إلغاء الرابط');
                          },
                        ),
                      ]),
                      const SizedBox(height: 6),
                      Text(
                        c.linkEnabled ? c.link : 'الرابط ملغي، من يفتحه يرى أنه أُلغي',
                        textDirection: c.linkEnabled ? TextDirection.ltr : TextDirection.rtl,
                        style: TextStyle(color: context.sub, fontSize: 12),
                      ),
                      Row(children: [
                        TextButton.icon(
                          onPressed: c.linkEnabled
                              ? () {
                                  Clipboard.setData(ClipboardData(text: c.link));
                                  toast(context, 'تم نسخ الرابط');
                                }
                              : null,
                          icon: Icon(Icons.copy_outlined, size: 18, color: primary),
                          label: arText('نسخ', style: TextStyle(color: primary)),
                        ),
                        if (!c.isPublic)
                          TextButton.icon(
                            onPressed: () {
                              setState(() {
                                c.inviteCode = randomCode();
                                c.linkEnabled = true;
                              });
                              toast(context, 'تم إنشاء رابط جديد وإلغاء القديم');
                            },
                            icon: Icon(Icons.refresh_rounded, size: 18, color: primary),
                            label: arText('رابط جديد', style: TextStyle(color: primary)),
                          ),
                      ]),
                    ]),
                  ),
                ),
              if (c.type == ChatType.group || (c.type == ChatType.channel && c.isStaff))
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                  child: Glass(
                    radius: 18,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      arText(
                        c.type == ChatType.group ? 'الأعضاء' : 'المشرفون والمالك',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: context.fg),
                      ),
                      const SizedBox(height: 8),
                      for (int i = 0; i < c.memberList.length; i++)
                        if (c.type != ChatType.channel || c.memberList[i].$2 != 'عضو')
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: roundAvatar(
                              context,
                              size: 38,
                              child: Text(
                                initialOf(c.memberList[i].$1),
                                style: TextStyle(color: primary, fontWeight: FontWeight.bold),
                              ),
                            ),
                            title: arText(
                              c.memberList[i].$1,
                              style: TextStyle(color: context.fg, fontSize: 14),
                            ),
                            trailing: arText(
                              c.memberList[i].$2,
                              style: TextStyle(
                                fontSize: 12,
                                color: c.memberList[i].$2 == 'عضو' ? context.sub : primary,
                              ),
                            ),
                            onTap: () {
                              final target = c.memberList[i];
                              if (target.$1 == 'أنت') return;
                              if (c.type == ChatType.channel) {
                                toast(context, 'لا يستطيع أحد طرد أحد من القناة');
                                return;
                              }
                              if (target.$2 != 'عضو') {
                                toast(context, 'لا يمكن طرد ${target.$2}');
                                return;
                              }
                              if (!c.isStaff) {
                                toast(context, 'هذه الصلاحية للمشرفين فقط');
                                return;
                              }
                              showModalBottomSheet(
                                context: context,
                                backgroundColor: context.card,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                                ),
                                builder: (_) => SafeArea(
                                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                                    const SizedBox(height: 14),
                                    arText(
                                      target.$1,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: context.fg,
                                      ),
                                    ),
                                    ListTile(
                                      leading: modernIcon(Icons.shield_outlined, size: 36),
                                      title: arText('ترقية لمشرف', style: TextStyle(color: context.fg)),
                                      onTap: () {
                                        setState(() => c.memberList[i] = (target.$1, 'مشرف'));
                                        Navigator.pop(context);
                                        toast(context, 'تمت ترقية ${target.$1} لمشرف');
                                      },
                                    ),
                                    ListTile(
                                      leading: modernIcon(Icons.person_remove_outlined, size: 36),
                                      title: arText(
                                        'طرد من المجموعة',
                                        style: const TextStyle(color: Colors.redAccent),
                                      ),
                                      onTap: () {
                                        setState(() => c.memberList.removeAt(i));
                                        Navigator.pop(context);
                                        toast(context, 'تم طرد ${target.$1}');
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                  ]),
                                ),
                              );
                            },
                          ),
                    ]),
                  ),
                ),
              if (c.type == ChatType.group)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                  child: Glass(
                    radius: 18,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        modernIcon(Icons.shield_outlined),
                        const SizedBox(width: 12),
                        Expanded(
                          child: arText('المشرف الذكي', style: TextStyle(fontSize: 15, color: context.fg)),
                        ),
                        Switch(
                          value: c.smartMod,
                          activeThumbColor: primary,
                          onChanged: (v) {
                            setState(() => c.smartMod = v);
                            toast(context, v ? 'المشرف الذكي يعمل' : 'تم إيقاف المشرف الذكي');
                          },
                        ),
                      ]),
                      arText(
                        'يحذف الرسائل المزعجة ويكتم ويطرد بالتدريج، وكل إجراء مسجل',
                        style: TextStyle(color: context.sub, fontSize: 12),
                      ),
                      if (c.smartMod) ...[
                        const SizedBox(height: 10),
                        Wrap(spacing: 8, children: [
                          for (final level in ['هادئ', 'متوسط', 'صارم'])
                            GestureDetector(
                              onTap: () => setState(() => c.smartLevel = level),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  gradient: c.smartLevel == level
                                      ? LinearGradient(colors: [primary, accentSoft])
                                      : null,
                                  color: c.smartLevel == level ? null : context.fill,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: c.smartLevel == level ? Colors.transparent : context.line,
                                  ),
                                ),
                                child: arText(
                                  level,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: c.smartLevel == level ? Colors.white : context.sub,
                                  ),
                                ),
                              ),
                            ),
                        ]),
                      ],
                    ]),
                  ),
                ),
              if (c.type == ChatType.group && c.isStaff)
                row(
                  Icons.lock_outline_rounded,
                  c.adminsOnly ? 'فتح الكتابة للجميع' : 'الكتابة للمشرفين فقط',
                  onTap: () {
                    setState(() => c.adminsOnly = !c.adminsOnly);
                    toast(
                      context,
                      c.adminsOnly ? 'المشرفون فقط يستطيعون الكتابة' : 'الكتابة مفتوحة للجميع',
                    );
                  },
                ),
              if (c.type == ChatType.channel && c.isStaff) ...[
                row(
                  Icons.emoji_emotions_outlined,
                  c.reactionsEnabled ? 'إلغاء التفاعلات' : 'تفعيل التفاعلات',
                  onTap: () {
                    setState(() => c.reactionsEnabled = !c.reactionsEnabled);
                    toast(context, c.reactionsEnabled ? 'التفاعلات مفعلة' : 'أُلغيت التفاعلات');
                  },
                ),
                row(Icons.admin_panel_settings_outlined, 'دعوة مشرف برابط', onTap: () {
                  final link = 'https://shadow.chat/admin/${randomCode()}';
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: context.card,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                    ),
                    builder: (_) => SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          arText(
                            'رابط دعوة مشرف',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.fg),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            link,
                            textDirection: TextDirection.ltr,
                            style: TextStyle(color: primary, fontSize: 13),
                          ),
                          const SizedBox(height: 8),
                          arText(
                            'من يصله الرابط يقبل أو يرفض، ولا يصبح مشرفًا إلا بعد القبول',
                            style: TextStyle(color: context.sub, fontSize: 12),
                          ),
                          const SizedBox(height: 14),
                          primaryButton('نسخ الرابط', () {
                            Clipboard.setData(ClipboardData(text: link));
                            Navigator.pop(context);
                            toast(context, 'تم نسخ رابط الدعوة');
                          }),
                          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                toast(context, 'قبل الدعوة وأصبح مشرفًا');
                              },
                              child: arText('محاكاة قبول', style: TextStyle(color: primary)),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                toast(context, 'رفض الدعوة');
                              },
                              child: arText('محاكاة رفض', style: TextStyle(color: context.sub)),
                            ),
                          ]),
                        ]),
                      ),
                    ),
                  );
                }),
              ],
              row(
                c.muted ? Icons.notifications_none_rounded : Icons.notifications_off_outlined,
                c.muted ? 'إلغاء الكتم' : 'كتم الإشعارات',
                onTap: () {
                  setState(() => c.muted = !c.muted);
                  toast(context, c.muted ? 'تم الكتم' : 'تم إلغاء الكتم');
                },
              ),
              if (c.type == ChatType.direct && !c.ai) ...[
                row(
                  Icons.call_outlined,
                  'مكالمة صوتية',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => CallScreen(targetName: c.name, isVideo: false)),
                  ),
                ),
                row(
                  Icons.videocam_outlined,
                  'مكالمة فيديو',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => CallScreen(targetName: c.name, isVideo: true)),
                  ),
                ),
                row(
                  Icons.block_outlined,
                  c.blocked ? 'إلغاء الحظر' : 'حظر',
                  color: c.blocked ? primary : Colors.redAccent,
                  onTap: () {
                    setState(() => c.blocked = !c.blocked);
                    toast(context, c.blocked ? 'تم الحظر' : 'تم إلغاء الحظر');
                  },
                ),
                row(
                  Icons.flag_outlined,
                  'إبلاغ',
                  color: Colors.redAccent,
                  onTap: () => reportSheet(context, c.name),
                ),
              ],
              if (c.type != ChatType.direct) ...[
                row(
                  Icons.flag_outlined,
                  'إبلاغ',
                  color: Colors.redAccent,
                  onTap: () => reportSheet(context, c.name),
                ),
                row(
                  c.joined ? Icons.exit_to_app_rounded : Icons.group_add_outlined,
                  c.type == ChatType.channel
                      ? (c.joined ? 'إلغاء الاشتراك' : 'اشتراك')
                      : (c.joined ? 'مغادرة المجموعة' : 'انضمام إلى المجموعة'),
                  color: c.joined ? Colors.redAccent : primary,
                  onTap: () {
                    if (c.joined && c.type == ChatType.group && (c.owner || c.myRole == 'المالك')) {
                      final others = c.memberList.where((m) => m.$1 != 'أنت').toList();
                      if (others.isEmpty) {
                        toast(context, 'لا يوجد من تنقل إليه الملكية');
                        return;
                      }
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: context.card,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                        ),
                        builder: (_) => SafeArea(
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            const SizedBox(height: 14),
                            arText(
                              'انقل الملكية قبل أن تغادر',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.fg),
                            ),
                            for (final m in others)
                              ListTile(
                                leading: modernIcon(Icons.workspace_premium_outlined, size: 36),
                                title: arText(m.$1, style: TextStyle(color: context.fg)),
                                subtitle: arText(m.$2, style: TextStyle(color: context.sub, fontSize: 12)),
                                onTap: () {
                                  setState(() {
                                    final idx = c.memberList.indexWhere((x) => x.$1 == m.$1);
                                    c.memberList[idx] = (m.$1, 'المالك');
                                    c.memberList.removeWhere((x) => x.$1 == 'أنت');
                                    c.myRole = 'عضو';
                                    c.joined = false;
                                  });
                                  Navigator.pop(context);
                                  toast(context, 'أصبحت الملكية مع ${m.$1} وغادرت المجموعة');
                                },
                              ),
                            const SizedBox(height: 12),
                          ]),
                        ),
                      );
                      return;
                    }
                    setState(() => c.joined = !c.joined);
                    toast(context, c.joined ? 'تم الانضمام' : 'تمت المغادرة');
                  },
                ),
              ],
            ],
          ),
        ),
      ]),
    );
  }
}

// ==========================================
// 7. محرر الوسائط وشاشة المحادثة التفاعلية
// ==========================================

class MediaResult {
  final String label;
  final IconData icon;
  final bool withSound;
  final int seconds;
  MediaResult(this.label, this.icon, {this.withSound = false, this.seconds = 0});
}

class MediaEditor extends StatefulWidget {
  final String kind;
  const MediaEditor({super.key, required this.kind});
  @override
  State<MediaEditor> createState() => _MediaEditorState();
}

class _MediaEditorState extends State<MediaEditor> {
  double brightness = 0.5, contrast = 0.5, saturation = 0.5;
  double trimEnd = 15;
  int filterIndex = 0;
  bool withSound = false, rotated = false;
  final caption = TextEditingController();
  static const filters = ['بدون', 'هادئ', 'دافئ', 'بارد', 'أبيض وأسود', 'سينمائي'];
  static const filterColors = [
    Colors.transparent,
    Color(0xFF6366F1),
    Color(0xFFC2A878),
    Color(0xFF7A93B8),
    Color(0xFF9AA0A3),
    Color(0xFF4A5A63),
  ];
  bool get isVideo => widget.kind != 'صورة';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: Bg()),
        SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 26),
            children: [
              Row(children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.arrow_forward_rounded, color: context.fg),
                ),
                arText(
                  'تعديل ${widget.kind}',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg),
                ),
              ]),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(children: [
                  Container(
                    height: widget.kind == 'ملصق' ? 260 : 320,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color.lerp(const Color(0xFF232B52), Colors.white, brightness * 0.35) ?? primary,
                          accentSoft,
                        ],
                      ),
                    ),
                    child: Icon(
                      widget.kind == 'صورة' ? Icons.image_outlined : Icons.play_circle_outline_rounded,
                      size: 64,
                      color: Colors.white70,
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      color: filterColors[filterIndex].withValues(alpha: saturation * 0.35),
                    ),
                  ),
                  if (caption.text.isNotEmpty)
                    Positioned(
                      bottom: 14,
                      left: 0,
                      right: 0,
                      child: arText(
                        caption.text,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ]),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: filters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => GestureDetector(
                    onTap: () => setState(() => filterIndex = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: filterIndex == i ? LinearGradient(colors: [primary, accentSoft]) : null,
                        color: filterIndex == i ? null : context.fill,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: filterIndex == i ? Colors.transparent : context.line,
                        ),
                      ),
                      child: arText(
                        filters[i],
                        style: TextStyle(fontSize: 13, color: filterIndex == i ? Colors.white : context.sub),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _slider('الإضاءة', brightness, (v) => setState(() => brightness = v)),
              _slider('التباين', contrast, (v) => setState(() => contrast = v)),
              _slider('تشبع الألوان', saturation, (v) => setState(() => saturation = v)),
              if (isVideo) ...[
                Row(children: [
                  arText('مدة المقطع', style: TextStyle(color: context.fg, fontSize: 14)),
                  const Spacer(),
                  arText(
                    '${trimEnd.round()} ثانية${widget.kind == 'ملصق' ? ' من 15 كحد أقصى' : ''}',
                    style: TextStyle(color: context.sub, fontSize: 13),
                  ),
                ]),
                Slider(
                  value: trimEnd,
                  min: 1,
                  max: widget.kind == 'ملصق' ? 15 : 60,
                  activeColor: primary,
                  onChanged: (v) => setState(() => trimEnd = v),
                ),
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: modernIcon(
                    withSound ? Icons.volume_up_outlined : Icons.volume_off_outlined,
                    size: 34,
                  ),
                  title: arText(withSound ? 'بصوت' : 'كتم', style: TextStyle(color: context.fg)),
                  trailing: Switch(
                    value: withSound,
                    activeThumbColor: primary,
                    onChanged: (v) => setState(() => withSound = v),
                  ),
                ),
              ],
              Row(children: [
                Expanded(child: ghostButton(context, 'قص', () => toast(context, 'اختر مقاس القص'))),
                const SizedBox(width: 10),
                Expanded(
                  child: ghostButton(context, 'تدوير', () {
                    setState(() => rotated = !rotated);
                    toast(context, 'تم التدوير');
                  }),
                ),
                const SizedBox(width: 10),
                Expanded(child: ghostButton(context, 'رسم', () => toast(context, 'ارسم على الصورة'))),
              ]),
              const SizedBox(height: 12),
              TextField(
                controller: caption,
                textDirection: TextDirection.rtl,
                onChanged: (_) => setState(() {}),
                style: TextStyle(color: context.fg),
                decoration: fieldDec(context, 'اكتب على الصورة', icon: Icons.text_fields_rounded),
              ),
              const SizedBox(height: 18),
              primaryButton(widget.kind == 'ملصق' ? 'حفظ الملصق' : 'إرسال', () {
                Navigator.pop(
                  context,
                  MediaResult(
                    widget.kind == 'ملصق' ? 'ملصق متحرك' : widget.kind,
                    widget.kind == 'صورة' ? Icons.image_outlined : Icons.play_circle_outline_rounded,
                    withSound: withSound,
                    seconds: trimEnd.round(),
                  ),
                );
              }),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _slider(String label, double value, ValueChanged<double> onChanged) => Row(children: [
        SizedBox(width: 92, child: arText(label, style: TextStyle(color: context.fg, fontSize: 13))),
        Expanded(child: Slider(value: value, activeColor: primary, onChanged: onChanged)),
      ]);
}

class ChatScreen extends StatefulWidget {
  final ChatItem item;
  final String senderName;
  const ChatScreen({super.key, required this.item, required this.senderName});
  @override
  State<ChatScreen> createState() => _ChatState();
}

class _ChatState extends State<ChatScreen> {
  final input = TextEditingController();
  late final List<Msg> messages;
  bool mediaPermission = false, showPanel = false, recording = false;
  int panelTab = 0, recordSeconds = 0;
  Timer? recordTimer;
  Msg? replyingTo, pinnedMessage;

  List<StickerItem> myStickers = [
    StickerItem('😂', Icons.emoji_emotions_outlined),
    StickerItem('❤️', Icons.favorite_outline_rounded),
    StickerItem('🔥', Icons.local_fire_department_outlined),
    StickerItem('ملصق متحرك', Icons.play_circle_outline_rounded, withSound: true, seconds: 8),
    StickerItem('🥳', Icons.celebration_outlined),
    StickerItem('😎', Icons.emoji_emotions_outlined),
  ];

  static const emojiCategories = <String, String>{
    'وجوه': '😀 😁 😂 🤣 😊 😍 😘 😎 🤔 😴 😭 😅 🥰 😇 🙃 😉 😋 🤩 😏 😌 😔 😪 🤤 😷 🤒 🥳 🥺 😢 😤 😡 🤯 🥶 🥵 😱 🤗 🤫 🤭 🫡',
    'أيدي': '👍 👎 👏 🙏 💪 🤝 ✌️ 🤞 🫶 👌 🤌 👋 🤙 👈 👉 👆 👇 ✋ 🖐️ 🤟 🤘 👊 ✊ ✍️',
    'قلوب': '❤️ 🧡 💛 💚 💙 💜 🖤 🤍 🤎 💔 💕 💞 💓 💗 💖 💘 💝 💟',
    'حيوانات': '🐱 🐶 🐭 🐹 🐰 🦊 🐻 🐼 🐨 🐯 🦁 🐮 🐷 🐸 🐵 🐔 🐧 🐦 🦄 🐴 🐺 🦋 🐢 🐠',
    'طعام': '🍎 🍐 🍊 🍋 🍉 🍇 🍓 🍒 🍑 🥭 🍍 🥥 🥝 🍅 🥑 🍔 🍟 🍕 🌭 🍿 🍩 🍪 🎂 ☕ 🍵',
    'رياضة': '⚽ 🏀 🏈 ⚾ 🎾 🏐 🏉 🎱 🏓 🏸 🥅 🏒 🏏 ⛳ 🏹 🎣 🤿 🥊 🛹 🚴 🏆 🥇',
    'أشياء': '⌚ 📱 💻 ⌨️ 🖥️ 📷 📸 🎥 📺 🎮 🎲 🎸 🎺 🎻 🚗 🚕 🚌 🚲 ✈️ 🚀 ⛵ 🏠 🏢 💡 🔑 🎁 🎈',
    'رموز': '⭐ 🌙 ☀️ 🌧️ ❄️ ⚡ 🔥 💧 🌊 🌈 💯 ✅ ❌ ⚠️ ♻️ 🔔 🔕 💤 💬 💭 🕐 🕑 🕒',
    'أعلام': '🇪🇬 🇸🇦 🇦🇪 🇰🇼 🇶🇦 🇯🇴 🇱🇧 🇸🇾 🇮🇶 🇵🇸 🇱🇾 🇹🇳 🇩🇿 🇲🇦 🇸🇩 🇺🇸 🇬🇧 🇩🇪 🇫🇷 🇹🇷 🇮🇳 🇯🇵 🇰🇷 🇧🇷',
  };
  String emojiCategory = 'وجوه';

  @override
  void initState() {
    super.initState();
    widget.item.unread = 0;
    if (widget.item.messages.isEmpty && widget.item.ai) {
      widget.item.messages.add(Msg(
        'أهلًا بك، أنا LUMEN AI. اسألني أي شيء أو اطلب تلخيصًا أو ترجمة أو كتابة رسالة',
        false,
        'الآن',
      ));
    }
    messages = widget.item.messages;
    input.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    recordTimer?.cancel();
    super.dispose();
  }

  bool _isSpamBySmartMod(String text) {
    final c = widget.item;
    if (!c.smartMod || c.type != ChatType.group || c.isStaff) return false;
    final lower = text.toLowerCase();
    final hasLink = lower.contains('http://') || lower.contains('https://');
    if (c.smartLevel == 'هادئ') return hasLink && lower.contains('free');
    if (c.smartLevel == 'متوسط') return hasLink;
    return hasLink || text.length > 260;
  }

  void send() {
    final text = input.text.trim();
    if (text.isEmpty) return;

    if (_isSpamBySmartMod(text)) {
      setState(() {
        messages.add(Msg(
          'المشرف الذكي (${widget.item.smartLevel}): تم حظر رسالة مخالفة تلقائيًا',
          false,
          'الآن',
          system: true,
        ));
        input.clear();
        replyingTo = null;
      });
      toast(context, 'حذف المشرف الذكي الرسالة المخالفة');
      return;
    }

    setState(() {
      messages.add(Msg(
        text,
        true,
        'الآن',
        replyTo: replyingTo?.text,
        sender: widget.item.type == ChatType.group ? widget.senderName : null,
      ));
      widget.item.last = text;
      widget.item.time = 'الآن';
      input.clear();
      replyingTo = null;
    });
    if (widget.item.ai) {
      Timer(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        setState(() => messages.add(Msg(
              'حسنًا، هذا مثال على الكود\n```dart\nvoid main() {\n  print(\'أهلًا من Shadow Chat\');\n}\n```\nوعند ربط النموذج الحقيقي سيرد عليك بهذه الطريقة على: $text',
              false,
              'الآن',
            )));
      });
    }
  }

  void summarize() {
    setState(() => messages.add(Msg(
          'ملخص ما فاتك حتى الآن في ${widget.item.name} (${messages.length} رسالة)',
          false,
          'الآن',
        )));
    toast(context, 'لخص LUMEN AI المحادثة');
  }

  void sendSticker(StickerItem s) => setState(() {
        messages.add(Msg(
          s.label,
          true,
          'الآن',
          sticker: true,
          icon: s.icon,
          stickerWithSound: s.withSound,
        ));
        widget.item.last = 'ملصق';
        widget.item.time = 'الآن';
      });

  void addMedia(MediaResult r) => setState(() {
        messages.add(Msg(r.label, true, 'الآن', icon: r.icon));
        widget.item.last = r.label;
        widget.item.time = 'الآن';
      });

  void startRecording() {
    setState(() {
      recording = true;
      recordSeconds = 0;
    });
    recordTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() => recordSeconds++),
    );
  }

  void stopRecording(bool sendIt) {
    recordTimer?.cancel();
    final secs = recordSeconds;
    setState(() => recording = false);
    if (sendIt && secs > 0) {
      setState(() {
        messages.add(Msg('رسالة صوتية', true, 'الآن', voice: true, voiceSeconds: secs));
        widget.item.last = 'رسالة صوتية';
        widget.item.time = 'الآن';
      });
    }
  }

  Future<void> createSticker() async {
    final result = await Navigator.of(context).push<MediaResult>(
      MaterialPageRoute(builder: (_) => const MediaEditor(kind: 'ملصق')),
    );
    if (result != null) {
      setState(() => myStickers.insert(
            0,
            StickerItem(
              result.label,
              result.icon,
              withSound: result.withSound,
              seconds: result.seconds,
            ),
          ));
      toast(context, 'تم حفظ الملصق');
    }
  }

  void forwardMessage(Msg m) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 14),
          arText(
            'إعادة توجيه إلى',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.fg),
          ),
          if (widget.item.ai)
            ListTile(
              leading: modernIcon(Icons.forum_outlined, size: 36),
              title: arText('إدراج في حقل الكتابة الحالي', style: TextStyle(color: context.fg)),
              onTap: () {
                setState(() => input.text = m.text);
                Navigator.pop(context);
                toast(context, 'تم وضع النص في حقل الإدخال');
              },
            ),
          for (final name in ['أحمد', 'محمود', 'نور', 'كريم'])
            ListTile(
              leading: modernIcon(Icons.person_outline_rounded, size: 36),
              title: arText(name, style: TextStyle(color: context.fg)),
              onTap: () {
                Navigator.pop(context);
                toast(context, 'تمت إعادة التوجيه إلى $name');
              },
            ),
          const SizedBox(height: 12),
        ]),
      ),
    );
  }

  void _toggleSaveMessage(Msg m) {
    setState(() {
      m.saved = !m.saved;
      if (m.saved) {
        globalSavedMessages.insert(0, SavedMessageEntry(chatName: widget.item.name, message: m));
        toast(context, 'تم حفظ الرسالة في الرسائل المحفوظة');
      } else {
        globalSavedMessages.removeWhere((e) => e.message == m);
        toast(context, 'تمت الإزالة من الرسائل المحفوظة');
      }
    });
  }

  void senderCard(String name) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            roundAvatar(
              context,
              size: 72,
              child: Text(
                initialOf(name),
                style: TextStyle(color: primary, fontSize: 30, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            arText(
              name,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg),
            ),
            const SizedBox(height: 6),
            arText('مرحبًا، أنا أستخدم Shadow Chat', style: TextStyle(color: context.sub, fontSize: 13)),
            const SizedBox(height: 16),
            primaryButton('إغلاق', () => Navigator.pop(context)),
          ]),
        ),
      ),
    );
  }

  Widget _aiAction(IconData icon, VoidCallback onTap, {bool active = false}) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 28,
          height: 28,
          margin: const EdgeInsets.only(left: 6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: context.card.withValues(alpha: 0.92),
            border: Border.all(color: context.line),
          ),
          child: Icon(icon, size: 14, color: active ? primary : context.sub),
        ),
      );

  void dislikeReason(Msg m) {
    var thanked = false;
    void thanks() {
      if (!thanked) {
        thanked = true;
        toast(context, 'شكرًا على تقييمك');
      }
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 14),
          arText(
            'ما السبب؟',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.fg),
          ),
          for (final r in [
            'إجابة غير صحيحة',
            'ليس هذا ما قصدته',
            'طويلة أكثر من اللازم',
            'لا يعجبني أسلوبها',
            'سبب آخر',
          ])
            ListTile(
              title: arText(r, style: TextStyle(color: context.fg)),
              onTap: () {
                Navigator.pop(context);
                thanks();
              },
            ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              thanks();
            },
            child: arText('تجاهل', style: TextStyle(color: context.sub)),
          ),
          const SizedBox(height: 12),
        ]),
      ),
    ).whenComplete(thanks);
  }

  void messageOptions(Msg m) {
    if (m.deletedForAll || m.system) return;
    if (widget.item.type == ChatType.channel && !widget.item.isStaff) {
      if (!widget.item.reactionsEnabled) {
        toast(context, 'ألغى المشرف التفاعلات');
        return;
      }
      showModalBottomSheet(
        context: context,
        backgroundColor: context.card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        builder: (_) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final r in ['❤️', '🔥', '👍', '😮', '😂', '👏'])
                  GestureDetector(
                    onTap: () {
                      setState(() => m.reaction = m.reaction == r ? null : r);
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: 46,
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: m.reaction == r ? primary.withValues(alpha: 0.22) : Colors.transparent,
                        border: Border.all(
                          color: m.reaction == r ? primary : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Text(r, style: const TextStyle(fontSize: 25)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final r in ['❤️', '😂', '🔥', '👍', '😮', '😢'])
                  GestureDetector(
                    onTap: () {
                      setState(() => m.reaction = m.reaction == r ? null : r);
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: m.reaction == r ? primary.withValues(alpha: 0.22) : Colors.transparent,
                        border: Border.all(
                          color: m.reaction == r ? primary : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(r, style: const TextStyle(fontSize: 25)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            _optionTile(Icons.reply_rounded, 'رد', () {
              setState(() => replyingTo = m);
              Navigator.pop(context);
            }),
            _optionTile(
              m.saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              m.saved ? 'إزالة من المحفوظة' : 'حفظ الرسالة',
              () {
                Navigator.pop(context);
                _toggleSaveMessage(m);
              },
            ),
            if (m.sticker)
              _optionTile(Icons.emoji_emotions_outlined, 'حفظ الملصق عندي', () {
                setState(() => myStickers.insert(
                      0,
                      StickerItem(
                        m.text,
                        m.icon ?? Icons.emoji_emotions_outlined,
                        withSound: m.stickerWithSound,
                      ),
                    ));
                Navigator.pop(context);
                toast(context, 'تم حفظ الملصق');
              }),
            _optionTile(Icons.repeat_rounded, 'إعادة توجيه', () {
              Navigator.pop(context);
              forwardMessage(m);
            }),
            _optionTile(Icons.copy_outlined, 'نسخ', () {
              Clipboard.setData(ClipboardData(text: m.text));
              Navigator.pop(context);
              toast(context, 'تم النسخ');
            }),
            _optionTile(
              pinnedMessage == m ? Icons.push_pin_rounded : Icons.push_pin_outlined,
              pinnedMessage == m ? 'إلغاء تثبيت الرسالة' : 'تثبيت الرسالة',
              () {
                setState(() => pinnedMessage = pinnedMessage == m ? null : m);
                Navigator.pop(context);
                toast(context, pinnedMessage == m ? 'تم التثبيت' : 'تم إلغاء التثبيت');
              },
            ),
            if (!m.mine)
              _optionTile(
                Icons.flag_outlined,
                'إبلاغ عن الرسالة',
                () {
                  Navigator.pop(context);
                  reportSheet(context, 'الرسالة');
                },
                color: Colors.redAccent,
              ),
            _optionTile(Icons.delete_outline_rounded, 'حذف عندي', () {
              setState(() {
                if (pinnedMessage == m) pinnedMessage = null;
                globalSavedMessages.removeWhere((e) => e.message == m);
                messages.remove(m);
              });
              Navigator.pop(context);
            }),
            if (m.mine || widget.item.isStaff)
              _optionTile(
                Icons.delete_forever_outlined,
                'حذف عند الكل',
                () {
                  setState(() {
                    m.deletedForAll = true;
                    m.reaction = null;
                    if (pinnedMessage == m) pinnedMessage = null;
                  });
                  Navigator.pop(context);
                },
                color: Colors.redAccent,
              ),
            const SizedBox(height: 12),
          ]),
        ),
      ),
    );
  }

  Widget _optionTile(IconData icon, String title, VoidCallback onTap, {Color? color}) => ListTile(
        leading: modernIcon(icon, size: 34, color: color),
        title: arText(title, style: TextStyle(color: color ?? context.fg)),
        onTap: onTap,
      );

  void _openInteractiveComposer(InteractiveType type) {
    Navigator.pop(context);
    final titleCtrl = TextEditingController();
    final opt1Ctrl = TextEditingController();
    final opt2Ctrl = TextEditingController();
    final explanationCtrl = TextEditingController();
    int correctIdx = 0;

    final label = type == InteractiveType.question
        ? 'سؤال'
        : type == InteractiveType.poll
            ? 'استطلاع رأي'
            : 'اختبار';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => SafeArea(
        child: StatefulBuilder(
          builder: (context, setLocal) => Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                arText(
                  'نشر $label',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.fg),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(color: context.fg),
                  decoration: fieldDec(
                    context,
                    type == InteractiveType.question ? 'اكتب نص السؤال' : 'اكتب العنوان',
                  ),
                ),
                if (type != InteractiveType.question) ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: opt1Ctrl,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(color: context.fg),
                    decoration: fieldDec(context, 'الاختيار الأول'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: opt2Ctrl,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(color: context.fg),
                    decoration: fieldDec(context, 'الاختيار الثاني'),
                  ),
                ],
                if (type == InteractiveType.quiz) ...[
                  const SizedBox(height: 10),
                  arText('الإجابة الصحيحة', style: TextStyle(color: context.sub, fontSize: 12.5)),
                  Row(children: [
                    for (int idx = 0; idx < 2; idx++)
                      Padding(
                        padding: const EdgeInsets.only(left: 8, top: 4),
                        child: ChoiceChip(
                          label: arText(idx == 0 ? 'الاختيار الأول' : 'الاختيار الثاني'),
                          selected: correctIdx == idx,
                          onSelected: (_) => setLocal(() => correctIdx = idx),
                        ),
                      ),
                  ]),
                  const SizedBox(height: 8),
                  TextField(
                    controller: explanationCtrl,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(color: context.fg),
                    decoration: fieldDec(context, 'شرح قصير بعد الإجابة (اختياري)'),
                  ),
                ],
                const SizedBox(height: 16),
                primaryButton('نشر', () {
                  final title = titleCtrl.text.trim();
                  if (title.isEmpty) return toast(context, 'اكتب النص أولًا');
                  List<String> opts = [];
                  if (type != InteractiveType.question) {
                    final o1 = opt1Ctrl.text.trim();
                    final o2 = opt2Ctrl.text.trim();
                    if (o1.isEmpty || o2.isEmpty) return toast(context, 'أدخل اختيارين على الأقل');
                    opts = [o1, o2];
                  }
                  final post = InteractivePost(
                    type: type,
                    title: title,
                    options: opts,
                    correctOptionIndex: type == InteractiveType.quiz ? correctIdx : null,
                    explanation: explanationCtrl.text.trim().isEmpty ? null : explanationCtrl.text.trim(),
                  );
                  setState(() {
                    messages.add(Msg('[$label] $title', true, 'الآن', interactive: post));
                    widget.item.last = '[$label] $title';
                    widget.item.time = 'الآن';
                  });
                  Navigator.pop(context);
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> attach() async {
    if (widget.item.ai) {
      toast(context, 'الإرفاق غير متاح في محادثة الذكاء الاصطناعي');
      return;
    }
    if (!mediaPermission) {
      final allowed = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: context.card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: arText('صلاحية الصور والفيديو', style: TextStyle(color: context.fg)),
          content: arText(
            'يحتاج تطبيق Shadow Chat إلى الوصول إلى الصور والفيديوهات لإرسالها في المحادثات',
            style: TextStyle(color: context.sub),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: arText('رفض', style: TextStyle(color: context.sub)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: arText('سماح', style: TextStyle(color: primary)),
            ),
          ],
        ),
      );
      if (allowed != true) {
        if (mounted) toast(context, 'لم يتم منح الصلاحية');
        return;
      }
      mediaPermission = true;
    }
    if (!mounted) return;
    final canUseStaffTools =
        (widget.item.type == ChatType.group || widget.item.type == ChatType.channel) && widget.item.isStaff;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              arText('إرفاق', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.fg)),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  _attachOption(Icons.image_outlined, 'صورة', () => _editAndSend('صورة')),
                  const SizedBox(width: 16),
                  _attachOption(Icons.videocam_outlined, 'فيديو', () => _editAndSend('فيديو')),
                  const SizedBox(width: 16),
                  _attachOption(Icons.insert_drive_file_outlined, 'ملف', () {
                    Navigator.pop(context);
                    addMedia(MediaResult('ملف', Icons.insert_drive_file_outlined));
                  }),
                  const SizedBox(width: 16),
                  _attachOption(Icons.camera_alt_outlined, 'كاميرا', () => _editAndSend('صورة')),
                  if (canUseStaffTools) ...[
                    const SizedBox(width: 16),
                    _attachOption(
                      Icons.help_outline_rounded,
                      'سؤال',
                      () => _openInteractiveComposer(InteractiveType.question),
                    ),
                    const SizedBox(width: 16),
                    _attachOption(
                      Icons.poll_outlined,
                      'استطلاع رأي',
                      () => _openInteractiveComposer(InteractiveType.poll),
                    ),
                    const SizedBox(width: 16),
                    _attachOption(
                      Icons.quiz_outlined,
                      'اختبار',
                      () => _openInteractiveComposer(InteractiveType.quiz),
                    ),
                  ],
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editAndSend(String kind) async {
    Navigator.pop(context);
    final result = await Navigator.of(context).push<MediaResult>(
      MaterialPageRoute(builder: (_) => MediaEditor(kind: kind)),
    );
    if (result != null) addMedia(result);
  }

  Widget _attachOption(IconData icon, String label, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 72,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  primary.withValues(alpha: 0.25),
                  accentSoft.withValues(alpha: 0.25),
                ]),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: primary.withValues(alpha: 0.35)),
              ),
              child: Icon(icon, color: primary, size: 25),
            ),
            const SizedBox(height: 7),
            arText(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: context.fg),
            ),
          ]),
        ),
      );

  void backgroundPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              arText(
                'خلفية المحادثة',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.fg),
              ),
              const SizedBox(height: 16),
              Wrap(spacing: 12, runSpacing: 12, children: [
                for (int i = 0; i < chatBackgrounds.length; i++)
                  GestureDetector(
                    onTap: () {
                      setState(() => widget.item.bgIndex = i);
                      Navigator.pop(context);
                    },
                    child: Column(children: [
                      Container(
                        width: 62,
                        height: 88,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: chatBackgrounds[i].$2,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: widget.item.bgIndex == i ? primary : context.line,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          chatBackgrounds[i].$3,
                          color: Colors.white.withValues(alpha: 0.35),
                          size: 26,
                        ),
                      ),
                      const SizedBox(height: 5),
                      arText(chatBackgrounds[i].$1, style: TextStyle(fontSize: 11, color: context.sub)),
                    ]),
                  ),
              ]),
              const SizedBox(height: 14),
              ghostButton(context, 'اختيار من المعرض', () {
                Navigator.pop(context);
                toast(context, 'تم اعتماد نمط الخلفية');
              }),
            ]),
          ),
        ),
      ),
    );
  }

  String get subtitle {
    final c = widget.item;
    if (c.ai) return 'مساعد ذكي رسمي';
    if (c.blocked) return 'محظور';
    if (c.type != ChatType.direct) return c.members;
    return c.online ? 'متصل الآن' : 'آخر ظهور قريبًا';
  }

  Widget _interactiveCard(InteractivePost post, bool mine) {
    final onLightBg = mine;
    final primaryText = onLightBg ? Colors.white : context.fg;
    final subText = onLightBg ? Colors.white70 : context.sub;

    if (post.type == InteractiveType.question) {
      final ansCtrl = TextEditingController();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [
            Icon(Icons.help_outline_rounded, size: 16, color: onLightBg ? Colors.white : primary),
            const SizedBox(width: 6),
            arText('سؤال مفتوح', style: TextStyle(fontSize: 12, color: subText)),
          ]),
          const SizedBox(height: 6),
          arText(post.title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: primaryText)),
          const SizedBox(height: 8),
          if (post.answers.isNotEmpty)
            ...post.answers.map((a) => Container(
                  margin: const EdgeInsets.only(bottom: 5),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: arText('• $a', style: TextStyle(fontSize: 12.5, color: primaryText)),
                )),
          Row(children: [
            Expanded(
              child: TextField(
                controller: ansCtrl,
                textDirection: TextDirection.rtl,
                style: TextStyle(fontSize: 13, color: primaryText),
                decoration: InputDecoration(
                  hintText: 'اكتب إجابتك',
                  hintStyle: TextStyle(fontSize: 12, color: subText),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  filled: true,
                  fillColor: Colors.black.withValues(alpha: 0.14),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: () {
                final v = ansCtrl.text.trim();
                if (v.isEmpty) return;
                setState(() => post.answers.add(v));
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: arText('إرسال', style: TextStyle(fontSize: 12, color: primaryText)),
              ),
            ),
          ]),
        ],
      );
    }

    final isQuiz = post.type == InteractiveType.quiz;
    final hasAnswered = post.mySelectedIndex != null;
    final total = post.totalVotes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(children: [
          Icon(
            isQuiz ? Icons.quiz_outlined : Icons.poll_outlined,
            size: 16,
            color: onLightBg ? Colors.white : primary,
          ),
          const SizedBox(width: 6),
          arText(isQuiz ? 'اختبار تفاعلي' : 'استطلاع رأي', style: TextStyle(fontSize: 12, color: subText)),
        ]),
        const SizedBox(height: 6),
        arText(post.title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: primaryText)),
        const SizedBox(height: 8),
        for (int i = 0; i < post.options.length; i++) ...[
          Builder(builder: (_) {
            final votes = post.votes[i];
            final pct = total == 0 ? 0 : ((votes / total) * 100).round();
            final isPicked = post.mySelectedIndex == i;
            final isCorrectOpt = isQuiz && post.correctOptionIndex == i;
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (post.mySelectedIndex == i) {
                    post.votes[i] = max(0, post.votes[i] - 1);
                    post.mySelectedIndex = null;
                  } else {
                    if (post.mySelectedIndex != null) {
                      post.votes[post.mySelectedIndex!] = max(0, post.votes[post.mySelectedIndex!] - 1);
                    }
                    post.mySelectedIndex = i;
                    post.votes[i]++;
                  }
                });
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: hasAnswered && isQuiz
                      ? (isCorrectOpt
                          ? Colors.green.withValues(alpha: 0.28)
                          : isPicked
                              ? Colors.redAccent.withValues(alpha: 0.28)
                              : Colors.black.withValues(alpha: 0.14))
                      : isPicked
                          ? Colors.black.withValues(alpha: 0.28)
                          : Colors.black.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isPicked ? Colors.white70 : Colors.transparent),
                ),
                child: Row(children: [
                  Expanded(
                    child: arText(post.options[i], style: TextStyle(fontSize: 13, color: primaryText)),
                  ),
                  if (hasAnswered) Text('$pct% ($votes)', style: TextStyle(fontSize: 11.5, color: subText)),
                ]),
              ),
            );
          }),
        ],
        if (hasAnswered && isQuiz) ...[
          arText(
            post.mySelectedIndex == post.correctOptionIndex ? 'إجابة صحيحة' : 'إجابة خاطئة',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: post.mySelectedIndex == post.correctOptionIndex
                  ? const Color(0xFF4ADE80)
                  : const Color(0xFFFCA5A5),
            ),
          ),
          if (post.explanation != null) ...[
            const SizedBox(height: 3),
            arText(post.explanation!, style: TextStyle(fontSize: 12, color: subText)),
          ],
        ],
        const SizedBox(height: 4),
        arText('إجمالي الأصوات: $total', style: TextStyle(fontSize: 11, color: subText)),
      ],
    );
  }

  Widget _codeBlock(String lang, String code) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1117),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
          ),
          child: Row(children: [
            const Icon(Icons.code_rounded, size: 16, color: Colors.white54),
            const SizedBox(width: 6),
            Text(
              lang.isEmpty ? 'code' : lang,
              textDirection: TextDirection.ltr,
              style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: code));
                toast(context, 'تم نسخ الكود');
              },
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.copy_outlined, size: 15, color: primary),
                const SizedBox(width: 4),
                arText('نسخ', style: TextStyle(color: primary, fontSize: 12)),
              ]),
            ),
          ]),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(12),
          child: SelectableText(
            code,
            textDirection: TextDirection.ltr,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 13,
              height: 1.45,
              color: Color(0xFFE6EDF3),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _messageBody(Msg m) {
    if (m.deletedForAll) {
      return arText(
        'حُذفت هذه الرسالة',
        style: TextStyle(fontSize: 15, fontStyle: FontStyle.italic, color: context.sub),
      );
    }
    if (m.interactive != null) {
      return _interactiveCard(m.interactive!, m.mine);
    }
    final style = TextStyle(fontSize: 15, color: m.mine ? Colors.white : context.fg);
    final parts = <Widget>[];
    final pattern = RegExp(r'```(\w*)\n?([\s\S]*?)```');
    var last = 0;
    for (final match in pattern.allMatches(m.text)) {
      if (match.start > last) {
        final before = m.text.substring(last, match.start).trim();
        if (before.isNotEmpty) parts.add(arText(before, style: style));
      }
      parts.add(_codeBlock(match.group(1) ?? '', (match.group(2) ?? '').trim()));
      last = match.end;
    }
    if (last < m.text.length) {
      final rest = m.text.substring(last).trim();
      if (rest.isNotEmpty) parts.add(arText(rest, style: style));
    }
    if (parts.isEmpty) return arText(m.text, style: style);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: parts,
    );
  }

  Widget _bubble(Msg m) {
    if (m.system) {
      return Center(
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(color: context.fill, borderRadius: BorderRadius.circular(14)),
          child: arText(m.text, style: TextStyle(fontSize: 12, color: context.sub)),
        ),
      );
    }
    if (m.sticker && !m.deletedForAll) {
      return GestureDetector(
        onLongPress: () => messageOptions(m),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
            if (m.text.length <= 2)
              Text(m.text, style: const TextStyle(fontSize: 62))
            else
              Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [primary, accentSoft]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(m.icon, size: 48, color: Colors.white70),
              ),
            if (m.stickerWithSound) ...[
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => setState(() => m.soundOn = !m.soundOn),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: context.card.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                    border: Border.all(color: context.line),
                  ),
                  child: Icon(
                    m.soundOn ? Icons.volume_up_outlined : Icons.volume_off_outlined,
                    size: 15,
                    color: primary,
                  ),
                ),
              ),
            ],
          ]),
        ),
      );
    }

    final isLastAiReply = widget.item.ai &&
        !m.mine &&
        !m.deletedForAll &&
        m == messages.lastWhere((x) => !x.mine && !x.system, orElse: () => m);

    return GestureDetector(
      onLongPress: () => messageOptions(m),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: m.mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
              decoration: BoxDecoration(
                gradient: m.mine ? LinearGradient(colors: [primary, accentSoft]) : null,
                color: m.mine ? null : context.card,
                border: Border.all(color: m.mine ? Colors.transparent : context.line),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(m.mine ? 18 : 4),
                  bottomRight: Radius.circular(m.mine ? 4 : 18),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (m.sender != null && !m.deletedForAll)
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () => senderCard(m.sender!),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: arText(
                            m.sender!,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: m.mine ? Colors.white : primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (m.forwarded && !m.deletedForAll)
                    Align(
                      alignment: Alignment.centerRight,
                      child: arText(
                        'مُعاد توجيهها',
                        style: TextStyle(
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                          color: m.mine ? Colors.white70 : context.sub,
                        ),
                      ),
                    ),
                  if (m.replyTo != null && !m.deletedForAll)
                    Container(
                      margin: const EdgeInsets.only(bottom: 7),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                        border: const Border(right: BorderSide(color: Colors.white70, width: 3)),
                      ),
                      child: arText(
                        m.replyTo!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: Colors.white70),
                      ),
                    ),
                  if (m.icon != null && !m.deletedForAll) ...[
                    Container(
                      width: 190,
                      height: 130,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [primary, accentSoft]),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(m.icon, size: 44, color: Colors.white70),
                    ),
                    const SizedBox(height: 6),
                  ],
                  if (m.voice && !m.deletedForAll)
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.play_arrow_rounded, color: m.mine ? Colors.white : context.fg, size: 28),
                      const SizedBox(width: 8),
                      for (final h in [10.0, 18.0, 26.0, 14.0, 22.0, 12.0, 20.0, 16.0])
                        Container(
                          width: 3,
                          height: h,
                          margin: const EdgeInsets.symmetric(horizontal: 1.5),
                          decoration: BoxDecoration(
                            color: m.mine ? Colors.white70 : context.sub,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      const SizedBox(width: 8),
                      Text(
                        '0:${m.voiceSeconds.toString().padLeft(2, '0')}',
                        textDirection: TextDirection.ltr,
                        style: TextStyle(fontSize: 12, color: m.mine ? Colors.white70 : context.sub),
                      ),
                    ])
                  else
                    _messageBody(m),
                  if (widget.item.type == ChatType.channel && m.adminNote != null && widget.item.isStaff)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: arText(
                        'للمشرفين: ${m.adminNote}',
                        style: TextStyle(fontSize: 12, color: m.mine ? Colors.white : context.fg),
                      ),
                    ),
                  const SizedBox(height: 4),
                  Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.end, children: [
                    if (m.reaction != null) ...[
                      GestureDetector(
                        onTap: () => messageOptions(m),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(m.reaction ?? '', style: const TextStyle(fontSize: 12)),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    if (m.saved) ...[
                      Icon(Icons.bookmark_rounded, size: 12, color: m.mine ? Colors.white70 : context.sub),
                      const SizedBox(width: 4),
                    ],
                    arText(
                      m.time,
                      style: TextStyle(fontSize: 10, color: m.mine ? Colors.white54 : context.sub),
                    ),
                    if (m.mine && !m.deletedForAll) ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.done_all_rounded, size: 14, color: Colors.white70),
                    ],
                  ]),
                ],
              ),
            ),
            if (isLastAiReply)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  _aiAction(Icons.copy_outlined, () {
                    Clipboard.setData(ClipboardData(text: m.text));
                    toast(context, 'تم النسخ');
                  }),
                  _aiAction(Icons.repeat_rounded, () => forwardMessage(m)),
                  if (m.aiFeedback == 0) ...[
                    _aiAction(Icons.thumb_up_alt_outlined, () {
                      setState(() => m.aiFeedback = 1);
                      toast(context, 'شكرًا على تقييمك');
                    }),
                    _aiAction(Icons.thumb_down_alt_outlined, () {
                      setState(() => m.aiFeedback = -1);
                      dislikeReason(m);
                    }),
                  ],
                ]),
              ),
            if (widget.item.type == ChatType.channel && !m.deletedForAll)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Wrap(spacing: 12, children: [
                  GestureDetector(
                    onTap: () => setState(() => m.reposts++),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.repeat_rounded, size: 15, color: context.sub),
                      const SizedBox(width: 3),
                      Text('${m.reposts}', style: TextStyle(fontSize: 11, color: context.sub)),
                    ]),
                  ),
                  if (widget.item.isStaff)
                    GestureDetector(
                      onTap: () {
                        final ctl = TextEditingController(text: m.adminNote ?? '');
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: context.card,
                          isScrollControlled: true,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                          ),
                          builder: (_) => SafeArea(
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
                              child: Column(mainAxisSize: MainAxisSize.min, children: [
                                arText(
                                  'تعليق للمشرفين فقط',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.fg),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: ctl,
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(color: context.fg),
                                  decoration: fieldDec(context, 'اكتب تكملة أو ملحوظة'),
                                ),
                                const SizedBox(height: 14),
                                primaryButton('حفظ التعليق', () {
                                  setState(() => m.adminNote = ctl.text.trim().isEmpty ? null : ctl.text.trim());
                                  Navigator.pop(context);
                                }),
                              ]),
                            ),
                          ),
                        );
                      },
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.admin_panel_settings_outlined, size: 15, color: primary),
                        const SizedBox(width: 3),
                        arText(
                          m.adminNote == null ? 'تعليق المشرفين' : 'تعديل التعليق',
                          style: TextStyle(fontSize: 11, color: primary),
                        ),
                      ]),
                    ),
                ]),
              ),
          ],
        ),
      ),
    );
  }

  Widget _panel() {
    return Container(
      height: 270,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
      child: Column(children: [
        Row(children: [
          for (final entry in [(0, 'ملصقات'), (1, 'إيموجي')])
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: GestureDetector(
                onTap: () => setState(() => panelTab = entry.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                  decoration: BoxDecoration(
                    gradient: panelTab == entry.$1 ? LinearGradient(colors: [primary, accentSoft]) : null,
                    color: panelTab == entry.$1 ? null : context.fill,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: arText(
                    entry.$2,
                    style: TextStyle(fontSize: 13, color: panelTab == entry.$1 ? Colors.white : context.sub),
                  ),
                ),
              ),
            ),
          const Spacer(),
          if (panelTab == 0)
            TextButton.icon(
              onPressed: createSticker,
              icon: Icon(Icons.add_rounded, size: 18, color: primary),
              label: arText('ملصق جديد', style: TextStyle(color: primary, fontSize: 13)),
            ),
        ]),
        const SizedBox(height: 8),
        if (panelTab == 1) ...[
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: emojiCategories.keys.length,
              separatorBuilder: (_, __) => const SizedBox(width: 7),
              itemBuilder: (_, i) {
                final cat = emojiCategories.keys.elementAt(i);
                final selected = emojiCategory == cat;
                return GestureDetector(
                  onTap: () => setState(() => emojiCategory = cat),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected ? primary.withValues(alpha: 0.18) : context.fill,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: arText(
                      cat,
                      style: TextStyle(fontSize: 12, color: selected ? primary : context.sub),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
        ],
        Expanded(
          child: panelTab == 0
              ? GridView.count(
                  crossAxisCount: 4,
                  children: [
                    for (final s in myStickers)
                      GestureDetector(
                        onTap: () => sendSticker(s),
                        onLongPress: () {
                          setState(() => myStickers.remove(s));
                          toast(context, 'تم حذف الملصق');
                        },
                        child: Center(
                          child: s.label.length <= 2
                              ? Text(s.label, style: const TextStyle(fontSize: 42))
                              : Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(colors: [primary, accentSoft]),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Icon(s.icon, color: Colors.white70, size: 28),
                                ),
                        ),
                      ),
                  ],
                )
              : GridView.count(
                  crossAxisCount: 8,
                  children: [
                    for (final e in (emojiCategories[emojiCategory] ?? '').split(' '))
                      GestureDetector(
                        onTap: () => setState(() => input.text = '${input.text}$e'),
                        child: Center(child: Text(e, style: const TextStyle(fontSize: 26))),
                      ),
                  ],
                ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.item;
    final pinned = pinnedMessage;
    final canWrite = c.joined &&
        !c.blocked &&
        (c.type == ChatType.direct ||
            c.ai ||
            (c.type == ChatType.channel ? c.canPostInChannel : !(c.adminsOnly && !c.isStaff)));
    final showBadge = c.verified || c.owner || c.ai;

    return Scaffold(
      body: Stack(children: [
        Positioned.fill(
          child: Stack(children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: context.isDark
                      ? chatBackgrounds[c.bgIndex].$2
                      : chatBackgrounds[c.bgIndex].$2.map((col) => Color.lerp(col, Colors.white, 0.86)!).toList(),
                ),
              ),
              child: const SizedBox.expand(),
            ),
            for (int i = 0; i < 12; i++)
              Positioned(
                top: 70.0 + i * 64,
                left: (i % 3) * 130.0 + 24,
                child: Icon(
                  chatBackgrounds[c.bgIndex].$3,
                  size: 26,
                  color: context.isDark ? Colors.white.withValues(alpha: 0.05) : primary.withValues(alpha: 0.08),
                ),
              ),
          ]),
        ),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.arrow_forward_rounded, color: context.fg),
                ),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => InfoScreen(item: c)))
                        .then((_) => setState(() {})),
                    child: Row(children: [
                      roundAvatar(
                        context,
                        size: 42,
                        child: c.ai
                            ? Icon(Icons.auto_awesome_rounded, color: primary, size: 21)
                            : c.type == ChatType.direct
                                ? Text(
                                    initialOf(c.name),
                                    style: TextStyle(color: primary, fontWeight: FontWeight.bold),
                                  )
                                : Icon(
                                    c.type == ChatType.group ? Icons.groups_2_outlined : Icons.campaign_outlined,
                                    color: primary,
                                    size: 21,
                                  ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Flexible(
                              child: arText(
                                c.name,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.fg),
                              ),
                            ),
                            if (showBadge) ...[
                              const SizedBox(width: 4),
                              verifiedBadge(owner: c.owner, ai: c.ai, size: 15),
                            ],
                          ]),
                          arText(
                            subtitle,
                            style: TextStyle(
                              color: c.online && c.type == ChatType.direct ? green : context.sub,
                              fontSize: 12,
                            ),
                          ),
                        ]),
                      ),
                    ]),
                  ),
                ),
                if (c.type == ChatType.group)
                  IconButton(
                    onPressed: summarize,
                    icon: Icon(Icons.auto_awesome_outlined, color: primary),
                  ),
                if (c.type == ChatType.direct && !c.blocked && !c.ai) ...[
                  IconButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => CallScreen(targetName: c.name, isVideo: true)),
                    ),
                    icon: Icon(Icons.videocam_outlined, color: context.fg),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => CallScreen(targetName: c.name, isVideo: false)),
                    ),
                    icon: Icon(Icons.call_outlined, color: context.fg),
                  ),
                ],
                IconButton(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: context.card,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                      ),
                      builder: (_) => SafeArea(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          ListTile(
                            leading: modernIcon(Icons.wallpaper_outlined, size: 36),
                            title: arText('خلفية المحادثة', style: TextStyle(color: context.fg)),
                            onTap: () {
                              Navigator.pop(context);
                              backgroundPicker();
                            },
                          ),
                          ListTile(
                            leading: modernIcon(
                              c.muted ? Icons.notifications_none_rounded : Icons.notifications_off_outlined,
                              size: 36,
                            ),
                            title: arText(c.muted ? 'إلغاء الكتم' : 'كتم الإشعارات', style: TextStyle(color: context.fg)),
                            onTap: () {
                              setState(() => c.muted = !c.muted);
                              Navigator.pop(context);
                              toast(context, c.muted ? 'تم الكتم' : 'تم إلغاء الكتم');
                            },
                          ),
                          const SizedBox(height: 12),
                        ]),
                      ),
                    );
                  },
                  icon: Icon(Icons.more_vert_rounded, color: context.fg),
                ),
              ]),
            ),
            Divider(color: context.line, height: 1),
            if (pinned != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: primary.withValues(alpha: 0.10),
                child: Row(children: [
                  Icon(Icons.push_pin_outlined, size: 15, color: primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: arText(
                      pinned.text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: context.sub),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => pinnedMessage = null),
                    child: Icon(Icons.close_rounded, size: 17, color: context.sub),
                  ),
                ]),
              ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (_, i) {
                  final m = messages[i];
                  return m.system
                      ? _bubble(m)
                      : Align(
                          alignment: m.mine ? Alignment.centerLeft : Alignment.centerRight,
                          child: _bubble(m),
                        );
                },
              ),
            ),
            if (replyingTo != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                child: Glass(
                  radius: 16,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  child: Row(children: [
                    Icon(Icons.reply_rounded, size: 17, color: primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: arText(
                        replyingTo?.text ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: context.sub),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => replyingTo = null),
                      child: Icon(Icons.close_rounded, size: 17, color: context.sub),
                    ),
                  ]),
                ),
              ),
            if (c.blocked)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                child: ghostButton(context, 'إلغاء الحظر', () {
                  setState(() => c.blocked = false);
                  toast(context, 'تم إلغاء الحظر');
                }),
              )
            else if (!c.joined)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                child: primaryButton(
                  c.type == ChatType.channel ? 'اشتراك' : 'انضمام إلى المجموعة',
                  () {
                    setState(() {
                      c.joined = true;
                      messages.add(Msg('انضممت إلى ${c.name}', false, '', system: true));
                    });
                    toast(context, 'تم الانضمام');
                  },
                ),
              )
            else if (!canWrite)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                child: arText(
                  c.type == ChatType.channel
                      ? 'النشر في هذه القناة متاح للمالك والمشرفين فقط'
                      : 'المشرفون فقط يستطيعون الكتابة في هذه المجموعة',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.sub, fontSize: 13),
                ),
              )
            else ...[
              if (recording)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                  child: Glass(
                    radius: 27,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    child: Row(children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 10),
                      arText(
                        'جارٍ التسجيل 0:${recordSeconds.toString().padLeft(2, '0')}',
                        style: TextStyle(fontSize: 14, color: context.fg),
                      ),
                      const Spacer(),
                      const RecordingWave(),
                    ]),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                  child: Row(children: [
                    if (!c.ai) ...[
                      GestureDetector(
                        onTap: attach,
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: LinearGradient(colors: [
                              primary.withValues(alpha: 0.25),
                              accentSoft.withValues(alpha: 0.25),
                            ]),
                            border: Border.all(color: primary.withValues(alpha: 0.4)),
                          ),
                          child: Icon(Icons.add_rounded, color: primary, size: 24),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: TextField(
                        controller: input,
                        textDirection: smartDir(input.text),
                        style: TextStyle(color: context.fg),
                        decoration: fieldDec(
                          context,
                          'اكتب رسالة',
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => showPanel = !showPanel),
                            icon: Icon(
                              showPanel ? Icons.keyboard_outlined : Icons.emoji_emotions_outlined,
                              color: primary,
                              size: 23,
                            ),
                          ),
                        ),
                        onSubmitted: (_) => send(),
                        onTap: () => setState(() => showPanel = false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (input.text.trim().isEmpty)
                      GestureDetector(
                        onLongPressStart: (_) => startRecording(),
                        onLongPressEnd: (_) => stopRecording(true),
                        onTap: () => toast(context, 'اضغط مطولًا للتسجيل'),
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: LinearGradient(colors: [primary, accentSoft]),
                          ),
                          child: const Icon(Icons.mic_none_rounded, color: Colors.white, size: 24),
                        ),
                      )
                    else
                      GestureDetector(
                        onTap: send,
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: LinearGradient(colors: [primary, accentSoft]),
                          ),
                          child: const Icon(Icons.send_rounded, color: Colors.white, size: 22),
                        ),
                      ),
                  ]),
                ),
              if (showPanel) _panel(),
            ],
          ]),
        ),
      ]),
    );
  }
}
