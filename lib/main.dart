import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const ShadowApp());

final themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.dark);
final langNotifier = ValueNotifier<String>('ar');
final themeColorNotifier = ValueNotifier<String>('violet');
const appThemes = <String, (Color, Color, String)>{
  'violet': (Color(0xFF6366F1), Color(0xFF8B5CF6), 'بنفسجي'),
  'blue': (Color(0xFF3B82F6), Color(0xFF60A5FA), 'أزرق'),
  'teal': (Color(0xFF14B8A6), Color(0xFF2DD4BF), 'فيروزي'),
  'green': (Color(0xFF22C55E), Color(0xFF4ADE80), 'أخضر'),
  'gold': (Color(0xFFD9A441), Color(0xFFF2C66D), 'ذهبي'),
  'rose': (Color(0xFFF472B6), Color(0xFFF9A8D4), 'وردي'),
  'black': (Color(0xFF111118), Color(0xFF3A3A48), 'أسود'),
};
Color get primary => appThemes[themeColorNotifier.value]!.$1;
Color get primaryDeep => appThemes[themeColorNotifier.value]!.$1;
Color get accentSoft => appThemes[themeColorNotifier.value]!.$2;
const green = Color(0xFF34D399);
void applyAppTheme(String name) => themeColorNotifier.value = name;

extension AppColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get bg => isDark ? const Color(0xFF0B1220) : const Color(0xFFF2F3F7);
  Color get bgTop => isDark ? const Color(0xFF151E33) : const Color(0xFFE9EAF2);
  Color get card => isDark ? const Color(0xFF151E33) : const Color(0xFFE9EAF2);
  Color get fg => isDark ? const Color(0xFFE5E7EB) : const Color(0xFF141A2E);
  Color get sub => isDark ? const Color(0xFF9AA3B8) : const Color(0xFF5B6478);
  Color get line => isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.07);
  Color get fill => isDark ? Colors.white.withValues(alpha: 0.045) : Colors.black.withValues(alpha: 0.035);
}

const languages = <(String, String, bool)>[
  ('ar', 'العربية', true), ('en', 'English', false), ('fr', 'Français', false),
  ('es', 'Español', false), ('tr', 'Türkçe', false), ('de', 'Deutsch', false),
  ('it', 'Italiano', false), ('pt', 'Português', false), ('ru', 'Русский', false),
  ('uk', 'Українська', false), ('nl', 'Nederlands', false), ('pl', 'Polski', false),
  ('fa', 'فارسی', true), ('ur', 'اردو', true), ('hi', 'हिन्दी', false),
  ('bn', 'বাংলা', false), ('id', 'Bahasa Indonesia', false), ('ms', 'Bahasa Melayu', false),
  ('zh', '中文', false), ('ja', '日本語', false), ('ko', '한국어', false),
  ('vi', 'Tiếng Việt', false), ('th', 'ไทย', false), ('fil', 'Filipino', false),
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
String tr(String key) => _strings[key]?[langNotifier.value] ?? _strings[key]?['en'] ?? key;
String initialOf(String n) => n.trim().isEmpty ? '؟' : n.trim().characters.first;
String randomCode() {
  const chars = 'abcdefghjkmnpqrstuvwxyzABCDEFGHJKMNPQRSTUVWXYZ23456789';
  final r = Random.secure();
  return List.generate(8, (_) => chars[r.nextInt(chars.length)]).join();
}

class ShadowApp extends StatelessWidget {
  const ShadowApp({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: Listenable.merge([themeNotifier, langNotifier, themeColorNotifier]),
        builder: (context, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'SHADOW CHAT',
          themeMode: themeNotifier.value,
          theme: ThemeData(
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF2F3F7),
            colorScheme: ColorScheme.light(primary: primaryDeep, surface: const Color(0xFFE9EAF2)),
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

class Bg extends StatelessWidget {
  const Bg({super.key});
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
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
      left: 24, right: 24, bottom: bottom,
      child: Material(
        color: Colors.transparent,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          builder: (_, v, child) => Opacity(
              opacity: v,
              child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: child)),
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
                  Expanded(child: Text(message,
                      style: TextStyle(fontSize: 14,
                          color: dark ? const Color(0xFFE5E7EB) : const Color(0xFF141A2E)))),
                ]),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  Timer(const Duration(milliseconds: 2600), () { if (entry.mounted) entry.remove(); });
}

Widget primaryButton(String text, VoidCallback onTap) => SizedBox(
      width: double.infinity, height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(27),
          gradient: LinearGradient(colors: [primary, accentSoft]),
        ),
        child: TextButton(
          onPressed: onTap,
          child: Text(text,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
        ),
      ),
    );

Widget ghostButton(BuildContext context, String text, VoidCallback onTap) => SizedBox(
      width: double.infinity, height: 54,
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
      filled: true, fillColor: context.fill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(27), borderSide: BorderSide(color: context.line)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(27), borderSide: BorderSide(color: context.line)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(27), borderSide: BorderSide(color: primary)),
    );

Widget roundAvatar(BuildContext context, {required Widget child, double size = 44}) => Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: context.card, shape: BoxShape.circle,
        border: Border.all(color: primary.withValues(alpha: 0.4)),
      ),
      alignment: Alignment.center, child: child,
    );

enum BadgeKind { celebrity, official, premium, owner }

class _SerratedClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    for (var i = 0; i < 24; i++) {
      final a = pi * i / 12;
      final rad = i.isEven ? r : r * 0.82;
      final p = Offset(c.dx + rad * cos(a), c.dy + rad * sin(a));
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }
  @override
  bool shouldReclip(_) => false;
}

class VerifiedBadge extends StatefulWidget {
  final BadgeKind kind;
  final double size;
  const VerifiedBadge({super.key, this.kind = BadgeKind.celebrity, this.size = 16});
  @override
  State<VerifiedBadge> createState() => _VerifiedBadgeState();
}

class _VerifiedBadgeState extends State<VerifiedBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2800))
    ..addListener(() { if (mounted) setState(() {}); });
  @override
  void initState() {
    super.initState();
    if (widget.kind == BadgeKind.owner) _c.repeat();
  }
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  double get _sheen => sin(_c.value * pi * 2) * pi;
  @override
  Widget build(BuildContext context) {
    final colors = switch (widget.kind) {
      BadgeKind.celebrity => [const Color(0xFF4A90B8), const Color(0xFF4A90B8)],
      BadgeKind.official => [const Color(0xFF8B5CF6), const Color(0xFF8B5CF6)],
      BadgeKind.premium => [const Color(0xFF10B981), const Color(0xFF10B981)],
      BadgeKind.owner => [const Color(0xFF0C0A16), const Color(0xFF7C5CF6)],
    };
    return ClipPath(
      clipper: _SerratedClipper(),
      child: Container(
        width: widget.size, height: widget.size,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(cos(_sheen), sin(_sheen)),
            end: Alignment(-cos(_sheen), -sin(_sheen)),
            colors: widget.kind == BadgeKind.owner
                ? [colors[0], const Color(0xFFA78BFA), Colors.white, colors[1]] : colors,
          ),
        ),
        child: Icon(Icons.check_rounded, size: widget.size * 0.68, color: Colors.white),
      ),
    );
  }
}

Widget verifiedBadge({bool owner = false, BadgeKind? kind, double size = 16}) =>
    VerifiedBadge(kind: kind ?? (owner ? BadgeKind.owner : BadgeKind.celebrity), size: size);

Widget modernIcon(IconData icon, {double size = 34, Color? color}) => Container(
      width: size, height: size,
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
  final double progress, appear, size;
  const PlaneLogo({super.key, this.progress = 1, this.appear = 1, required this.size});
  @override
  Widget build(BuildContext context) => SizedBox(
      width: size, height: size,
      child: CustomPaint(painter: _Plane(progress, appear, context.fg)));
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
    canvas.drawCircle(center, r,
        Paint()..style = PaintingStyle.stroke..strokeWidth = 1
          ..color = fg.withValues(alpha: 0.10));
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.35);
    canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * 2.25, height: r * 0.85),
        Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2
          ..color = accentSoft.withValues(alpha: 0.55 * appear));
    canvas.restore();
    final s = size.width / 230;
    Offset p(double x, double y) => Offset(center.dx + x * s, center.dy + y * s);
    final path = Path()
      ..moveTo(center.dx, center.dy)
      ..cubicTo(p(45, -70).dx, p(45, -70).dy, p(105, -85).dx, p(105, -85).dy, p(102, -48).dx, p(102, -48).dy)
      ..cubicTo(p(99, -14).dx, p(99, -14).dy, p(55, -18).dx, p(55, -18).dy, p(18, 8).dx, p(18, 8).dy)
      ..cubicTo(p(-25, 38).dx, p(-25, 38).dy, p(-88, 72).dx, p(-88, 72).dy, p(-90, 42).dx, p(-90, 42).dy)
      ..cubicTo(p(-92, 14).dx, p(-92, 14).dy, p(-40, 6).dx, p(-40, 6).dy, center.dx, center.dy);
    final metric = path.computeMetrics().first;
    canvas.drawPath(metric.extractPath(0, metric.length * t.clamp(0.0, 1.0)),
        Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round..color = primary.withValues(alpha: 0.85));
    final tangent = metric.getTangentForOffset(metric.length * t.clamp(0.0, 1.0))!;
    canvas.save();
    canvas.translate(t >= 1 ? center.dx : tangent.position.dx,
        t >= 1 ? center.dy : tangent.position.dy);
    canvas.rotate((t >= 1 ? -0.31 : tangent.angle) + 0.31);
    canvas.scale(s * (0.7 + 0.3 * appear));
    final plane = Path()
      ..moveTo(-62, 6)..lineTo(66, -44)..lineTo(30, 58)..lineTo(2, 22)..lineTo(-62, 6)
      ..moveTo(2, 22)..lineTo(66, -44);
    canvas.drawPath(plane,
        Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4
          ..strokeJoin = StrokeJoin.round..color = fg.withValues(alpha: appear));
    canvas.restore();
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
      vsync: this, duration: const Duration(milliseconds: 1700))..forward();
  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 1950), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, a, __) => FadeTransition(opacity: a, child: const AuthScreen()),
      ));
    });
  }
  @override
  void dispose() { c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(children: [
          const Positioned.fill(child: Bg()),
          Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            AnimatedBuilder(
              animation: c,
              builder: (_, __) {
                final grow = Curves.easeOutBack.transform((c.value / 0.45).clamp(0.0, 1.0));
                final pulse = c.value > 0.5 && c.value < 0.8
                    ? 1 + sin((c.value - 0.5) / 0.3 * pi) * 0.05 : 1.0;
                return Transform.scale(
                  scale: grow * pulse,
                  child: Container(
                    width: 190, height: 190, alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(begin: Alignment.topRight,
                          end: Alignment.bottomLeft, colors: [primary, accentSoft]),
                      boxShadow: [BoxShadow(color: primary.withValues(alpha: 0.45),
                          blurRadius: 42, spreadRadius: 4)],
                    ),
                    child: PlaneLogo(
                        progress: Curves.easeInOutCubic.transform(c.value),
                        appear: Curves.easeOut.transform((c.value / 0.4).clamp(0.0, 1.0)),
                        size: 170),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            AnimatedBuilder(
              animation: c,
              builder: (_, child) =>
                  Opacity(opacity: ((c.value - 0.55) / 0.45).clamp(0.0, 1.0), child: child),
              child: Text('SHADOW CHAT',
                  style: TextStyle(fontSize: 19, letterSpacing: 4,
                      fontWeight: FontWeight.w300, color: context.fg)),
            ),
          ])),
          Positioned(left: 0, right: 0, bottom: 46,
            child: Text('®KIRA', textAlign: TextAlign.center,
                style: TextStyle(color: context.sub, letterSpacing: 3, fontSize: 12))),
        ]),
      );
}
const countries = <(String, String, String)>[
  ('مصر', '+20', '🇪🇬'), ('السعودية', '+966', '🇸🇦'), ('الإمارات', '+971', '🇦🇪'),
  ('الكويت', '+965', '🇰🇼'), ('قطر', '+974', '🇶🇦'), ('الأردن', '+962', '🇯🇴'),
  ('لبنان', '+961', '🇱🇧'), ('سوريا', '+963', '🇸🇾'), ('العراق', '+964', '🇮🇶'),
  ('فلسطين', '+970', '🇵🇸'), ('ليبيا', '+218', '🇱🇾'), ('تونس', '+216', '🇹🇳'),
  ('الجزائر', '+213', '🇩🇿'), ('المغرب', '+212', '🇲🇦'), ('السودان', '+249', '🇸🇩'),
  ('أمريكا', '+1', '🇺🇸'), ('بريطانيا', '+44', '🇬🇧'), ('ألمانيا', '+49', '🇩🇪'),
  ('فرنسا', '+33', '🇫🇷'), ('تركيا', '+90', '🇹🇷'), ('الهند', '+91', '🇮🇳'),
];

Future<String?> countryPicker(BuildContext context, String current) =>
    showModalBottomSheet<String>(
      context: context, isScrollControlled: true, backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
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
    final list = countries.where((c) => q.isEmpty || c.$1.contains(q) || c.$2.contains(q)).toList();
    return SafeArea(child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('اختر الدولة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg)),
        Padding(padding: const EdgeInsets.all(14),
          child: TextField(onChanged: (v) => setState(() => q = v.trim()),
              style: TextStyle(color: context.fg),
              decoration: fieldDec(context, 'ابحث عن دولة', icon: Icons.search_rounded))),
        Flexible(child: ListView(shrinkWrap: true, children: [
          for (final c in list)
            ListTile(
              leading: Text(c.$3, style: const TextStyle(fontSize: 24)),
              title: Text(c.$1, style: TextStyle(color: context.fg)),
              trailing: Text(c.$2, textDirection: TextDirection.ltr,
                  style: TextStyle(color: context.sub)),
              onTap: () => Navigator.pop(context, c.$2),
            ),
        ])),
      ]),
    ));
  }
}

class PhoneField extends StatelessWidget {
  final TextEditingController controller;
  final String country;
  final ValueChanged<String> onCountry;
  const PhoneField({super.key, required this.controller, required this.country, required this.onCountry});
  @override
  Widget build(BuildContext context) {
    final flag = countries.where((c) => c.$2 == country).map((c) => c.$3).firstOrNull ?? '🌍';
    return Row(children: [
      GestureDetector(
        onTap: () async {
          final picked = await countryPicker(context, country);
          if (picked != null) onCountry(picked);
        },
        child: Container(height: 54, padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: context.fill,
              borderRadius: BorderRadius.circular(27),
              border: Border.all(color: context.line)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(flag, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 6),
            Text(country, textDirection: TextDirection.ltr, style: TextStyle(color: context.fg)),
            Icon(Icons.keyboard_arrow_down_rounded, color: context.sub, size: 18),
          ])),
      ),
      const SizedBox(width: 10),
      Expanded(child: TextField(controller: controller,
          keyboardType: TextInputType.phone, textDirection: TextDirection.ltr,
          style: TextStyle(color: context.fg),
          decoration: fieldDec(context, 'رقم الهاتف', icon: Icons.phone_outlined))),
    ]);
  }
}

const takenNames = {'shadow', 'admin', 'kira', 'support', 'official'};

class UsernameField extends StatefulWidget {
  final TextEditingController controller;
  const UsernameField({super.key, required this.controller});
  @override
  State<UsernameField> createState() => _UsernameFieldState();
}
class _UsernameFieldState extends State<UsernameField> {
  String get value => widget.controller.text.trim().toLowerCase();
  bool get valid => RegExp(r'^[a-z][a-z0-9_]{3,19}$').hasMatch(value);
  bool get taken => takenNames.contains(value);
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(controller: widget.controller,
              textDirection: TextDirection.ltr, autocorrect: false,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_]'))],
              onChanged: (_) => setState(() {}),
              style: TextStyle(color: context.fg),
              decoration: fieldDec(context, 'اسم المستخدم', icon: Icons.alternate_email_rounded)
                  .copyWith(suffixIcon: value.isEmpty ? null
                      : Icon(valid && !taken ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                          color: valid && !taken ? green : Colors.redAccent))),
          if (value.isNotEmpty) Padding(
            padding: const EdgeInsets.only(top: 6, right: 14),
            child: Text(
              !valid ? 'يبدأ بحرف إنجليزي، من 4 إلى 20 حرفًا'
                  : taken ? 'هذا الاسم مستخدم، جرّب: ${value}_1 أو $value.chat'
                  : 'هذا الاسم متاح',
              style: TextStyle(fontSize: 12,
                  color: valid && !taken ? green : Colors.redAccent)),
          ),
        ],
      );
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthState();
}
class _AuthState extends State<AuthScreen> {
  bool login = true, showPass = false;
  String country = '+20', gender = 'ذكر', via = 'واتساب';
  final name = TextEditingController(), user = TextEditingController(),
      phone = TextEditingController(), pass = TextEditingController();

  void submit() {
    if (!login) {
      final u = user.text.trim().toLowerCase();
      if (name.text.trim().isEmpty) return toast(context, 'أدخل الاسم');
      if (!RegExp(r'^[a-z][a-z0-9_]{3,19}$').hasMatch(u)) {
        return toast(context, 'اسم المستخدم يبدأ بحرف إنجليزي، من 4 إلى 20 حرفًا');
      }
      if (takenNames.contains(u)) return toast(context, 'هذا الاسم مستخدم');
    }
    if (phone.text.trim().length < 8) return toast(context, 'أدخل رقم هاتف صحيحًا');
    if (pass.text.length < 6) return toast(context, 'كلمة السر 6 أحرف على الأقل');
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => OtpScreen(
              via: via,
              onDone: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => HomeScreen(
                    myName: name.text.trim().isEmpty ? 'سعيد محمود' : name.text.trim(),
                    myUsername: user.text.trim().isEmpty ? 'saeed' : user.text.trim().toLowerCase())),
                (_) => false,
              ),
            )));
  }

  Widget chip(String label, bool selected, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
          decoration: BoxDecoration(
            gradient: selected ? LinearGradient(colors: [primary, accentSoft]) : null,
            color: selected ? null : context.fill,
            borderRadius: BorderRadius.circular(27),
            border: Border.all(color: selected ? Colors.transparent : context.line)),
          child: Text(label, style: TextStyle(
              color: selected ? Colors.white : context.fg, fontSize: 13)),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(body: Stack(children: [
        const Positioned.fill(child: Bg()),
        SafeArea(child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(children: [
            const SizedBox(height: 30),
            Container(width: 104, height: 104, alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle,
                gradient: LinearGradient(colors: [primary, accentSoft]),
                boxShadow: [BoxShadow(color: primary.withValues(alpha: 0.4), blurRadius: 30)]),
              child: const PlaneLogo(size: 88)),
            const SizedBox(height: 18),
            Text('SHADOW CHAT', style: TextStyle(fontSize: 24,
                fontWeight: FontWeight.bold, letterSpacing: 2, color: context.fg)),
            const SizedBox(height: 26),
            Row(children: [
              Expanded(child: chip('تسجيل الدخول', login, () => setState(() => login = true))),
              const SizedBox(width: 10),
              Expanded(child: chip('حساب جديد', !login, () => setState(() => login = false))),
            ]),
            const SizedBox(height: 20),
            if (!login) ...[
              TextField(controller: name, style: TextStyle(color: context.fg),
                  decoration: fieldDec(context, 'الاسم', icon: Icons.person_outline_rounded)),
              const SizedBox(height: 12),
              UsernameField(controller: user),
              const SizedBox(height: 12),
              Row(children: [
                chip('ذكر', gender == 'ذكر', () => setState(() => gender = 'ذكر')),
                const SizedBox(width: 10),
                chip('أنثى', gender == 'أنثى', () => setState(() => gender = 'أنثى')),
              ]),
              const SizedBox(height: 12),
            ],
            PhoneField(controller: phone, country: country,
                onCountry: (v) => setState(() => country = v)),
            const SizedBox(height: 12),
            TextField(controller: pass, obscureText: !showPass,
                style: TextStyle(color: context.fg),
                decoration: fieldDec(context, 'كلمة السر', icon: Icons.lock_outline_rounded)
                    .copyWith(suffixIcon: IconButton(
                      onPressed: () => setState(() => showPass = !showPass),
                      icon: Icon(showPass ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined, color: context.sub)))),
            const SizedBox(height: 14),
            Row(children: [
              Text('رمز التحقق عبر', style: TextStyle(color: context.sub, fontSize: 13)),
              const SizedBox(width: 10),
              chip('واتساب', via == 'واتساب', () => setState(() => via = 'واتساب')),
              const SizedBox(width: 8),
              chip('تيليجرام', via == 'تيليجرام', () => setState(() => via = 'تيليجرام')),
            ]),
            const SizedBox(height: 22),
            primaryButton(login ? 'دخول' : 'إنشاء الحساب', submit),
            if (login) TextButton(
              onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ForgotScreen())),
              child: Text('نسيت كلمة السر؟', style: TextStyle(color: primary))),
            const SizedBox(height: 20),
            Text('®KIRA', style: TextStyle(color: context.sub, letterSpacing: 3, fontSize: 12)),
            const SizedBox(height: 24),
          ]),
        )),
      ]));
}

class ForgotScreen extends StatefulWidget {
  const ForgotScreen({super.key});
  @override
  State<ForgotScreen> createState() => _ForgotState();
}
class _ForgotState extends State<ForgotScreen> {
  String country = '+20', via = 'واتساب';
  final phone = TextEditingController();
  @override
  Widget build(BuildContext context) => Scaffold(body: Stack(children: [
        const Positioned.fill(child: Bg()),
        SafeArea(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(children: [
            Align(alignment: AlignmentDirectional.centerStart,
                child: IconButton(onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back_rounded, color: context.fg))),
            const SizedBox(height: 20),
            Text('نسيت كلمة السر', style: TextStyle(fontSize: 22,
                fontWeight: FontWeight.bold, color: context.fg)),
            const SizedBox(height: 8),
            Text('سنرسل رمزًا إلى رقم هاتفك', style: TextStyle(color: context.sub)),
            const SizedBox(height: 26),
            PhoneField(controller: phone, country: country,
                onCountry: (v) => setState(() => country = v)),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (final v in ['واتساب', 'تيليجرام'])
                Padding(padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: GestureDetector(onTap: () => setState(() => via = v),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
                      decoration: BoxDecoration(
                        gradient: via == v ? LinearGradient(colors: [primary, accentSoft]) : null,
                        color: via == v ? null : context.fill,
                        borderRadius: BorderRadius.circular(27)),
                      child: Text(v, style: TextStyle(
                          color: via == v ? Colors.white : context.fg))))),
            ]),
            const SizedBox(height: 24),
            primaryButton('إرسال الرمز', () {
              if (phone.text.trim().length < 8) return toast(context, 'أدخل رقم هاتف صحيحًا');
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => OtpScreen(via: via, onDone: () =>
                      Navigator.of(context).pushReplacement(MaterialPageRoute(
                          builder: (_) => const ResetPasswordScreen())))));
            }),
          ]))),
      ]));
}

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});
  @override
  State<ResetPasswordScreen> createState() => _ResetState();
}
class _ResetState extends State<ResetPasswordScreen> {
  final pass = TextEditingController(), again = TextEditingController();
  @override
  Widget build(BuildContext context) => Scaffold(body: Stack(children: [
        const Positioned.fill(child: Bg()),
        SafeArea(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(children: [
            Align(alignment: AlignmentDirectional.centerStart,
                child: IconButton(onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back_rounded, color: context.fg))),
            const SizedBox(height: 20),
            Text('كلمة سر جديدة', style: TextStyle(fontSize: 22,
                fontWeight: FontWeight.bold, color: context.fg)),
            const SizedBox(height: 26),
            TextField(controller: pass, obscureText: true,
                style: TextStyle(color: context.fg),
                decoration: fieldDec(context, 'كلمة السر الجديدة', icon: Icons.lock_outline_rounded)),
            const SizedBox(height: 12),
            TextField(controller: again, obscureText: true,
                style: TextStyle(color: context.fg),
                decoration: fieldDec(context, 'أعد كتابتها', icon: Icons.lock_outline_rounded)),
            const SizedBox(height: 24),
            primaryButton('حفظ', () {
              if (pass.text.length < 6) return toast(context, 'كلمة السر 6 أحرف على الأقل');
              if (pass.text != again.text) return toast(context, 'كلمتا السر غير متطابقتين');
              Navigator.of(context).popUntil((r) => r.isFirst);
              toast(context, 'تم تغيير كلمة السر');
            }),
          ]))),
      ]));
}

class OtpScreen extends StatefulWidget {
  final String via;
  final VoidCallback onDone;
  const OtpScreen({super.key, required this.via, required this.onDone});
  @override
  State<OtpScreen> createState() => _OtpState();
}
class _OtpState extends State<OtpScreen> {
  final code = TextEditingController();
  int seconds = 30;
  Timer? timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (seconds > 0) setState(() => seconds--);
    });
  }
  @override
  void dispose() { timer?.cancel(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(body: Stack(children: [
        const Positioned.fill(child: Bg()),
        SafeArea(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(children: [
            Align(alignment: AlignmentDirectional.centerStart,
                child: IconButton(onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back_rounded, color: context.fg))),
            const SizedBox(height: 20),
            Text('رمز التحقق', style: TextStyle(fontSize: 22,
                fontWeight: FontWeight.bold, color: context.fg)),
            const SizedBox(height: 8),
            Text('أرسلنا رمزًا عبر ${widget.via}', style: TextStyle(color: context.sub)),
            const SizedBox(height: 26),
            TextField(controller: code, keyboardType: TextInputType.number,
                textAlign: TextAlign.center, maxLength: 6,
                style: TextStyle(color: context.fg, letterSpacing: 8, fontSize: 20),
                decoration: fieldDec(context, '------').copyWith(counterText: '')),
            const SizedBox(height: 10),
            Text(seconds > 0 ? 'إعادة الإرسال بعد $seconds ثانية' : 'لم يصلك الرمز؟',
                style: TextStyle(color: context.sub, fontSize: 13)),
            if (seconds == 0) TextButton(
                onPressed: () => setState(() => seconds = 30),
                child: Text('إعادة إرسال الرمز', style: TextStyle(color: primary))),
            const SizedBox(height: 18),
            primaryButton('تأكيد', () {
              if (code.text.trim().length < 4) return toast(context, 'أدخل الرمز كاملًا');
              widget.onDone();
            }),
          ]))),
      ]));
}

enum ChatType { direct, group, channel }

class ChatItem {
  String name, last, time, slug, phone, members;
  ChatType type;
  bool online, pinned, muted, blocked, joined, isPublic, ai, linkEnabled, smartMod;
  int unread, bgIndex;
  BadgeKind? badgeKind;
  String inviteCode, smartLevel;
  Map<String, bool> modRules;
  Map<String, String> modPenalty;
  List<String> modBannedWords, modAllowedLinks;
  ChatItem(this.name, this.last, this.time, {
    this.slug = '', this.phone = '', this.members = '', this.type = ChatType.direct,
    this.online = false, this.pinned = false, this.muted = false, this.blocked = false,
    this.joined = true, this.isPublic = true, this.ai = false, this.linkEnabled = true,
    this.smartMod = false, this.unread = 0, this.bgIndex = 0, this.badgeKind,
    this.smartLevel = 'متوسط',
  })  : inviteCode = randomCode(),
        modRules = {'حذف الروابط': true, 'منع كلمات يحددها المشرف': true,
          'منع الرسائل المزعجة': true, 'منع الإشارات العشوائية': false, 'منع الوسائط': false},
        modPenalty = {'حذف الروابط': 'تحذير', 'منع كلمات يحددها المشرف': 'كتم',
          'منع الرسائل المزعجة': 'تحذير', 'منع الإشارات العشوائية': 'حذف فقط',
          'منع الوسائط': 'حذف فقط'},
        modBannedWords = [], modAllowedLinks = [];
  String get link => type == ChatType.channel
      ? 'https://shadow.chat/c/${isPublic && slug.isNotEmpty ? slug : inviteCode}'
      : 'https://shadow.chat/g/${isPublic && slug.isNotEmpty ? slug : inviteCode}';
}

class Story {
  final String name;
  final List<String> items;
  final int viewers;
  final bool mine;
  const Story(this.name, this.items, {this.viewers = 0, this.mine = false});
}

const chatBackgrounds = <(String, List<Color>, IconData)>[
  ('ليلي', [Color(0xFF151E33), Color(0xFF0B1220)], Icons.nightlight_outlined),
  ('بنفسجي', [Color(0xFF3B2A72), Color(0xFF17102E)], Icons.auto_awesome_outlined),
  ('بحري', [Color(0xFF123A5C), Color(0xFF0A1B2E)], Icons.waves_outlined),
  ('غابة', [Color(0xFF173D2A), Color(0xFF0B1F16)], Icons.forest_outlined),
  ('غروب', [Color(0xFF6B2D4F), Color(0xFF24102A)], Icons.wb_twilight_outlined),
  ('رملي', [Color(0xFF5C4A2E), Color(0xFF2A2114)], Icons.landscape_outlined),
];

void reportSheet(BuildContext context, String name) {
  showModalBottomSheet(
    context: context, backgroundColor: context.card,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
    builder: (_) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const SizedBox(height: 16),
      Text('إبلاغ عن $name', style: TextStyle(fontSize: 17,
          fontWeight: FontWeight.bold, color: context.fg)),
      const SizedBox(height: 8),
      for (final r in ['رسائل مزعجة', 'انتحال شخصية', 'محتوى مسيء', 'احتيال', 'سبب آخر'])
        ListTile(title: Text(r, style: TextStyle(color: context.fg)),
            onTap: () {
              Navigator.pop(context);
              toast(context, 'سيصل بلاغك إلى الإدارة، ولن يظهر اسمك');
            }),
      const SizedBox(height: 12),
    ])),
  );
}
class HomeScreen extends StatefulWidget {
  final String myName, myUsername;
  const HomeScreen({super.key, required this.myName, required this.myUsername});
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> {
  int tab = 0, filter = 0;
  String query = '', bio = 'مرحبًا، أنا أستخدم SHADOW CHAT', bioDuration = 'دائمة';
  String lastSeenWho = 'الكل', photoWho = 'الكل', addMeWho = 'الكل', lockType = 'رقم سري';
  bool searchByUsername = true, searchByPhone = false, readReceipts = true;
  bool appLock = false, aiEnabled = true, notifications = true, offlineMode = false;
  bool myLinkEnabled = true;
  String myCode = randomCode();
  final chats = <ChatItem>[
    ChatItem('KIRA AI', 'اسألني أي شيء', 'الآن', slug: 'kira_ai', ai: true, badgeKind: BadgeKind.official, pinned: true),
    ChatItem('محمود علي', 'تمام، سأكون هناك', '10:24', slug: 'mahmoud', phone: '+20 100 000 0001', online: true, unread: 2),
    ChatItem('سارة أحمد', 'أرسلت لك الصور', '09:40', slug: 'sara', phone: '+20 100 000 0002', badgeKind: BadgeKind.premium),
    ChatItem('أصدقاء الجامعة', 'سارة: اتفقنا، الساعة الخامسة', '09:12', slug: 'friends', type: ChatType.group, members: '24 عضوًا', smartMod: true, unread: 5),
    ChatItem('كريم سامي', 'شكرًا لك', 'أمس', slug: 'karim', phone: '+20 100 000 0003', muted: true),
  ];
  final channels = <ChatItem>[
    ChatItem('SHADOW CHAT الرسمية', 'كل جديد عن التطبيق هنا', '08:30', slug: 'shadowchat', type: ChatType.channel, members: '50 ألف مشترك', badgeKind: BadgeKind.official, pinned: true),
    ChatItem('تقنية اليوم', 'أهم أخبار التقنية', 'أمس', slug: 'tech_today', type: ChatType.channel, members: '18 ألف مشترك'),
  ];
  final contacts = <ChatItem>[
    ChatItem('محمود علي', '', '', slug: 'mahmoud', phone: '+20 100 000 0001', online: true),
    ChatItem('سارة أحمد', '', '', slug: 'sara', phone: '+20 100 000 0002', badgeKind: BadgeKind.premium, online: true),
    ChatItem('كريم سامي', '', '', slug: 'karim', phone: '+20 100 000 0003'),
    ChatItem('نور الدين', '', '', slug: 'nour', phone: '+20 100 000 0004', badgeKind: BadgeKind.celebrity, online: true),
    ChatItem('ليلى حسن', '', '', slug: 'layla', phone: '+20 100 000 0005'),
  ];
  final stories = <Story>[
    Story('حالتي', ['يوم جديد'], viewers: 12, mine: true),
    Story('محمود علي', ['في الطريق', 'وصلت'], viewers: 30),
    Story('سارة أحمد', ['قهوة الصباح'], viewers: 45),
    Story('نور الدين', ['تمرين اليوم', 'نتيجة المباراة'], viewers: 90),
  ];

  List<ChatItem> get visibleChats {
    var list = chats.where((c) => filter == 0 || (filter == 1 && c.type == ChatType.direct) || (filter == 2 && c.type == ChatType.group)).toList();
    if (query.isNotEmpty) list = list.where((c) => c.name.contains(query) || c.slug.contains(query.toLowerCase())).toList();
    list.sort((a, b) => (b.pinned ? 1 : 0).compareTo(a.pinned ? 1 : 0));
    return list;
  }
  void openChat(ChatItem c) => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => ChatScreen(item: c)))
      .then((_) => setState(() {}));
  void sheet(Widget child) => showModalBottomSheet(context: context,
      isScrollControlled: true, backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (_) => SafeArea(child: child));

  void chatOptions(ChatItem c) {
    sheet(Column(mainAxisSize: MainAxisSize.min, children: [
      const SizedBox(height: 14),
      Text(c.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.fg)),
      ListTile(leading: modernIcon(Icons.push_pin_outlined, size: 34),
          title: Text(c.pinned ? 'إلغاء التثبيت' : 'تثبيت', style: TextStyle(color: context.fg)),
          onTap: () { setState(() => c.pinned = !c.pinned); Navigator.pop(context); }),
      ListTile(leading: modernIcon(Icons.notifications_off_outlined, size: 34),
          title: Text(c.muted ? 'إلغاء الكتم' : 'كتم الإشعارات', style: TextStyle(color: context.fg)),
          onTap: () { setState(() => c.muted = !c.muted); Navigator.pop(context); }),
      ListTile(leading: modernIcon(Icons.done_all_rounded, size: 34),
          title: Text('تعليم كمقروء', style: TextStyle(color: context.fg)),
          onTap: () { setState(() => c.unread = 0); Navigator.pop(context); }),
      ListTile(leading: modernIcon(Icons.delete_outline_rounded, size: 34, color: Colors.redAccent),
          title: const Text('حذف المحادثة', style: TextStyle(color: Colors.redAccent)),
          onTap: () { setState(() { chats.remove(c); channels.remove(c); }); Navigator.pop(context); }),
      const SizedBox(height: 12),
    ]));
  }

  Widget _searchField(String hint, ValueChanged<String> onChanged) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: SizedBox(height: 42, child: TextField(
          onChanged: onChanged, style: TextStyle(color: context.fg, fontSize: 14),
          decoration: InputDecoration(hintText: hint,
            hintStyle: TextStyle(color: context.sub, fontSize: 13),
            prefixIcon: Icon(Icons.search_rounded, size: 19, color: context.sub),
            filled: true, fillColor: context.fill, contentPadding: EdgeInsets.zero,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(21), borderSide: BorderSide(color: context.line)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(21), borderSide: BorderSide(color: context.line)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(21), borderSide: BorderSide(color: primary))),
        )),
      );

  void newChat() {
    var q = '';
    sheet(StatefulBuilder(builder: (context, setSheet) {
      final list = contacts.where((c) => q.isEmpty || c.name.contains(q) ||
          c.slug.contains(q.toLowerCase()) || c.phone.replaceAll(' ', '').contains(q)).toList();
      return Padding(padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('محادثة جديدة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg)),
          _searchField('ابحث برقم الهاتف أو اسم المستخدم', (v) => setSheet(() => q = v.trim())),
          Flexible(child: ListView(shrinkWrap: true, children: [
            for (final c in list)
              ListTile(
                leading: roundAvatar(context, size: 46, child: Text(initialOf(c.name),
                    style: TextStyle(color: primary, fontWeight: FontWeight.bold))),
                title: Row(children: [Text(c.name, style: TextStyle(color: context.fg)),
                  if (c.badgeKind != null) ...[const SizedBox(width: 5), verifiedBadge(kind: c.badgeKind, size: 15)]]),
                subtitle: Text('@${c.slug}  ${c.phone}', textDirection: TextDirection.ltr,
                    style: TextStyle(color: context.sub, fontSize: 12)),
                trailing: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: primary,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  onPressed: () { Navigator.pop(context);
                    if (!chats.contains(c)) setState(() => chats.insert(1, c)); openChat(c); },
                  child: const Text('دردشة', style: TextStyle(fontSize: 13))),
              ),
          ])),
          ListTile(leading: modernIcon(Icons.person_add_outlined, size: 36),
              title: Text('إضافة جهة اتصال', style: TextStyle(color: context.fg)),
              onTap: () { Navigator.pop(context); addContact(); }),
        ]));
    }));
  }

  void addContact() {
    final n = TextEditingController(), p = TextEditingController();
    sheet(Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('إضافة جهة اتصال', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg)),
        const SizedBox(height: 16),
        TextField(controller: n, style: TextStyle(color: context.fg),
            decoration: fieldDec(context, 'الاسم', icon: Icons.person_outline_rounded)),
        const SizedBox(height: 12),
        TextField(controller: p, keyboardType: TextInputType.phone, textDirection: TextDirection.ltr,
            style: TextStyle(color: context.fg),
            decoration: fieldDec(context, 'رقم الهاتف', icon: Icons.phone_outlined)),
        const SizedBox(height: 16),
        primaryButton('إضافة', () {
          if (n.text.trim().isEmpty || p.text.trim().length < 8) {
            return toast(context, 'أدخل الاسم ورقمًا صحيحًا');
          }
          setState(() => contacts.add(ChatItem(n.text.trim(), '', '', phone: p.text.trim())));
          Navigator.pop(context); toast(context, 'تمت الإضافة');
        }),
      ])));
  }

  Future<void> createChat(ChatType type) async {
    final item = await Navigator.of(context)
        .push<ChatItem>(MaterialPageRoute(builder: (_) => CreateScreen(type: type)));
    if (item != null) setState(() => type == ChatType.channel
        ? channels.insert(0, item) : chats.insert(1, item));
  }

  Widget _header(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
        child: Row(children: [
          Text(title, style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold,
              letterSpacing: title == 'SHADOW CHAT' ? 1.5 : 0, color: context.fg)),
          const Spacer(),
          if (tab == 0) IconButton(onPressed: newChat, icon: Icon(Icons.edit_square, color: context.sub)),
          if (tab == 1) IconButton(onPressed: () => createChat(ChatType.channel),
              icon: Icon(Icons.add_circle_outline_rounded, color: context.sub)),
          if (tab == 0) IconButton(onPressed: () => createChat(ChatType.group),
              icon: Icon(Icons.group_add_outlined, color: context.sub)),
        ]),
      );

  Widget _storiesRow() => SizedBox(height: 104, child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        itemCount: stories.length, separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (_, i) {
          final s = stories[i];
          return GestureDetector(
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => StoryViewer(story: s))),
            child: Column(children: [
              Container(width: 62, height: 62, padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [primary, accentSoft])),
                child: Container(
                  decoration: BoxDecoration(shape: BoxShape.circle, color: context.fill,
                      border: Border.all(color: context.bg, width: 2)),
                  alignment: Alignment.center,
                  child: s.mine ? Icon(Icons.add_rounded, color: primary, size: 26)
                      : Text(initialOf(s.name), style: TextStyle(
                          color: primary, fontSize: 22, fontWeight: FontWeight.bold)))),
              const SizedBox(height: 5),
              SizedBox(width: 66, child: Text(s.mine ? 'حالتي' : s.name, maxLines: 1,
                  overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: context.fg))),
            ]),
          );
        },
      ));

  Widget _chatCard(ChatItem c) => GestureDetector(
        onTap: () => openChat(c), onLongPress: () => chatOptions(c),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: context.fill,
              borderRadius: BorderRadius.circular(20), border: Border.all(color: context.line)),
          child: Row(children: [
            Stack(clipBehavior: Clip.none, children: [
              roundAvatar(context, size: 52, child: Text(initialOf(c.name),
                  style: TextStyle(color: primary, fontSize: 20, fontWeight: FontWeight.bold))),
              if (c.online) Positioned(bottom: 1, left: 1, child: Container(width: 13, height: 13,
                  decoration: BoxDecoration(color: green, shape: BoxShape.circle,
                      border: Border.all(color: context.bg, width: 2)))),
            ]),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: Text(c.name, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: context.fg))),
                if (c.badgeKind != null) ...[const SizedBox(width: 5), verifiedBadge(kind: c.badgeKind, size: 16)],
                if (c.muted) ...[const SizedBox(width: 5), Icon(Icons.notifications_off_outlined, size: 15, color: context.sub)],
                if (c.pinned) ...[const SizedBox(width: 5), Icon(Icons.push_pin_rounded, size: 15, color: context.sub)],
              ]),
              const SizedBox(height: 3),
              Text(c.type == ChatType.channel && c.members.isNotEmpty ? c.members : c.last,
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: context.sub)),
            ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(c.time, style: TextStyle(fontSize: 11, color: context.sub)),
              const SizedBox(height: 6),
              if (c.unread > 0) Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [primary, accentSoft]),
                      borderRadius: BorderRadius.circular(12)),
                  child: Text('${c.unread}', style: const TextStyle(
                      color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
            ]),
          ]),
        ),
      );

  Widget _chatsPage() {
    final filters = ['الكل', 'محادثات', 'مجموعات'];
    return Column(children: [
      _header('SHADOW CHAT'),
      _searchField(tr('search'), (v) => setState(() => query = v.trim())),
      SizedBox(height: 40, child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        itemCount: filters.length, separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final selected = filter == i;
          return GestureDetector(onTap: () => setState(() => filter = i),
            child: AnimatedContainer(duration: const Duration(milliseconds: 260),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                gradient: selected ? LinearGradient(colors: [primary, accentSoft]) : null,
                color: selected ? null : context.fill,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: selected ? Colors.transparent : context.line)),
              child: Text(filters[i], style: TextStyle(
                  fontSize: 13, color: selected ? Colors.white : context.sub))));
        },
      )),
      Expanded(child: ListView(padding: const EdgeInsets.only(bottom: 170),
          children: [for (final c in visibleChats) _chatCard(c)])),
    ]);
  }

  Widget _channelsPage() {
    final suggested = [
      ChatItem('أخبار مصر', 'آخر الأخبار أولًا بأول', '09:00', slug: 'egypt_news', type: ChatType.channel, members: '120 ألف مشترك', badgeKind: BadgeKind.celebrity, joined: false),
      ChatItem('كرة القدم', 'مباريات ونتائج وتحليل', '08:15', slug: 'football', type: ChatType.channel, members: '85 ألف مشترك', joined: false),
      ChatItem('وصفات سهلة', 'وصفة جديدة كل يوم', 'أمس', slug: 'recipes', type: ChatType.channel, members: '40 ألف مشترك', joined: false),
      ChatItem('تعلم الإنجليزية', 'كلمة وجملة كل يوم', 'أمس', slug: 'learn_english', type: ChatType.channel, members: '62 ألف مشترك', badgeKind: BadgeKind.official, joined: false),
      ChatItem('ضحك وبس', 'مقاطع خفيفة كل يوم', 'الاثنين', slug: 'fun', type: ChatType.channel, members: '200 ألف مشترك', joined: false),
    ];
    return Column(children: [
      _header(tr('channels')),
      _storiesRow(),
      Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 4), child: Row(children: [
        Expanded(child: Divider(color: context.line, thickness: 1)),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text('قنواتي', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: context.sub))),
        Expanded(child: Divider(color: context.line, thickness: 1)),
      ])),
      Expanded(child: ListView(padding: const EdgeInsets.only(bottom: 170), children: [
        for (final c in channels) _chatCard(c),
        const SizedBox(height: 14),
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 4), child: Row(children: [
          Icon(Icons.explore_outlined, size: 20, color: primary), const SizedBox(width: 8),
          Text('استكشاف القنوات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.fg)),
        ])),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('قنوات مقترحة لك، اشترك فيما يعجبك', style: TextStyle(fontSize: 12, color: context.sub))),
        const SizedBox(height: 8),
        for (final c in suggested)
          Container(margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: context.fill, borderRadius: BorderRadius.circular(20),
                border: Border.all(color: context.line)),
            child: Row(children: [
              roundAvatar(context, size: 52, child: Text(initialOf(c.name),
                  style: TextStyle(color: primary, fontSize: 20, fontWeight: FontWeight.bold))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(child: Text(c.name, overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: context.fg))),
                  if (c.badgeKind != null) ...[const SizedBox(width: 5), verifiedBadge(kind: c.badgeKind, size: 16)],
                ]),
                Text(c.members, style: TextStyle(fontSize: 12, color: context.sub)),
                Text(c.last, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: context.sub)),
              ])),
              StatefulBuilder(builder: (context, setBtn) => FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: c.joined ? context.fill : primary,
                      foregroundColor: c.joined ? context.sub : Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                    onPressed: () => setBtn(() => c.joined = !c.joined),
                    child: Text(c.joined ? 'مشترك' : 'اشتراك', style: const TextStyle(fontSize: 13)))),
            ])),
        const SizedBox(height: 16),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            side: BorderSide(color: context.line)),
          onPressed: _verifySheet,
          icon: Icon(Icons.verified_outlined, color: primary),
          label: Text('طلب توثيق قناة', style: TextStyle(color: context.fg)),
        )),
      ])),
    ]);
  }

  Widget _nearbyPage() => Column(children: [
        _header(tr('nearby')),
        Expanded(child: ListView(padding: const EdgeInsets.only(bottom: 110), children: [
          Padding(padding: const EdgeInsets.all(16),
              child: Text('القريبون منك', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.fg))),
          for (final c in contacts.where((c) => c.online))
            ListTile(
              leading: roundAvatar(context, size: 48, child: Text(initialOf(c.name),
                  style: TextStyle(color: primary, fontWeight: FontWeight.bold))),
              title: Row(children: [Text(c.name, style: TextStyle(color: context.fg)),
                if (c.badgeKind != null) ...[const SizedBox(width: 5), verifiedBadge(kind: c.badgeKind, size: 16)]]),
              subtitle: Text('@${c.slug}', textDirection: TextDirection.ltr, style: TextStyle(color: context.sub)),
              trailing: TextButton(onPressed: () => openChat(c),
                  child: Text('محادثة', style: TextStyle(color: primary))),
            ),
        ])),
      ]);

  Widget _group(List<Widget> children) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: context.fill, borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.line)),
        child: Column(children: children),
      );
  Widget _tile(IconData icon, String title, {String? sub, Widget? trailing, VoidCallback? onTap}) =>
      ListTile(
        leading: modernIcon(icon, size: 36),
        title: Text(title, style: TextStyle(color: context.fg)),
        subtitle: sub == null ? null : Text(sub, style: TextStyle(color: context.sub, fontSize: 12)),
        trailing: trailing ?? Icon(Icons.chevron_left_rounded, color: context.sub),
        onTap: onTap,
      );
  Widget _switch(bool value, ValueChanged<bool> onChanged) =>
      Switch(value: value, activeThumbColor: primary, onChanged: onChanged);

  void _choice(String title, List<String> options, String current, ValueChanged<String> pick) {
    sheet(Column(mainAxisSize: MainAxisSize.min, children: [
      const SizedBox(height: 16),
      Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.fg)),
      const SizedBox(height: 8),
      for (final o in options)
        ListTile(title: Text(o, style: TextStyle(color: context.fg)),
            trailing: o == current ? Icon(Icons.check_rounded, color: primary) : null,
            onTap: () { setState(() => pick(o)); Navigator.pop(context); }),
      const SizedBox(height: 12),
    ]));
  }

  void _privacyPage() {
    sheet(StatefulBuilder(builder: (context, setSheet) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('الخصوصية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg)),
        _tile(Icons.schedule_outlined, 'آخر ظهور', sub: lastSeenWho,
            onTap: () => _choice('آخر ظهور', ['الكل', 'جهات اتصالي', 'لا أحد'], lastSeenWho, (v) => lastSeenWho = v)),
        _tile(Icons.image_outlined, 'الصورة الشخصية', sub: photoWho,
            onTap: () => _choice('الصورة الشخصية', ['الكل', 'جهات اتصالي', 'لا أحد'], photoWho, (v) => photoWho = v)),
        _tile(Icons.panorama_outlined, 'البانر', sub: 'الكل', onTap: () {}),
        _tile(Icons.group_add_outlined, 'من يستطيع إضافتي إلى مجموعة', sub: addMeWho,
            onTap: () => _choice('من يستطيع إضافتي إلى مجموعة', ['الكل', 'جهات اتصالي', 'لا أحد'], addMeWho, (v) => addMeWho = v)),
        _tile(Icons.search_rounded, 'البحث عني باسم المستخدم',
            trailing: _switch(searchByUsername, (v) => setSheet(() => searchByUsername = v))),
        _tile(Icons.phone_outlined, 'البحث عني برقم الهاتف', sub: 'رقم الهاتف هو الأساس، وإظهاره اختيارك',
            trailing: _switch(searchByPhone, (v) => setSheet(() => searchByPhone = v))),
        _tile(Icons.done_all_rounded, 'مؤشرات القراءة',
            trailing: _switch(readReceipts, (v) => setSheet(() => readReceipts = v))),
      ]))));
  }

  void _editProfile() {
    final nameC = TextEditingController(text: widget.myName), bioC = TextEditingController(text: bio);
    sheet(StatefulBuilder(builder: (context, setSheet) => Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('تعديل الملف الشخصي', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg)),
        const SizedBox(height: 16),
        TextField(controller: nameC, style: TextStyle(color: context.fg),
            decoration: fieldDec(context, 'الاسم', icon: Icons.person_outline_rounded)),
        const SizedBox(height: 12),
        TextField(controller: bioC, style: TextStyle(color: context.fg),
            decoration: fieldDec(context, 'النبذة', icon: Icons.notes_outlined)),
        const SizedBox(height: 14),
        Align(alignment: AlignmentDirectional.centerStart,
            child: Text('مدة ظهور النبذة', style: TextStyle(color: context.sub, fontSize: 13))),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          for (final d in ['يوم', 'أسبوع', 'شهر', 'دائمة'])
            GestureDetector(onTap: () => setSheet(() => bioDuration = d),
              child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: bioDuration == d ? LinearGradient(colors: [primary, accentSoft]) : null,
                  color: bioDuration == d ? null : context.fill,
                  borderRadius: BorderRadius.circular(18), border: Border.all(color: context.line)),
                child: Text(d, style: TextStyle(color: bioDuration == d ? Colors.white : context.fg)))),
        ]),
        const SizedBox(height: 18),
        primaryButton('حفظ', () {
          setState(() => bio = bioC.text.trim());
          Navigator.pop(context); toast(context, 'تم الحفظ');
        }),
      ]))));
  }

  void _languagePicker() {
    sheet(Column(mainAxisSize: MainAxisSize.min, children: [
      const SizedBox(height: 16),
      Text('اللغة', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.fg)),
      const SizedBox(height: 8),
      Flexible(child: ListView(shrinkWrap: true, children: [
        for (final l in languages)
          ListTile(title: Text(l.$2, style: TextStyle(color: context.fg)),
              trailing: langNotifier.value == l.$1 ? Icon(Icons.check_rounded, color: primary) : null,
              onTap: () { langNotifier.value = l.$1; Navigator.pop(context); }),
      ])),
    ]));
  }

  void _themePicker() {
    sheet(StatefulBuilder(builder: (context, setSheet) => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('ثيم التطبيق', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg)),
        const SizedBox(height: 6),
        Text('اختر لونًا وسيتغير التطبيق كله', style: TextStyle(color: context.sub, fontSize: 13)),
        const SizedBox(height: 18),
        Wrap(spacing: 16, runSpacing: 16, alignment: WrapAlignment.center, children: [
          for (final entry in appThemes.entries)
            GestureDetector(
              onTap: () { setState(() => applyAppTheme(entry.key)); setSheet(() {}); },
              child: Column(children: [
                Container(width: 56, height: 56,
                  decoration: BoxDecoration(color: entry.value.$1, shape: BoxShape.circle,
                    border: Border.all(
                      color: themeColorNotifier.value == entry.key ? context.fg : context.line,
                      width: themeColorNotifier.value == entry.key ? 3 : 1)),
                  child: themeColorNotifier.value == entry.key
                      ? const Icon(Icons.check_rounded, color: Colors.white, size: 24) : null),
                const SizedBox(height: 5),
                Text(entry.value.$3, style: TextStyle(fontSize: 12, color: context.fg)),
              ]),
            ),
        ]),
        const SizedBox(height: 16),
        primaryButton('تم', () => Navigator.pop(context)),
      ]),
    )));
  }

  void _premiumSheet() {
    final features = <(IconData, String, String)>[
      (Icons.verified_outlined, 'علامة خضراء', 'علامة توثيق خضراء بجانب اسمك'),
      (Icons.auto_awesome_outlined, 'KIRA AI بلا حدود', 'حد أعلى بكثير للمساعد الذكي'),
      (Icons.folder_outlined, 'ملفات أكبر', 'أرسل ملفات وفيديو بحجم أكبر'),
      (Icons.palette_outlined, 'ثيمات متدرجة', 'ثيمات خاصة واختيار لون حر'),
      (Icons.gif_box_outlined, 'بانر وصورة متحركان', 'حركة في ملفك الشخصي'),
      (Icons.emoji_emotions_outlined, 'ملصقات حصرية', 'حزم ملصقات للمشتركين فقط'),
      (Icons.cloud_outlined, 'تخزين أكبر', 'مساحة أكبر لرسائلك ووسائطك'),
      (Icons.support_agent_outlined, 'دعم أسرع', 'رد أسرع من فريق الدعم'),
    ];
    sheet(SingleChildScrollView(child: Padding(padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('البريميوم', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: context.fg)),
          const SizedBox(width: 6),
          verifiedBadge(kind: BadgeKind.premium, size: 20),
        ]),
        const SizedBox(height: 6),
        Text('تجربة مجانية 7 أيام عند الاشتراك أول مرة', style: TextStyle(color: context.sub, fontSize: 13)),
        const SizedBox(height: 16),
        GridView.count(crossAxisCount: 2, shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.25,
          children: [
            for (final f in features)
              Container(padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: context.fill, borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: context.line)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  modernIcon(f.$1, size: 38), const SizedBox(height: 8),
                  Text(f.$2, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: context.fg)),
                  Text(f.$3, style: TextStyle(fontSize: 11, color: context.sub)),
                ])),
          ]),
        const SizedBox(height: 16),
        for (final plan in [('أسبوعي', '29 جنيهًا'), ('شهري', '79 جنيهًا'), ('سنوي', '599 جنيهًا')])
          Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: context.fill, borderRadius: BorderRadius.circular(18),
                border: Border.all(color: context.line)),
            child: Row(children: [
              Text(plan.$1, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.fg)),
              const Spacer(),
              Text(plan.$2, style: TextStyle(color: primary, fontWeight: FontWeight.bold)),
            ])),
        Text('الأساسيات مجانية للجميع، والبريميوم يضيف فوقها.', style: TextStyle(color: context.sub, fontSize: 12)),
        const SizedBox(height: 14),
        primaryButton('اشترك الآن', () => toast(context, 'الدفع من داخل التطبيق عند النشر')),
      ]))));
  }

  void _verifySheet() {
    sheet(Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('طلب توثيق قناة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg)),
        const SizedBox(height: 16),
        TextField(style: TextStyle(color: context.fg),
            decoration: fieldDec(context, 'اسم القناة', icon: Icons.campaign_outlined)),
        const SizedBox(height: 12),
        TextField(style: TextStyle(color: context.fg),
            decoration: fieldDec(context, 'المجال', icon: Icons.work_outline_rounded)),
        const SizedBox(height: 12),
        TextField(style: TextStyle(color: context.fg),
            decoration: fieldDec(context, 'روابط حساباتك الأخرى', icon: Icons.link_rounded)),
        const SizedBox(height: 12),
        TextField(maxLines: 3, style: TextStyle(color: context.fg),
            decoration: fieldDec(context, 'سبب استحقاق التوثيق')),
        const SizedBox(height: 16),
        primaryButton('إرسال الطلب', () {
          Navigator.pop(context);
          toast(context, 'أُرسل طلبك، وسيصلك إشعار عند المراجعة');
        }),
        const SizedBox(height: 10),
        Text('التوثيق ليس للبيع، ويُسحب عند انتحال شخصية أو تغيير جذري للاسم.',
            style: TextStyle(color: context.sub, fontSize: 12)),
      ]))));
  }

  Widget _settingsPage() {
    final dark = themeNotifier.value == ThemeMode.dark;
    final langName = languages.where((l) => l.$1 == langNotifier.value).first.$2;
    final myLink = 'https://shadow.chat/u/$myCode';
    return ListView(padding: const EdgeInsets.only(bottom: 110), children: [
      Container(height: 170,
        decoration: BoxDecoration(gradient: LinearGradient(
            begin: Alignment.topRight, end: Alignment.bottomLeft,
            colors: [primary, accentSoft, const Color(0xFF0C0A16)])),
        child: SafeArea(bottom: false, child: Align(alignment: AlignmentDirectional.topStart,
          child: Padding(padding: const EdgeInsets.all(18),
            child: Text(tr('settings'),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)))))),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Column(children: [
        Transform.translate(offset: const Offset(0, -42), child: Stack(clipBehavior: Clip.none, children: [
          Container(width: 92, height: 92, alignment: Alignment.center,
            decoration: BoxDecoration(color: context.card, shape: BoxShape.circle,
                border: Border.all(color: context.bg, width: 5)),
            child: Text(initialOf(widget.myName),
                style: TextStyle(color: primary, fontSize: 34, fontWeight: FontWeight.bold))),
          Positioned(bottom: 2, left: 2, child: verifiedBadge(owner: true, size: 24)),
        ])),
        Transform.translate(offset: const Offset(0, -30), child: Column(children: [
          Text(widget.myName, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: context.fg)),
          Text('@${widget.myUsername}', textDirection: TextDirection.ltr,
              style: TextStyle(color: context.sub, fontSize: 13)),
          const SizedBox(height: 6),
          Text(bio, textAlign: TextAlign.center, style: TextStyle(color: context.fg, fontSize: 14)),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, height: 50, child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            onPressed: _editProfile,
            child: const Text('تعديل الملف الشخصي', style: TextStyle(fontWeight: FontWeight.bold)))),
          const SizedBox(height: 10),
          SizedBox(width: double.infinity, height: 50, child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                side: BorderSide(color: primary)),
            onPressed: _premiumSheet,
            icon: verifiedBadge(kind: BadgeKind.premium, size: 18),
            label: Text('البريميوم', style: TextStyle(color: context.fg, fontWeight: FontWeight.bold)))),
        ])),
      ])),
      _group([
        ListTile(
          leading: modernIcon(Icons.link_rounded, size: 36),
          title: Text('رابطي الخاص', style: TextStyle(color: context.fg)),
          subtitle: Text(myLinkEnabled ? myLink : 'الرابط ملغي، من يضغط عليه يرى أنه أُلغي',
              textDirection: TextDirection.ltr, style: TextStyle(color: context.sub, fontSize: 12)),
          trailing: _switch(myLinkEnabled, (v) => setState(() => myLinkEnabled = v)),
        ),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          TextButton.icon(
              onPressed: () { Clipboard.setData(ClipboardData(text: myLink)); toast(context, 'تم نسخ الرابط'); },
              icon: Icon(Icons.copy_outlined, size: 18, color: primary),
              label: Text('نسخ', style: TextStyle(color: primary))),
          TextButton.icon(
              onPressed: () => setState(() => myCode = randomCode()),
              icon: Icon(Icons.refresh_rounded, size: 18, color: primary),
              label: Text('رابط جديد', style: TextStyle(color: primary))),
        ]),
      ]),
      _group([
        _tile(Icons.lock_outline_rounded, 'الخصوصية', sub: 'آخر ظهور، الصورة، البانر، من يضيفني', onTap: _privacyPage),
        _tile(Icons.fingerprint_rounded, 'قفل التطبيق', sub: lockType,
            trailing: _switch(appLock, (v) {
              setState(() => appLock = v);
              if (v) {
                _choice('نوع القفل', ['رقم سري', 'نقش', 'بصمة'], lockType, (t) {
                  lockType = t;
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => LockScreen(type: t)));
                });
              }
            })),
        _tile(Icons.auto_awesome_outlined, 'KIRA AI',
            trailing: _switch(aiEnabled, (v) => setState(() => aiEnabled = v))),
        _tile(Icons.person_add_outlined, 'إنشاء حساب ثانٍ', sub: 'حساب إضافي برقم هاتف آخر',
            onTap: () => toast(context, 'إنشاء حساب ثانٍ عند ربط Firebase')),
        _tile(Icons.notifications_none_rounded, 'الإشعارات',
            trailing: _switch(notifications, (v) => setState(() => notifications = v))),
        _tile(Icons.bluetooth_outlined, 'وضع عدم الاتصال',
            trailing: _switch(offlineMode, (v) => setState(() => offlineMode = v))),
        _tile(Icons.block_outlined, 'المحظورون',
    onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const BlockedScreen()))),
        _tile(Icons.bookmark_border_rounded, 'الرسائل المحفوظة', onTap: () {}),
      ]),
      _group([
        _tile(Icons.language_outlined, 'اللغة', sub: langName, onTap: _languagePicker),
        _tile(Icons.dark_mode_outlined, 'الوضع الليلي', sub: 'يُحفظ اختيارك ولا يتغير إلا إذا غيّرته',
            trailing: _switch(dark, (v) =>
                themeNotifier.value = v ? ThemeMode.dark : ThemeMode.light)),
        _tile(Icons.palette_outlined, 'ثيم التطبيق', sub: themeColorNotifier.value, onTap: _themePicker),
        _tile(Icons.storage_outlined, 'التخزين والبيانات', onTap: () {}),
        _tile(Icons.help_outline_rounded, 'المساعدة', onTap: () {}),
      ]),
      _group([
        _tile(Icons.logout_rounded, 'تسجيل الخروج',
            onTap: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const AuthScreen()), (_) => false)),
        _tile(Icons.delete_outline_rounded, 'حذف الحساب', onTap: () {}),
      ]),
      const SizedBox(height: 18),
      Text('®KIRA', textAlign: TextAlign.center,
          style: TextStyle(color: context.sub, letterSpacing: 3, fontSize: 12)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_chatsPage(), _channelsPage(), _nearbyPage(), _settingsPage()];
    final items = <(IconData, IconData, String)>[
      (Icons.forum_outlined, Icons.forum_rounded, tr('chats')),
      (Icons.campaign_outlined, Icons.campaign_rounded, tr('channels')),
      (Icons.near_me_outlined, Icons.near_me_rounded, tr('nearby')),
      (Icons.settings_outlined, Icons.settings_rounded, tr('settings')),
    ];
    return Scaffold(body: Stack(children: [
      const Positioned.fill(child: Bg()),
      SafeArea(bottom: false, child: pages[tab]),
      if (aiEnabled && tab == 0)
        Positioned(bottom: 104, left: 16, child: GestureDetector(
          onTap: () => openChat(chats.firstWhere((c) => c.ai)),
          child: Container(width: 58, height: 58, alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle,
                gradient: LinearGradient(colors: [primary, accentSoft]),
                boxShadow: [BoxShadow(color: primary.withValues(alpha: 0.45), blurRadius: 20)]),
            child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 27)),
        )),
      Positioned(bottom: 0, left: 0, right: 0, child: Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 18),
        decoration: BoxDecoration(color: context.card,
            border: Border(top: BorderSide(color: context.line))),
        child: Row(children: [
          for (var i = 0; i < items.length; i++)
            Expanded(child: GestureDetector(
              onTap: () => setState(() => tab = i),
              child: AnimatedContainer(duration: const Duration(milliseconds: 260),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  gradient: tab == i ? LinearGradient(colors: [primary, accentSoft]) : null,
                  borderRadius: BorderRadius.circular(18)),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(tab == i ? items[i].$2 : items[i].$1, size: 23,
                      color: tab == i ? Colors.white : context.sub),
                  const SizedBox(height: 3),
                  Text(items[i].$3, style: TextStyle(
                      fontSize: 11, color: tab == i ? Colors.white : context.sub)),
                ])),
            )),
        ]),
      )),
    ]));
  }
}

class LockScreen extends StatefulWidget {
  final String type;
  const LockScreen({super.key, this.type = 'رقم سري'});
  @override
  State<LockScreen> createState() => _LockState();
}
class _LockState extends State<LockScreen> {
  String pin = '';
  final pattern = <int>[];
  void press(String d) {
    if (d == '⌫') {
      if (pin.isNotEmpty) setState(() => pin = pin.substring(0, pin.length - 1));
      return;
    }
    if (pin.length >= 4) return;
    setState(() => pin += d);
    if (pin.length == 4) {
      Timer(const Duration(milliseconds: 250), () {
        if (mounted) Navigator.pop(context, true);
      });
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(body: Stack(children: [
        const Positioned.fill(child: Bg()),
        SafeArea(child: Column(children: [
          const SizedBox(height: 60), const PlaneLogo(size: 100), const SizedBox(height: 20),
          Text(widget.type == 'بصمة' ? 'ضع بصمتك'
              : widget.type == 'نقش' ? 'ارسم النقش' : 'أدخل الرقم السري',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: context.fg)),
          const Spacer(),
          if (widget.type == 'بصمة')
            GestureDetector(
              onTap: () => Navigator.pop(context, true),
              child: Container(width: 110, height: 110, alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [primary, accentSoft]),
                    boxShadow: [BoxShadow(color: primary.withValues(alpha: 0.45), blurRadius: 30)]),
                child: const Icon(Icons.fingerprint_rounded, color: Colors.white, size: 58)),
            )
          else if (widget.type == 'نقش')
            SizedBox(width: 270, height: 270, child: GridView.count(
              crossAxisCount: 3, physics: const NeverScrollableScrollPhysics(),
              children: [
                for (var i = 0; i < 9; i++)
                  GestureDetector(
                    onTap: () {
                      if (pattern.contains(i)) return;
                      setState(() => pattern.add(i));
                      if (pattern.length >= 4) {
                        Timer(const Duration(milliseconds: 350), () {
                          if (mounted) Navigator.pop(context, true);
                        });
                      }
                    },
                    child: Center(child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: pattern.contains(i) ? 26 : 16,
                      height: pattern.contains(i) ? 26 : 16,
                      decoration: BoxDecoration(shape: BoxShape.circle,
                          color: pattern.contains(i) ? primary : context.fill,
                          border: Border.all(color: pattern.contains(i) ? primary : context.line)),
                    )),
                  ),
              ],
            ))
          else ...[
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < 4; i++)
                Container(width: 16, height: 16, margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(shape: BoxShape.circle,
                      color: i < pin.length ? primary : context.fill,
                      border: Border.all(color: context.line))),
            ]),
            const SizedBox(height: 30),
            for (final row in [['1','2','3'],['4','5','6'],['7','8','9'],['','0','⌫']])
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (final d in row)
                  Padding(padding: const EdgeInsets.all(10), child: GestureDetector(
                    onTap: d.isEmpty ? null : () => press(d),
                    child: Container(width: 72, height: 72, alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: d.isEmpty ? Colors.transparent : context.fill,
                          shape: BoxShape.circle,
                          border: Border.all(color: d.isEmpty ? Colors.transparent : context.line)),
                      child: Text(d, style: TextStyle(fontSize: 26, color: context.fg))))),
              ]),
          ],
          const SizedBox(height: 50),
        ])),
      ]));
}

class StoryViewer extends StatefulWidget {
  final Story story;
  const StoryViewer({super.key, required this.story});
  @override
  State<StoryViewer> createState() => _StoryViewerState();
}
class _StoryViewerState extends State<StoryViewer> {
  int index = 0;
  void next() => index < widget.story.items.length - 1
      ? setState(() => index++) : Navigator.pop(context);
  void prev() { if (index > 0) setState(() => index--); }
  @override
  Widget build(BuildContext context) {
    final s = widget.story;
    return Scaffold(backgroundColor: const Color(0xFF0B1220), body: GestureDetector(
      onTapUp: (d) => d.globalPosition.dx < MediaQuery.of(context).size.width / 3 ? prev() : next(),
      child: Stack(children: [
        Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft,
                colors: [primary, accentSoft, const Color(0xFF0C0A16)])))),
        Center(child: Text(s.items[index], textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold))),
        SafeArea(child: Column(children: [
          Padding(padding: const EdgeInsets.all(14), child: Row(children: [
            for (var i = 0; i < s.items.length; i++)
              Expanded(child: Container(height: 3, margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                      color: i <= index ? Colors.white : Colors.white38,
                      borderRadius: BorderRadius.circular(2)))),
          ])),
          ListTile(
            leading: roundAvatar(context, size: 44, child: Text(initialOf(s.name),
                style: TextStyle(color: primary, fontWeight: FontWeight.bold))),
            title: Text(s.mine ? 'حالتي' : s.name,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text('${s.viewers} مشاهدة',
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
            trailing: IconButton(onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded, color: Colors.white)),
          ),
          const Spacer(),
          if (!s.mine) Padding(padding: const EdgeInsets.all(16), child: Row(children: [
            Expanded(child: TextField(style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(hintText: 'رد على الحالة',
                hintStyle: const TextStyle(color: Colors.white60),
                filled: true, fillColor: Colors.white24,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(27),
                    borderSide: BorderSide.none)))),
            const SizedBox(width: 10),
            const Icon(Icons.favorite_border_rounded, color: Colors.white, size: 28),
          ])),
        ])),
      ]),
    ));
  }
}

class CreateScreen extends StatefulWidget {
  final ChatType type;
  const CreateScreen({super.key, required this.type});
  @override
  State<CreateScreen> createState() => _CreateState();
}
class _CreateState extends State<CreateScreen> {
  final name = TextEditingController(), slug = TextEditingController(), desc = TextEditingController();
  bool isPublic = true;
  void create() {
    final s = slug.text.trim().toLowerCase();
    if (name.text.trim().isEmpty) return toast(context, 'أدخل الاسم');
    if (isPublic && !RegExp(r'^[a-z][a-z0-9_]{3,19}$').hasMatch(s)) {
      return toast(context, 'رابط الاسم غير صحيح');
    }
    if (takenNames.contains(s)) return toast(context, 'هذا الاسم مستخدم');
    Navigator.pop(context, ChatItem(name.text.trim(),
        desc.text.trim().isEmpty ? 'تم الإنشاء الآن' : desc.text.trim(), 'الآن',
        slug: s, type: widget.type, isPublic: isPublic,
        members: widget.type == ChatType.channel ? 'مشترك واحد' : 'عضو واحد',
        smartMod: widget.type == ChatType.group));
  }
  @override
  Widget build(BuildContext context) {
    final isChannel = widget.type == ChatType.channel;
    return Scaffold(body: Stack(children: [
      const Positioned.fill(child: Bg()),
      SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(children: [
          Align(alignment: AlignmentDirectional.centerStart,
              child: IconButton(onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.arrow_back_rounded, color: context.fg))),
          const SizedBox(height: 10),
          Text(isChannel ? 'قناة جديدة' : 'مجموعة جديدة',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: context.fg)),
          const SizedBox(height: 26),
          TextField(controller: name, style: TextStyle(color: context.fg),
              decoration: fieldDec(context, isChannel ? 'اسم القناة' : 'اسم المجموعة',
                  icon: isChannel ? Icons.campaign_outlined : Icons.groups_2_outlined)),
          const SizedBox(height: 12),
          TextField(controller: desc, maxLines: 2, style: TextStyle(color: context.fg),
              decoration: fieldDec(context, 'الوصف', icon: Icons.notes_outlined)),
          const SizedBox(height: 12),
          Glass(radius: 20, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(isPublic ? 'عامة' : 'خاصة',
                    style: TextStyle(color: context.fg, fontWeight: FontWeight.w600)),
                Text(isPublic ? 'لها رابط باسمها ويستطيع أي شخص العثور عليها'
                    : 'رابطها رمز عشوائي وبالدعوة فقط',
                    style: TextStyle(color: context.sub, fontSize: 12)),
              ])),
              Switch(value: isPublic, activeThumbColor: primary,
                  onChanged: (v) => setState(() => isPublic = v)),
            ])),
          if (isPublic) ...[
            const SizedBox(height: 12),
            TextField(controller: slug, textDirection: TextDirection.ltr, autocorrect: false,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_]'))],
              style: TextStyle(color: context.fg),
              decoration: fieldDec(context, '').copyWith(hintText: 'رابط الاسم',
                  prefixText: isChannel ? 'shadow.chat/c/  ' : 'shadow.chat/g/  ',
                  prefixStyle: TextStyle(color: primary, fontSize: 13))),
          ],
          const SizedBox(height: 24),
          primaryButton('إنشاء', create),
        ]))),
    ]));
  }
}

class InfoScreen extends StatefulWidget {
  final ChatItem item;
  const InfoScreen({super.key, required this.item});
  @override
  State<InfoScreen> createState() => _InfoState();
}
class _InfoState extends State<InfoScreen> {
  Widget row(IconData icon, String title, {String? sub, Color? color, VoidCallback? onTap}) =>
      ListTile(
        leading: modernIcon(icon, size: 36, color: color),
        title: Text(title, style: TextStyle(color: color ?? context.fg)),
        subtitle: sub == null ? null : Text(sub, style: TextStyle(color: context.sub, fontSize: 12)),
        onTap: onTap);
  void _addWord(String title, List<String> list, String hint) {
    final c = TextEditingController();
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.fg)),
          const SizedBox(height: 14),
          TextField(controller: c, style: TextStyle(color: context.fg),
              decoration: fieldDec(context, hint)),
          const SizedBox(height: 14),
          primaryButton('إضافة', () {
            if (c.text.trim().isEmpty) return;
            setState(() => list.add(c.text.trim()));
            Navigator.pop(context);
          }),
        ])));
  }
  @override
  Widget build(BuildContext context) {
    final c = widget.item;
    final title = c.type == ChatType.group ? 'معلومات المجموعة'
        : c.type == ChatType.channel ? 'معلومات القناة' : 'الملف الشخصي';
    return Scaffold(body: Stack(children: [
      const Positioned.fill(child: Bg()),
      SafeArea(child: ListView(padding: const EdgeInsets.only(bottom: 30), children: [
        Row(children: [
          IconButton(onPressed: () => Navigator.pop(context),
              icon: Icon(Icons.arrow_back_rounded, color: context.fg)),
          Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.fg)),
        ]),
        const SizedBox(height: 16),
        Center(child: Stack(clipBehavior: Clip.none, children: [
          roundAvatar(context, size: 96, child: Text(initialOf(c.name),
              style: TextStyle(color: primary, fontSize: 38, fontWeight: FontWeight.bold))),
          if (c.badgeKind != null)
            Positioned(bottom: 0, left: 0, child: verifiedBadge(kind: c.badgeKind, size: 26)),
        ])),
        const SizedBox(height: 14),
        Text(c.name, textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: context.fg)),
        if (c.slug.isNotEmpty) Text('@${c.slug}', textAlign: TextAlign.center,
            textDirection: TextDirection.ltr, style: TextStyle(color: context.sub, fontSize: 13)),
        if (c.phone.isNotEmpty) Text(c.phone, textAlign: TextAlign.center,
            textDirection: TextDirection.ltr, style: TextStyle(color: context.sub, fontSize: 13)),
        if (c.members.isNotEmpty) Text(c.members, textAlign: TextAlign.center,
            style: TextStyle(color: context.sub, fontSize: 13)),
        const SizedBox(height: 18),
        if (c.type != ChatType.direct)
          Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Glass(radius: 18, padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(c.link, textDirection: TextDirection.ltr,
                      style: TextStyle(color: primary, fontSize: 13))),
                  Switch(value: c.linkEnabled, activeThumbColor: primary,
                      onChanged: (v) => setState(() => c.linkEnabled = v)),
                ]),
                Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                  TextButton.icon(
                      onPressed: () { Clipboard.setData(ClipboardData(text: c.link));
                        toast(context, 'تم نسخ الرابط'); },
                      icon: Icon(Icons.copy_outlined, size: 18, color: primary),
                      label: Text('نسخ', style: TextStyle(color: primary))),
                  TextButton.icon(
                      onPressed: () { setState(() => c.inviteCode = randomCode());
                        toast(context, 'تم إنشاء رابط جديد وإلغاء القديم'); },
                      icon: Icon(Icons.refresh_rounded, size: 18, color: primary),
                      label: Text('رابط جديد', style: TextStyle(color: primary))),
                ]),
              ]))),
        if (c.type == ChatType.group)
          Padding(padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Glass(radius: 18, padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  modernIcon(Icons.shield_outlined), const SizedBox(width: 12),
                  Expanded(child: Text('المشرف الذكي',
                      style: TextStyle(fontSize: 15, color: context.fg))),
                  Switch(value: c.smartMod, activeThumbColor: primary, onChanged: (v) {
                    setState(() => c.smartMod = v);
                    toast(context, v ? 'المشرف الذكي يعمل' : 'تم إيقاف المشرف الذكي');
                  }),
                ]),
                Text('أنت من يحدد ما يفعله، ولكل مخالفة عقوبتها، وكل إجراء مسجل',
                    style: TextStyle(color: context.sub, fontSize: 12)),
                if (c.smartMod) ...[
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, children: [
                    for (final level in ['هادئ', 'متوسط', 'صارم'])
                      GestureDetector(onTap: () => setState(() => c.smartLevel = level),
                        child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: c.smartLevel == level
                                ? LinearGradient(colors: [primary, accentSoft]) : null,
                            color: c.smartLevel == level ? null : context.fill,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: c.smartLevel == level
                                ? Colors.transparent : context.line)),
                          child: Text(level, style: TextStyle(fontSize: 13,
                              color: c.smartLevel == level ? Colors.white : context.sub)))),
                  ]),
                  const SizedBox(height: 8),
                  for (final rule in c.modRules.keys)
                    Row(children: [
                      Expanded(child: Text(rule, style: TextStyle(color: context.fg, fontSize: 14))),
                      DropdownButton<String>(value: c.modPenalty[rule], dropdownColor: context.card,
                        style: TextStyle(color: context.fg, fontSize: 13), underline: const SizedBox(),
                        items: [for (final p in ['حذف فقط', 'تحذير', 'كتم', 'طرد', 'حظر'])
                          DropdownMenuItem(value: p, child: Text(p))],
                        onChanged: (v) => setState(() => c.modPenalty[rule] = v!)),
                      Switch(value: c.modRules[rule]!, activeThumbColor: primary,
                          onChanged: (v) => setState(() => c.modRules[rule] = v)),
                    ]),
                  const Divider(),
                  row(Icons.block_outlined, 'الكلمات الممنوعة',
                      sub: c.modBannedWords.isEmpty ? 'لا توجد كلمات بعد' : c.modBannedWords.join('، '),
                      onTap: () => _addWord('إضافة كلمة ممنوعة', c.modBannedWords, 'الكلمة')),
                  row(Icons.link_rounded, 'الروابط المسموحة',
                      sub: c.modAllowedLinks.isEmpty ? 'لا توجد روابط مسموحة بعد' : c.modAllowedLinks.join('، '),
                      onTap: () => _addWord('إضافة رابط مسموح', c.modAllowedLinks, 'مثال: shadow.chat')),
                  row(Icons.receipt_long_outlined, 'سجل إجراءات المشرف الذكي',
                      sub: 'مراجعة كل حذف وتحذير وكتم', onTap: () {}),
                ],
              ]))),
        const SizedBox(height: 10),
        row(c.muted ? Icons.notifications_none_rounded : Icons.notifications_off_outlined,
            c.muted ? 'إلغاء الكتم' : 'كتم الإشعارات', onTap: () {
          setState(() => c.muted = !c.muted);
          toast(context, c.muted ? 'تم الكتم' : 'تم إلغاء الكتم');
        }),
        if (c.type == ChatType.direct && !c.ai) ...[
          row(Icons.call_outlined, 'مكالمة صوتية', onTap: () {}),
          row(Icons.videocam_outlined, 'مكالمة فيديو', onTap: () {}),
          row(Icons.block_outlined, c.blocked ? 'إلغاء الحظر' : 'حظر',
              color: c.blocked ? primary : Colors.redAccent, onTap: () {
            setState(() => c.blocked = !c.blocked);
            toast(context, c.blocked ? 'تم الحظر' : 'تم إلغاء الحظر');
          }),
          row(Icons.flag_outlined, 'إبلاغ', color: Colors.redAccent,
              onTap: () => reportSheet(context, c.name)),
        ],
        if (c.type != ChatType.direct) ...[
          row(Icons.flag_outlined, 'إبلاغ', color: Colors.redAccent,
              onTap: () => reportSheet(context, c.name)),
          row(c.joined ? Icons.exit_to_app_rounded : Icons.group_add_outlined,
              c.type == ChatType.channel
                  ? (c.joined ? 'إلغاء الاشتراك' : 'اشتراك')
                  : (c.joined ? 'مغادرة المجموعة' : 'انضمام إلى المجموعة'),
              color: c.joined ? Colors.redAccent : primary, onTap: () {
            setState(() => c.joined = !c.joined);
            toast(context, c.joined ? 'تم الانضمام' : 'تمت المغادرة');
          }),
        ],
      ])),
    ]));
  }
}

class MediaResult {
  final String label;
  final IconData icon;
  final bool withSound;
  final int seconds;
  const MediaResult(this.label, this.icon, {this.withSound = false, this.seconds = 0});
}

class MediaEditor extends StatefulWidget {
  final String kind;
  const MediaEditor({super.key, required this.kind});
  @override
  State<MediaEditor> createState() => _MediaEditorState();
}
class _MediaEditorState extends State<MediaEditor> {
  final caption = TextEditingController();
  double brightness = 0.5, contrast = 0.5, saturation = 0.5, rotation = 0;
  bool withSound = false;
  int seconds = 8;
  String filter = 'طبيعي', tool = 'فلاتر';
  final points = <Offset>[];
  Widget _slider(String label, double value, ValueChanged<double> onChanged) => Row(children: [
        SizedBox(width: 70, child: Text(label, style: TextStyle(color: context.fg, fontSize: 13))),
        Expanded(child: Slider(value: value, activeColor: primary, onChanged: onChanged)),
      ]);
  @override
  Widget build(BuildContext context) {
    final isSticker = widget.kind == 'ملصق';
    return Scaffold(body: Stack(children: [
      const Positioned.fill(child: Bg()),
      SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(children: [
          Row(children: [
            IconButton(onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.arrow_back_rounded, color: context.fg)),
            Text('محرر ${widget.kind}',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg)),
            const Spacer(),
            IconButton(onPressed: () => setState(() => rotation += pi / 2),
                icon: Icon(Icons.rotate_right_rounded, color: context.sub)),
            IconButton(onPressed: () => toast(context, 'تم القص'),
                icon: Icon(Icons.crop_rounded, color: context.sub)),
          ]),
          const SizedBox(height: 16),
          GestureDetector(
            onPanUpdate: tool == 'رسم' ? (d) => setState(() => points.add(d.localPosition)) : null,
            child: Transform.rotate(angle: rotation, child: Container(
              height: 300, width: double.infinity,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft,
                    colors: [Color.lerp(const Color(0xFF232B52), Colors.white, brightness * 0.35) ?? primary, accentSoft])),
              child: Stack(children: [
                Center(child: Icon(widget.kind == 'فيديو' ? Icons.play_circle_outline_rounded
                    : widget.kind == 'ملصق' ? Icons.emoji_emotions_outlined : Icons.image_outlined,
                    color: Colors.white70, size: 72)),
                CustomPaint(size: const Size(double.infinity, 300),
                    painter: _DrawPainter(points, primary)),
              ]),
            )),
          ),
          const SizedBox(height: 14),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            for (final t in [('فلاتر', Icons.auto_fix_high_outlined), ('ضبط', Icons.tune_rounded),
                ('رسم', Icons.draw_outlined), ('كتابة', Icons.text_fields_rounded)])
              GestureDetector(onTap: () => setState(() => tool = t.$1),
                child: Column(children: [
                  modernIcon(t.$2, size: 46, color: tool == t.$1 ? primary : context.sub),
                  const SizedBox(height: 4),
                  Text(t.$1, style: TextStyle(fontSize: 11,
                      color: tool == t.$1 ? primary : context.sub)),
                ])),
          ]),
          const SizedBox(height: 14),
          if (tool == 'فلاتر')
            Wrap(spacing: 8, children: [
              for (final f in ['طبيعي', 'دافئ', 'بارد', 'أبيض وأسود', 'قديم', 'لامع'])
                GestureDetector(onTap: () => setState(() => filter = f),
                  child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: filter == f ? LinearGradient(colors: [primary, accentSoft]) : null,
                      color: filter == f ? null : context.fill,
                      borderRadius: BorderRadius.circular(16)),
                    child: Text(f, style: TextStyle(fontSize: 12,
                        color: filter == f ? Colors.white : context.fg)))),
            ]),
          if (tool == 'ضبط') ...[
            _slider('السطوع', brightness, (v) => setState(() => brightness = v)),
            _slider('التباين', contrast, (v) => setState(() => contrast = v)),
            _slider('التشبع', saturation, (v) => setState(() => saturation = v)),
          ],
          if (tool == 'رسم')
            Row(children: [
              Expanded(child: Text('ارسم بإصبعك على الصورة',
                  style: TextStyle(color: context.sub, fontSize: 13))),
              TextButton(onPressed: () => setState(points.clear),
                  child: Text('مسح الرسم', style: TextStyle(color: primary))),
            ]),
          if (isSticker) ...[
            Row(children: [
              Expanded(child: Text('ملصق بصوت', style: TextStyle(color: context.fg))),
              Switch(value: withSound, activeThumbColor: primary,
                  onChanged: (v) => setState(() => withSound = v))]),
            Row(children: [
              Expanded(child: Text('المدة بالثواني', style: TextStyle(color: context.fg))),
              IconButton(onPressed: () => setState(() => seconds = max(1, seconds - 1)),
                  icon: Icon(Icons.remove_circle_outline_rounded, color: context.sub)),
              Text('$seconds', style: TextStyle(color: context.fg, fontWeight: FontWeight.bold)),
              IconButton(onPressed: () => setState(() => seconds = min(15, seconds + 1)),
                  icon: Icon(Icons.add_circle_outline_rounded, color: context.sub)),
            ]),
          ],
          const SizedBox(height: 12),
          TextField(controller: caption, style: TextStyle(color: context.fg),
              decoration: fieldDec(context, 'تعليق', icon: Icons.notes_outlined)),
          const SizedBox(height: 20),
          primaryButton(isSticker ? 'حفظ الملصق' : 'إرسال', () {
            Navigator.pop(context, MediaResult(
              caption.text.trim().isEmpty ? widget.kind : caption.text.trim(),
              widget.kind == 'فيديو' ? Icons.play_circle_outline_rounded
                  : widget.kind == 'ملصق' ? Icons.emoji_emotions_outlined : Icons.image_outlined,
              withSound: withSound, seconds: isSticker ? seconds : 0));
          }),
          const SizedBox(height: 30),
        ]))),
    ]));
  }
}

class _DrawPainter extends CustomPainter {
  final List<Offset> points;
  final Color color;
  _DrawPainter(this.points, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color..strokeWidth = 4..strokeCap = StrokeCap.round;
    for (var i = 0; i < points.length - 1; i++) {
      if ((points[i] - points[i + 1]).distance < 60) {
        canvas.drawLine(points[i], points[i + 1], p);
      }
    }
  }
  @override
  bool shouldRepaint(_DrawPainter o) => o.points.length != points.length;
}

class StickerItem {
  final String label;
  final IconData icon;
  final bool withSound;
  final int seconds;
  const StickerItem(this.label, this.icon, {this.withSound = false, this.seconds = 0});
}

class Msg {
  final String text;
  final bool mine, sticker, system, voice;
  final String time;
  final IconData? icon;
  final int voiceSeconds;
  final bool stickerWithSound;
  String? reaction;
  Msg(this.text, this.mine, this.time, {this.sticker = false, this.system = false,
      this.voice = false, this.icon, this.voiceSeconds = 0, this.stickerWithSound = false});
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
    'أيدٍ': '👍 👎 👏 🙏 💪 🤝 ✌️ 🤞 🫶 👌 🤌 👋 🤙 👈 👉 👆 👇 ✋ 🖐️ 🤟 🤘 👊 ✊',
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
        ? [Msg('أهلًا بك، أنا KIRA AI. اسألني أي شيء، أو اطلب تلخيصًا أو ترجمة أو كتابة رسالة.', false, 'الآن')]
        : widget.item.type == ChatType.channel
            ? [Msg('مرحبًا بكم في ${widget.item.name}', false, '08:30'),
               Msg('سننشر هنا كل جديد أولًا بأول', false, '08:31')]
            : widget.item.type == ChatType.group
                ? [Msg('انضم محمود إلى المجموعة', false, '', system: true),
                   Msg('محمود: نلتقي غدًا', false, '09:10'),
                   Msg('سارة: اتفقنا، الساعة الخامسة', false, '09:12'),
                   Msg('تمام، سأكون هناك', true, '09:13'),
                   Msg('غادر كريم المجموعة', false, '', system: true),
                   Msg('حذف المشرف رسالة', false, '', system: true)]
                : [Msg('مرحبًا، كيف حالك؟', false, '10:20'),
                   Msg('بخير الحمد لله، وأنت؟', true, '10:22'),
                   Msg(widget.item.last, false, widget.item.time)];
    input.addListener(() => setState(() {}));
  }
  @override
  void dispose() { recordTimer?.cancel(); super.dispose(); }

  String? smartModCheck(String text) {
    final c = widget.item;
    if (!c.smartMod || c.type != ChatType.group) return null;
    final hasLink = RegExp(r'(https?://|www\.|\.com|\.net|\.chat)').hasMatch(text);
    if (hasLink && c.modRules['حذف الروابط'] == true &&
        !c.modAllowedLinks.any((l) => text.contains(l))) {
      return 'حذف المشرف الذكي رسالة فيها رابط، العقوبة: ${c.modPenalty['حذف الروابط']}';
    }
    for (final w in c.modBannedWords) {
      if (text.contains(w) && c.modRules['منع كلمات يحددها المشرف'] == true) {
        return 'حذف المشرف الذكي رسالة فيها كلمة ممنوعة، العقوبة: ${c.modPenalty['منع كلمات يحددها المشرف']}';
      }
    }
    return null;
  }

  void send() {
    final text = input.text.trim();
    if (text.isEmpty) return;
    final blocked = smartModCheck(text);
    setState(() {
      if (blocked != null) {
        messages.add(Msg(blocked, false, '', system: true));
      } else {
        messages.add(Msg(replyingTo == null ? text
            : 'ردًا على: ${replyingTo!.text}\n$text', true, 'الآن'));
        widget.item.last = text;
        widget.item.time = 'الآن';
      }
      input.clear();
      replyingTo = null;
    });
    if (widget.item.ai && blocked == null) {
      Timer(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => messages.add(
            Msg('فهمت عليك. هذا رد تجريبي من KIRA AI حتى نربط النموذج الحقيقي.', false, 'الآن')));
      });
    }
  }

  void summarize() {
    final recent = messages.where((m) => !m.system).take(20).map((m) => m.text).join('، ');
    setState(() => messages.add(Msg('ملخص المحادثة: $recent', false, 'الآن')));
  }
  void sendSticker(StickerItem s) => setState(() {
        messages.add(Msg(s.label, true, 'الآن', sticker: true,
            icon: s.icon, stickerWithSound: s.withSound));
        showPanel = false;
      });
  void addMedia(MediaResult r) => setState(() => messages.add(
      Msg(r.label, true, 'الآن', sticker: true, icon: r.icon, stickerWithSound: r.withSound)));
  void startRecording() {
    setState(() { recording = true; recordSeconds = 0; });
    recordTimer = Timer.periodic(const Duration(seconds: 1),
        (_) => setState(() => recordSeconds++));
  }
  void stopRecording(bool sendIt) {
    recordTimer?.cancel();
    final secs = recordSeconds;
    setState(() => recording = false);
    if (sendIt && secs > 0) {
      setState(() => messages.add(
          Msg('رسالة صوتية', true, 'الآن', voice: true, voiceSeconds: secs)));
    }
  }
  Future<void> createSticker() async {
    final result = await Navigator.of(context).push<MediaResult>(
        MaterialPageRoute(builder: (_) => const MediaEditor(kind: 'ملصق')));
    if (result != null) {
      setState(() => myStickers.insert(0, StickerItem(result.label, result.icon,
          withSound: result.withSound, seconds: result.seconds)));
      toast(context, 'تم حفظ الملصق');
    }
  }

  Widget _optionTile(IconData icon, String title, VoidCallback onTap, {Color? color}) =>
      ListTile(
        leading: modernIcon(icon, size: 34, color: color),
        title: Text(title, style: TextStyle(color: color ?? context.fg)),
        onTap: onTap);

  void messageOptions(Msg m) {
    showModalBottomSheet(context: context, backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (_) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(height: 14),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (final r in ['❤️', '😂', '🔥', '👍', '😮', '😢'])
            GestureDetector(onTap: () { setState(() => m.reaction = r); Navigator.pop(context); },
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(r, style: const TextStyle(fontSize: 28)))),
        ]),
        const SizedBox(height: 10),
        _optionTile(Icons.reply_rounded, 'رد',
            () { setState(() => replyingTo = m); Navigator.pop(context); }),
        _optionTile(Icons.push_pin_outlined, 'تثبيت الرسالة',
            () { setState(() => pinnedMessage = m); Navigator.pop(context); }),
        _optionTile(Icons.copy_outlined, 'نسخ', () {
          Clipboard.setData(ClipboardData(text: m.text));
          Navigator.pop(context); toast(context, 'تم النسخ');
        }),
        _optionTile(Icons.bookmark_border_rounded, 'حفظ الرسالة', () {
          Navigator.pop(context); toast(context, 'تم حفظ الرسالة');
        }),
        _optionTile(Icons.forward_rounded, 'إعادة توجيه', () {
          Navigator.pop(context);
          showModalBottomSheet(context: context, backgroundColor: context.card,
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
            builder: (_) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
              const SizedBox(height: 16),
              Text('إعادة توجيه إلى', style: TextStyle(fontSize: 17,
                  fontWeight: FontWeight.bold, color: context.fg)),
              const SizedBox(height: 8),
              for (final name in ['محمود علي', 'سارة أحمد', 'أصدقاء الجامعة', 'كريم سامي'])
                ListTile(
                  leading: roundAvatar(context, size: 42, child: Text(initialOf(name),
                      style: TextStyle(color: primary, fontWeight: FontWeight.bold))),
                  title: Text(name, style: TextStyle(color: context.fg)),
                  onTap: () { Navigator.pop(context);
                    toast(context, 'تمت إعادة التوجيه إلى $name'); },
                ),
              const SizedBox(height: 12),
            ])));
        }),
        if (m.mine) ...[
          _optionTile(Icons.delete_outline_rounded, 'حذف عندي', () {
            setState(() => messages.remove(m)); Navigator.pop(context);
          }, color: Colors.redAccent),
          _optionTile(Icons.delete_forever_outlined, 'حذف عند الكل', () {
            setState(() {
              final i = messages.indexOf(m);
              messages[i] = Msg('حذفت هذه الرسالة', true, m.time, system: true);
            });
            Navigator.pop(context);
          }, color: Colors.redAccent),
        ],
        const SizedBox(height: 12),
      ])));
  }

  Future<void> attach() async {
    if (!mediaPermission) {
      final allowed = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
        backgroundColor: context.card,
        title: Text('السماح بالوصول إلى الوسائط', style: TextStyle(color: context.fg)),
        content: Text('يحتاج التطبيق إلى إذنك لاختيار الصور والفيديو من جهازك.',
            style: TextStyle(color: context.sub)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: Text('رفض', style: TextStyle(color: context.sub))),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: Text('سماح', style: TextStyle(color: primary))),
        ]));
      if (allowed != true) return;
      mediaPermission = true;
    }
    if (!mounted) return;
    showModalBottomSheet(context: context, backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (_) => SafeArea(child: Padding(padding: const EdgeInsets.all(20),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _attachOption(Icons.image_outlined, 'صورة', () => _editAndSend('صورة')),
          _attachOption(Icons.videocam_outlined, 'فيديو', () => _editAndSend('فيديو')),
          _attachOption(Icons.insert_drive_file_outlined, 'ملف', () {
            Navigator.pop(context);
            addMedia(const MediaResult('ملف', Icons.insert_drive_file_outlined));
          }),
          _attachOption(Icons.location_on_outlined, 'الموقع', () {
            Navigator.pop(context);
            addMedia(const MediaResult('الموقع', Icons.location_on_outlined));
          }),
        ]))));
  }
  Future<void> _editAndSend(String kind) async {
    Navigator.pop(context);
    final result = await Navigator.of(context)
        .push<MediaResult>(MaterialPageRoute(builder: (_) => MediaEditor(kind: kind)));
    if (result != null) addMedia(result);
  }
  Widget _attachOption(IconData icon, String label, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          modernIcon(icon, size: 54), const SizedBox(height: 6),
          Text(label, style: TextStyle(color: context.fg, fontSize: 12)),
        ]));

  void backgroundPicker() {
    showModalBottomSheet(context: context, backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (_) => SafeArea(child: Padding(padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('خلفية المحادثة', style: TextStyle(fontSize: 17,
              fontWeight: FontWeight.bold, color: context.fg)),
          const SizedBox(height: 16),
          Wrap(spacing: 12, runSpacing: 12, children: [
            for (var i = 0; i < chatBackgrounds.length; i++)
              GestureDetector(
                onTap: () { setState(() => widget.item.bgIndex = i); Navigator.pop(context); },
                child: Column(children: [
                  Container(width: 64, height: 64,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(18),
                      gradient: LinearGradient(colors: chatBackgrounds[i].$2),
                      border: Border.all(
                          color: widget.item.bgIndex == i ? primary : context.line,
                          width: widget.item.bgIndex == i ? 3 : 1)),
                    child: Icon(chatBackgrounds[i].$3, color: Colors.white70)),
                  const SizedBox(height: 4),
                  Text(chatBackgrounds[i].$1,
                      style: TextStyle(fontSize: 11, color: context.sub)),
                ])),
            GestureDetector(
              onTap: () { Navigator.pop(context); toast(context, 'اختر صورة من معرضك عند ربط الجهاز'); },
              child: Column(children: [
                Container(width: 64, height: 64,
                  decoration: BoxDecoration(color: context.fill,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: context.line)),
                  child: Icon(Icons.photo_library_outlined, color: primary)),
                const SizedBox(height: 4),
                Text('من المعرض', style: TextStyle(fontSize: 11, color: context.sub)),
              ])),
          ]),
        ]))));
  }

  Widget _bubble(Msg m) {
    if (m.system) {
      return Center(child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        decoration: BoxDecoration(color: context.fill, borderRadius: BorderRadius.circular(14)),
        child: Text(m.text, style: TextStyle(fontSize: 12, color: context.sub))));
    }
    return Align(
      alignment: m.mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: GestureDetector(onLongPress: () => messageOptions(m),
        child: Stack(clipBehavior: Clip.none, children: [
          Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.74),
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
            decoration: BoxDecoration(
              gradient: m.mine ? LinearGradient(colors: [primary, accentSoft]) : null,
              color: m.mine ? null : context.card,
              borderRadius: BorderRadius.only(
                  topRight: const Radius.circular(20), topLeft: const Radius.circular(20),
                  bottomRight: Radius.circular(m.mine ? 6 : 20),
                  bottomLeft: Radius.circular(m.mine ? 20 : 6)),
              border: Border.all(color: context.line)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (m.sticker && m.text.length > 2) ...[
                Icon(m.icon ?? Icons.image_outlined,
                    color: m.mine ? Colors.white70 : context.sub, size: 54),
                const SizedBox(height: 6),
              ],
              if (m.voice)
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.play_arrow_rounded,
                      color: m.mine ? Colors.white : primary, size: 28),
                  const SizedBox(width: 6),
                  for (final h in [10.0, 18.0, 26.0, 14.0, 22.0, 12.0, 20.0, 16.0])
                    Container(width: 3, height: h,
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        decoration: BoxDecoration(
                            color: m.mine ? Colors.white70 : context.sub,
                            borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 8),
                  Text('0:${m.voiceSeconds.toString().padLeft(2, '0')}',
                      style: TextStyle(color: m.mine ? Colors.white : context.fg, fontSize: 12)),
                ])
              else
                Text(m.text, style: TextStyle(
                    fontSize: m.sticker && m.text.length <= 2 ? 44 : 15,
                    color: m.mine ? Colors.white : context.fg)),
              if (m.stickerWithSound)
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.volume_up_outlined, size: 14,
                      color: m.mine ? Colors.white70 : context.sub),
                  const SizedBox(width: 4),
                  Text('بصوت', style: TextStyle(fontSize: 11,
                      color: m.mine ? Colors.white70 : context.sub)),
                ]),
              const SizedBox(height: 3),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Text(m.time, style: TextStyle(fontSize: 10,
                    color: m.mine ? Colors.white70 : context.sub)),
                if (m.mine) ...[const SizedBox(width: 4),
                  const Icon(Icons.done_all_rounded, size: 14, color: Colors.white70)],
              ]),
            ]),
          ),
          if (m.reaction != null)
            Positioned(bottom: -8, left: 18, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: context.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.line)),
              child: Text(m.reaction!, style: const TextStyle(fontSize: 13)))),
        ])),
    );
  }

  Widget _panel() => Container(height: 270,
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
        child: Column(children: [
          Row(children: [
            for (final entry in [(0, 'ملصقات'), (1, 'رموز تعبيرية')])
              Padding(padding: const EdgeInsets.only(left: 8), child: GestureDetector(
                onTap: () => setState(() => panelTab = entry.$1),
                child: AnimatedContainer(duration: const Duration(milliseconds: 240),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                  decoration: BoxDecoration(
                      gradient: panelTab == entry.$1
                          ? LinearGradient(colors: [primary, accentSoft]) : null,
                      color: panelTab == entry.$1 ? null : context.fill,
                      borderRadius: BorderRadius.circular(18)),
                  child: Text(entry.$2, style: TextStyle(fontSize: 13,
                      color: panelTab == entry.$1 ? Colors.white : context.sub))))),
            const Spacer(),
            if (panelTab == 0) TextButton.icon(onPressed: createSticker,
                icon: Icon(Icons.add_rounded, size: 18, color: primary),
                label: Text('ملصق جديد', style: TextStyle(color: primary, fontSize: 13))),
          ]),
          const SizedBox(height: 8),
          if (panelTab == 1) ...[
            SizedBox(height: 34, child: ListView.separated(
              scrollDirection: Axis.horizontal, itemCount: emojiCategories.keys.length,
              separatorBuilder: (_, __) => const SizedBox(width: 7),
              itemBuilder: (_, i) {
                final cat = emojiCategories.keys.elementAt(i), selected = emojiCategory == cat;
                return GestureDetector(onTap: () => setState(() => emojiCategory = cat),
                  child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                        color: selected ? primary.withValues(alpha: 0.18) : context.fill,
                        borderRadius: BorderRadius.circular(16)),
                    child: Text(cat, style: TextStyle(fontSize: 12,
                        color: selected ? primary : context.sub))));
              })),
            const SizedBox(height: 8),
          ],
          Expanded(child: panelTab == 0
              ? GridView.count(crossAxisCount: 4, children: [
                  for (final s in myStickers)
                    GestureDetector(onTap: () => sendSticker(s),
                      onLongPress: () {
                        setState(() => myStickers.remove(s));
                        toast(context, 'تم حذف الملصق');
                      },
                      child: Center(child: s.label.length <= 2
                          ? Text(s.label, style: const TextStyle(fontSize: 42))
                          : Container(width: 64, height: 64,
                              decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [primary, accentSoft]),
                                  borderRadius: BorderRadius.circular(16)),
                              child: Icon(s.icon, color: Colors.white70, size: 28)))),
                ])
              : GridView.count(crossAxisCount: 8, children: [
                  for (final e in (emojiCategories[emojiCategory] ?? '').split(' '))
                    GestureDetector(
                        onTap: () => setState(() => input.text = '${input.text}$e'),
                        child: Center(child: Text(e, style: const TextStyle(fontSize: 26)))),
                ])),
        ]));

  @override
  Widget build(BuildContext context) {
    final c = widget.item, pinned = pinnedMessage;
    final canWrite = c.type != ChatType.channel && c.joined && !c.blocked;
    return Scaffold(body: Stack(children: [
      Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: context.isDark ? chatBackgrounds[c.bgIndex].$2
                  : [context.bgTop, context.bg])))),
      SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(8, 8, 12, 4), child: Row(children: [
          IconButton(onPressed: () => Navigator.pop(context),
              icon: Icon(Icons.arrow_back_rounded, color: context.fg)),
          GestureDetector(
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => InfoScreen(item: c)))
                .then((_) => setState(() {})),
            child: Row(children: [
              Stack(clipBehavior: Clip.none, children: [
                roundAvatar(context, size: 44, child: Text(initialOf(c.name),
                    style: TextStyle(color: primary, fontWeight: FontWeight.bold))),
                if (c.online) Positioned(bottom: 0, left: 0, child: Container(width: 12, height: 12,
                    decoration: BoxDecoration(color: green, shape: BoxShape.circle,
                        border: Border.all(color: context.bg, width: 2)))),
              ]),
              const SizedBox(width: 10),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(c.name, style: TextStyle(fontSize: 16,
                      fontWeight: FontWeight.bold, color: context.fg)),
                  if (c.badgeKind != null) ...[const SizedBox(width: 5),
                    verifiedBadge(kind: c.badgeKind, size: 16)],
                ]),
                Text(c.ai ? 'مساعد ذكي'
                    : c.type == ChatType.direct
                        ? (c.online ? 'متصل الآن' : 'آخر ظهور قريبًا') : c.members,
                    style: TextStyle(fontSize: 12, color: context.sub)),
              ]),
            ])),
          const Spacer(),
          if (c.ai) IconButton(onPressed: summarize, tooltip: 'تلخيص المحادثة',
              icon: Icon(Icons.summarize_outlined, color: context.sub)),
          IconButton(onPressed: backgroundPicker, tooltip: 'خلفية المحادثة',
              icon: Icon(Icons.wallpaper_outlined, color: context.sub)),
          if (c.type == ChatType.direct && !c.ai) ...[
            IconButton(onPressed: () {}, icon: Icon(Icons.call_outlined, color: context.sub)),
            IconButton(onPressed: () {}, icon: Icon(Icons.videocam_outlined, color: context.sub)),
          ],
        ])),
        if (pinned != null)
          Container(margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: context.fill,
                borderRadius: BorderRadius.circular(14), border: Border.all(color: context.line)),
            child: Row(children: [
              Icon(Icons.push_pin_rounded, size: 16, color: primary), const SizedBox(width: 8),
              Expanded(child: Text(pinned.text, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.fg, fontSize: 13))),
              GestureDetector(onTap: () => setState(() => pinnedMessage = null),
                  child: Icon(Icons.close_rounded, size: 16, color: context.sub)),
            ])),
        Expanded(child: ListView.builder(padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: messages.length, itemBuilder: (_, i) => _bubble(messages[i]))),
        if (replyingTo != null)
          Container(margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: context.fill,
                borderRadius: BorderRadius.circular(14), border: Border.all(color: context.line)),
            child: Row(children: [
              Icon(Icons.reply_rounded, size: 16, color: primary), const SizedBox(width: 8),
              Expanded(child: Text(replyingTo!.text, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.fg, fontSize: 13))),
              GestureDetector(onTap: () => setState(() => replyingTo = null),
                  child: Icon(Icons.close_rounded, size: 16, color: context.sub)),
            ])),
        if (!canWrite)
          Padding(padding: const EdgeInsets.all(16), child: Text(
              c.blocked ? 'لقد حظرت هذا المستخدم'
                  : c.type == ChatType.channel
                      ? 'المشرفون فقط يستطيعون النشر في القناة'
                      : 'انضم أولًا لتستطيع الكتابة',
              style: TextStyle(color: context.sub)))
        else
          Padding(padding: const EdgeInsets.fromLTRB(10, 6, 10, 10), child: Row(children: [
            IconButton(onPressed: () => setState(() => showPanel = !showPanel),
                icon: Icon(showPanel ? Icons.keyboard_outlined
                    : Icons.emoji_emotions_outlined, color: context.sub)),
            Expanded(child: TextField(controller: input, style: TextStyle(color: context.fg),
              decoration: fieldDec(context,
                  recording ? 'جارٍ التسجيل... $recordSeconds ثانية' : 'اكتب رسالة')
                  .copyWith(suffixIcon: IconButton(onPressed: attach,
                      icon: Icon(Icons.attach_file_rounded, color: context.sub))),
              onSubmitted: (_) => send())),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: input.text.trim().isEmpty
                  ? (recording ? () => stopRecording(true) : startRecording) : send,
              onLongPress: recording ? () => stopRecording(false) : null,
              child: Container(width: 52, height: 52,
                decoration: BoxDecoration(shape: BoxShape.circle,
                    gradient: LinearGradient(colors: recording
                        ? [Colors.redAccent, Colors.red] : [primary, accentSoft])),
                child: Icon(input.text.trim().isEmpty
                    ? (recording ? Icons.stop_rounded : Icons.mic_none_rounded)
                    : Icons.send_rounded, color: Colors.white))),
          ])),
        if (showPanel) _panel(),
      ])),
    ]));
  }
}
class SimplePage extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const SimplePage({super.key, required this.title, required this.children});
  @override
  Widget build(BuildContext context) => Scaffold(body: Stack(children: [
        const Positioned.fill(child: Bg()),
        SafeArea(child: ListView(padding: const EdgeInsets.only(bottom: 30), children: [
          Row(children: [
            IconButton(onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.arrow_back_rounded, color: context.fg)),
            Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.fg)),
          ]),
          const SizedBox(height: 10),
          ...children,
        ])),
      ]));
}

Widget pageTile(BuildContext context, IconData icon, String title,
        {String? sub, Widget? trailing, VoidCallback? onTap}) =>
    Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: context.fill, borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.line)),
      child: ListTile(
        leading: modernIcon(icon, size: 36),
        title: Text(title, style: TextStyle(color: context.fg)),
        subtitle: sub == null ? null : Text(sub, style: TextStyle(color: context.sub, fontSize: 12)),
        trailing: trailing,
        onTap: onTap,
      ),
    );

class BlockedScreen extends StatefulWidget {
  const BlockedScreen({super.key});
  @override
  State<BlockedScreen> createState() => _BlockedState();
}
class _BlockedState extends State<BlockedScreen> {
  final blocked = [
    ChatItem('رقم غير معروف', '', '', slug: 'unknown', phone: '+20 111 222 3333'),
    ChatItem('حساب مزعج', '', '', slug: 'spam_acc', phone: '+20 122 333 4444'),
  ];
  @override
  Widget build(BuildContext context) => SimplePage(title: 'المحظورون', children: [
        if (blocked.isEmpty)
          Padding(padding: const EdgeInsets.all(30),
              child: Text('لا يوجد محظورون', textAlign: TextAlign.center,
                  style: TextStyle(color: context.sub))),
        for (final c in blocked)
          pageTile(context, Icons.block_outlined, c.name, sub: '@${c.slug}  ${c.phone}',
              trailing: TextButton(
                onPressed: () {
                  setState(() => blocked.remove(c));
                  toast(context, 'تم إلغاء حظر ${c.name}');
                },
                child: Text('إلغاء الحظر', style: TextStyle(color: primary)),
              )),
        Padding(padding: const EdgeInsets.all(16),
            child: Text('الحظر على هذا الحساب فقط، ولا يؤثر في حسابك الثاني.',
                style: TextStyle(color: context.sub, fontSize: 12))),
      ]);
}

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final saved = [
      ('محمود علي', 'نلتقي غدًا الساعة الخامسة', '09:10'),
      ('أصدقاء الجامعة', 'رابط المحاضرة هنا', 'أمس'),
      ('سارة أحمد', 'هذه الصورة مهمة', 'الاثنين'),
    ];
    return SimplePage(title: 'الرسائل المحفوظة', children: [
      for (final m in saved)
        pageTile(context, Icons.bookmark_outlined, m.$2, sub: '${m.$1} • ${m.$3}',
            trailing: Icon(Icons.chevron_left_rounded, color: context.sub), onTap: () {}),
    ]);
  }
}

class StorageScreen extends StatefulWidget {
  const StorageScreen({super.key});
  @override
  State<StorageScreen> createState() => _StorageState();
}
class _StorageState extends State<StorageScreen> {
  bool autoDownload = true, wifiOnly = true;
  @override
  Widget build(BuildContext context) => SimplePage(title: 'التخزين والبيانات', children: [
        pageTile(context, Icons.storage_outlined, 'المساحة المستخدمة', sub: '248 ميجابايت من 2 جيجابايت'),
        pageTile(context, Icons.image_outlined, 'الصور', sub: '120 ميجابايت'),
        pageTile(context, Icons.videocam_outlined, 'الفيديو', sub: '96 ميجابايت'),
        pageTile(context, Icons.insert_drive_file_outlined, 'الملفات', sub: '32 ميجابايت'),
        pageTile(context, Icons.download_outlined, 'تنزيل الوسائط تلقائيًا',
            trailing: Switch(value: autoDownload, activeThumbColor: primary,
                onChanged: (v) => setState(() => autoDownload = v))),
        pageTile(context, Icons.wifi_outlined, 'التنزيل على الواي فاي فقط',
            trailing: Switch(value: wifiOnly, activeThumbColor: primary,
                onChanged: (v) => setState(() => wifiOnly = v))),
        Padding(padding: const EdgeInsets.all(16),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  side: const BorderSide(color: Colors.redAccent)),
              onPressed: () => toast(context, 'تم مسح الذاكرة المؤقتة'),
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
              label: const Text('مسح الذاكرة المؤقتة', style: TextStyle(color: Colors.redAccent)),
            )),
      ]);
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final faqs = [
      ('كيف أغير اسم المستخدم؟', 'من تعديل الملف الشخصي، بشرط أن يكون الاسم الجديد غير مستخدم.'),
      ('كيف يعمل المشرف الذكي؟', 'من معلومات المجموعة، أنت تحدد القواعد وعقوبة كل مخالفة.'),
      ('كيف ألغي رابطي الخاص؟', 'من الإعدادات، أوقف مفتاح الرابط أو أنشئ رابطًا جديدًا.'),
      ('ماذا يحدث عند حذف الحساب؟', 'تبدأ فترة سماح 30 يومًا، ولو دخلت خلالها يلغى الحذف.'),
      ('هل البريميوم يلغي المجاني؟', 'لا، الأساسيات مجانية للجميع والبريميوم يضيف فوقها.'),
    ];
    return SimplePage(title: 'المساعدة', children: [
      for (final f in faqs)
        Container(margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(color: context.fill, borderRadius: BorderRadius.circular(18),
              border: Border.all(color: context.line)),
          child: ExpansionTile(
            leading: modernIcon(Icons.help_outline_rounded, size: 36),
            title: Text(f.$1, style: TextStyle(color: context.fg, fontSize: 14)),
            children: [
              Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Align(alignment: AlignmentDirectional.centerStart,
                      child: Text(f.$2, style: TextStyle(color: context.sub, fontSize: 13)))),
            ],
          )),
      const SizedBox(height: 14),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
          child: primaryButton('مراسلة الدعم',
              () => toast(context, 'سيصلك رد الدعم في محادثة هنا'))),
    ]);
  }
}

void deleteAccountSheet(BuildContext context) {
  final pass = TextEditingController();
  showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: context.card,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
    builder: (_) => Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 44),
        const SizedBox(height: 12),
        Text('حذف الحساب', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: context.fg)),
        const SizedBox(height: 8),
        Text('سيبدأ الحذف بعد 30 يومًا. لو سجلت الدخول خلال هذه الفترة سيلغى الحذف ويعود حسابك كما هو.',
            textAlign: TextAlign.center, style: TextStyle(color: context.sub, fontSize: 13)),
        const SizedBox(height: 16),
        TextField(controller: pass, obscureText: true, style: TextStyle(color: context.fg),
            decoration: fieldDec(context, 'أدخل كلمة السر للتأكيد', icon: Icons.lock_outline_rounded)),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, height: 52, child: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
          onPressed: () {
            if (pass.text.length < 6) return toast(context, 'أدخل كلمة السر');
            Navigator.pop(context);
            toast(context, 'بدأت فترة السماح، سيحذف الحساب بعد 30 يومًا');
          },
          child: const Text('تأكيد حذف الحساب', style: TextStyle(fontWeight: FontWeight.bold)))),
        TextButton(onPressed: () => Navigator.pop(context),
            child: Text('إلغاء', style: TextStyle(color: context.sub))),
      ])));
}

class SecondAccountScreen extends StatefulWidget {
  const SecondAccountScreen({super.key});
  @override
  State<SecondAccountScreen> createState() => _SecondAccountState();
}
class _SecondAccountState extends State<SecondAccountScreen> {
  final name = TextEditingController(), user = TextEditingController(),
      phone = TextEditingController(), pass = TextEditingController();
  String country = '+20';
  @override
  Widget build(BuildContext context) => Scaffold(body: Stack(children: [
        const Positioned.fill(child: Bg()),
        SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(children: [
            Align(alignment: AlignmentDirectional.centerStart,
                child: IconButton(onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back_rounded, color: context.fg))),
            const SizedBox(height: 6),
            Text('إنشاء حساب ثانٍ', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: context.fg)),
            const SizedBox(height: 8),
            Text('حساب منفصل تمامًا برقم هاتف آخر، والحظر على حساب لا يؤثر في الثاني.',
                textAlign: TextAlign.center, style: TextStyle(color: context.sub, fontSize: 13)),
            const SizedBox(height: 24),
            TextField(controller: name, style: TextStyle(color: context.fg),
                decoration: fieldDec(context, 'الاسم', icon: Icons.person_outline_rounded)),
            const SizedBox(height: 12),
            UsernameField(controller: user),
            const SizedBox(height: 12),
            PhoneField(controller: phone, country: country,
                onCountry: (v) => setState(() => country = v)),
            const SizedBox(height: 12),
            TextField(controller: pass, obscureText: true, style: TextStyle(color: context.fg),
                decoration: fieldDec(context, 'كلمة السر', icon: Icons.lock_outline_rounded)),
            const SizedBox(height: 22),
            primaryButton('إنشاء الحساب الثاني', () {
              final u = user.text.trim().toLowerCase();
              if (name.text.trim().isEmpty) return toast(context, 'أدخل الاسم');
              if (!RegExp(r'^[a-z][a-z0-9_]{3,19}$').hasMatch(u)) {
                return toast(context, 'اسم المستخدم غير صحيح');
              }
              if (takenNames.contains(u)) return toast(context, 'هذا الاسم مستخدم');
              if (phone.text.trim().length < 8) return toast(context, 'أدخل رقم هاتف صحيحًا');
              if (pass.text.length < 6) return toast(context, 'كلمة السر 6 أحرف على الأقل');
              Navigator.pop(context);
              toast(context, 'تم إنشاء حسابك الثاني');
            }),
          ]))),
      ]));
}

class StoryViewersScreen extends StatelessWidget {
  const StoryViewersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final viewers = [('محمود علي', 'قبل 10 دقائق'), ('سارة أحمد', 'قبل ساعة'), ('نور الدين', 'قبل ساعتين')];
    return SimplePage(title: 'من شاهد حالتك', children: [
      for (final v in viewers)
        pageTile(context, Icons.visibility_outlined, v.$1, sub: v.$2),
      const SizedBox(height: 10),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('الحالة تظهر لمن سجلتهم عندك فقط، وتختفي بعد يوم واحد.',
              style: TextStyle(color: context.sub, fontSize: 12))),
    ]);
  }
}

class GalleryBackgroundScreen extends StatefulWidget {
  const GalleryBackgroundScreen({super.key});
  @override
  State<GalleryBackgroundScreen> createState() => _GalleryBgState();
}
class _GalleryBgState extends State<GalleryBackgroundScreen> {
  int selected = -1;
  double dim = 0.3, blur = 0.2;
  final photos = <(String, List<Color>, IconData)>[
    ('صورة 1', [Color(0xFF3B2A72), Color(0xFF17102E)], Icons.landscape_outlined),
    ('صورة 2', [Color(0xFF123A5C), Color(0xFF0A1B2E)], Icons.waves_outlined),
    ('صورة 3', [Color(0xFF6B2D4F), Color(0xFF24102A)], Icons.wb_twilight_outlined),
    ('صورة 4', [Color(0xFF173D2A), Color(0xFF0B1F16)], Icons.forest_outlined),
    ('صورة 5', [Color(0xFF5C4A2E), Color(0xFF2A2114)], Icons.terrain_outlined),
    ('صورة 6', [Color(0xFF232B52), Color(0xFF0E0B1A)], Icons.nightlight_outlined),
  ];
  @override
  Widget build(BuildContext context) => SimplePage(title: 'خلفية من المعرض', children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('اختر صورة من معرضك، واضبط تعتيمها حتى تبقى الرسائل واضحة.',
                style: TextStyle(color: context.sub, fontSize: 13))),
        const SizedBox(height: 14),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
          child: GridView.count(crossAxisCount: 3, shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10, crossAxisSpacing: 10,
            children: [
              for (var i = 0; i < photos.length; i++)
                GestureDetector(onTap: () => setState(() => selected = i),
                  child: Container(
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(18),
                      gradient: LinearGradient(colors: photos[i].$2),
                      border: Border.all(color: selected == i ? primary : context.line,
                          width: selected == i ? 3 : 1)),
                    child: Icon(photos[i].$3, color: Colors.white70, size: 34))),
            ])),
        const SizedBox(height: 18),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Column(children: [
          Row(children: [
            SizedBox(width: 80, child: Text('التعتيم', style: TextStyle(color: context.fg, fontSize: 13))),
            Expanded(child: Slider(value: dim, activeColor: primary,
                onChanged: (v) => setState(() => dim = v))),
          ]),
          Row(children: [
            SizedBox(width: 80, child: Text('التمويه', style: TextStyle(color: context.fg, fontSize: 13))),
            Expanded(child: Slider(value: blur, activeColor: primary,
                onChanged: (v) => setState(() => blur = v))),
          ]),
          const SizedBox(height: 12),
          primaryButton('تعيين الخلفية', () {
            if (selected < 0) return toast(context, 'اختر صورة أولًا');
            Navigator.pop(context);
            toast(context, 'تم تعيين الخلفية');
          }),
        ])),
      ]);
}

class VideoStickerScreen extends StatefulWidget {
  const VideoStickerScreen({super.key});
  @override
  State<VideoStickerScreen> createState() => _VideoStickerState();
}
class _VideoStickerState extends State<VideoStickerScreen> {
  double start = 0, length = 8;
  bool withSound = true;
  @override
  Widget build(BuildContext context) => SimplePage(title: 'ملصق من فيديو', children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Column(children: [
          Container(height: 260, width: double.infinity,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(colors: [primary, accentSoft, const Color(0xFF0C0A16)])),
            child: const Icon(Icons.play_circle_outline_rounded, color: Colors.white70, size: 72)),
          const SizedBox(height: 18),
          Row(children: [
            SizedBox(width: 90, child: Text('بداية المقطع', style: TextStyle(color: context.fg, fontSize: 13))),
            Expanded(child: Slider(value: start, max: 60, activeColor: primary,
                onChanged: (v) => setState(() => start = v))),
            Text('${start.round()} ث', style: TextStyle(color: context.sub, fontSize: 12)),
          ]),
          Row(children: [
            SizedBox(width: 90, child: Text('طول الملصق', style: TextStyle(color: context.fg, fontSize: 13))),
            Expanded(child: Slider(value: length, min: 1, max: 15, divisions: 14, activeColor: primary,
                onChanged: (v) => setState(() => length = v))),
            Text('${length.round()} ث', style: TextStyle(color: context.sub, fontSize: 12)),
          ]),
          Row(children: [
            Expanded(child: Text('ملصق بصوت', style: TextStyle(color: context.fg))),
            Switch(value: withSound, activeThumbColor: primary,
                onChanged: (v) => setState(() => withSound = v)),
          ]),
          const SizedBox(height: 8),
          Text('أقصى طول للملصق 15 ثانية، وزر الصوت يظهر خارج الملصق.',
              style: TextStyle(color: context.sub, fontSize: 12)),
          const SizedBox(height: 16),
          primaryButton('حفظ الملصق', () {
            Navigator.pop(context, MediaResult('ملصق فيديو', Icons.play_circle_outline_rounded,
                withSound: withSound, seconds: length.round()));
          }),
        ])),
      ]);
}

class ShadowModeScreen extends StatefulWidget {
  const ShadowModeScreen({super.key});
  @override
  State<ShadowModeScreen> createState() => _ShadowModeState();
}
class _ShadowModeState extends State<ShadowModeScreen> {
  bool shadow = false, lockChat = false, summary = true;
  @override
  Widget build(BuildContext context) => SimplePage(title: 'KIRA AI', children: [
        pageTile(context, Icons.dark_mode_outlined, 'وضع الظل',
            sub: 'يخفي اسمك وصورتك مؤقتًا في المحادثات الجديدة',
            trailing: Switch(value: shadow, activeThumbColor: primary,
                onChanged: (v) => setState(() => shadow = v))),
        pageTile(context, Icons.lock_outline_rounded, 'قفل المحادثة',
            sub: 'لا تفتح المحادثة إلا برقمك السري',
            trailing: Switch(value: lockChat, activeThumbColor: primary,
                onChanged: (v) => setState(() => lockChat = v))),
        pageTile(context, Icons.summarize_outlined, 'ملخص ما فاتك',
            sub: 'يلخص الرسائل التي وصلت وأنت غير متصل',
            trailing: Switch(value: summary, activeThumbColor: primary,
                onChanged: (v) => setState(() => summary = v))),
        pageTile(context, Icons.translate_outlined, 'ترجمة الرسائل',
            sub: 'ترجمة فورية داخل المحادثة', onTap: () {}),
        pageTile(context, Icons.edit_note_outlined, 'كتابة رسالة بمساعدة الذكاء',
            sub: 'اقتراح صياغة قبل الإرسال', onTap: () {}),
      ]);
}

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});
  @override
  State<AdminPanelScreen> createState() => _AdminPanelState();
}
class _AdminPanelState extends State<AdminPanelScreen> {
  final reports = [
    ('حساب مزعج', 'رسائل مزعجة متكررة', 'قبل ساعة'),
    ('قناة أخبار وهمية', 'انتحال شخصية', 'قبل 3 ساعات'),
    ('مجموعة بيع', 'احتيال', 'أمس'),
  ];
  @override
  Widget build(BuildContext context) => SimplePage(title: 'لوحة تحكم الإدارة', children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('اسم المبلّغ لا يظهر هنا أبدًا.',
                style: TextStyle(color: context.sub, fontSize: 12))),
        const SizedBox(height: 10),
        for (final r in reports)
          Container(margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: context.fill, borderRadius: BorderRadius.circular(18),
                border: Border.all(color: context.line)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.$1, style: TextStyle(fontWeight: FontWeight.bold, color: context.fg)),
              Text('${r.$2} • ${r.$3}', style: TextStyle(color: context.sub, fontSize: 12)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, children: [
                for (final action in ['تقييد', 'حظر يوم', 'حظر أسبوع', 'حظر شهر', 'حظر دائم', 'تجاهل'])
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        side: BorderSide(color: context.line)),
                    onPressed: () => toast(context, 'تم تنفيذ: $action على ${r.$1}'),
                    child: Text(action, style: TextStyle(color: context.fg, fontSize: 12))),
              ]),
            ])),
      ]);
}
