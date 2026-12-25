import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const ShadowApp());

Color get primary => themeColor;
Color get primaryDeep => HSLColor.fromColor(primary)
    .withLightness((HSLColor.fromColor(primary).lightness * 0.72).clamp(0.0, 1.0))
    .toColor();
Color get accentSoft => HSLColor.fromColor(primary)
    .withLightness((HSLColor.fromColor(primary).lightness + 0.16).clamp(0.0, 1.0))
    .toColor();
const green = Color(0xFF34D399);

final themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.system);
final themeColorNotifier = ValueNotifier<int>(0);
final appRefresh = ValueNotifier<int>(0);
String profileName = '';
String profileUsername = '';
bool profileHasPhoto = true, profileHasBanner = true;
int usernameChangesThisMonth = 0;
int usernameChangeMonth = DateTime.now().month;

bool get canChangeUsername {
  if (usernameChangeMonth != DateTime.now().month) {
    usernameChangeMonth = DateTime.now().month;
    usernameChangesThisMonth = 0;
  }
  return usernameChangesThisMonth < 2;
}

const appThemes = <(String, Color)>[
  ('بنفسجي', Color(0xFF6366F1)),
  ('أزرق', Color(0xFF2196F3)),
  ('أخضر', Color(0xFF00BFA5)),
  ('أسود', Color(0xFF212121)),
  ('وردي', Color(0xFFEC407A)),
  ('برتقالي', Color(0xFFFF7043)),
  ('ذهبي', Color(0xFFFFB300)),
  ('سماوي', Color(0xFF00BCD4)),
  ('أحمر', Color(0xFFE53935)),
  ('زيتي', Color(0xFF8BC34A)),
];
Color get themeColor => appThemes[themeColorNotifier.value].$2;
final langNotifier = ValueNotifier<String>('ar');

extension AppColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get bg => isDark ? const Color(0xFF0B1220) : const Color(0xFFF5F6FA);
  Color get bgTop => isDark ? const Color(0xFF151E33) : const Color(0xFFE8EAF6);
  Color get card => isDark ? const Color(0xFF151E33) : Colors.white;
  Color get fg => isDark ? const Color(0xFFE5E7EB) : const Color(0xFF141A2E);
  Color get sub => isDark ? const Color(0xFF9AA3B8) : const Color(0xFF5B6478);
  Color get line =>
      isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.07);
  Color get fill =>
      isDark ? Colors.white.withValues(alpha: 0.045) : Colors.black.withValues(alpha: 0.035);
}

const languages = <(String, String, bool)>[
  ('ar', 'العربية', true),
  ('en', 'English', false),
  ('fr', 'Français', false),
  ('es', 'Español', false),
  ('tr', 'Türkçe', false),
  ('de', 'Deutsch', false),
  ('it', 'Italiano', false),
  ('pt', 'Português', false),
  ('ru', 'Русский', false),
  ('uk', 'Українська', false),
  ('nl', 'Nederlands', false),
  ('pl', 'Polski', false),
  ('fa', 'فارسی', true),
  ('ur', 'اردو', true),
  ('hi', 'हिन्दी', false),
  ('bn', 'বাংলা', false),
  ('id', 'Bahasa Indonesia', false),
  ('ms', 'Bahasa Melayu', false),
  ('zh', '中文', false),
  ('ja', '日本語', false),
  ('ko', '한국어', false),
  ('vi', 'Tiếng Việt', false),
  ('th', 'ไทย', false),
  ('fil', 'Filipino', false),
  ('sw', 'Kiswahili', false),
];
bool isRtlLang(String code) =>
    languages.where((l) => l.$1 == code).map((l) => l.$3).firstOrNull ?? false;

const _strings = <String, Map<String, String>>{
  'chats': {'ar': 'المحادثات', 'en': 'Chats'},
  'channels': {'ar': 'القنوات', 'en': 'Channels'},
  'nearby': {'ar': 'القريبون', 'en': 'Nearby'},
  'settings': {'ar': 'الإعدادات', 'en': 'Settings'},
  'search': {'ar': 'ابحث عن محادثة أو مجموعة', 'en': 'Search chats or groups'},
};

String tr(String key) =>
    _strings[key]?[langNotifier.value] ?? _strings[key]?['en'] ?? key;

String initialOf(String n) => n.trim().isEmpty ? '؟' : n.trim().characters.first;

String randomCode() {
  const chars = 'abcdefghjkmnpqrstuvwxyzABCDEFGHJKMNPQRSTUVWXYZ23456789';
  final r = Random.secure();
  return List.generate(8, (_) => chars[r.nextInt(chars.length)]).join();
}

class ShadowApp extends StatelessWidget {
  const ShadowApp({super.key});
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([themeNotifier, langNotifier, themeColorNotifier, appRefresh]),
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Shadow Chat',
        themeMode: themeNotifier.value,
        theme: ThemeData(
          brightness: Brightness.light,
          scaffoldBackgroundColor: const Color(0xFFF5F6FA),
          colorScheme: ColorScheme.light(primary: primaryDeep, surface: Colors.white),
        ),
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF0B1220),
          colorScheme: ColorScheme.dark(primary: primary, surface: const Color(0xFF151E33)),
        ),
        builder: (context, child) => Directionality(
          textDirection: isRtlLang(langNotifier.value) ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox(),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}

class Bg extends StatelessWidget {
  const Bg({super.key});
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [context.bgTop, context.bg],
          ),
        ),
        child: const SizedBox.expand(),
      );
}

class Glass extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  const Glass({super.key, required this.child, this.radius = 18, this.padding});
  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: context.fill,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: context.line),
        ),
        child: child,
      );
}

void toast(BuildContext context, String message) {
  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return;
  final bottom = MediaQuery.of(context).viewInsets.bottom + 26;
  final dark = context.isDark;
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => Positioned(
      left: 24,
      right: 24,
      bottom: bottom,
      child: Material(
        color: Colors.transparent,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          builder: (_, v, child) => Opacity(
            opacity: v,
            child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: child),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                decoration: BoxDecoration(
                  color: (dark ? const Color(0xFF1E2A47) : Colors.white).withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: primary.withValues(alpha: 0.5)),
                ),
                child: Row(children: [
                  Icon(Icons.info_outline_rounded, color: primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      message,
                      style: TextStyle(
                        fontSize: 14,
                        color: dark ? const Color(0xFFE5E7EB) : const Color(0xFF141A2E),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  Timer(const Duration(milliseconds: 2600), () {
    if (entry.mounted) entry.remove();
  });
}

Widget primaryButton(String text, VoidCallback onTap) => SizedBox(
      width: double.infinity,
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(27),
          gradient: LinearGradient(colors: [primary, accentSoft]),
        ),
        child: TextButton(
          onPressed: onTap,
          child: Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );

Widget ghostButton(BuildContext context, String text, VoidCallback onTap) => SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
          side: BorderSide(color: primary.withValues(alpha: 0.45)),
          backgroundColor: context.fill,
        ),
        onPressed: onTap,
        child: Text(text, style: TextStyle(color: context.fg, fontSize: 15)),
      ),
    );

InputDecoration fieldDec(BuildContext context, String hint, {IconData? icon}) => InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: context.sub),
      prefixIcon: icon == null ? null : Icon(icon, color: context.sub, size: 21),
      filled: true,
      fillColor: context.fill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(27),
        borderSide: BorderSide(color: context.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(27),
        borderSide: BorderSide(color: context.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(27),
        borderSide: BorderSide(color: primary),
      ),
    );

Widget roundAvatar(BuildContext context, {required Widget child, double size = 44}) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.card,
        shape: BoxShape.circle,
        border: Border.all(color: primary.withValues(alpha: 0.4)),
      ),
      alignment: Alignment.center,
      child: child,
    );

Widget verifiedBadge({bool owner = false, bool ai = false, double size = 13}) =>
    _VerifiedBadge(owner: owner, ai: ai, size: size);

class _VerifiedBadge extends StatefulWidget {
  final bool owner;
  final bool ai;
  final double size;
  const _VerifiedBadge({required this.owner, required this.ai, required this.size});
  @override
  State<_VerifiedBadge> createState() => _VerifiedBadgeState();
}

class _VerifiedBadgeState extends State<_VerifiedBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Stack(alignment: Alignment.center, children: [
          CustomPaint(
            size: Size(widget.size, widget.size),
            painter: _BadgePainter(owner: widget.owner, ai: widget.ai, shine: _c.value),
          ),
          Icon(Icons.check_rounded, size: widget.size * 0.62, color: Colors.white),
        ]),
      ),
    );
  }
}

class _BadgePainter extends CustomPainter {
  final bool owner;
  final bool ai;
  final double shine;
  const _BadgePainter({required this.owner, required this.ai, required this.shine});
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outer = size.width / 2;
    final inner = outer * 0.82;
    final path = Path();
    for (int i = 0; i < 24; i++) {
      final r = i.isEven ? outer : inner;
      final a = (i / 24) * pi * 2 - pi / 2;
      final p = Offset(center.dx + r * cos(a), center.dy + r * sin(a));
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = owner
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: const [Color(0xFF09070F), Color(0xFF2A144A), Color(0xFF7C3AED), Color(0xFF140D24)],
              stops: [
                0.0,
                ((shine - 0.15).clamp(0.0, 1.0)),
                shine.clamp(0.0, 1.0),
                1.0,
              ],
            ).createShader(rect)
          : ai
              ? const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)]).createShader(rect)
              : const LinearGradient(colors: [Color(0xFF38BDF8), Color(0xFF2563EB)]).createShader(rect);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_BadgePainter old) =>
      old.shine != shine || old.owner != owner || old.ai != ai;
}

Widget modernIcon(IconData icon, {double size = 34, Color? color}) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          (color ?? primary).withValues(alpha: 0.28),
          (color ?? accentSoft).withValues(alpha: 0.28),
        ]),
        borderRadius: BorderRadius.circular(size * 0.32),
        border: Border.all(color: (color ?? primary).withValues(alpha: 0.35)),
      ),
      child: Icon(icon, color: color ?? primary, size: size * 0.56),
    );

class PlaneLogo extends StatelessWidget {
  final double progress;
  final double appear;
  final double size;
  const PlaneLogo({super.key, this.progress = 0.15, this.appear = 1, required this.size});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _Plane(progress, appear, context.fg)),
      );
}

class _Plane extends CustomPainter {
  final double t, appear;
  final Color fg;
  _Plane(this.t, this.appear, this.fg);
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2 - 8;
    canvas.drawCircle(center, r, Paint()..color = fg.withValues(alpha: 0.03));
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = fg.withValues(alpha: 0.08),
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r),
      -pi / 2 + t * pi * 2,
      pi * 0.7,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..color = primary,
    );
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.35 + t * 0.5);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: r * 2.25, height: r * 0.85),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = accentSoft.withValues(alpha: 0.55 * appear),
    );
    canvas.restore();
    final s = (size.width / 230) * (0.85 + 0.15 * appear);
    final path = Path()
      ..moveTo(center.dx - 62 * s, center.dy + 6 * s)
      ..lineTo(center.dx + 66 * s, center.dy - 44 * s)
      ..lineTo(center.dx + 30 * s, center.dy + 58 * s)
      ..lineTo(center.dx + 2 * s, center.dy + 22 * s)
      ..lineTo(center.dx - 62 * s, center.dy + 6 * s)
      ..moveTo(center.dx + 2 * s, center.dy + 22 * s)
      ..lineTo(center.dx + 66 * s, center.dy - 44 * s);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeJoin = StrokeJoin.round
        ..color = fg.withValues(alpha: appear),
    );
  }

  @override
  bool shouldRepaint(_Plane old) => old.t != t || old.appear != appear || old.fg != fg;
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashState();
}

class _SplashState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();
  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, a, __) => FadeTransition(opacity: a, child: const AuthScreen()),
        ),
      );
    });
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(children: [
          const Positioned.fill(child: Bg()),
          Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              AnimatedBuilder(
                animation: c,
                builder: (_, __) => PlaneLogo(
                  progress: Curves.easeOutCubic.transform(c.value) * 0.85,
                  appear: Curves.easeOut.transform((c.value / 0.6).clamp(0.0, 1.0)),
                  size: 220,
                ),
              ),
              const SizedBox(height: 24),
              AnimatedBuilder(
                animation: c,
                builder: (_, child) =>
                    Opacity(opacity: ((c.value - 0.4) / 0.6).clamp(0.0, 1.0), child: child),
                child: Text(
                  'Shadow Chat',
                  style: TextStyle(
                    fontSize: 19,
                    letterSpacing: 4,
                    fontWeight: FontWeight.w300,
                    color: context.fg,
                  ),
                ),
              ),
            ]),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 46,
            child: Text(
              '®𝑏𝑦 𝑑𝑒𝑣 𝗞𝗜𝗥𝗔',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.sub, letterSpacing: 3, fontSize: 12),
            ),
          ),
        ]),
      );
}

const countries = <(String, String, String)>[
  ('مصر', '+20', '🇪🇬'),
  ('السعودية', '+966', '🇸🇦'),
  ('الإمارات', '+971', '🇦🇪'),
  ('الكويت', '+965', '🇰🇼'),
  ('قطر', '+974', '🇶🇦'),
  ('الأردن', '+962', '🇯🇴'),
  ('لبنان', '+961', '🇱🇧'),
  ('سوريا', '+963', '🇸🇾'),
  ('العراق', '+964', '🇮🇶'),
  ('فلسطين', '+970', '🇵🇸'),
  ('ليبيا', '+218', '🇱🇾'),
  ('تونس', '+216', '🇹🇳'),
  ('الجزائر', '+213', '🇩🇿'),
  ('المغرب', '+212', '🇲🇦'),
  ('السودان', '+249', '🇸🇩'),
  ('أمريكا', '+1', '🇺🇸'),
  ('بريطانيا', '+44', '🇬🇧'),
  ('ألمانيا', '+49', '🇩🇪'),
  ('فرنسا', '+33', '🇫🇷'),
  ('تركيا', '+90', '🇹🇷'),
  ('الهند', '+91', '🇮🇳'),
];

Future<String?> countryPicker(BuildContext context, String current) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _CountrySheet(current: current),
    );

class _CountrySheet extends StatefulWidget {
  final String current;
  const _CountrySheet({required this.current});
  @override
  State<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends State<_CountrySheet> {
  String q = '';
  @override
  Widget build(BuildContext context) {
    final list = countries.where((c) => c.$1.contains(q) || c.$2.contains(q)).toList();
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.8,
      child: Column(children: [
        const SizedBox(height: 14),
        Container(
          width: 44,
          height: 4,
          decoration: BoxDecoration(color: context.sub, borderRadius: BorderRadius.circular(2)),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              'اختر الدولة',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: context.fg),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            onChanged: (v) => setState(() => q = v.trim()),
            style: TextStyle(color: context.fg),
            decoration: fieldDec(context, 'ابحث عن دولة أو رمز', icon: Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) {
              final c = list[i];
              return ListTile(
                leading: Text(c.$3, style: const TextStyle(fontSize: 24)),
                title: Text(c.$1, style: TextStyle(color: context.fg)),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(c.$2, textDirection: TextDirection.ltr, style: TextStyle(color: context.sub)),
                  if (c.$2 == widget.current) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.check_circle_outline_rounded, color: primary, size: 20),
                  ],
                ]),
                onTap: () => Navigator.pop(context, c.$2),
              );
            },
          ),
        ),
      ]),
    );
  }
}

class PhoneField extends StatelessWidget {
  final TextEditingController controller;
  final String dial;
  final ValueChanged<String> onDial;
  const PhoneField({super.key, required this.controller, required this.dial, required this.onDial});
  @override
  Widget build(BuildContext context) => Glass(
        radius: 27,
        child: Row(children: [
          InkWell(
            borderRadius: BorderRadius.circular(27),
            onTap: () async {
              final picked = await countryPicker(context, dial);
              if (picked != null) onDial(picked);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
              child: Text(
                dial,
                textDirection: TextDirection.ltr,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: context.fg),
              ),
            ),
          ),
          Container(width: 1, height: 26, color: context.line),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.start,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: TextStyle(fontSize: 16, color: context.fg),
              decoration: InputDecoration(
                hintText: 'رقم الهاتف',
                hintStyle: TextStyle(color: context.sub),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
        ]),
      );
}

String? phoneError(String dial, String raw) {
  var n = raw.trim();
  if (n.isEmpty) return 'أدخل رقم الهاتف';
  if (dial == '+20' && n.startsWith('0')) n = n.substring(1);
  if (dial == '+20') {
    if (n.length < 10) return 'الرقم أقصر من المطلوب';
    if (n.length > 10) return 'الرقم أطول من المطلوب';
  } else {
    if (n.length < 7) return 'الرقم أقصر من المطلوب';
    if (n.length > 12) return 'الرقم أطول من المطلوب';
  }
  return null;
}

String fullPhone(String dial, String raw) {
  var n = raw.trim();
  if (dial == '+20' && n.startsWith('0')) n = n.substring(1);
  return '$dial$n';
}

final takenNames = <String>{'shadow', 'kira', 'admin'};

class UsernameField extends StatefulWidget {
  final TextEditingController controller;
  const UsernameField({super.key, required this.controller});
  @override
  State<UsernameField> createState() => _UsernameFieldState();
}

class _UsernameFieldState extends State<UsernameField> {
  String get user => widget.controller.text.trim().toLowerCase();
  bool get valid => RegExp(r'^[a-z][a-z0-9_]{3,19}$').hasMatch(user);
  bool get isTaken => takenNames.contains(user);
  List<String> get suggestions => (!valid || !isTaken)
      ? []
      : ['${user}_1', '${user}2026', 'the_$user', '${user}_official']
          .where((o) => !takenNames.contains(o))
          .toList();

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Glass(
          radius: 27,
          child: Row(children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '@',
                textDirection: TextDirection.ltr,
                style: TextStyle(color: primary, fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
            Container(width: 1, height: 24, color: context.line),
            Expanded(
              child: TextField(
                controller: widget.controller,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.start,
                autocorrect: false,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_]'))],
                onChanged: (_) => setState(() {}),
                style: TextStyle(color: context.fg),
                decoration: InputDecoration(
                  hintText: 'اسم المستخدم',
                  hintStyle: TextStyle(color: context.sub),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  suffixIcon: user.isEmpty
                      ? null
                      : Icon(
                          valid && !isTaken
                              ? Icons.check_circle_outline_rounded
                              : Icons.cancel_outlined,
                          color: valid && !isTaken ? green : Colors.redAccent,
                          size: 20,
                        ),
                ),
              ),
            ),
          ]),
        ),
        if (user.isNotEmpty) ...[
          const SizedBox(height: 9),
          Text(
            !valid
                ? 'إنجليزي فقط، يبدأ بحرف، من 4 إلى 20 حرفًا'
                : isTaken
                    ? 'هذا الاسم مستخدم، جرّب أحد الاقتراحات'
                    : 'الاسم متاح',
            style: TextStyle(fontSize: 13, color: valid && !isTaken ? green : context.sub),
          ),
          if (suggestions.isNotEmpty) ...[
            const SizedBox(height: 9),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final s in suggestions)
                GestureDetector(
                  onTap: () => setState(() => widget.controller.text = s),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: primary.withValues(alpha: 0.35)),
                    ),
                    child: Text(
                      '@$s',
                      textDirection: TextDirection.ltr,
                      style: TextStyle(color: primary, fontSize: 13),
                    ),
                  ),
                ),
            ]),
          ],
        ],
      ]);
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthState();
}

class _AuthState extends State<AuthScreen> {
  bool isRegister = true, showPass = false;
  String dial = '+20';
  final name = TextEditingController(),
      username = TextEditingController(),
      phone = TextEditingController(),
      password = TextEditingController(),
      identifier = TextEditingController(),
      loginPassword = TextEditingController();
  String get user => username.text.trim().toLowerCase();

  void register(String channel) {
    if (name.text.trim().isEmpty) return toast(context, 'أدخل اسمك');
    if (!RegExp(r'^[a-z][a-z0-9_]{3,19}$').hasMatch(user)) {
      return toast(context, 'اسم المستخدم غير صحيح');
    }
    if (takenNames.contains(user)) return toast(context, 'اسم المستخدم مستخدم');
    final e = phoneError(dial, phone.text);
    if (e != null) return toast(context, e);
    if (password.text.length < 6) return toast(context, 'كلمة السر قصيرة');
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OtpScreen(
          fullNumber: fullPhone(dial, phone.text),
          channel: channel,
          myName: name.text.trim(),
          myUsername: user,
        ),
      ),
    );
  }

  void login() {
    if (identifier.text.trim().isEmpty) return toast(context, 'أدخل الرقم أو اسم المستخدم');
    if (loginPassword.text.length < 6) return toast(context, 'كلمة السر قصيرة');
    FocusScope.of(context).unfocus();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => HomeScreen(
          myName: 'أنا',
          myUsername: identifier.text.trim().replaceAll('@', ''),
          myNumber: identifier.text.trim(),
        ),
      ),
      (_) => false,
    );
  }

  Widget passField(TextEditingController c, String hint) => TextField(
        controller: c,
        obscureText: !showPass,
        style: TextStyle(color: context.fg),
        decoration: fieldDec(context, hint, icon: Icons.lock_outline_rounded).copyWith(
          suffixIcon: IconButton(
            onPressed: () => setState(() => showPass = !showPass),
            icon: Icon(
              showPass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              color: context.sub,
              size: 21,
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final kb = MediaQuery.of(context).viewInsets.bottom;
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: Bg()),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(children: [
              const SizedBox(height: 26),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                width: kb > 0 ? 84 : 124,
                height: kb > 0 ? 84 : 124,
                child: const PlaneLogo(size: 124),
              ),
              const SizedBox(height: 10),
              Text(
                'Shadow Chat',
                style: TextStyle(
                  fontSize: 16,
                  letterSpacing: 3.5,
                  fontWeight: FontWeight.w300,
                  color: context.fg,
                ),
              ),
              const SizedBox(height: 24),
              Glass(
                radius: 24,
                padding: const EdgeInsets.all(5),
                child: Row(children: [
                  for (final entry in [(true, 'إنشاء حساب'), (false, 'تسجيل دخول')])
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => isRegister = entry.$1),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 280),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            gradient: isRegister == entry.$1
                                ? LinearGradient(colors: [primary, accentSoft])
                                : null,
                            color: isRegister == entry.$1 ? null : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            entry.$2,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isRegister == entry.$1 ? Colors.white : context.sub,
                            ),
                          ),
                        ),
                      ),
                    ),
                ]),
              ),
              const SizedBox(height: 18),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: isRegister
                    ? Column(key: const ValueKey('r'), children: [
                        TextField(
                          controller: name,
                          style: TextStyle(color: context.fg),
                          decoration: fieldDec(context, 'الاسم', icon: Icons.person_outline_rounded),
                        ),
                        const SizedBox(height: 12),
                        UsernameField(controller: username),
                        const SizedBox(height: 12),
                        PhoneField(
                          controller: phone,
                          dial: dial,
                          onDial: (v) => setState(() => dial = v),
                        ),
                        const SizedBox(height: 12),
                        passField(password, 'كلمة السر'),
                        const SizedBox(height: 20),
                        primaryButton('إرسال الرمز عبر واتساب', () => register('واتساب')),
                        const SizedBox(height: 10),
                        ghostButton(context, 'التأكيد عبر تيليجرام', () => register('تيليجرام')),
                        const SizedBox(height: 14),
                        Text(
                          'بالمتابعة فإنك توافق على شروط الاستخدام وسياسة الخصوصية',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: context.sub, fontSize: 12),
                        ),
                      ])
                    : Column(key: const ValueKey('l'), children: [
                        TextField(
                          controller: identifier,
                          style: TextStyle(color: context.fg),
                          decoration: fieldDec(
                            context,
                            'رقم الهاتف أو اسم المستخدم',
                            icon: Icons.alternate_email_rounded,
                          ),
                        ),
                        const SizedBox(height: 12),
                        passField(loginPassword, 'كلمة السر'),
                        const SizedBox(height: 20),
                        primaryButton('تسجيل الدخول', login),
                        const SizedBox(height: 10),
                        TextButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ForgotScreen()),
                          ),
                          child: Text('هل نسيت كلمة السر؟', style: TextStyle(color: primary)),
                        ),
                      ]),
              ),
              SizedBox(height: kb > 0 ? 24 : 84),
            ]),
          ),
        ),
        if (kb == 0)
          Positioned(
            left: 0,
            right: 0,
            bottom: 46,
            child: Text(
              '®𝑏𝑦 𝑑𝑒𝑣 𝗞𝗜𝗥𝗔',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.sub, letterSpacing: 3, fontSize: 12),
            ),
          ),
      ]),
    );
  }
}

class ForgotScreen extends StatefulWidget {
  const ForgotScreen({super.key});
  @override
  State<ForgotScreen> createState() => _ForgotState();
}

class _ForgotState extends State<ForgotScreen> {
  String dial = '+20';
  final phone = TextEditingController();
  void send(String channel) {
    final e = phoneError(dial, phone.text);
    if (e != null) return toast(context, e);
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OtpScreen(
          fullNumber: fullPhone(dial, phone.text),
          channel: channel,
          myName: '',
          myUsername: '',
          isReset: true,
        ),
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
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back_rounded, color: context.fg),
                  ),
                ),
                const SizedBox(height: 20),
                const PlaneLogo(size: 110),
                const SizedBox(height: 20),
                Text(
                  'استعادة كلمة السر',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: context.fg),
                ),
                const SizedBox(height: 8),
                Text(
                  'اكتب رقمك وسيصلك رمز، وبعده تختار كلمة سر جديدة',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.sub, fontSize: 14),
                ),
                const SizedBox(height: 28),
                PhoneField(
                  controller: phone,
                  dial: dial,
                  onDial: (v) => setState(() => dial = v),
                ),
                const SizedBox(height: 18),
                primaryButton('إرسال الرمز عبر واتساب', () => send('واتساب')),
                const SizedBox(height: 10),
                ghostButton(context, 'إرسال الرمز عبر تيليجرام', () => send('تيليجرام')),
              ]),
            ),
          ),
        ]),
      );
}

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});
  @override
  State<ResetPasswordScreen> createState() => _ResetState();
}

class _ResetState extends State<ResetPasswordScreen> {
  final password = TextEditingController(), confirm = TextEditingController();
  bool show = false;
  Widget field(TextEditingController c, String hint) => TextField(
        controller: c,
        obscureText: !show,
        style: TextStyle(color: context.fg),
        decoration: fieldDec(context, hint, icon: Icons.lock_outline_rounded).copyWith(
          suffixIcon: IconButton(
            onPressed: () => setState(() => show = !show),
            icon: Icon(
              show ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              color: context.sub,
              size: 21,
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(children: [
          const Positioned.fill(child: Bg()),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(children: [
                const SizedBox(height: 50),
                const PlaneLogo(size: 110),
                const SizedBox(height: 20),
                Text(
                  'كلمة سر جديدة',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: context.fg),
                ),
                const SizedBox(height: 28),
                field(password, 'كلمة السر الجديدة'),
                const SizedBox(height: 12),
                field(confirm, 'تأكيد كلمة السر'),
                const SizedBox(height: 20),
                primaryButton('حفظ وتسجيل الدخول', () {
                  if (password.text.length < 6) return toast(context, 'كلمة السر قصيرة');
                  if (password.text != confirm.text) {
                    return toast(context, 'كلمتا السر غير متطابقتين');
                  }
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const AuthScreen()),
                    (_) => false,
                  );
                }),
              ]),
            ),
          ),
        ]),
      );
}

class OtpScreen extends StatefulWidget {
  final String fullNumber, channel, myName, myUsername;
  final bool isReset;
  const OtpScreen({
    super.key,
    required this.fullNumber,
    required this.channel,
    required this.myName,
    required this.myUsername,
    this.isReset = false,
  });
  @override
  State<OtpScreen> createState() => _OtpState();
}

class _OtpState extends State<OtpScreen> {
  final boxes = List.generate(6, (_) => TextEditingController());
  final nodes = List.generate(6, (_) => FocusNode());
  int seconds = 60;
  Timer? timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (seconds == 0) {
        t.cancel();
      } else {
        setState(() => seconds--);
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void verify() {
    if (boxes.map((b) => b.text).join().length < 6) return toast(context, 'الرمز ناقص');
    if (widget.isReset) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ResetPasswordScreen()),
      );
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => HomeScreen(
          myName: widget.myName,
          myUsername: widget.myUsername,
          myNumber: widget.fullNumber,
        ),
      ),
      (_) => false,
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
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back_rounded, color: context.fg),
                  ),
                ),
                const SizedBox(height: 12),
                const PlaneLogo(size: 100),
                const SizedBox(height: 20),
                Text(
                  'أُرسل الرمز عبر ${widget.channel}',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: context.fg),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.fullNumber,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(color: context.sub, fontSize: 15),
                ),
                const SizedBox(height: 32),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      6,
                      (i) => SizedBox(
                        width: 48,
                        height: 58,
                        child: TextField(
                          controller: boxes[i],
                          focusNode: nodes[i],
                          autofocus: i == 0,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          maxLength: 1,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: context.fg,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            filled: true,
                            fillColor: context.fill,
                            contentPadding: EdgeInsets.zero,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: context.line),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: context.line),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: primary),
                            ),
                          ),
                          onChanged: (v) {
                            if (v.isNotEmpty && i < 5) nodes[i + 1].requestFocus();
                            if (v.isEmpty && i > 0) nodes[i - 1].requestFocus();
                            if (boxes.every((b) => b.text.isNotEmpty)) verify();
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                primaryButton('تأكيد', verify),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: seconds == 0
                      ? () {
                          setState(() => seconds = 60);
                          toast(context, 'أُعيد إرسال الرمز');
                        }
                      : null,
                  child: Text(
                    seconds > 0
                        ? 'إعادة الإرسال بعد $seconds ثانية'
                        : 'لم يصلك الرمز؟ إعادة الإرسال',
                    style: TextStyle(color: seconds > 0 ? context.sub : primary),
                  ),
                ),
                const SizedBox(height: 40),
              ]),
            ),
          ),
        ]),
      );
}

enum ChatType { direct, group, channel }

class ChatItem {
  final String name, slug, members;
  String last, time, inviteCode;
  int unread, bgIndex;
  bool online, pinned, muted, joined, blocked, isPublic, linkEnabled;
  bool smartMod, leftGroup = false, reactionsEnabled = true, adminsOnly = false;
  String smartLevel;
  final bool verified, owner, ai;
  final ChatType type;
  final String createdAt;
  String myRole;
  List<(String, String)> memberList;
  ChatItem(
    this.name,
    this.last,
    this.time, {
    this.slug = '',
    this.unread = 0,
    this.online = false,
    this.pinned = false,
    this.muted = false,
    this.joined = true,
    this.blocked = false,
    this.isPublic = true,
    this.linkEnabled = true,
    this.verified = false,
    this.owner = false,
    this.ai = false,
    this.bgIndex = 0,
    this.smartMod = false,
    this.smartLevel = 'متوسط',
    this.type = ChatType.direct,
    this.members = '',
    this.createdAt = '16 ديسمبر 2026',
    this.myRole = 'عضو',
    List<(String, String)>? memberList,
  })  : inviteCode = randomCode(),
        memberList = memberList ?? [];

  bool get canPostInChannel => type == ChatType.channel && (owner || myRole == 'المالك' || myRole == 'مشرف');
  bool get isStaff => owner || myRole == 'المالك' || myRole == 'مشرف';

  String get link {
    if (type == ChatType.group) return 'https://shadow.chat/g/${isPublic ? slug : inviteCode}';
    if (type == ChatType.channel) return 'https://shadow.chat/c/${isPublic ? slug : inviteCode}';
    return 'https://shadow.chat/u/$inviteCode';
  }
}

const chatBackgrounds = <(String, List<Color>, IconData)>[
  ('الافتراضية', [Color(0xFF151E33), Color(0xFF0B1220)], Icons.auto_awesome_outlined),
  ('نجوم', [Color(0xFF1B2340), Color(0xFF0D1226)], Icons.star_outline_rounded),
  ('دوائر', [Color(0xFF1E1B3A), Color(0xFF100E24)], Icons.bubble_chart_outlined),
  ('موجات', [Color(0xFF14263E), Color(0xFF0A1626)], Icons.waves_rounded),
  ('بنفسجي', [Color(0xFF261B45), Color(0xFF140F2A)], Icons.nightlight_outlined),
  ('شبكة', [Color(0xFF16203A), Color(0xFF0B1120)], Icons.grid_view_rounded),
];

class Story {
  final String name;
  final List<String> items;
  final bool mine;
  int viewers;
  Story(this.name, this.items, {this.mine = false, this.viewers = 0});
}

final stories = <Story>[
  Story('حالتي', [], mine: true, viewers: 0),
];

void reportSheet(BuildContext context, String what) {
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
          const SizedBox(height: 16),
          Text(
            'إبلاغ عن $what',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.fg),
          ),
          const SizedBox(height: 6),
          Text(
            'سيصل للإدارة، ولن يظهر اسمك',
            style: TextStyle(color: context.sub, fontSize: 13),
          ),
          const SizedBox(height: 10),
          for (final reason in [
            'إساءة أو تنمر',
            'رسائل مزعجة أو إعلانات',
            'محتوى خطر',
            'انتحال شخصية',
            'سبب آخر',
          ])
            ListTile(
              leading: modernIcon(Icons.flag_outlined, size: 32),
              title: Text(reason, style: TextStyle(color: context.fg)),
              onTap: () {
                Navigator.pop(context);
                toast(context, 'تم إرسال البلاغ للإدارة');
              },
            ),
          const SizedBox(height: 12),
        ]),
      ),
    ),
  );
}
class HomeScreen extends StatefulWidget {
  final String myName, myUsername, myNumber;
  const HomeScreen({
    super.key,
    required this.myName,
    required this.myUsername,
    required this.myNumber,
  });
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> {
  int tab = 0, filter = 0;
  String query = '';
  bool offlineMode = false, notifications = true, readReceipts = true;
  bool myLinkEnabled = true, searchByUsername = true;
  bool searchByPhone = true, hidePhone = false;
  bool aiEnabled = true, appLock = false, secondAccount = false;
  String lockType = 'رقم سري';
  String myCode = randomCode();
  String bio = 'مرحبًا، أنا أستخدم Shadow Chat';
  String bioDuration = 'دائمة';
  String lastSeenWho = 'الكل', photoWho = 'الكل', addMeWho = 'جهات اتصالي';

  final chats = <ChatItem>[];

  List<ChatItem> get visibleChats {
    var list = chats.where((c) => c.type != ChatType.channel && c.name.contains(query)).toList();
    if (filter == 1) list = list.where((c) => c.type == ChatType.direct).toList();
    if (filter == 2) list = list.where((c) => c.type == ChatType.group).toList();
    list.sort((a, b) => (b.pinned ? 1 : 0).compareTo(a.pinned ? 1 : 0));
    return list;
  }

  List<ChatItem> get channels => chats.where((c) => c.type == ChatType.channel).toList();

  void openChat(ChatItem c) => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => ChatScreen(item: c)))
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

  void createMenu() {
    sheet(Column(mainAxisSize: MainAxisSize.min, children: [
      const SizedBox(height: 14),
      ListTile(
        leading: modernIcon(Icons.chat_bubble_outline_rounded, size: 36),
        title: Text('محادثة جديدة', style: TextStyle(color: context.fg)),
        onTap: () {
          Navigator.pop(context);
          _contactsSheet();
        },
      ),
      ListTile(
        leading: modernIcon(Icons.groups_2_outlined, size: 36),
        title: Text('مجموعة جديدة', style: TextStyle(color: context.fg)),
        onTap: () {
          Navigator.pop(context);
          createGroupOrChannel(ChatType.group);
        },
      ),
      ListTile(
        leading: modernIcon(Icons.campaign_outlined, size: 36),
        title: Text('قناة جديدة', style: TextStyle(color: context.fg)),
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
      Text(c.name, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.fg)),
      const SizedBox(height: 8),
      ListTile(
        leading: modernIcon(
          c.muted ? Icons.notifications_none_rounded : Icons.notifications_off_outlined,
          size: 36,
        ),
        title: Text(c.muted ? 'إلغاء الكتم' : 'كتم الإشعارات', style: TextStyle(color: context.fg)),
        onTap: () {
          setState(() => c.muted = !c.muted);
          Navigator.pop(context);
          toast(context, c.muted ? 'تم الكتم' : 'تم إلغاء الكتم');
        },
      ),
      ListTile(
        leading: modernIcon(c.pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined, size: 36),
        title: Text(c.pinned ? 'إلغاء التثبيت' : 'تثبيت في الأعلى', style: TextStyle(color: context.fg)),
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
          title: Text(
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
        title: Text('إبلاغ', style: const TextStyle(color: Colors.redAccent)),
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
          title: Text(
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
        title: Text(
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
            color: context.card.withValues(alpha: 0.82),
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
                        Text(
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
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              letterSpacing: 2,
              fontWeight: FontWeight.w500,
              color: context.fg,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onLongPress: () => toast(
              context,
              secondAccount ? 'تبديل الحساب' : 'أضف حسابًا آخر من الإعدادات',
            ),
            child: roundAvatar(
              context,
              size: 38,
              child: Text(
                initialOf(profileName.isEmpty ? widget.myName : profileName),
                style: TextStyle(color: primary, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ]),
      );

  Widget _storiesRow() => SizedBox(
        height: 106,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          itemCount: stories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (_, i) {
            final s = stories[i];
            return GestureDetector(
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => StoryViewer(story: s)))
                  .then((_) => setState(() {})),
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
                          initialOf(s.mine ? widget.myName : s.name),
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
                          child: Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [primary, accentSoft]),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.add_rounded, size: 13, color: Colors.white),
                          ),
                        ),
                    ]),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  s.mine ? 'حالتي' : s.name,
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
                child: Text(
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
                child: Text(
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
              child: Text(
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
              child: Text(
                'الحالات',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: context.fg),
              ),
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
                      child: Text(
                        c.name,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          color: context.fg,
                          fontWeight:
                              c.unread > 0 && !c.muted ? FontWeight.bold : FontWeight.w500,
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
                  Text(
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
                Text(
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
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            'القريبون منك',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: context.fg),
          ),
        ),
      ),
      const PlaneLogo(size: 160),
      const SizedBox(height: 10),
      Text(
        offlineMode
            ? 'وضع عدم الاتصال مفعّل، جارٍ البحث عن الأجهزة القريبة'
            : 'فعّل وضع عدم الاتصال للبحث عن القريبين منك',
        textAlign: TextAlign.center,
        style: TextStyle(color: context.sub, fontSize: 13),
      ),
      const SizedBox(height: 18),
      Expanded(
        child: Center(
          child: Text(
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
      title: Text(title, style: TextStyle(fontSize: 15, color: color ?? context.fg)),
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
      Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.fg)),
      const SizedBox(height: 8),
      for (final o in options)
        ListTile(
          title: Text(o, style: TextStyle(color: context.fg)),
          trailing: o == current
              ? Icon(Icons.check_circle_outline_rounded, color: primary)
              : null,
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
                        icon: Icon(Icons.arrow_back_rounded, color: context.fg),
                      ),
                      Text(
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
    if (profileName.isEmpty) profileName = widget.myName;
    if (profileUsername.isEmpty) profileUsername = widget.myUsername;
    final bioController = TextEditingController(text: bio);
    final nameController = TextEditingController(text: profileName);
    final userController = TextEditingController(text: profileUsername);
    sheet(StatefulBuilder(
      builder: (context, setLocal) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'تعديل الملف الشخصي',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: ghostButton(context, 'تغيير الصورة', () {
                  setLocal(() => profileHasPhoto = true);
                  toast(context, 'اختر صورة من المعرض');
                }),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ghostButton(
                  context,
                  'حذف الصورة',
                  () => setLocal(() => profileHasPhoto = false),
                ),
              ),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: ghostButton(context, 'تغيير الغلاف', () {
                  setLocal(() => profileHasBanner = true);
                  toast(context, 'اختر صورة غلاف من المعرض');
                }),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ghostButton(
                  context,
                  'حذف الغلاف',
                  () => setLocal(() => profileHasBanner = false),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            TextField(
              controller: nameController,
              style: TextStyle(color: context.fg),
              decoration: fieldDec(context, 'الاسم', icon: Icons.person_outline_rounded),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: userController,
              enabled: canChangeUsername,
              style: TextStyle(color: context.fg),
              decoration: fieldDec(
                context,
                'اسم المستخدم',
                icon: Icons.alternate_email_rounded,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: bioController,
              maxLength: 80,
              style: TextStyle(color: context.fg),
              decoration: fieldDec(context, 'النبذة', icon: Icons.notes_outlined),
            ),
            const SizedBox(height: 6),
            Text('مدة ظهور النبذة', style: TextStyle(color: context.sub, fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              for (final d in ['يوم', 'أسبوع', 'شهر', 'دائمة'])
                GestureDetector(
                  onTap: () => setLocal(() => bioDuration = d),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: bioDuration == d
                          ? LinearGradient(colors: [primary, accentSoft])
                          : null,
                      color: bioDuration == d ? null : context.fill,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: bioDuration == d ? Colors.transparent : context.line,
                      ),
                    ),
                    child: Text(
                      d,
                      style: TextStyle(
                        fontSize: 13,
                        color: bioDuration == d ? Colors.white : context.sub,
                      ),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 18),
            primaryButton('حفظ', () {
              setState(() {
                bio = bioController.text.trim();
                profileName = nameController.text.trim();
                final u = userController.text.trim().replaceAll('@', '');
                if (u != profileUsername && canChangeUsername) {
                  usernameChangesThisMonth++;
                  profileUsername = u;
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
      Text('اللغة', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.fg)),
      const SizedBox(height: 8),
      for (final l in languages)
        ListTile(
          title: Text(l.$2, style: TextStyle(color: context.fg)),
          trailing: langNotifier.value == l.$1
              ? Icon(Icons.check_circle_outline_rounded, color: primary)
              : null,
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
        title: Text('حذف الحساب', style: TextStyle(color: context.fg)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(
            'إذا سجلت الدخول مرة أخرى خلال هذه الفترة، سيُلغى الحذف ويعود حسابك كما كان.',
            style: TextStyle(color: context.sub, fontSize: 14),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: pc,
            obscureText: true,
            style: TextStyle(color: context.fg),
            decoration: fieldDec(
              context,
              'كلمة السر للتأكيد',
              icon: Icons.lock_outline_rounded,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => showForgotPasswordDialog(context),
              child: Text('هل نسيت كلمة السر؟', style: TextStyle(color: primary)),
            ),
          ),
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('إلغاء', style: TextStyle(color: context.sub)),
          ),
          TextButton(
            onPressed: () {
              if (pc.text.length < 6) return toast(context, 'كلمة السر غير صحيحة');
              Navigator.pop(context, true);
            },
            child: const Text('حذف الحساب', style: TextStyle(color: Colors.redAccent)),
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
            .where((c) => c.type == ChatType.direct && (q.isEmpty || c.name.toLowerCase().contains(q) || c.slug.toLowerCase().contains(q)))
            .toList();
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(
              'جهات الاتصال',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: search,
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
                title: Text('بحث عن "$q"', style: TextStyle(color: context.fg)),
                subtitle: Text(
                  q.startsWith(RegExp(r'[0-9+]'))
                      ? 'سيتم البحث برقم الهاتف، وإن أخفاه صاحبه فلن يظهر'
                      : 'سيتم البحث باسم المستخدم',
                  style: TextStyle(color: context.sub, fontSize: 12),
                ),
                onTap: () => toast(context, 'جارٍ البحث عن $q'),
              ),
            if (people.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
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
                  title: Text(c.name, style: TextStyle(color: context.fg)),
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
              () => toast(context, 'اكتب اسم المستخدم أو رقم الهاتف في الأعلى للبحث'),
            ),
          ]),
        );
      },
    ));
  }

  Widget _settingsPage() {
    final myLink = 'https://shadow.chat/u/$myCode';
    final langName =
        languages.where((l) => l.$1 == langNotifier.value).map((l) => l.$2).firstOrNull ?? '';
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
          child: Text(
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
                  colors: profileHasBanner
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
                child: profileHasPhoto
                    ? Text(
                        initialOf(profileName.isEmpty ? widget.myName : profileName),
                        style: TextStyle(color: primary, fontSize: 34, fontWeight: FontWeight.bold),
                      )
                    : Icon(Icons.person_outline_rounded, color: context.sub, size: 38),
              ),
            ),
          ],
        ),
        const SizedBox(height: 50),
        Center(
          child: Text(
            profileName.isEmpty ? widget.myName : profileName,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg),
          ),
        ),
        if ((profileUsername.isEmpty ? widget.myUsername : profileUsername).isNotEmpty)
          Center(
            child: Text(
              '@${profileUsername.isEmpty ? widget.myUsername : profileUsername}',
              textDirection: TextDirection.ltr,
              style: TextStyle(color: primary, fontSize: 13),
            ),
          ),
        if (!hidePhone && widget.myNumber.isNotEmpty)
          Center(
            child: Text(
              widget.myNumber,
              textDirection: TextDirection.ltr,
              style: TextStyle(color: context.sub, fontSize: 12),
            ),
          ),
        if (bio.isNotEmpty) ...[
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              bio,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.sub, fontSize: 13),
            ),
          ),
          Center(
            child: Text(
              'النبذة: $bioDuration',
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
                      child: Text('رابطي الخاص', style: TextStyle(fontSize: 15, color: context.fg)),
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
                      label: Text('نسخ', style: TextStyle(color: primary)),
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
                      label: Text('رابط جديد', style: TextStyle(color: primary)),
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
                sub: secondAccount
                    ? 'لديك حساب آخر، اضغط مطولًا على صورتك للتبديل'
                    : 'أضف حسابًا آخر على الجهاز نفسه',
                onTap: () {
                  setState(() => secondAccount = true);
                  toast(context, 'تمت إضافة حساب آخر');
                },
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
                onTap: () => toast(context, 'لا يوجد محظورون'),
              ),
              _tile(
                Icons.bookmark_border_rounded,
                'الرسائل المحفوظة',
                onTap: () => toast(context, 'لا توجد رسائل محفوظة بعد'),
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
                onTap: () => toast(context, 'لا توجد بيانات مخزنة بعد'),
              ),
              _tile(
                Icons.help_outline_rounded,
                'المساعدة',
                onTap: () => toast(context, 'للمساعدة راسلنا من داخل التطبيق'),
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
        Text(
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
                    child: themeColorNotifier.value == i
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    appThemes[i].$1,
                    style: TextStyle(fontSize: 11, color: context.fg),
                  ),
                ]),
              ),
          ],
        ),
      ]),
    ),
  );
}

void showEditNameDialog(BuildContext context, VoidCallback refresh) {
  final nameCtrl = TextEditingController(text: profileName);
  final userCtrl = TextEditingController(text: profileUsername);
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: context.card,
      title: Text(
        'تعديل الملف الشخصي',
        style: TextStyle(color: context.fg, fontWeight: FontWeight.w800),
      ),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(
          controller: nameCtrl,
          style: TextStyle(color: context.fg),
          decoration: const InputDecoration(labelText: 'الاسم'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: userCtrl,
          enabled: canChangeUsername,
          style: TextStyle(color: context.fg),
          decoration: InputDecoration(
            labelText: 'اسم المستخدم',
            prefixText: '@',
            helperText: canChangeUsername
                ? 'تبقى لك ${2 - usernameChangesThisMonth} من التغييرات هذا الشهر'
                : 'استنفدت تغييري هذا الشهر، انتظر الشهر القادم',
          ),
        ),
      ]),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('إلغاء'),
        ),
        TextButton(
          onPressed: () {
            final newUser = userCtrl.text.trim().replaceAll('@', '');
            if (newUser != profileUsername) {
              if (!canChangeUsername) return;
              usernameChangesThisMonth++;
              profileUsername = newUser;
            }
            profileName = nameCtrl.text.trim();
            refresh();
            Navigator.pop(dialogContext);
          },
          child: const Text('حفظ'),
        ),
      ],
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
        title: Text(
          'نسيت كلمة السر',
          style: TextStyle(color: context.fg, fontWeight: FontWeight.w800),
        ),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          if (stage == 0) ...[
            Text('إلى أين نرسل رمز التأكيد؟', style: TextStyle(color: context.fg)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: ChoiceChip(
                  label: const Text('واتساب'),
                  selected: method == 'واتساب',
                  onSelected: (_) => setDialog(() => method = 'واتساب'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  label: const Text('تيليجرام'),
                  selected: method == 'تيليجرام',
                  onSelected: (_) => setDialog(() => method = 'تيليجرام'),
                ),
              ),
            ]),
          ] else if (stage == 1) ...[
            Text('أرسلنا الرمز عبر $method، اكتبه هنا', style: TextStyle(color: context.fg)),
            const SizedBox(height: 12),
            TextField(
              controller: codeCtrl,
              keyboardType: TextInputType.number,
              style: TextStyle(color: context.fg),
              decoration: const InputDecoration(labelText: 'رمز التأكيد'),
            ),
          ] else ...[
            Text('اكتب كلمة السر الجديدة وأعد كتابتها', style: TextStyle(color: context.fg)),
            const SizedBox(height: 12),
            TextField(
              controller: passCtrl,
              obscureText: true,
              style: TextStyle(color: context.fg),
              decoration: const InputDecoration(labelText: 'كلمة السر الجديدة'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmCtrl,
              obscureText: true,
              style: TextStyle(color: context.fg),
              decoration: const InputDecoration(labelText: 'إعادة كتابة كلمة السر'),
            ),
          ],
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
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
            child: Text(stage == 0 ? 'إرسال الرمز' : stage == 1 ? 'تأكيد الرمز' : 'حفظ'),
          ),
        ],
      ),
    ),
  );
}

class RecordingWave extends StatefulWidget {
  const RecordingWave({super.key});
  @override
  State<RecordingWave> createState() => _RecordingWaveState();
}

class _RecordingWaveState extends State<RecordingWave>
    with SingleTickerProviderStateMixin {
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
              decoration: BoxDecoration(
                color: primary,
                borderRadius: BorderRadius.circular(4),
              ),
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
  void press(String d) {
    if (widget.type == 'نقش' && pin.contains(d)) return;
    setState(() => pin += d);
    if (pin.length >= 4) {
      toast(context, 'تم فتح القفل');
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(children: [
          const Positioned.fill(child: Bg()),
          SafeArea(
            child: Column(children: [
              const SizedBox(height: 50),
              const PlaneLogo(size: 110),
              const SizedBox(height: 18),
              Text(
                widget.type == 'نقش' ? 'ارسم النقش' : 'أدخل الرقم السري',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg),
              ),
              const SizedBox(height: 22),
              if (widget.type == 'نقش')
                Wrap(
                  spacing: 34,
                  runSpacing: 34,
                  children: [
                    for (int i = 0; i < 9; i++)
                      GestureDetector(
                        onTap: () => press('$i'),
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: pin.contains('$i') ? primary : context.sub,
                          ),
                        ),
                      ),
                  ],
                )
              else ...[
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
                const SizedBox(height: 30),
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
                                  ? setState(() => pin =
                                      pin.isEmpty ? pin : pin.substring(0, pin.length - 1))
                                  : press(d),
                          child: Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: d.isEmpty ? Colors.transparent : context.fill,
                              border: Border.all(
                                color: d.isEmpty ? Colors.transparent : context.line,
                              ),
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
                child: Text('نسيت؟', style: TextStyle(color: primary)),
              ),
              const SizedBox(height: 26),
            ]),
          ),
        ]),
      );
}

class StoryViewer extends StatefulWidget {
  final Story story;
  const StoryViewer({super.key, required this.story});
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
              const Text('لا توجد حالات منشورة بعد', style: TextStyle(color: Colors.white70, fontSize: 16)),
              const SizedBox(height: 14),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('رجوع', style: TextStyle(color: primary)),
              ),
            ]),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: const Color(0xFF0B1220),
      body: SafeArea(
        child: Stack(children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Text(
                s.items[index],
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 28, color: Color(0xFFE5E7EB)),
              ),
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
                Text(s.name, style: const TextStyle(color: Colors.white, fontSize: 15)),
                const Spacer(),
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
                Text(
                  '${s.viewers} شاهدوا حالتك',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => toast(context, 'اختر مجموعة للإرسال إليها'),
                  icon: Icon(Icons.send_rounded, size: 17, color: primary),
                  label: Text('إرسال إلى مجموعة', style: TextStyle(color: primary)),
                ),
              ] else ...[
                Expanded(
                  child: TextField(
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
  final name = TextEditingController(),
      slug = TextEditingController(),
      description = TextEditingController();
  bool isPublic = true;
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
                    icon: Icon(Icons.arrow_back_rounded, color: context.fg),
                  ),
                  Text(
                    isChannel ? 'قناة جديدة' : 'مجموعة جديدة',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg),
                  ),
                ]),
                const SizedBox(height: 24),
                Stack(children: [
                  roundAvatar(
                    context,
                    size: 92,
                    child: Icon(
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
                const SizedBox(height: 26),
                TextField(
                  controller: name,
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
                    title: Text(
                      isPublic ? 'عامة' : 'خاصة',
                      style: TextStyle(fontSize: 15, color: context.fg),
                    ),
                    subtitle: Text(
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
                    alignment: AlignmentDirectional.centerStart,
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
              title: Text(text, style: TextStyle(fontSize: 15, color: color ?? context.fg)),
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
                    icon: Icon(Icons.arrow_back_rounded, color: context.fg),
                  ),
                  Text(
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
                    Text(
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
                    Text(
                      '${c.type == ChatType.group ? 'أُنشئت المجموعة' : 'أُنشئت القناة'} في ${c.createdAt}',
                      style: TextStyle(color: context.sub, fontSize: 12),
                    ),
                  ],
                  if (c.type == ChatType.direct && !c.ai) ...[
                    const SizedBox(height: 6),
                    Text('نبذة قصيرة تظهر هنا', style: TextStyle(color: context.sub, fontSize: 13)),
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
                          child: Text(
                            'رابط الدعوة',
                            style: TextStyle(fontSize: 15, color: context.fg),
                          ),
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
                          label: Text('نسخ', style: TextStyle(color: primary)),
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
                            label: Text('رابط جديد', style: TextStyle(color: primary)),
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
                      Text(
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
                            title: Text(
                              c.memberList[i].$1,
                              style: TextStyle(color: context.fg, fontSize: 14),
                            ),
                            trailing: Text(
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
                                    Text(
                                      target.$1,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: context.fg,
                                      ),
                                    ),
                                    ListTile(
                                      leading: modernIcon(Icons.shield_outlined, size: 36),
                                      title: Text('ترقية لمشرف', style: TextStyle(color: context.fg)),
                                      onTap: () {
                                        setState(() => c.memberList[i] = (target.$1, 'مشرف'));
                                        Navigator.pop(context);
                                        toast(context, 'تمت ترقية ${target.$1} لمشرف');
                                      },
                                    ),
                                    ListTile(
                                      leading: modernIcon(Icons.person_remove_outlined, size: 36),
                                      title: const Text(
                                        'طرد من المجموعة',
                                        style: TextStyle(color: Colors.redAccent),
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
                          child: Text(
                            'المشرف الذكي',
                            style: TextStyle(fontSize: 15, color: context.fg),
                          ),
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
                      Text(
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
                                child: Text(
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
                          Text(
                            'رابط دعوة مشرف',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: context.fg,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            link,
                            textDirection: TextDirection.ltr,
                            style: TextStyle(color: primary, fontSize: 13),
                          ),
                          const SizedBox(height: 8),
                          Text(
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
                              child: Text('محاكاة قبول', style: TextStyle(color: primary)),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                toast(context, 'رفض الدعوة');
                              },
                              child: Text('محاكاة رفض', style: TextStyle(color: context.sub)),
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
                  onTap: () => toast(context, 'جارٍ الاتصال بـ ${c.name}'),
                ),
                row(
                  Icons.videocam_outlined,
                  'مكالمة فيديو',
                  onTap: () => toast(context, 'جارٍ بدء مكالمة فيديو مع ${c.name}'),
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
                            Text(
                              'انقل الملكية قبل أن تغادر',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: context.fg,
                              ),
                            ),
                            for (final m in others)
                              ListTile(
                                leading: modernIcon(Icons.workspace_premium_outlined, size: 36),
                                title: Text(m.$1, style: TextStyle(color: context.fg)),
                                subtitle: Text(
                                  m.$2,
                                  style: TextStyle(color: context.sub, fontSize: 12),
                                ),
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
                  icon: Icon(Icons.arrow_back_rounded, color: context.fg),
                ),
                Text(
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
                          Color.lerp(const Color(0xFF232B52), Colors.white, brightness * 0.35) ??
                              primary,
                          accentSoft,
                        ],
                      ),
                    ),
                    child: Icon(
                      widget.kind == 'صورة'
                          ? Icons.image_outlined
                          : Icons.play_circle_outline_rounded,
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
                      child: Text(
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
                        gradient: filterIndex == i
                            ? LinearGradient(colors: [primary, accentSoft])
                            : null,
                        color: filterIndex == i ? null : context.fill,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: filterIndex == i ? Colors.transparent : context.line,
                        ),
                      ),
                      child: Text(
                        filters[i],
                        style: TextStyle(
                          fontSize: 13,
                          color: filterIndex == i ? Colors.white : context.sub,
                        ),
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
                  Text('مدة المقطع', style: TextStyle(color: context.fg, fontSize: 14)),
                  const Spacer(),
                  Text(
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
                  title: Text(withSound ? 'بصوت' : 'كتم', style: TextStyle(color: context.fg)),
                  trailing: Switch(
                    value: withSound,
                    activeThumbColor: primary,
                    onChanged: (v) => setState(() => withSound = v),
                  ),
                ),
              ],
              Row(children: [
                Expanded(
                  child: ghostButton(context, 'قص', () => toast(context, 'اختر مقاس القص')),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ghostButton(context, 'تدوير', () {
                    setState(() => rotated = !rotated);
                    toast(context, 'تم التدوير');
                  }),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ghostButton(context, 'رسم', () => toast(context, 'ارسم على الصورة')),
                ),
              ]),
              const SizedBox(height: 12),
              TextField(
                controller: caption,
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
                    widget.kind == 'صورة'
                        ? Icons.image_outlined
                        : Icons.play_circle_outline_rounded,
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
        SizedBox(width: 92, child: Text(label, style: TextStyle(color: context.fg, fontSize: 13))),
        Expanded(child: Slider(value: value, activeColor: primary, onChanged: onChanged)),
      ]);
}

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
    this.replyTo,
    this.sender,
    this.deletedForAll = false,
    this.saved = false,
    this.soundOn = false,
    this.forwarded = false,
    this.aiFeedback = 0,
  });
}

class ChatScreen extends StatefulWidget {
  final ChatItem item;
  const ChatScreen({super.key, required this.item});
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
    messages = widget.item.ai
        ? [
            Msg(
              'أهلًا بك، أنا LUMEN AI. اسألني أي شيء أو اطلب تلخيصًا أو ترجمة أو كتابة رسالة.',
              false,
              'الآن',
            ),
          ]
        : [];
    input.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    recordTimer?.cancel();
    super.dispose();
  }

  void send() {
    final text = input.text.trim();
    if (text.isEmpty) return;
    setState(() {
      messages.add(Msg(text, true, 'الآن', replyTo: replyingTo?.text));
      widget.item.last = text;
      widget.item.time = 'الآن';
      input.clear();
      replyingTo = null;
    });
    if (widget.item.ai) {
      Timer(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        setState(() => messages.add(Msg(
              'حسنًا، هذا مثال على الكود:\n```dart\nvoid main() {\n  print(\'أهلًا من Shadow Chat\');\n}\n```\nوعند ربط النموذج الحقيقي سيرد عليك بهذه الطريقة على: "$text"',
              false,
              'الآن',
            )));
      });
    }
  }

  void summarize() {
    setState(() => messages.add(Msg(
          'ملخص ما فاتك حتى الآن في ${widget.item.name}.',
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
    final targets = ['أحمد', 'محمود', 'نور', 'كريم'];
    showModalBottomSheet(
      context: context,
      backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 14),
          Text(
            'إعادة توجيه إلى',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.fg),
          ),
          for (final name in targets)
            ListTile(
              leading: modernIcon(Icons.person_outline_rounded, size: 36),
              title: Text(name, style: TextStyle(color: context.fg)),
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
            Text(
              name,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg),
            ),
            const SizedBox(height: 6),
            Text(
              'مرحبًا، أنا أستخدم Shadow Chat',
              style: TextStyle(color: context.sub, fontSize: 13),
            ),
            const SizedBox(height: 16),
            primaryButton('مراسلة', () => Navigator.pop(context)),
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
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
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
          Text(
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
              title: Text(r, style: TextStyle(color: context.fg)),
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
            child: Text('تجاهل', style: TextStyle(color: context.sub)),
          ),
          const SizedBox(height: 12),
        ]),
      ),
    ).whenComplete(thanks);
  }

  void messageOptions(Msg m) {
    if (m.deletedForAll || m.system) return;
    if (widget.item.type == ChatType.channel) {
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
                setState(() => m.saved = !m.saved);
                Navigator.pop(context);
                toast(context, m.saved ? 'تم حفظ الرسالة' : 'تمت الإزالة');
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
        title: Text(title, style: TextStyle(color: color ?? context.fg)),
        onTap: onTap,
      );

  void _openToolComposer(String kind) {
    Navigator.pop(context);
    final ctl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(
              'إرسال $kind',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.fg),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctl,
              style: TextStyle(color: context.fg),
              decoration: fieldDec(context, 'اكتب نص الـ$kind'),
            ),
            const SizedBox(height: 14),
            primaryButton('إرسال', () {
              final val = ctl.text.trim();
              Navigator.pop(context);
              if (val.isEmpty) return;
              setState(() {
                messages.add(Msg('[$kind] $val', true, 'الآن'));
                widget.item.last = '[$kind] $val';
                widget.item.time = 'الآن';
              });
            }),
          ]),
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
          title: Text('صلاحية الصور والفيديو', style: TextStyle(color: context.fg)),
          content: Text(
            'يحتاج تطبيق Shadow Chat إلى الوصول إلى الصور والفيديوهات لإرسالها في المحادثات.',
            style: TextStyle(color: context.sub),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('رفض', style: TextStyle(color: context.sub)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('سماح', style: TextStyle(color: primary)),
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
        (widget.item.type == ChatType.group || widget.item.type == ChatType.channel) &&
            widget.item.isStaff;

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
              Text(
                'إرفاق',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.fg),
              ),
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
                      () => _openToolComposer('سؤال'),
                    ),
                    const SizedBox(width: 16),
                    _attachOption(
                      Icons.poll_outlined,
                      'استطلاع رأي',
                      () => _openToolComposer('استطلاع رأي'),
                    ),
                    const SizedBox(width: 16),
                    _attachOption(
                      Icons.quiz_outlined,
                      'اختبار',
                      () => _openToolComposer('اختبار'),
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
            Text(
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
              Text(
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
                      Text(
                        chatBackgrounds[i].$1,
                        style: TextStyle(fontSize: 11, color: context.sub),
                      ),
                    ]),
                  ),
              ]),
              const SizedBox(height: 14),
              ghostButton(context, 'اختيار من المعرض', () {
                Navigator.pop(context);
                toast(context, 'اختر صورة من المعرض');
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
                Text('نسخ', style: TextStyle(color: primary, fontSize: 12)),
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
      return Text(
        'حُذفت هذه الرسالة',
        style: TextStyle(fontSize: 15, fontStyle: FontStyle.italic, color: context.sub),
      );
    }
    final style = TextStyle(fontSize: 15, color: m.mine ? Colors.white : context.fg);
    final parts = <Widget>[];
    final pattern = RegExp(r'```(\w*)\n?([\s\S]*?)```');
    var last = 0;
    for (final match in pattern.allMatches(m.text)) {
      if (match.start > last) {
        final before = m.text.substring(last, match.start).trim();
        if (before.isNotEmpty) parts.add(Text(before, style: style));
      }
      parts.add(_codeBlock(match.group(1) ?? '', (match.group(2) ?? '').trim()));
      last = match.end;
    }
    if (last < m.text.length) {
      final rest = m.text.substring(last).trim();
      if (rest.isNotEmpty) parts.add(Text(rest, style: style));
    }
    if (parts.isEmpty) return Text(m.text, style: style);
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
          child: Text(m.text, style: TextStyle(fontSize: 12, color: context.sub)),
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
    final isLastAiReply =
        widget.item.ai && !m.mine && !m.deletedForAll && m == messages.lastWhere((x) => !x.mine && !x.system, orElse: () => m);

    return GestureDetector(
      onLongPress: () => messageOptions(m),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            margin: EdgeInsets.only(
              bottom: widget.item.type == ChatType.channel
                  ? 24
                  : isLastAiReply
                      ? 36
                      : 10,
            ),
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 7),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.74),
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
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (m.sender != null && !m.deletedForAll)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: GestureDetector(
                      onTap: () => senderCard(m.sender!),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          m.sender!,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (m.forwarded && !m.deletedForAll)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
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
                    child: Text(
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
                      color: primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'للمشرفين: ${m.adminNote}',
                      style: TextStyle(fontSize: 12, color: context.fg),
                    ),
                  ),
                const SizedBox(height: 3),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  if (m.saved) ...[
                    Icon(
                      Icons.bookmark_rounded,
                      size: 12,
                      color: m.mine ? Colors.white54 : context.sub,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(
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
            Positioned(
              bottom: 0,
              right: 10,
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
            Positioned(
              bottom: -4,
              right: 8,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                GestureDetector(
                  onTap: () => setState(() => m.reposts++),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.repeat_rounded, size: 15, color: context.sub),
                    const SizedBox(width: 3),
                    Text('${m.reposts}', style: TextStyle(fontSize: 11, color: context.sub)),
                  ]),
                ),
                if (widget.item.isStaff) ...[
                  const SizedBox(width: 12),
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
                            padding: EdgeInsets.fromLTRB(
                              20,
                              20,
                              20,
                              MediaQuery.of(context).viewInsets.bottom + 20,
                            ),
                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                              Text(
                                'تعليق للمشرفين فقط',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: context.fg,
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: ctl,
                                style: TextStyle(color: context.fg),
                                decoration: fieldDec(context, 'اكتب تكملة أو ملحوظة'),
                              ),
                              const SizedBox(height: 14),
                              primaryButton('حفظ التعليق', () {
                                setState(
                                  () => m.adminNote = ctl.text.trim().isEmpty ? null : ctl.text.trim(),
                                );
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
                      Text(
                        m.adminNote == null ? 'تعليق المشرفين' : 'تعديل التعليق',
                        style: TextStyle(fontSize: 11, color: primary),
                      ),
                    ]),
                  ),
                ],
              ]),
            ),
          if (m.reaction != null)
            Positioned(
              bottom: 2,
              left: m.mine ? null : -6,
              right: m.mine ? -6 : null,
              child: GestureDetector(
                onTap: () => messageOptions(m),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: context.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: context.line),
                  ),
                  child: Text(m.reaction ?? '', style: const TextStyle(fontSize: 13)),
                ),
              ),
            ),
        ],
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
                    gradient: panelTab == entry.$1
                        ? LinearGradient(colors: [primary, accentSoft])
                        : null,
                    color: panelTab == entry.$1 ? null : context.fill,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    entry.$2,
                    style: TextStyle(
                      fontSize: 13,
                      color: panelTab == entry.$1 ? Colors.white : context.sub,
                    ),
                  ),
                ),
              ),
            ),
          const Spacer(),
          if (panelTab == 0)
            TextButton.icon(
              onPressed: createSticker,
              icon: Icon(Icons.add_rounded, size: 18, color: primary),
              label: Text('ملصق جديد', style: TextStyle(color: primary, fontSize: 13)),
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
                    child: Text(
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
                      : chatBackgrounds[c.bgIndex]
                          .$2
                          .map((col) => Color.lerp(col, Colors.white, 0.86)!)
                          .toList(),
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
                  color: context.isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : primary.withValues(alpha: 0.08),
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
                  icon: Icon(Icons.arrow_back_rounded, color: context.fg),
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
                                    c.type == ChatType.group
                                        ? Icons.groups_2_outlined
                                        : Icons.campaign_outlined,
                                    color: primary,
                                    size: 21,
                                  ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Flexible(
                              child: Text(
                                c.name,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: context.fg,
                                ),
                              ),
                            ),
                            if (showBadge) ...[
                              const SizedBox(width: 4),
                              verifiedBadge(owner: c.owner, ai: c.ai, size: 15),
                            ],
                          ]),
                          Text(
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
                    onPressed: () => toast(context, 'جارٍ بدء مكالمة فيديو مع ${c.name}'),
                    icon: Icon(Icons.videocam_outlined, color: context.fg),
                  ),
                  IconButton(
                    onPressed: () => toast(context, 'جارٍ الاتصال بـ ${c.name}'),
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
                            title: Text('خلفية المحادثة', style: TextStyle(color: context.fg)),
                            onTap: () {
                              Navigator.pop(context);
                              backgroundPicker();
                            },
                          ),
                          ListTile(
                            leading: modernIcon(
                              c.muted
                                  ? Icons.notifications_none_rounded
                                  : Icons.notifications_off_outlined,
                              size: 36,
                            ),
                            title: Text(
                              c.muted ? 'إلغاء الكتم' : 'كتم الإشعارات',
                              style: TextStyle(color: context.fg),
                            ),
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
                    child: Text(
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
                          alignment: m.mine
                              ? AlignmentDirectional.centerEnd
                              : AlignmentDirectional.centerStart,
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
                      child: Text(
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
                child: Text(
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
                        decoration: const BoxDecoration(
                          color: Colors.redAccent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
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
                        style: TextStyle(color: context.fg),
                        decoration: fieldDec(context, 'اكتب رسالة').copyWith(
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => showPanel = !showPanel),
                            icon: Icon(
                              showPanel
                                  ? Icons.keyboard_outlined
                                  : Icons.emoji_emotions_outlined,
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
