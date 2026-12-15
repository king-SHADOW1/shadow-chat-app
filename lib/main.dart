import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const ShadowApp());

const bg = Color(0xFF101E2C);
const panel = Color(0xFF182C3F);
const blue = Color(0xFF4A90B8);
const deepBlue = Color(0xFF2E6B8F);
const green = Color(0xFF5FA87A);

String initialOf(String n) => n.trim().isEmpty ? '؟' : n.trim().characters.first;

String randomCode() {
  const chars = 'abcdefghjkmnpqrstuvwxyzABCDEFGHJKMNPQRSTUVWXYZ23456789';
  final r = Random.secure();
  return List.generate(8, (_) => chars[r.nextInt(chars.length)]).join();
}

class ShadowApp extends StatelessWidget {
  const ShadowApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'SHADOW CHAT',
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: bg,
          colorScheme: const ColorScheme.dark(primary: blue, surface: panel),
        ),
        builder: (context, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child ?? const SizedBox()),
        home: const SplashScreen(),
      );
}

class Bg extends StatelessWidget {
  const Bg({super.key});
  @override
  Widget build(BuildContext context) => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A3049), Color(0xFF142639), Color(0xFF101E2C)],
          ),
        ),
        child: SizedBox.expand(),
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
          color: Colors.white.withValues(alpha: 0.045),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: child,
      );
}

void toast(BuildContext context, String message) {
  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return;
  final bottom = MediaQuery.of(context).viewInsets.bottom + 26;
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
                  color: deepBlue.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: blue.withValues(alpha: 0.5)),
                ),
                child: Row(children: [
                  const Icon(Icons.info_outline_rounded, color: blue, size: 20),
                  const SizedBox(width: 10),
                  Expanded(child: Text(message, style: const TextStyle(fontSize: 14))),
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
      width: double.infinity, height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(27),
          gradient: const LinearGradient(colors: [Color(0xFF5B9DC4), deepBlue]),
        ),
        child: TextButton(
          onPressed: onTap,
          child: Text(text,
              style: const TextStyle(
                  color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
        ),
      ),
    );

Widget ghostButton(String text, VoidCallback onTap) => SizedBox(
      width: double.infinity, height: 54,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
          side: BorderSide(color: blue.withValues(alpha: 0.45)),
          backgroundColor: Colors.white.withValues(alpha: 0.03),
        ),
        onPressed: onTap,
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 15)),
      ),
    );

InputDecoration fieldDec(String hint, {IconData? icon}) => InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white38),
      prefixIcon: icon == null ? null : Icon(icon, color: Colors.white54, size: 21),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.045),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(27),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.10))),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(27),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.10))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(27),
          borderSide: const BorderSide(color: blue)),
    );

Widget modernAvatar({required Widget child, double size = 44}) => Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(size * 0.34),
        border: Border.all(color: blue.withValues(alpha: 0.35)),
      ),
      alignment: Alignment.center,
      child: child,
    );

class PlaneLogo extends StatelessWidget {
  final double progress;
  final double appear;
  final double size;
  const PlaneLogo({super.key, this.progress = 0.15, this.appear = 1, required this.size});
  @override
  Widget build(BuildContext context) => SizedBox(
      width: size, height: size, child: CustomPaint(painter: _Plane(progress, appear)));
}

class _Plane extends CustomPainter {
  final double t, appear;
  _Plane(this.t, this.appear);
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2 - 8;
    canvas.drawCircle(center, r, Paint()..color = Colors.white.withValues(alpha: 0.03));
    canvas.drawCircle(
        center, r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Colors.white.withValues(alpha: 0.08));
    canvas.drawArc(Rect.fromCircle(center: center, radius: r), -pi / 2 + t * pi * 2,
        pi * 0.7, false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..color = blue);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.35 + t * 0.5);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: r * 2.25, height: r * 0.85),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = blue.withValues(alpha: 0.5 * appear));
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
          ..color = Colors.white.withValues(alpha: appear));
  }

  @override
  bool shouldRepaint(_Plane old) => old.t != t || old.appear != appear;
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashState();
}

class _SplashState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400))..forward();
  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, a, __) => FadeTransition(opacity: a, child: const AuthScreen()),
      ));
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
                    size: 220),
              ),
              const SizedBox(height: 24),
              AnimatedBuilder(
                animation: c,
                builder: (_, child) => Opacity(
                    opacity: ((c.value - 0.4) / 0.6).clamp(0.0, 1.0), child: child),
                child: const Text('SHADOW CHAT',
                    style: TextStyle(fontSize: 19, letterSpacing: 4, fontWeight: FontWeight.w300)),
              ),
            ]),
          ),
          const Positioned(
            left: 0, right: 0, bottom: 46,
            child: Text('®KIRA',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, letterSpacing: 3, fontSize: 12)),
          ),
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
      context: context,
      isScrollControlled: true,
      backgroundColor: panel,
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
    final list = countries.where((c) => c.$1.contains(q) || c.$2.contains(q)).toList();
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.8,
      child: Column(children: [
        const SizedBox(height: 14),
        Container(width: 44, height: 4,
            decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
        const Padding(
          padding: EdgeInsets.all(20),
          child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text('اختر الدولة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            onChanged: (v) => setState(() => q = v.trim()),
            style: const TextStyle(color: Colors.white),
            decoration: fieldDec('ابحث عن دولة أو رمز', icon: Icons.search_rounded),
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
                title: Text(c.$1),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(c.$2, textDirection: TextDirection.ltr,
                      style: const TextStyle(color: Colors.white70)),
                  if (c.$2 == widget.current) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.check_circle_outline_rounded, color: blue, size: 20),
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
              child: Text(dial, textDirection: TextDirection.ltr,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ),
          Container(width: 1, height: 26, color: Colors.white24),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.start,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(fontSize: 16, color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'رقم الهاتف',
                hintStyle: TextStyle(color: Colors.white38),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16),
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

const takenNames = {'ahmed', 'sara', 'shadow', 'kira', 'admin', 'mohamed', 'nour',
  'tech_news', 'uni_friends', 'arab_devs', 'ui_design'};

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
          .where((o) => !takenNames.contains(o)).toList();

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextField(
          controller: widget.controller,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.start,
          autocorrect: false,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_]'))],
          onChanged: (_) => setState(() {}),
          style: const TextStyle(color: Colors.white),
          decoration: fieldDec('').copyWith(
            hintText: '',
            prefixText: '@  ',
            prefixStyle: const TextStyle(color: blue, fontSize: 16, fontWeight: FontWeight.w600),
            suffixIcon: user.isEmpty
                ? null
                : Icon(
                    valid && !isTaken
                        ? Icons.check_circle_outline_rounded
                        : Icons.cancel_outlined,
                    color: valid && !isTaken ? green : Colors.redAccent, size: 20),
          ),
        ),
        if (user.isNotEmpty) ...[
          const SizedBox(height: 9),
          Text(
            !valid
                ? 'إنجليزي فقط، يبدأ بحرف، من 4 إلى 20 حرفًا'
                : isTaken
                    ? 'هذا الاسم مستخدم، جرّب أحد الاقتراحات'
                    : 'الاسم متاح',
            style: TextStyle(
                fontSize: 13, color: valid && !isTaken ? green : Colors.white60),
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
                      color: blue.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: blue.withValues(alpha: 0.35)),
                    ),
                    child: Text('@  $s', textDirection: TextDirection.ltr,
                        style: const TextStyle(color: blue, fontSize: 13)),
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
  final name = TextEditingController(), username = TextEditingController(),
      phone = TextEditingController(), password = TextEditingController(),
      identifier = TextEditingController(), loginPassword = TextEditingController();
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
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => OtpScreen(
            fullNumber: fullPhone(dial, phone.text),
            channel: channel,
            myName: name.text.trim(),
            myUsername: user)));
  }

  void login() {
    if (identifier.text.trim().isEmpty) {
      return toast(context, 'أدخل الرقم أو اسم المستخدم');
    }
    if (loginPassword.text.length < 6) return toast(context, 'كلمة السر قصيرة');
    FocusScope.of(context).unfocus();
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
            builder: (_) => HomeScreen(
                myName: 'أنا',
                myUsername: identifier.text.trim().replaceAll('@', ''),
                myNumber: identifier.text.trim())),
        (_) => false);
  }

  Widget passField(TextEditingController c, String hint) => TextField(
        controller: c,
        obscureText: !showPass,
        style: const TextStyle(color: Colors.white),
        decoration: fieldDec(hint, icon: Icons.lock_outline_rounded).copyWith(
          suffixIcon: IconButton(
            onPressed: () => setState(() => showPass = !showPass),
            icon: Icon(showPass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: Colors.white54, size: 21),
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
                width: kb > 0 ? 84 : 124, height: kb > 0 ? 84 : 124,
                child: const PlaneLogo(size: 124),
              ),
              const SizedBox(height: 10),
              const Text('SHADOW CHAT',
                  style: TextStyle(fontSize: 16, letterSpacing: 3.5, fontWeight: FontWeight.w300)),
              const SizedBox(height: 24),
              Glass(
                radius: 24, padding: const EdgeInsets.all(5),
                child: Row(children: [
                  for (final entry in [(true, 'إنشاء حساب'), (false, 'تسجيل دخول')])
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => isRegister = entry.$1),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 280),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            color: isRegister == entry.$1 ? deepBlue : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(entry.$2,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w600,
                                  color: isRegister == entry.$1 ? Colors.white : Colors.white70)),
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
                        TextField(controller: name, style: const TextStyle(color: Colors.white),
                            decoration: fieldDec('الاسم', icon: Icons.person_outline_rounded)),
                        const SizedBox(height: 12),
                        UsernameField(controller: username),
                        const SizedBox(height: 12),
                        PhoneField(controller: phone, dial: dial,
                            onDial: (v) => setState(() => dial = v)),
                        const SizedBox(height: 12),
                        passField(password, 'كلمة السر'),
                        const SizedBox(height: 20),
                        primaryButton('إرسال الرمز عبر واتساب', () => register('واتساب')),
                        const SizedBox(height: 10),
                        ghostButton('التأكيد عبر تيليجرام', () => register('تيليجرام')),
                      ])
                    : Column(key: const ValueKey('l'), children: [
                        TextField(controller: identifier, style: const TextStyle(color: Colors.white),
                            decoration: fieldDec('رقم الهاتف أو اسم المستخدم',
                                icon: Icons.alternate_email_rounded)),
                        const SizedBox(height: 12),
                        passField(loginPassword, 'كلمة السر'),
                        const SizedBox(height: 20),
                        primaryButton('تسجيل الدخول', login),
                        const SizedBox(height: 10),
                        TextButton(
                          onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const ForgotScreen())),
                          child: const Text('هل نسيت كلمة السر؟', style: TextStyle(color: blue)),
                        ),
                      ]),
              ),
              SizedBox(height: kb > 0 ? 24 : 84),
            ]),
          ),
        ),
        if (kb == 0)
          const Positioned(
            left: 0, right: 0, bottom: 46,
            child: Text('®KIRA', textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, letterSpacing: 3, fontSize: 12)),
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
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => OtpScreen(
            fullNumber: fullPhone(dial, phone.text), channel: channel,
            myName: '', myUsername: '', isReset: true)));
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
                  child: IconButton(onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_rounded)),
                ),
                const SizedBox(height: 20),
                const PlaneLogo(size: 110),
                const SizedBox(height: 20),
                const Text('استعادة كلمة السر',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('اكتب رقمك وسيصلك رمز، وبعده تختار كلمة سر جديدة',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60, fontSize: 14)),
                const SizedBox(height: 28),
                PhoneField(controller: phone, dial: dial,
                    onDial: (v) => setState(() => dial = v)),
                const SizedBox(height: 18),
                primaryButton('إرسال الرمز عبر واتساب', () => send('واتساب')),
                const SizedBox(height: 10),
                ghostButton('إرسال الرمز عبر تيليجرام', () => send('تيليجرام')),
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
        controller: c, obscureText: !show,
        style: const TextStyle(color: Colors.white),
        decoration: fieldDec(hint, icon: Icons.lock_outline_rounded).copyWith(
          suffixIcon: IconButton(
            onPressed: () => setState(() => show = !show),
            icon: Icon(show ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: Colors.white54, size: 21),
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
                const Text('كلمة سر جديدة',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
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
                      MaterialPageRoute(builder: (_) => const AuthScreen()), (_) => false);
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
  const OtpScreen({super.key, required this.fullNumber, required this.channel,
      required this.myName, required this.myUsername, this.isReset = false});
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
          MaterialPageRoute(builder: (_) => const ResetPasswordScreen()));
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
            builder: (_) => HomeScreen(
                myName: widget.myName,
                myUsername: widget.myUsername,
                myNumber: widget.fullNumber)),
        (_) => false);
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
                  child: IconButton(onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_rounded)),
                ),
                const SizedBox(height: 12),
                const PlaneLogo(size: 100),
                const SizedBox(height: 20),
                Text('أُرسل الرمز عبر ${widget.channel}',
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(widget.fullNumber, textDirection: TextDirection.ltr,
                    style: const TextStyle(color: Colors.white60, fontSize: 15)),
                const SizedBox(height: 32),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(6, (i) => SizedBox(
                          width: 48, height: 58,
                          child: TextField(
                            controller: boxes[i], focusNode: nodes[i], autofocus: i == 0,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center, maxLength: 1,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            style: const TextStyle(
                                fontSize: 23, fontWeight: FontWeight.bold, color: Colors.white),
                            decoration: InputDecoration(
                              counterText: '', filled: true,
                              fillColor: Colors.white.withValues(alpha: 0.045),
                              contentPadding: EdgeInsets.zero,
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                      color: Colors.white.withValues(alpha: 0.10))),
                              enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                      color: Colors.white.withValues(alpha: 0.10))),
                              focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(color: blue)),
                            ),
                            onChanged: (v) {
                              if (v.isNotEmpty && i < 5) nodes[i + 1].requestFocus();
                              if (v.isEmpty && i > 0) nodes[i - 1].requestFocus();
                              if (boxes.every((b) => b.text.isNotEmpty)) verify();
                            },
                          ),
                        )),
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
                      seconds > 0 ? 'إعادة الإرسال بعد $seconds ثانية' : 'لم يصلك الرمز؟ إعادة الإرسال',
                      style: TextStyle(color: seconds > 0 ? Colors.white38 : blue)),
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
  int unread;
  bool online, pinned, muted, joined, blocked, isPublic, linkEnabled;
  final ChatType type;
  ChatItem(this.name, this.last, this.time,
      {this.slug = '', this.unread = 0, this.online = false, this.pinned = false,
      this.muted = false, this.joined = true, this.blocked = false,
      this.isPublic = true, this.linkEnabled = true,
      this.type = ChatType.direct, this.members = ''})
      : inviteCode = randomCode();

  String get link {
    if (type == ChatType.group) {
      return 'https://shadow.chat/g/${isPublic ? slug : inviteCode}';
    }
    if (type == ChatType.channel) {
      return 'https://shadow.chat/c/${isPublic ? slug : inviteCode}';
    }
    return 'https://shadow.chat/u/$inviteCode';
  }
}

class HomeScreen extends StatefulWidget {
  final String myName, myUsername, myNumber;
  const HomeScreen({super.key, required this.myName, required this.myUsername, required this.myNumber});
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> {
  int tab = 0, filter = 0;
  String query = '';
  bool offlineMode = false, notifications = true, readReceipts = true;
  bool myLinkEnabled = true, searchByUsername = true;
  String myCode = randomCode();

  final chats = <ChatItem>[
    ChatItem('أحمد', 'سأرسل لك الملف الآن', '10:24', slug: 'ahmed', unread: 2, online: true, pinned: true),
    ChatItem('سارة', 'هل رأيت التصميم الجديد؟', '09:41', slug: 'sara', unread: 1, online: true),
    ChatItem('أصدقاء الجامعة', 'محمود: نلتقي غدًا', '09:12',
        slug: 'uni_friends', unread: 5, type: ChatType.group, members: '24 عضوًا', isPublic: false),
    ChatItem('أخبار التقنية', 'إطلاق تحديث جديد اليوم', '08:30',
        slug: 'tech_news', unread: 3, type: ChatType.channel, members: '12 ألف مشترك'),
    ChatItem('محمود', 'نلتقي غدًا إن شاء الله', 'أمس', slug: 'mahmoud'),
    ChatItem('نور', '😂😂', 'أمس', slug: 'nour', online: true),
    ChatItem('مطورون عرب', 'من جرّب الإصدار الأخير؟', 'أمس',
        slug: 'arab_devs', type: ChatType.group, members: '340 عضوًا', joined: false),
    ChatItem('تصميم واجهات', 'أفكار جديدة للوضع الليلي', 'الاثنين',
        slug: 'ui_design', type: ChatType.channel, members: '8 آلاف مشترك', joined: false),
    ChatItem('كريم', 'هل أنهيت العمل؟', 'الاثنين', slug: 'karim'),
  ];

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

  void createMenu() {
    showModalBottomSheet(
      context: context, backgroundColor: panel,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 14),
          ListTile(
            leading: const Icon(Icons.chat_bubble_outline_rounded, color: blue),
            title: const Text('محادثة جديدة'),
            onTap: () {
              Navigator.pop(context);
              toast(context, 'اختر جهة اتصال لبدء محادثة');
            },
          ),
          ListTile(
            leading: const Icon(Icons.groups_2_outlined, color: blue),
            title: const Text('مجموعة جديدة'),
            onTap: () {
              Navigator.pop(context);
              createGroupOrChannel(ChatType.group);
            },
          ),
          ListTile(
            leading: const Icon(Icons.campaign_outlined, color: blue),
            title: const Text('قناة جديدة'),
            onTap: () {
              Navigator.pop(context);
              createGroupOrChannel(ChatType.channel);
            },
          ),
          const SizedBox(height: 12),
        ]),
      ),
    );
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
    showModalBottomSheet(
      context: context, backgroundColor: panel,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 12),
          Text(c.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ListTile(
            leading: Icon(c.muted ? Icons.notifications_none_rounded : Icons.notifications_off_outlined, color: blue),
            title: Text(c.muted ? 'إلغاء الكتم' : 'كتم الإشعارات'),
            onTap: () {
              setState(() => c.muted = !c.muted);
              Navigator.pop(context);
              toast(context, c.muted ? 'تم الكتم' : 'تم إلغاء الكتم');
            },
          ),
          ListTile(
            leading: Icon(c.pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined, color: blue),
            title: Text(c.pinned ? 'إلغاء التثبيت' : 'تثبيت في الأعلى'),
            onTap: () {
              setState(() => c.pinned = !c.pinned);
              Navigator.pop(context);
            },
          ),
          if (c.type == ChatType.direct)
            ListTile(
              leading: Icon(Icons.block_outlined, color: c.blocked ? blue : Colors.redAccent),
              title: Text(c.blocked ? 'إلغاء الحظر' : 'حظر',
                  style: TextStyle(color: c.blocked ? Colors.white : Colors.redAccent)),
              onTap: () {
                setState(() => c.blocked = !c.blocked);
                Navigator.pop(context);
                toast(context, c.blocked ? 'تم الحظر' : 'تم إلغاء الحظر');
              },
            ),
          if (c.type != ChatType.direct)
            ListTile(
              leading: Icon(c.joined ? Icons.exit_to_app_rounded : Icons.group_add_outlined,
                  color: c.joined ? Colors.redAccent : blue),
              title: Text(
                  c.type == ChatType.channel
                      ? (c.joined ? 'إلغاء الاشتراك' : 'اشتراك')
                      : (c.joined ? 'مغادرة المجموعة' : 'انضمام إلى المجموعة'),
                  style: TextStyle(color: c.joined ? Colors.redAccent : Colors.white)),
              onTap: () {
                setState(() => c.joined = !c.joined);
                Navigator.pop(context);
                toast(context, c.joined ? 'تم الانضمام' : 'تمت المغادرة');
              },
            ),
          const SizedBox(height: 12),
        ]),
      ),
    );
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
                  child: child),
            ),
            child: KeyedSubtree(key: ValueKey(tab), child: pages[tab]),
          ),
        ),
        if (tab == 0 || tab == 1)
          Positioned(
            left: 16, bottom: 92,
            child: GestureDetector(
              onTap: createMenu,
              child: Container(
                width: 50, height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(17),
                  gradient: const LinearGradient(colors: [Color(0xFF5B9DC4), deepBlue]),
                ),
                child: const Icon(Icons.edit_outlined, color: Colors.white, size: 22),
              ),
            ),
          ),
        Positioned(left: 0, right: 0, bottom: 0, child: _nav()),
      ]),
    );
  }

  Widget _nav() {
    final items = [
      (Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, 'المحادثات'),
      (Icons.campaign_outlined, Icons.campaign_rounded, 'القنوات'),
      (Icons.radar_outlined, Icons.radar_rounded, 'القريبون'),
      (Icons.settings_outlined, Icons.settings_rounded, 'الإعدادات'),
    ];
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
          decoration: BoxDecoration(
            color: panel.withValues(alpha: 0.72),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.09))),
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
                        color: selected ? blue.withValues(alpha: 0.16) : Colors.transparent,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(selected ? items[i].$2 : items[i].$1,
                            size: 22, color: selected ? blue : Colors.white60),
                        const SizedBox(height: 3),
                        Text(items[i].$3,
                            style: TextStyle(
                                fontSize: 12,
                                color: selected ? Colors.white : Colors.white60)),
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
          Text(title, style: const TextStyle(fontSize: 16, letterSpacing: 2, fontWeight: FontWeight.w500)),
          const Spacer(),
          modernAvatar(size: 36,
              child: Text(initialOf(widget.myName),
                  style: const TextStyle(color: blue, fontWeight: FontWeight.bold))),
        ]),
      );

  Widget _chatsPage() {
    final filters = ['الكل', 'محادثات', 'مجموعات'];
    return Column(children: [
      _header('SHADOW CHAT'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: SizedBox(
          height: 42,
          child: TextField(
            onChanged: (v) => setState(() => query = v.trim()),
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'ابحث عن محادثة أو مجموعة',
              hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
              prefixIcon: const Icon(Icons.search_rounded, size: 19, color: Colors.white38),
              filled: true, fillColor: Colors.white.withValues(alpha: 0.045),
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(21),
                  borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.09))),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(21),
                  borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.09))),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(21),
                  borderSide: const BorderSide(color: blue)),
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
                  color: selected ? deepBlue : Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                      color: selected ? deepBlue : Colors.white.withValues(alpha: 0.09)),
                ),
                child: Text(filters[i],
                    style: TextStyle(fontSize: 13, color: selected ? Colors.white : Colors.white70)),
              ),
            );
          },
        ),
      ),
      Expanded(
        child: ListView.builder(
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
              child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ),
            for (final c in list) _chatCard(c),
          ]);
    return Column(children: [
      _header('القنوات'),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(10, 4, 10, 104),
          children: [
            section('قنواتي', channels.where((c) => c.joined).toList()),
            section('اكتشف قنوات', channels.where((c) => !c.joined).toList()),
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
                modernAvatar(
                  size: 46,
                  child: icon != null
                      ? Icon(icon, color: blue, size: 22)
                      : Text(initialOf(c.name),
                          style: const TextStyle(
                              color: blue, fontSize: 17, fontWeight: FontWeight.bold)),
                ),
                if (c.online)
                  Positioned(
                    bottom: 0, left: 0,
                    child: Container(
                      width: 11, height: 11,
                      decoration: BoxDecoration(
                        color: green, shape: BoxShape.circle,
                        border: Border.all(color: bg, width: 2),
                      ),
                    ),
                  ),
              ]),
              const SizedBox(width: 11),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Flexible(
                      child: Text(c.name, overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: c.unread > 0 && !c.muted
                                  ? FontWeight.bold : FontWeight.w500)),
                    ),
                    if (c.pinned) ...[
                      const SizedBox(width: 5),
                      const Icon(Icons.push_pin_outlined, size: 12, color: Colors.white38),
                    ],
                    if (c.muted) ...[
                      const SizedBox(width: 5),
                      const Icon(Icons.notifications_off_outlined, size: 13, color: Colors.white38),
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
                        : c.type != ChatType.direct && !c.joined
                            ? '${c.members} · لم تنضم بعد'
                            : c.last,
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12.5,
                        color: c.unread > 0 && !c.muted ? Colors.white : Colors.white54),
                  ),
                ]),
              ),
              const SizedBox(width: 8),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(c.time,
                    style: TextStyle(
                        fontSize: 11,
                        color: c.unread > 0 && !c.muted ? blue : Colors.white38)),
                const SizedBox(height: 5),
                if (c.unread > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                    decoration: BoxDecoration(
                      color: c.muted ? Colors.white24 : deepBlue,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text('${c.unread}',
                        style: const TextStyle(fontSize: 11, color: Colors.white)),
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
    final people = [('يوسف', 'على بعد 12 مترًا'), ('مريم', 'على بعد 30 مترًا'), ('عمر', 'على بعد 55 مترًا')];
    return Column(children: [
      const Padding(
        padding: EdgeInsets.all(20),
        child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text('القريبون منك', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold))),
      ),
      const PlaneLogo(size: 180),
      const SizedBox(height: 8),
      Text(offlineMode ? 'وضع عدم الاتصال يعمل، نبحث حولك الآن' : 'فعّل وضع عدم الاتصال للبحث حولك',
          style: const TextStyle(color: Colors.white60, fontSize: 13)),
      const SizedBox(height: 18),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 104),
          children: [
            for (final p in people)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Glass(
                  radius: 18,
                  child: ListTile(
                    dense: true,
                    leading: modernAvatar(size: 46,
                        child: Text(initialOf(p.$1),
                            style: const TextStyle(
                                color: blue, fontSize: 17, fontWeight: FontWeight.bold))),
                    title: Text(p.$1, style: const TextStyle(fontSize: 15)),
                    subtitle: Text(p.$2, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    trailing: TextButton(
                      onPressed: () => openChat(ChatItem(p.$1, '', 'الآن', online: true)),
                      child: const Text('محادثة', style: TextStyle(color: blue)),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ]);
  }

  Future<void> deleteAccount() async {
    final pc = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: panel,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('حذف الحساب'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text(
              'سيُحذف حسابك نهائيًا بعد 30 يومًا. لو سجلت الدخول خلال الفترة دي، الحذف يتلغي وحسابك يرجع زي ما كان. بعدها لا يمكن الاسترجاع.',
              style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 16),
          TextField(controller: pc, obscureText: true,
              style: const TextStyle(color: Colors.white),
              decoration: fieldDec('كلمة السر للتأكيد', icon: Icons.lock_outline_rounded)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('إلغاء', style: TextStyle(color: Colors.white70))),
          TextButton(
              onPressed: () {
                if (pc.text.length < 6) return toast(context, 'كلمة السر غير صحيحة');
                Navigator.pop(context, true);
              },
              child: const Text('حذف الحساب', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AuthScreen()), (_) => false);
    }
  }

  Widget _settingsPage() {
    Widget tile(IconData icon, String title,
        {String? sub, VoidCallback? onTap, Widget? trailing, Color? color}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Glass(
            radius: 18,
            child: ListTile(
              dense: true,
              leading: Icon(icon, color: color ?? blue),
              title: Text(title, style: TextStyle(fontSize: 15, color: color ?? Colors.white)),
              subtitle: sub == null
                  ? null
                  : Text(sub,
                      textDirection:
                          sub.contains('shadow.chat') ? TextDirection.ltr : TextDirection.rtl,
                      textAlign: TextAlign.start,
                      style: const TextStyle(color: Colors.white54, fontSize: 12)),
              trailing: trailing ??
                  const Icon(Icons.chevron_left_rounded, color: Colors.white38, size: 20),
              onTap: onTap,
            ),
          ),
        );

    final myLink = 'https://shadow.chat/u/$myCode';
    return ListView(
      padding: const EdgeInsets.fromLTRB(10, 24, 10, 104),
      children: [
        const Padding(
          padding: EdgeInsets.only(right: 6, bottom: 16),
          child: Text('الإعدادات', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
        ),
        Glass(
          radius: 20,
          child: Column(children: [
            Container(
              height: 84, width: double.infinity,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                gradient: LinearGradient(
                    colors: [Color(0xFF24455F), Color(0xFF2E6B8F), Color(0xFF1A3049)]),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -26),
              child: modernAvatar(size: 64,
                  child: Text(initialOf(widget.myName),
                      style: const TextStyle(
                          color: blue, fontSize: 28, fontWeight: FontWeight.bold))),
            ),
            Transform.translate(
              offset: const Offset(0, -16),
              child: Column(children: [
                Text(widget.myName,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                if (widget.myUsername.isNotEmpty)
                  Text('@  ${widget.myUsername}', textDirection: TextDirection.ltr,
                      style: const TextStyle(color: blue, fontSize: 13)),
                Text(widget.myNumber, textDirection: TextDirection.ltr,
                    style: const TextStyle(color: Colors.white54, fontSize: 13)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        // رابطي الخاص: كود عشوائي، تشغيل وإيقاف وتجديد
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Glass(
            radius: 18,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.link_rounded, color: blue),
                const SizedBox(width: 12),
                const Expanded(child: Text('رابطي الخاص', style: TextStyle(fontSize: 15))),
                Switch(
                  value: myLinkEnabled, activeThumbColor: blue,
                  onChanged: (v) {
                    setState(() => myLinkEnabled = v);
                    toast(context, v ? 'تم تفعيل الرابط' : 'تم إلغاء الرابط');
                  },
                ),
              ]),
              Text(myLinkEnabled ? myLink : 'الرابط ملغي، من يضغط عليه يرى أنه أُلغي',
                  textDirection: myLinkEnabled ? TextDirection.ltr : TextDirection.rtl,
                  style: const TextStyle(color: Colors.white54, fontSize: 12)),
              const SizedBox(height: 10),
              Row(children: [
                TextButton.icon(
                  onPressed: myLinkEnabled
                      ? () {
                          Clipboard.setData(ClipboardData(text: myLink));
                          toast(context, 'تم نسخ رابطك');
                        }
                      : null,
                  icon: const Icon(Icons.copy_outlined, size: 18, color: blue),
                  label: const Text('نسخ', style: TextStyle(color: blue)),
                ),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      myCode = randomCode();
                      myLinkEnabled = true;
                    });
                    toast(context, 'تم إنشاء رابط جديد وإلغاء القديم');
                  },
                  icon: const Icon(Icons.refresh_rounded, size: 18, color: blue),
                  label: const Text('رابط جديد', style: TextStyle(color: blue)),
                ),
              ]),
            ]),
          ),
        ),
        tile(Icons.search_rounded, 'البحث عني باسم المستخدم',
            sub: searchByUsername ? 'من يكتب اسمك يجدك' : 'لا أحد يجدك بالاسم',
            trailing: Switch(
              value: searchByUsername, activeThumbColor: blue,
              onChanged: (v) => setState(() => searchByUsername = v),
            )),
        tile(Icons.lock_outline_rounded, 'الخصوصية',
            sub: 'آخر ظهور، الصورة، من يقدر يضيفني لمجموعة', onTap: () {}),
        tile(Icons.notifications_none_rounded, 'الإشعارات',
            trailing: Switch(value: notifications, activeThumbColor: blue,
                onChanged: (v) => setState(() => notifications = v))),
        tile(Icons.done_all_rounded, 'مؤشرات القراءة',
            trailing: Switch(value: readReceipts, activeThumbColor: blue,
                onChanged: (v) => setState(() => readReceipts = v))),
        tile(Icons.bluetooth_outlined, 'وضع عدم الاتصال',
            sub: 'مراسلة القريبين عبر البلوتوث',
            trailing: Switch(value: offlineMode, activeThumbColor: blue,
                onChanged: (v) => setState(() => offlineMode = v))),
        tile(Icons.block_outlined, 'المحظورون', onTap: () {}),
        tile(Icons.bookmark_border_rounded, 'الرسائل المحفوظة', onTap: () {}),
        tile(Icons.language_outlined, 'اللغة', sub: 'العربية', onTap: () {}),
        tile(Icons.palette_outlined, 'المظهر', sub: 'داكن هادئ', onTap: () {}),
        tile(Icons.storage_outlined, 'التخزين والبيانات', onTap: () {}),
        tile(Icons.help_outline_rounded, 'المساعدة', onTap: () {}),
        tile(Icons.logout_rounded, 'تسجيل الخروج',
            color: Colors.redAccent, trailing: const SizedBox.shrink(),
            onTap: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const AuthScreen()), (_) => false)),
        tile(Icons.delete_outline_rounded, 'حذف الحساب',
            sub: 'فترة سماح 30 يومًا قبل الحذف النهائي',
            color: Colors.redAccent, trailing: const SizedBox.shrink(),
            onTap: deleteAccount),
        const SizedBox(height: 12),
        const Center(
            child: Text('®KIRA',
                style: TextStyle(color: Colors.white30, letterSpacing: 3, fontSize: 11))),
      ],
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
  final name = TextEditingController(), slug = TextEditingController(),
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
        slug: s, type: widget.type, isPublic: isPublic,
        members: isChannel ? 'مشترك واحد' : 'عضو واحد',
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
                  IconButton(onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_rounded)),
                  Text(isChannel ? 'قناة جديدة' : 'مجموعة جديدة',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ]),
                const SizedBox(height: 24),
                Stack(children: [
                  modernAvatar(size: 92,
                      child: Icon(isChannel ? Icons.campaign_outlined : Icons.groups_2_outlined,
                          color: blue, size: 42)),
                  Positioned(
                    bottom: 0, left: 0,
                    child: CircleAvatar(
                      radius: 15, backgroundColor: deepBlue,
                      child: const Icon(Icons.camera_alt_outlined, size: 15, color: Colors.white),
                    ),
                  ),
                ]),
                const SizedBox(height: 26),
                TextField(controller: name, style: const TextStyle(color: Colors.white),
                    decoration: fieldDec(isChannel ? 'اسم القناة' : 'اسم المجموعة',
                        icon: isChannel ? Icons.campaign_outlined : Icons.groups_2_outlined)),
                const SizedBox(height: 12),
                Glass(
                  radius: 20,
                  child: ListTile(
                    dense: true,
                    leading: Icon(isPublic ? Icons.public_outlined : Icons.lock_outline_rounded, color: blue),
                    title: Text(isPublic ? 'عامة' : 'خاصة', style: const TextStyle(fontSize: 15)),
                    subtitle: Text(
                        isPublic
                            ? 'لها رابط باسمها وأي حد يقدر يلاقيها'
                            : 'رابطها كود عشوائي وبالدعوة فقط',
                        style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    trailing: Switch(value: isPublic, activeThumbColor: blue,
                        onChanged: (v) => setState(() => isPublic = v)),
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
                      style: const TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(controller: description, maxLines: 2,
                    style: const TextStyle(color: Colors.white),
                    decoration: fieldDec('الوصف', icon: Icons.notes_outlined)),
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
    Widget row(IconData icon, String text, {Color? color, VoidCallback? onTap}) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Glass(
            radius: 18,
            child: ListTile(
              dense: true,
              leading: Icon(icon, color: color ?? blue),
              title: Text(text, style: TextStyle(fontSize: 15, color: color ?? Colors.white)),
              onTap: onTap,
            ),
          ),
        );

    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: Bg()),
        SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 30),
            children: [
              Row(children: [
                IconButton(onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded)),
                Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 10),
              // بانر عريض
              Glass(
                radius: 20,
                child: Column(children: [
                  Container(
                    height: 96, width: double.infinity,
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      gradient: LinearGradient(
                          colors: [Color(0xFF24455F), Color(0xFF2E6B8F), Color(0xFF1A3049)]),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -30),
                    child: modernAvatar(size: 72,
                        child: c.type == ChatType.direct
                            ? Text(initialOf(c.name),
                                style: const TextStyle(
                                    color: blue, fontSize: 32, fontWeight: FontWeight.bold))
                            : Icon(
                                c.type == ChatType.group
                                    ? Icons.groups_2_outlined
                                    : Icons.campaign_outlined,
                                color: blue, size: 36)),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -18),
                    child: Column(children: [
                      Text(c.name,
                          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(c.type == ChatType.direct ? '@  ${c.slug}' : c.members,
                          textDirection:
                              c.type == ChatType.direct ? TextDirection.ltr : TextDirection.rtl,
                          style: const TextStyle(color: blue, fontSize: 14)),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              if (c.type != ChatType.direct)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Glass(
                    radius: 18,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        const Icon(Icons.link_rounded, color: blue),
                        const SizedBox(width: 12),
                        const Expanded(child: Text('رابط الدعوة', style: TextStyle(fontSize: 15))),
                        Switch(
                          value: c.linkEnabled, activeThumbColor: blue,
                          onChanged: (v) {
                            setState(() => c.linkEnabled = v);
                            toast(context, v ? 'تم تفعيل الرابط' : 'تم إلغاء الرابط');
                          },
                        ),
                      ]),
                      Text(c.linkEnabled ? c.link : 'الرابط ملغي، من يضغط عليه يرى أنه أُلغي',
                          textDirection: c.linkEnabled ? TextDirection.ltr : TextDirection.rtl,
                          style: const TextStyle(color: Colors.white54, fontSize: 12)),
                      const SizedBox(height: 8),
                      Row(children: [
                        TextButton.icon(
                          onPressed: c.linkEnabled
                              ? () {
                                  Clipboard.setData(ClipboardData(text: c.link));
                                  toast(context, 'تم نسخ الرابط');
                                }
                              : null,
                          icon: const Icon(Icons.copy_outlined, size: 18, color: blue),
                          label: const Text('نسخ', style: TextStyle(color: blue)),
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
                            icon: const Icon(Icons.refresh_rounded, size: 18, color: blue),
                            label: const Text('رابط جديد', style: TextStyle(color: blue)),
                          ),
                      ]),
                    ]),
                  ),
                ),
              row(c.muted ? Icons.notifications_none_rounded : Icons.notifications_off_outlined,
                  c.muted ? 'إلغاء الكتم' : 'كتم الإشعارات', onTap: () {
                setState(() => c.muted = !c.muted);
                toast(context, c.muted ? 'تم الكتم' : 'تم إلغاء الكتم');
              }),
              if (c.type == ChatType.direct) ...[
                row(Icons.call_outlined, 'مكالمة صوتية', onTap: () {}),
                row(Icons.videocam_outlined, 'مكالمة فيديو', onTap: () {}),
                row(Icons.block_outlined, c.blocked ? 'إلغاء الحظر' : 'حظر',
                    color: c.blocked ? blue : Colors.redAccent, onTap: () {
                  setState(() => c.blocked = !c.blocked);
                  toast(context, c.blocked ? 'تم الحظر' : 'تم إلغاء الحظر');
                }),
              ],
              if (c.type != ChatType.direct)
                row(c.joined ? Icons.exit_to_app_rounded : Icons.group_add_outlined,
                    c.type == ChatType.channel
                        ? (c.joined ? 'إلغاء الاشتراك' : 'اشتراك')
                        : (c.joined ? 'مغادرة المجموعة' : 'انضمام إلى المجموعة'),
                    color: c.joined ? Colors.redAccent : blue, onTap: () {
                  setState(() => c.joined = !c.joined);
                  toast(context, c.joined ? 'تم الانضمام' : 'تمت المغادرة');
                }),
            ],
          ),
        ),
      ]),
    );
  }
}

class Msg {
  String text;
  final bool mine, sticker, system, voice;
  final String time;
  final IconData? icon;
  final int voiceSeconds;
  String? replyTo, reaction;
  bool deletedForAll, saved;
  Msg(this.text, this.mine, this.time,
      {this.icon, this.sticker = false, this.system = false, this.voice = false,
      this.voiceSeconds = 0, this.replyTo, this.deletedForAll = false, this.saved = false});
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

  List<String> myStickers = ['😂', '❤️', '🔥', '😍', '🥳', '😎', '💙', '✈️', '🌙', '🎉', '🥰', '🫡'];
  static const emojis =
      '😀 😁 😂 🤣 😊 😍 😘 😎 🤔 😴 😭 😅 🥰 😇 🙃 😉 😋 🤩 😏 😌 😔 😪 🤤 😷 🤒 🤕 🥳 🥺 😢 😤 😡 🤯 🥶 🥵 😱 🤗 🤫 🤭 🫡 👀 👍 👎 👏 🙏 💪 🤝 ✌️ 🤞 🫶 ❤️ 🧡 💛 💚 💙 💜 🖤 🤍 💔 💯 🔥 ⭐ 🌙 ☀️ 🌧️ ❄️ ⚡ 🎉 🎁 🏆 ⚽ 🎮 🎵 📷 ✈️ 🚗 🏠 ☕ 🍕 🍔 🍎 🐱 🐶 🌹 🌸';

  @override
  void initState() {
    super.initState();
    widget.item.unread = 0;
    messages = widget.item.type == ChatType.channel
        ? [
            Msg('مرحبًا بكم في ${widget.item.name}', false, '08:30'),
            Msg('سننشر هنا كل جديد أولًا بأول', false, '08:31'),
          ]
        : widget.item.type == ChatType.group
            ? [
                Msg('انضم محمود إلى المجموعة', false, '', system: true),
                Msg('محمود: نلتقي غدًا', false, '09:10'),
                Msg('سارة: اتفقنا، الساعة الخامسة', false, '09:12'),
                Msg('تمام، سأكون هناك', true, '09:13'),
                Msg('غادر كريم المجموعة', false, '', system: true),
                Msg('حذف المشرف رسالة', false, '', system: true),
              ]
            : [
                Msg('مرحبًا، كيف حالك؟', false, '10:20'),
                Msg('بخير الحمد لله، وأنت؟', true, '10:22'),
                Msg(widget.item.last, false, widget.item.time),
              ];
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
  }

  void sendSticker(String s) => setState(() {
        messages.add(Msg(s, true, 'الآن', sticker: true));
        widget.item.last = s;
        widget.item.time = 'الآن';
      });

  void addMedia(String label, IconData icon) => setState(() {
        messages.add(Msg(label, true, 'الآن', icon: icon));
        widget.item.last = label;
        widget.item.time = 'الآن';
      });

  void startRecording() {
    setState(() {
      recording = true;
      recordSeconds = 0;
    });
    recordTimer = Timer.periodic(const Duration(seconds: 1),
        (_) => setState(() => recordSeconds++));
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
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: panel,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('ملصق جديد'),
        content: TextField(
          controller: controller, autofocus: true,
          style: const TextStyle(color: Colors.white, fontSize: 20),
          decoration: fieldDec('اكتب إيموجي أو كلمة قصيرة'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء', style: TextStyle(color: Colors.white70))),
          TextButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text('حفظ', style: TextStyle(color: blue))),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      setState(() => myStickers.insert(0, result));
      toast(context, 'تم حفظ الملصق');
    }
  }

  void messageOptions(Msg m) {
    if (m.deletedForAll || m.system) return;
    showModalBottomSheet(
      context: context, backgroundColor: panel,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (_) => SafeArea(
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
                    width: 46, height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: m.reaction == r ? blue.withValues(alpha: 0.22) : Colors.transparent,
                      border: Border.all(
                          color: m.reaction == r ? blue : Colors.transparent, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(r, style: const TextStyle(fontSize: 25)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.reply_rounded, color: blue),
            title: const Text('رد'),
            onTap: () {
              setState(() => replyingTo = m);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: Icon(m.saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, color: blue),
            title: Text(m.saved ? 'إزالة من المحفوظة' : 'حفظ الرسالة'),
            onTap: () {
              setState(() => m.saved = !m.saved);
              Navigator.pop(context);
              toast(context, m.saved ? 'تم حفظ الرسالة' : 'تمت الإزالة');
            },
          ),
          if (m.sticker)
            ListTile(
              leading: const Icon(Icons.emoji_emotions_outlined, color: blue),
              title: const Text('حفظ الملصق عندي'),
              onTap: () {
                if (!myStickers.contains(m.text)) {
                  setState(() => myStickers.insert(0, m.text));
                }
                Navigator.pop(context);
                toast(context, 'تم حفظ الملصق');
              },
            ),
          ListTile(
            leading: const Icon(Icons.copy_outlined, color: blue),
            title: const Text('نسخ'),
            onTap: () {
              Clipboard.setData(ClipboardData(text: m.text));
              Navigator.pop(context);
              toast(context, 'تم النسخ');
            },
          ),
          ListTile(
            leading: Icon(pinnedMessage == m ? Icons.push_pin_rounded : Icons.push_pin_outlined, color: blue),
            title: Text(pinnedMessage == m ? 'إلغاء تثبيت الرسالة' : 'تثبيت الرسالة'),
            onTap: () {
              setState(() => pinnedMessage = pinnedMessage == m ? null : m);
              Navigator.pop(context);
              toast(context, pinnedMessage == m ? 'تم التثبيت' : 'تم إلغاء التثبيت');
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline_rounded, color: blue),
            title: const Text('حذف عندي'),
            onTap: () {
              setState(() {
                if (pinnedMessage == m) pinnedMessage = null;
                messages.remove(m);
              });
              Navigator.pop(context);
            },
          ),
          if (m.mine)
            ListTile(
              leading: const Icon(Icons.delete_forever_outlined, color: Colors.redAccent),
              title: const Text('حذف عند الكل', style: TextStyle(color: Colors.redAccent)),
              onTap: () {
                setState(() {
                  m.deletedForAll = true;
                  m.reaction = null;
                  if (pinnedMessage == m) pinnedMessage = null;
                });
                Navigator.pop(context);
              },
            ),
          const SizedBox(height: 12),
        ]),
      ),
    );
  }

  Future<void> attach() async {
    if (!mediaPermission) {
      final allowed = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: panel,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: const Text('صلاحية الصور والفيديو'),
          content: const Text('يحتاج SHADOW CHAT إلى الوصول إلى الصور والفيديوهات لإرسالها في المحادثات.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false),
                child: const Text('رفض', style: TextStyle(color: Colors.white70))),
            TextButton(onPressed: () => Navigator.pop(context, true),
                child: const Text('سماح', style: TextStyle(color: blue))),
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
    showModalBottomSheet(
      context: context, backgroundColor: panel,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _attachOption(Icons.image_outlined, 'صورة', () {
                Navigator.pop(context);
                addMedia('صورة', Icons.image_outlined);
              }),
              _attachOption(Icons.videocam_outlined, 'فيديو', () {
                Navigator.pop(context);
                addMedia('فيديو', Icons.videocam_outlined);
              }),
              _attachOption(Icons.insert_drive_file_outlined, 'ملف', () {
                Navigator.pop(context);
                addMedia('ملف', Icons.insert_drive_file_outlined);
              }),
              _attachOption(Icons.camera_alt_outlined, 'كاميرا', () {
                Navigator.pop(context);
                addMedia('صورة', Icons.camera_alt_outlined);
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _attachOption(IconData icon, String label, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 54, height: 54,
            decoration: BoxDecoration(
              color: blue.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: blue, size: 25),
          ),
          const SizedBox(height: 7),
          Text(label, style: const TextStyle(fontSize: 13)),
        ]),
      );

  String get subtitle {
    final c = widget.item;
    if (c.blocked) return 'محظور';
    if (c.type != ChatType.direct) return c.members;
    return c.online ? 'متصل الآن' : 'آخر ظهور قريبًا';
  }

  Widget _bubble(Msg m) {
    if (m.system) {
      return Center(
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(m.text, style: const TextStyle(fontSize: 12, color: Colors.white60)),
        ),
      );
    }
    if (m.sticker && !m.deletedForAll) {
      return GestureDetector(
        onLongPress: () => messageOptions(m),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(m.text, style: const TextStyle(fontSize: 62)),
        ),
      );
    }
    return GestureDetector(
      onLongPress: () => messageOptions(m),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 7),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.74),
            decoration: BoxDecoration(
              color: m.mine ? deepBlue : Colors.white.withValues(alpha: 0.055),
              border: Border.all(
                  color: m.mine ? Colors.transparent : Colors.white.withValues(alpha: 0.08)),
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
                if (m.replyTo != null && !m.deletedForAll)
                  Container(
                    margin: const EdgeInsets.only(bottom: 7),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                      border: const Border(right: BorderSide(color: blue, width: 3)),
                    ),
                    child: Text(m.replyTo!, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: Colors.white70)),
                  ),
                if (m.icon != null && !m.deletedForAll) ...[
                  Container(
                    width: 190, height: 130,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(m.icon, size: 44, color: Colors.white70),
                  ),
                  const SizedBox(height: 6),
                ],
                if (m.voice && !m.deletedForAll)
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
                    const SizedBox(width: 8),
                    for (final h in [10.0, 18.0, 26.0, 14.0, 22.0, 12.0, 20.0, 16.0])
                      Container(
                        width: 3, height: h,
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        decoration: BoxDecoration(
                            color: Colors.white70, borderRadius: BorderRadius.circular(2)),
                      ),
                    const SizedBox(width: 8),
                    Text('0:${m.voiceSeconds.toString().padLeft(2, '0')}',
                        style: const TextStyle(fontSize: 12, color: Colors.white70)),
                  ])
                else
                  Text(
                    m.deletedForAll ? 'حُذفت هذه الرسالة' : m.text,
                    style: TextStyle(
                        fontSize: 15,
                        fontStyle: m.deletedForAll ? FontStyle.italic : FontStyle.normal,
                        color: m.deletedForAll ? Colors.white60 : Colors.white),
                  ),
                const SizedBox(height: 3),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  if (m.saved) ...[
                    const Icon(Icons.bookmark_rounded, size: 12, color: Colors.white54),
                    const SizedBox(width: 4),
                  ],
                  Text(m.time, style: const TextStyle(fontSize: 10, color: Colors.white54)),
                  if (m.mine && !m.deletedForAll) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.done_all_rounded, size: 14, color: Colors.white70),
                  ],
                ]),
              ],
            ),
          ),
          if (m.reaction != null)
            Positioned(
              bottom: 2,
              left: m.mine ? null : -6,
              right: m.mine ? -6 : null,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: panel,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                ),
                child: Text(m.reaction ?? '', style: const TextStyle(fontSize: 13)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _panel() {
    return Container(
      height: 250,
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
                    color: panelTab == entry.$1 ? deepBlue : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(entry.$2,
                      style: TextStyle(
                          fontSize: 13,
                          color: panelTab == entry.$1 ? Colors.white : Colors.white70)),
                ),
              ),
            ),
          const Spacer(),
          if (panelTab == 0)
            TextButton.icon(
              onPressed: createSticker,
              icon: const Icon(Icons.add_rounded, size: 18, color: blue),
              label: const Text('ملصق جديد', style: TextStyle(color: blue, fontSize: 13)),
            ),
        ]),
        const SizedBox(height: 8),
        Expanded(
          child: panelTab == 0
              ? GridView.count(
                  crossAxisCount: 5,
                  children: [
                    for (final s in myStickers)
                      GestureDetector(
                        onTap: () => sendSticker(s),
                        onLongPress: () {
                          setState(() => myStickers.remove(s));
                          toast(context, 'تم حذف الملصق');
                        },
                        child: Center(child: Text(s, style: const TextStyle(fontSize: 40))),
                      ),
                  ],
                )
              : GridView.count(
                  crossAxisCount: 8,
                  children: [
                    for (final e in emojis.split(' '))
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
    final canWrite = c.type != ChatType.channel && c.joined && !c.blocked;
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: Bg()),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(children: [
                IconButton(onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded)),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => InfoScreen(item: c)))
                        .then((_) => setState(() {})),
                    child: Row(children: [
                      modernAvatar(size: 42,
                          child: c.type == ChatType.direct
                              ? Text(initialOf(c.name),
                                  style: const TextStyle(
                                      color: blue, fontWeight: FontWeight.bold))
                              : Icon(
                                  c.type == ChatType.group
                                      ? Icons.groups_2_outlined
                                      : Icons.campaign_outlined,
                                  color: blue, size: 21)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(c.name, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          Text(subtitle,
                              style: TextStyle(
                                  color: c.online && c.type == ChatType.direct
                                      ? green : Colors.white54,
                                  fontSize: 12)),
                        ]),
                      ),
                    ]),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() => c.muted = !c.muted);
                    toast(context, c.muted ? 'تم الكتم' : 'تم إلغاء الكتم');
                  },
                  icon: Icon(c.muted
                      ? Icons.notifications_off_outlined
                      : Icons.notifications_none_rounded),
                ),
                if (c.type == ChatType.direct && !c.blocked)
                  IconButton(onPressed: () {}, icon: const Icon(Icons.call_outlined)),
              ]),
            ),
            const Divider(color: Colors.white10, height: 1),
            if (pinned != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: blue.withValues(alpha: 0.10),
                child: Row(children: [
                  const Icon(Icons.push_pin_outlined, size: 15, color: blue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(pinned.text, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, color: Colors.white70)),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => pinnedMessage = null),
                    child: const Icon(Icons.close_rounded, size: 17, color: Colors.white54),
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
                    const Icon(Icons.reply_rounded, size: 17, color: blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(replyingTo?.text ?? '', maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, color: Colors.white70)),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => replyingTo = null),
                      child: const Icon(Icons.close_rounded, size: 17, color: Colors.white54),
                    ),
                  ]),
                ),
              ),
            if (c.blocked)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                child: ghostButton('إلغاء الحظر', () {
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
            else if (c.type == ChatType.channel)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                child: ghostButton('إلغاء الاشتراك', () {
                  setState(() => c.joined = false);
                  toast(context, 'تم إلغاء الاشتراك');
                }),
              )
            else if (canWrite) ...[
              if (recording)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                  child: Glass(
                    radius: 27,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    child: Row(children: [
                      Container(width: 10, height: 10,
                          decoration: const BoxDecoration(
                              color: Colors.redAccent, shape: BoxShape.circle)),
                      const SizedBox(width: 10),
                      Text('جارٍ التسجيل 0:${recordSeconds.toString().padLeft(2, '0')}',
                          style: const TextStyle(fontSize: 14)),
                      const Spacer(),
                      const Text('ارفع إصبعك للإرسال',
                          style: TextStyle(fontSize: 12, color: Colors.white54)),
                    ]),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                  child: Row(children: [
                    GestureDetector(
                      onTap: attach,
                      child: Container(
                        width: 46, height: 46,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.white.withValues(alpha: 0.05),
                          border: Border.all(color: blue.withValues(alpha: 0.35)),
                        ),
                        child: const Icon(Icons.add_rounded, color: blue, size: 24),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: input,
                        style: const TextStyle(color: Colors.white),
                        decoration: fieldDec('اكتب رسالة').copyWith(
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => showPanel = !showPanel),
                            icon: Icon(
                                showPanel
                                    ? Icons.keyboard_outlined
                                    : Icons.emoji_emotions_outlined,
                                color: blue, size: 23),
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
                          width: 52, height: 52,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: const LinearGradient(
                                colors: [Color(0xFF5B9DC4), deepBlue]),
                          ),
                          child: const Icon(Icons.mic_none_rounded, color: Colors.white, size: 24),
                        ),
                      )
                    else
                      GestureDetector(
                        onTap: send,
                        child: Container(
                          width: 52, height: 52,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: const LinearGradient(
                                colors: [Color(0xFF5B9DC4), deepBlue]),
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
