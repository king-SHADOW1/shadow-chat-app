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
