import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const ShadowApp());

const bg = Color(0xFF0D1E30);
const panel = Color(0xFF14304C);
const blue = Color(0xFF1DA1E8);

class ShadowApp extends StatelessWidget {
  const ShadowApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SHADOW CHAT',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(primary: blue, surface: panel),
      ),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const SplashScreen(),
    );
  }
}

class GlowBackground extends StatelessWidget {
  const GlowBackground({super.key});
  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      const Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1B3D5E), Color(0xFF122C46), Color(0xFF10273E)],
            ),
          ),
        ),
      ),
      Positioned(
        left: -80, right: -80, bottom: -140, height: 320,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [blue.withValues(alpha: 0.18), Colors.transparent],
            ),
          ),
        ),
      ),
      Positioned(
        left: -60, right: -60, top: -120, height: 300,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [blue.withValues(alpha: 0.13), Colors.transparent],
            ),
          ),
        ),
      ),
    ]);
  }
}

class Glass extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  const Glass({super.key, required this.child, this.radius = 18, this.padding});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.055),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: child,
    );
  }
}

class BlurGlass extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  const BlurGlass({super.key, required this.child, this.radius = 28, this.padding});
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withValues(alpha: 0.11)),
          ),
          child: child,
        ),
      ),
    );
  }
}

void showGlassToast(BuildContext context, String message) {
  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => Positioned(
      left: 24, right: 24,
      bottom: MediaQuery.of(context).viewInsets.bottom + 26,
      child: Material(
        color: Colors.transparent,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 320),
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
                  color: const Color(0xFF0E7FC4).withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: blue.withValues(alpha: 0.55)),
                  boxShadow: [
                    BoxShadow(color: blue.withValues(alpha: 0.30), blurRadius: 20)
                  ],
                ),
                child: Row(children: [
                  const Icon(Icons.info_rounded, color: blue, size: 20),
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
  Timer(const Duration(milliseconds: 2600), () => entry.remove());
}

class KiraMark extends StatelessWidget {
  const KiraMark({super.key});
  @override
  Widget build(BuildContext context) {
    return const Positioned(
      left: 0, right: 0, bottom: 46,
      child: Text('®KIRA',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white54, letterSpacing: 3, fontSize: 12)),
    );
  }
}

class PlaneLogo extends StatelessWidget {
  final double progress;
  final double appear;
  final double size;
  const PlaneLogo({super.key, this.progress = 0.15, this.appear = 1, required this.size});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
        width: size, height: size,
        child: CustomPaint(painter: _PlanePainter(progress, appear)));
  }
}

class _PlanePainter extends CustomPainter {
  final double t;
  final double appear;
  _PlanePainter(this.t, this.appear);
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2 - 8;
    canvas.drawCircle(center, r,
        Paint()..color = Colors.white.withValues(alpha: 0.03));
    canvas.drawCircle(
        center, r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Colors.white.withValues(alpha: 0.08));
    canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        -pi / 2 + t * pi * 2, pi * 0.7, false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..color = blue);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.35 + t * 0.5);
    canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * 2.25, height: r * 0.85),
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
  bool shouldRepaint(_PlanePainter old) => old.t != t || old.appear != appear;
}

Widget primaryButton(String text, VoidCallback onTap) {
  return SizedBox(
    width: double.infinity, height: 54,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(27),
        gradient: const LinearGradient(
            colors: [Color(0xFF35B6F2), Color(0xFF0E7FC4)]),
        boxShadow: [
          BoxShadow(color: blue.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 6))
        ],
      ),
      child: TextButton(
        onPressed: onTap,
        child: Text(text,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
      ),
    ),
  );
}

Widget ghostButton(String text, VoidCallback onTap) {
  return SizedBox(
    width: double.infinity, height: 54,
    child: OutlinedButton(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
        side: BorderSide(color: blue.withValues(alpha: 0.5)),
        backgroundColor: Colors.white.withValues(alpha: 0.03),
      ),
      onPressed: onTap,
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 15)),
    ),
  );
}

InputDecoration fieldDecoration(String hint, {IconData? icon}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.white38),
    prefixIcon: icon == null ? null : Icon(icon, color: Colors.white54, size: 21),
    filled: true,
    fillColor: Colors.white.withValues(alpha: 0.05),
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(27),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12))),
    enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(27),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12))),
    focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(27),
        borderSide: const BorderSide(color: blue)),
  );
}

// صورة بإطار أزرق متدرج
Widget ringAvatar({required Widget child, double radius = 20}) {
  return Container(
    padding: const EdgeInsets.all(2),
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(colors: [Color(0xFF35B6F2), Color(0xFF0E7FC4)]),
    ),
    child: CircleAvatar(radius: radius, backgroundColor: panel, child: child),
  );
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400))..forward();

  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, a, __) =>
            FadeTransition(opacity: a, child: const AuthScreen()),
      ));
    });
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: GlowBackground()),
        Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            AnimatedBuilder(
              animation: c,
              builder: (_, __) {
                final appear = Curves.easeOut.transform((c.value / 0.6).clamp(0.0, 1.0));
                final spin = Curves.easeOutCubic.transform(c.value);
                return PlaneLogo(progress: spin * 0.85, appear: appear, size: 220);
              },
            ),
            const SizedBox(height: 24),
            AnimatedBuilder(
              animation: c,
              builder: (_, child) => Opacity(
                opacity: ((c.value - 0.4) / 0.6).clamp(0.0, 1.0),
                child: child,
              ),
              child: const Text('SHADOW CHAT',
                  style: TextStyle(fontSize: 19, letterSpacing: 4, fontWeight: FontWeight.w300)),
            ),
          ]),
        ),
        const KiraMark(),
      ]),
    );
  }
}

const countries = <(String, String, String)>[
  ('مصر', '+20', '🇪🇬'), ('السعودية', '+966', '🇸🇦'), ('الإمارات', '+971', '🇦🇪'),
  ('الكويت', '+965', '🇰🇼'), ('قطر', '+974', '🇶🇦'), ('البحرين', '+973', '🇧🇭'),
  ('عمان', '+968', '🇴🇲'), ('الأردن', '+962', '🇯🇴'), ('لبنان', '+961', '🇱🇧'),
  ('سوريا', '+963', '🇸🇾'), ('العراق', '+964', '🇮🇶'), ('فلسطين', '+970', '🇵🇸'),
  ('اليمن', '+967', '🇾🇪'), ('ليبيا', '+218', '🇱🇾'), ('تونس', '+216', '🇹🇳'),
  ('الجزائر', '+213', '🇩🇿'), ('المغرب', '+212', '🇲🇦'), ('السودان', '+249', '🇸🇩'),
  ('الولايات المتحدة', '+1', '🇺🇸'), ('بريطانيا', '+44', '🇬🇧'), ('ألمانيا', '+49', '🇩🇪'),
  ('فرنسا', '+33', '🇫🇷'), ('إيطاليا', '+39', '🇮🇹'), ('إسبانيا', '+34', '🇪🇸'),
  ('تركيا', '+90', '🇹🇷'), ('روسيا', '+7', '🇷🇺'), ('الهند', '+91', '🇮🇳'),
  ('باكستان', '+92', '🇵🇰'), ('الصين', '+86', '🇨🇳'), ('اليابان', '+81', '🇯🇵'),
  ('كندا', '+1', '🇨🇦'), ('أستراليا', '+61', '🇦🇺'), ('البرازيل', '+55', '🇧🇷'),
  ('نيجيريا', '+234', '🇳🇬'), ('جنوب أفريقيا', '+27', '🇿🇦'), ('إندونيسيا', '+62', '🇮🇩'),
  ('ماليزيا', '+60', '🇲🇾'), ('كوريا الجنوبية', '+82', '🇰🇷'), ('هولندا', '+31', '🇳🇱'),
  ('السويد', '+46', '🇸🇪'),
];

Future<String?> showCountryPicker(BuildContext context, String current) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: panel,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => _CountrySheet(current: current),
  );
}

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
            decoration: BoxDecoration(
                color: Colors.white24, borderRadius: BorderRadius.circular(2))),
        const Padding(
          padding: EdgeInsets.all(20),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text('اختر الدولة',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            onChanged: (v) => setState(() => q = v.trim()),
            style: const TextStyle(color: Colors.white),
            decoration: fieldDecoration('ابحث عن دولة أو رمز', icon: Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) {
              final c = list[i];
              final selected = c.$2 == widget.current;
              return ListTile(
                leading: Text(c.$3, style: const TextStyle(fontSize: 24)),
                title: Text(c.$1),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(c.$2,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(color: Colors.white70)),
                  if (selected) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.check_circle_rounded, color: blue, size: 20),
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

// خانة رقم الهاتف برمز الدولة، تستخدم في التسجيل والاسترجاع
class PhoneField extends StatelessWidget {
  final TextEditingController controller;
  final String dialCode;
  final ValueChanged<String> onDialChanged;
  const PhoneField(
      {super.key,
      required this.controller,
      required this.dialCode,
      required this.onDialChanged});
  @override
  Widget build(BuildContext context) {
    return Glass(
      radius: 27,
      child: Row(children: [
        InkWell(
          borderRadius: BorderRadius.circular(27),
          onTap: () async {
            final picked = await showCountryPicker(context, dialCode);
            if (picked != null) onDialChanged(picked);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
            child: Text(dialCode,
                textDirection: TextDirection.ltr,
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
}

String? phoneError(String dialCode, String raw) {
  var number = raw.trim();
  if (number.isEmpty) return 'أدخل رقم الهاتف';
  if (dialCode == '+20' && number.startsWith('0')) number = number.substring(1);
  if (dialCode == '+20') {
    if (number.length < 10) return 'الرقم أقصر من المطلوب';
    if (number.length > 10) return 'الرقم أطول من المطلوب';
  } else {
    if (number.length < 7) return 'الرقم أقصر من المطلوب';
    if (number.length > 12) return 'الرقم أطول من المطلوب';
  }
  return null;
}

String fullPhone(String dialCode, String raw) {
  var number = raw.trim();
  if (dialCode == '+20' && number.startsWith('0')) number = number.substring(1);
  return '$dialCode$number';
}

// خانة @ والاسم الإنجليزي مع الاقتراحات، تستخدم في التسجيل وإنشاء مجموعة أو قناة
class UsernameField extends StatefulWidget {
  final TextEditingController controller;
  final Set<String> taken;
  const UsernameField({super.key, required this.controller, required this.taken});
  @override
  State<UsernameField> createState() => _UsernameFieldState();
}

class _UsernameFieldState extends State<UsernameField> {
  String get user => widget.controller.text.trim().toLowerCase();
  bool get valid => RegExp(r'^[a-z][a-z0-9_]{3,19}$').hasMatch(user);
  bool get isTaken => widget.taken.contains(user);
  List<String> get suggestions {
    if (!valid || !isTaken) return [];
    return ['${user}_1', '${user}2026', 'the_$user', '${user}_official']
        .where((o) => !widget.taken.contains(o))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(
        controller: widget.controller,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.start,
        autocorrect: false,
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_]'))],
        onChanged: (_) => setState(() {}),
        style: const TextStyle(color: Colors.white),
        decoration: fieldDecoration('').copyWith(
          hintText: '',
          prefixText: '@  ',
          prefixStyle:
              const TextStyle(color: blue, fontSize: 16, fontWeight: FontWeight.w600),
          suffixIcon: user.isEmpty
              ? null
              : Icon(
                  valid && !isTaken
                      ? Icons.check_circle_rounded
                      : Icons.cancel_rounded,
                  color: valid && !isTaken
                      ? const Color(0xFF2ECC71)
                      : Colors.redAccent,
                  size: 20),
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
              fontSize: 13,
              color: valid && !isTaken ? const Color(0xFF2ECC71) : Colors.white60),
        ),
        if (suggestions.isNotEmpty) ...[
          const SizedBox(height: 9),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: [
              for (final s in suggestions)
                GestureDetector(
                  onTap: () => setState(() => widget.controller.text = s),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: blue.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: blue.withValues(alpha: 0.4)),
                    ),
                    child: Text('@  $s',
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(color: blue, fontSize: 13)),
                  ),
                ),
            ],
          ),
        ],
      ],
    ]);
  }
}

const takenNames = {'ahmed', 'sara', 'shadow', 'kira', 'admin', 'mohamed', 'nour',
  'tech_news', 'uni_friends', 'arab_devs', 'ui_design'};

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isRegister = true;
  bool showPassword = false;
  String dialCode = '+20';

  final name = TextEditingController();
  final username = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();
  final identifier = TextEditingController();
  final loginPassword = TextEditingController();

  String get user => username.text.trim().toLowerCase();

  void register(String channel) {
    if (name.text.trim().isEmpty) {
      showGlassToast(context, 'أدخل اسمك');
      return;
    }
    if (!RegExp(r'^[a-z][a-z0-9_]{3,19}$').hasMatch(user)) {
      showGlassToast(context, 'اسم المستخدم غير صحيح');
      return;
    }
    if (takenNames.contains(user)) {
      showGlassToast(context, 'اسم المستخدم مستخدم');
      return;
    }
    final error = phoneError(dialCode, phone.text);
    if (error != null) {
      showGlassToast(context, error);
      return;
    }
    if (password.text.length < 6) {
      showGlassToast(context, 'كلمة السر قصيرة');
      return;
    }
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => OtpScreen(
              fullNumber: fullPhone(dialCode, phone.text),
              channel: channel,
              myName: name.text.trim(),
              myUsername: user,
            )));
  }

  void login() {
    if (identifier.text.trim().isEmpty) {
      showGlassToast(context, 'أدخل الرقم أو اسم المستخدم');
      return;
    }
    if (loginPassword.text.length < 6) {
      showGlassToast(context, 'كلمة السر قصيرة');
      return;
    }
    FocusScope.of(context).unfocus();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
          builder: (_) => HomeScreen(
                myName: 'أنا',
                myUsername: identifier.text.trim().replaceAll('@', ''),
                myNumber: identifier.text.trim(),
              )),
      (_) => false,
    );
  }

  Widget passwordField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      obscureText: !showPassword,
      style: const TextStyle(color: Colors.white),
      decoration: fieldDecoration(hint, icon: Icons.lock_rounded).copyWith(
        suffixIcon: IconButton(
          onPressed: () => setState(() => showPassword = !showPassword),
          icon: Icon(
              showPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
              color: Colors.white54, size: 21),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.of(context).viewInsets.bottom;
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: GlowBackground()),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(children: [
              const SizedBox(height: 26),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                width: keyboard > 0 ? 84 : 124,
                height: keyboard > 0 ? 84 : 124,
                child: const PlaneLogo(size: 124),
              ),
              const SizedBox(height: 10),
              const Text('SHADOW CHAT',
                  style: TextStyle(fontSize: 16, letterSpacing: 3.5, fontWeight: FontWeight.w300)),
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
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            color: isRegister == entry.$1 ? blue : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(entry.$2,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: isRegister == entry.$1
                                      ? Colors.white
                                      : Colors.white70)),
                        ),
                      ),
                    ),
                ]),
              ),
              const SizedBox(height: 18),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: isRegister
                    ? Column(
                        key: const ValueKey('register'),
                        children: [
                          TextField(
                              controller: name,
                              style: const TextStyle(color: Colors.white),
                              decoration:
                                  fieldDecoration('الاسم', icon: Icons.person_rounded)),
                          const SizedBox(height: 12),
                          UsernameField(controller: username, taken: takenNames),
                          const SizedBox(height: 12),
                          PhoneField(
                            controller: phone,
                            dialCode: dialCode,
                            onDialChanged: (v) => setState(() => dialCode = v),
                          ),
                          const SizedBox(height: 12),
                          passwordField(password, 'كلمة السر'),
                          const SizedBox(height: 20),
                          primaryButton(
                              'إرسال الرمز عبر واتساب', () => register('واتساب')),
                          const SizedBox(height: 10),
                          ghostButton(
                              'التأكيد عبر تيليجرام', () => register('تيليجرام')),
                        ],
                      )
                    : Column(
                        key: const ValueKey('login'),
                        children: [
                          TextField(
                              controller: identifier,
                              style: const TextStyle(color: Colors.white),
                              decoration: fieldDecoration('رقم الهاتف أو اسم المستخدم',
                                  icon: Icons.alternate_email_rounded)),
                          const SizedBox(height: 12),
                          passwordField(loginPassword, 'كلمة السر'),
                          const SizedBox(height: 20),
                          primaryButton('تسجيل الدخول', login),
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) => const ForgotScreen())),
                            child: const Text('هل نسيت كلمة السر؟',
                                style: TextStyle(color: blue)),
                          ),
                        ],
                      ),
              ),
              SizedBox(height: keyboard > 0 ? 24 : 84),
            ]),
          ),
        ),
        if (keyboard == 0) const KiraMark(),
      ]),
    );
  }
}

// ---------- نسيت كلمة السر ----------
class ForgotScreen extends StatefulWidget {
  const ForgotScreen({super.key});
  @override
  State<ForgotScreen> createState() => _ForgotScreenState();
}

class _ForgotScreenState extends State<ForgotScreen> {
  String dialCode = '+20';
  final phone = TextEditingController();

  void sendCode(String channel) {
    final error = phoneError(dialCode, phone.text);
    if (error != null) {
      showGlassToast(context, error);
      return;
    }
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => OtpScreen(
              fullNumber: fullPhone(dialCode, phone.text),
              channel: channel,
              myName: '',
              myUsername: '',
              isReset: true,
            )));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: GlowBackground()),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: IconButton(
                    onPressed: () => Navigator.pop(context),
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
              PhoneField(
                controller: phone,
                dialCode: dialCode,
                onDialChanged: (v) => setState(() => dialCode = v),
              ),
              const SizedBox(height: 18),
              primaryButton('إرسال الرمز عبر واتساب', () => sendCode('واتساب')),
              const SizedBox(height: 10),
              ghostButton('إرسال الرمز عبر تيليجرام', () => sendCode('تيليجرام')),
            ]),
          ),
        ),
      ]),
    );
  }
}

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});
  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final password = TextEditingController();
  final confirm = TextEditingController();
  bool show = false;

  Widget field(TextEditingController c, String hint) {
    return TextField(
      controller: c,
      obscureText: !show,
      style: const TextStyle(color: Colors.white),
      decoration: fieldDecoration(hint, icon: Icons.lock_rounded).copyWith(
        suffixIcon: IconButton(
          onPressed: () => setState(() => show = !show),
          icon: Icon(show ? Icons.visibility_off_rounded : Icons.visibility_rounded,
              color: Colors.white54, size: 21),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: GlowBackground()),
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
                if (password.text.length < 6) {
                  showGlassToast(context, 'كلمة السر قصيرة');
                  return;
                }
                if (password.text != confirm.text) {
                  showGlassToast(context, 'كلمتا السر غير متطابقتين');
                  return;
                }
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                  (_) => false,
                );
                showGlassToast(context, 'تم تغيير كلمة السر');
              }),
            ]),
          ),
        ),
      ]),
    );
  }
}

class OtpScreen extends StatefulWidget {
  final String fullNumber;
  final String channel;
  final String myName;
  final String myUsername;
  final bool isReset;
  const OtpScreen(
      {super.key,
      required this.fullNumber,
      required this.channel,
      required this.myName,
      required this.myUsername,
      this.isReset = false});
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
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
    final code = boxes.map((b) => b.text).join();
    if (code.length < 6) {
      showGlassToast(context, 'الرمز ناقص');
      return;
    }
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
                myNumber: widget.fullNumber,
              )),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: GlowBackground()),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded)),
              ),
              const SizedBox(height: 12),
              const PlaneLogo(size: 100),
              const SizedBox(height: 20),
              Text('أُرسل الرمز عبر ${widget.channel}',
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(widget.fullNumber,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(color: Colors.white60, fontSize: 15)),
              const SizedBox(height: 32),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(6, (i) {
                    return SizedBox(
                      width: 48, height: 58,
                      child: TextField(
                        controller: boxes[i],
                        focusNode: nodes[i],
                        autofocus: i == 0,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        style: const TextStyle(
                            fontSize: 23, fontWeight: FontWeight.bold, color: Colors.white),
                        decoration: InputDecoration(
                          counterText: '',
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.05),
                          contentPadding: EdgeInsets.zero,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.12))),
                          enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.12))),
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
                    );
                  }),
                ),
              ),
              const SizedBox(height: 26),
              primaryButton('تأكيد', verify),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: seconds == 0
                    ? () {
                        setState(() => seconds = 60);
                        showGlassToast(context, 'أُعيد إرسال الرمز');
                      }
                    : null,
                child: Text(
                  seconds > 0
                      ? 'إعادة الإرسال بعد $seconds ثانية'
                      : 'لم يصلك الرمز؟ إعادة الإرسال',
                  style: TextStyle(color: seconds > 0 ? Colors.white38 : blue),
                ),
              ),
              const SizedBox(height: 40),
            ]),
          ),
        ),
      ]),
    );
  }
}

enum ChatType { direct, group, channel }

class ChatItem {
  final String name;
  final String slug;
  String last;
  String time;
  int unread;
  bool online;
  bool pinned;
  bool muted;
  bool joined;
  bool blocked;
  bool saved;
  final ChatType type;
  final String members;
  ChatItem(this.name, this.last, this.time,
      {this.slug = '',
      this.unread = 0,
      this.online = false,
      this.pinned = false,
      this.muted = false,
      this.joined = true,
      this.blocked = false,
      this.saved = false,
      this.type = ChatType.direct,
      this.members = ''});

  String get link {
    if (type == ChatType.group) return 'shadowchat.app/g/$slug';
    if (type == ChatType.channel) return 'shadowchat.app/c/$slug';
    return 'shadowchat.app/u/$slug';
  }
}

class HomeScreen extends StatefulWidget {
  final String myName;
  final String myUsername;
  final String myNumber;
  const HomeScreen(
      {super.key, required this.myName, required this.myUsername, required this.myNumber});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  int filter = 0;
  String query = '';
  bool offlineMode = false;
  bool notifications = true;
  bool readReceipts = true;

  final chats = <ChatItem>[
    ChatItem('أحمد', 'سأرسل لك الملف الآن', '10:24',
        slug: 'ahmed', unread: 2, online: true, pinned: true, saved: true),
    ChatItem('سارة', 'هل رأيت التصميم الجديد؟', '09:41',
        slug: 'sara', unread: 1, online: true),
    ChatItem('أصدقاء الجامعة', 'محمود: نلتقي غدًا', '09:12',
        slug: 'uni_friends', unread: 5, type: ChatType.group, members: '24 عضوًا'),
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
    var list = chats
        .where((c) => c.type != ChatType.channel && c.name.contains(query))
        .toList();
    if (filter == 1) list = list.where((c) => c.type == ChatType.direct).toList();
    if (filter == 2) list = list.where((c) => c.type == ChatType.group).toList();
    list.sort((a, b) => (b.pinned ? 1 : 0).compareTo(a.pinned ? 1 : 0));
    return list;
  }

  List<ChatItem> get channels =>
      chats.where((c) => c.type == ChatType.channel).toList();

  void openChat(ChatItem c) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => ChatScreen(item: c)))
        .then((_) => setState(() {}));
  }

  void createMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: panel,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 14),
          ListTile(
            leading: const Icon(Icons.chat_bubble_rounded, color: blue),
            title: const Text('محادثة جديدة'),
            onTap: () {
              Navigator.pop(context);
              showGlassToast(context, 'اختر جهة اتصال لبدء محادثة');
            },
          ),
          ListTile(
            leading: const Icon(Icons.groups_rounded, color: blue),
            title: const Text('مجموعة جديدة'),
            onTap: () {
              Navigator.pop(context);
              createGroupOrChannel(ChatType.group);
            },
          ),
          ListTile(
            leading: const Icon(Icons.campaign_rounded, color: blue),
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
    final created = await Navigator.of(context).push<ChatItem>(
        MaterialPageRoute(builder: (_) => CreateScreen(type: type)));
    if (created != null) {
      setState(() {
        chats.insert(0, created);
        tab = type == ChatType.channel ? 1 : 0;
      });
      showGlassToast(context, 'تم الإنشاء');
    }
  }

  void chatOptions(ChatItem c) {
    showModalBottomSheet(
      context: context,
      backgroundColor: panel,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 12),
          Text(c.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ListTile(
            leading: Icon(
                c.muted ? Icons.notifications_rounded : Icons.notifications_off_rounded,
                color: blue),
            title: Text(c.muted ? 'إلغاء الكتم' : 'كتم الإشعارات'),
            onTap: () {
              setState(() => c.muted = !c.muted);
              Navigator.pop(context);
              showGlassToast(context, c.muted ? 'تم الكتم' : 'تم إلغاء الكتم');
            },
          ),
          ListTile(
            leading: Icon(c.pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                color: blue),
            title: Text(c.pinned ? 'إلغاء التثبيت' : 'تثبيت في الأعلى'),
            onTap: () {
              setState(() => c.pinned = !c.pinned);
              Navigator.pop(context);
            },
          ),
          if (c.type == ChatType.direct) ...[
            ListTile(
              leading: Icon(
                  c.saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: blue),
              title: Text(c.saved ? 'إزالة من المحفوظة' : 'حفظ عندي'),
              onTap: () {
                setState(() => c.saved = !c.saved);
                Navigator.pop(context);
                showGlassToast(context, c.saved ? 'تم الحفظ' : 'تمت الإزالة');
              },
            ),
            ListTile(
              leading: Icon(Icons.block_rounded,
                  color: c.blocked ? blue : Colors.redAccent),
              title: Text(c.blocked ? 'إلغاء الحظر' : 'حظر',
                  style: TextStyle(color: c.blocked ? Colors.white : Colors.redAccent)),
              onTap: () {
                setState(() => c.blocked = !c.blocked);
                Navigator.pop(context);
                showGlassToast(context, c.blocked ? 'تم الحظر' : 'تم إلغاء الحظر');
              },
            ),
          ],
          if (c.type != ChatType.direct)
            ListTile(
              leading: Icon(c.joined ? Icons.exit_to_app_rounded : Icons.group_add_rounded,
                  color: c.joined ? Colors.redAccent : blue),
              title: Text(
                c.type == ChatType.channel
                    ? (c.joined ? 'إلغاء الاشتراك' : 'اشتراك')
                    : (c.joined ? 'مغادرة المجموعة' : 'انضمام إلى المجموعة'),
                style: TextStyle(color: c.joined ? Colors.redAccent : Colors.white),
              ),
              onTap: () {
                setState(() => c.joined = !c.joined);
                Navigator.pop(context);
                showGlassToast(context, c.joined ? 'تم الانضمام' : 'تمت المغادرة');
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
        const Positioned.fill(child: GlowBackground()),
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
        if (tab == 0 || tab == 1)
          Positioned(
            left: 18, bottom: 96,
            child: GestureDetector(
              onTap: createMenu,
              child: Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                      colors: [Color(0xFF35B6F2), Color(0xFF0E7FC4)]),
                  boxShadow: [
                    BoxShadow(
                        color: blue.withValues(alpha: 0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 5))
                  ],
                ),
                child: const Icon(Icons.edit_rounded, color: Colors.white, size: 23),
              ),
            ),
          ),
        // الشريط جوه الشاشة فوق الخلفية، مفيش حتة سودا
        Positioned(
          left: 22, right: 22, bottom: 14,
          child: SafeArea(top: false, child: _glassNav()),
        ),
      ]),
    );
  }

  Widget _glassNav() {
    final items = [
      (Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, 'المحادثات'),
      (Icons.campaign_outlined, Icons.campaign_rounded, 'القنوات'),
      (Icons.radar_outlined, Icons.radar_rounded, 'القريبون'),
      (Icons.settings_outlined, Icons.settings_rounded, 'الإعدادات'),
    ];
    return BlurGlass(
      radius: 30,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: List.generate(items.length, (i) {
          final selected = tab == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => tab = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: selected ? blue.withValues(alpha: 0.22) : Colors.transparent,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                      color: selected ? blue.withValues(alpha: 0.35) : Colors.transparent),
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
    );
  }

  Widget _header(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Row(children: [
        Text(title,
            style: const TextStyle(
                fontSize: 16, letterSpacing: 2, fontWeight: FontWeight.w500)),
        const Spacer(),
        ringAvatar(
          radius: 15,
          child: Text(widget.myName.characters.first,
              style: const TextStyle(color: blue, fontWeight: FontWeight.bold)),
        ),
      ]),
    );
  }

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
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.05),
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(21),
                  borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.10))),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(21),
                  borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.10))),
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
                  color: selected ? blue : Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                      color: selected ? blue : Colors.white.withValues(alpha: 0.10)),
                ),
                child: Text(filters[i],
                    style: TextStyle(
                        fontSize: 13, color: selected ? Colors.white : Colors.white70)),
              ),
            );
          },
        ),
      ),
      Expanded(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 110),
          itemCount: visibleChats.length,
          itemBuilder: (_, i) => _chatCard(visibleChats[i]),
        ),
      ),
    ]);
  }

  Widget _channelsPage() {
    final mine = channels.where((c) => c.joined).toList();
    final discover = channels.where((c) => !c.joined).toList();
    Widget section(String title, List<ChatItem> list) {
      if (list.isEmpty) return const SizedBox.shrink();
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 14, 6, 8),
          child: Text(title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        ),
        for (final c in list) _chatCard(c),
      ]);
    }

    return Column(children: [
      _header('القنوات'),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(10, 4, 10, 110),
          children: [
            section('قنواتي', mine),
            section('اكتشف قنوات', discover),
          ],
        ),
      ),
    ]);
  }

  Widget _chatCard(ChatItem c) {
    final icon = c.type == ChatType.group
        ? Icons.groups_rounded
        : c.type == ChatType.channel
            ? Icons.campaign_rounded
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
                CircleAvatar(
                  radius: 23, backgroundColor: panel,
                  child: icon != null
                      ? Icon(icon, color: blue, size: 21)
                      : Text(c.name.characters.first,
                          style: const TextStyle(
                              color: blue, fontSize: 17, fontWeight: FontWeight.bold)),
                ),
                if (c.online)
                  Positioned(
                    bottom: 0, left: 0,
                    child: Container(
                      width: 11, height: 11,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2ECC71),
                        shape: BoxShape.circle,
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
                      child: Text(c.name,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: c.unread > 0 && !c.muted
                                  ? FontWeight.bold
                                  : FontWeight.w500)),
                    ),
                    if (c.pinned) ...[
                      const SizedBox(width: 5),
                      const Icon(Icons.push_pin_rounded, size: 12, color: Colors.white38),
                    ],
                    if (c.muted) ...[
                      const SizedBox(width: 5),
                      const Icon(Icons.notifications_off_rounded,
                          size: 13, color: Colors.white38),
                    ],
                    if (c.blocked) ...[
                      const SizedBox(width: 5),
                      const Icon(Icons.block_rounded, size: 13, color: Colors.redAccent),
                    ],
                  ]),
                  const SizedBox(height: 2),
                  Text(
                    c.blocked
                        ? 'محظور'
                        : c.type != ChatType.direct && !c.joined
                            ? '${c.members} · لم تنضم بعد'
                            : c.last,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
                      color: c.muted ? Colors.white24 : blue,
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
          child: Text('القريبون منك',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
        ),
      ),
      const PlaneLogo(size: 180),
      const SizedBox(height: 8),
      Text(offlineMode ? 'وضع عدم الاتصال يعمل، نبحث حولك الآن' : 'فعّل وضع عدم الاتصال للبحث حولك',
          style: const TextStyle(color: Colors.white60, fontSize: 13)),
      const SizedBox(height: 18),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 110),
          children: [
            for (final p in people)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Glass(
                  radius: 18,
                  child: ListTile(
                    dense: true,
                    leading: CircleAvatar(
                      radius: 23, backgroundColor: panel,
                      child: Text(p.$1.characters.first,
                          style: const TextStyle(
                              color: blue, fontSize: 17, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(p.$1, style: const TextStyle(fontSize: 15)),
                    subtitle: Text(p.$2,
                        style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    trailing: TextButton(
                      onPressed: () =>
                          openChat(ChatItem(p.$1, '', 'الآن', online: true)),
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
    final passwordController = TextEditingController();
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
          TextField(
            controller: passwordController,
            obscureText: true,
            style: const TextStyle(color: Colors.white),
            decoration: fieldDecoration('كلمة السر للتأكيد', icon: Icons.lock_rounded),
          ),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('إلغاء', style: TextStyle(color: Colors.white70))),
          TextButton(
              onPressed: () {
                if (passwordController.text.length < 6) {
                  showGlassToast(context, 'كلمة السر غير صحيحة');
                  return;
                }
                Navigator.pop(context, true);
              },
              child: const Text('حذف الحساب', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AuthScreen()), (_) => false);
      showGlassToast(context, 'سيُحذف حسابك بعد 30 يومًا');
    }
  }

  Widget _settingsPage() {
    Widget tile(IconData icon, String title,
        {String? sub, VoidCallback? onTap, Widget? trailing, Color? color}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Glass(
          radius: 18,
          child: ListTile(
            dense: true,
            leading: Icon(icon, color: color ?? blue),
            title: Text(title,
                style: TextStyle(fontSize: 15, color: color ?? Colors.white)),
            subtitle: sub == null
                ? null
                : Text(sub, style: const TextStyle(color: Colors.white54, fontSize: 12)),
            trailing: trailing ??
                const Icon(Icons.chevron_left_rounded, color: Colors.white38, size: 20),
            onTap: onTap,
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(10, 24, 10, 110),
      children: [
        const Padding(
          padding: EdgeInsets.only(right: 6, bottom: 16),
          child: Text('الإعدادات',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
        ),
        Glass(
          radius: 20,
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            ringAvatar(
              radius: 26,
              child: Text(widget.myName.characters.first,
                  style: const TextStyle(
                      color: blue, fontSize: 24, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.myName,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                if (widget.myUsername.isNotEmpty)
                  Text('@  ${widget.myUsername}',
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(color: blue, fontSize: 13)),
                Text(widget.myNumber,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(color: Colors.white54, fontSize: 13)),
              ]),
            ),
            IconButton(
                onPressed: () {},
                icon: const Icon(Icons.edit_rounded, color: blue)),
          ]),
        ),
        const SizedBox(height: 16),
        tile(Icons.lock_rounded, 'الخصوصية',
            sub: 'آخر ظهور، الصورة، من يمكنه مراسلتك', onTap: () {}),
        tile(Icons.notifications_rounded, 'الإشعارات',
            trailing: Switch(
              value: notifications,
              activeThumbColor: blue,
              onChanged: (v) => setState(() => notifications = v),
            )),
        tile(Icons.done_all_rounded, 'مؤشرات القراءة',
            trailing: Switch(
              value: readReceipts,
              activeThumbColor: blue,
              onChanged: (v) => setState(() => readReceipts = v),
            )),
        tile(Icons.bluetooth_rounded, 'وضع عدم الاتصال',
            sub: 'مراسلة القريبين عبر البلوتوث',
            trailing: Switch(
              value: offlineMode,
              activeThumbColor: blue,
              onChanged: (v) => setState(() => offlineMode = v),
            )),
        tile(Icons.block_rounded, 'المحظورون', onTap: () {}),
        tile(Icons.bookmark_rounded, 'المحفوظة', onTap: () {}),
        tile(Icons.language_rounded, 'اللغة', sub: 'العربية', onTap: () {}),
        tile(Icons.palette_rounded, 'المظهر', sub: 'داكن زجاجي', onTap: () {}),
        tile(Icons.storage_rounded, 'التخزين والبيانات', onTap: () {}),
        tile(Icons.help_rounded, 'المساعدة', onTap: () {}),
        tile(Icons.logout_rounded, 'تسجيل الخروج',
            color: Colors.redAccent,
            trailing: const SizedBox.shrink(),
            onTap: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const AuthScreen()), (_) => false)),
        tile(Icons.delete_forever_rounded, 'حذف الحساب',
            sub: 'فترة سماح 30 يومًا قبل الحذف النهائي',
            color: Colors.redAccent,
            trailing: const SizedBox.shrink(),
            onTap: deleteAccount),
        const SizedBox(height: 12),
        const Center(
            child: Text('®KIRA',
                style: TextStyle(color: Colors.white30, letterSpacing: 3, fontSize: 11))),
      ],
    );
  }
}

// ---------- إنشاء مجموعة أو قناة ----------
class CreateScreen extends StatefulWidget {
  final ChatType type;
  const CreateScreen({super.key, required this.type});
  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  final name = TextEditingController();
  final slug = TextEditingController();
  final description = TextEditingController();
  bool isPublic = true;

  bool get isChannel => widget.type == ChatType.channel;

  void create() {
    final s = slug.text.trim().toLowerCase();
    if (name.text.trim().isEmpty) {
      showGlassToast(context, 'أدخل الاسم');
      return;
    }
    if (!RegExp(r'^[a-z][a-z0-9_]{3,19}$').hasMatch(s)) {
      showGlassToast(context, 'الرابط غير صحيح');
      return;
    }
    if (takenNames.contains(s)) {
      showGlassToast(context, 'الرابط مستخدم');
      return;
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
        members: isChannel ? 'مشترك واحد' : 'عضو واحد',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: GlowBackground()),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(children: [
              Row(children: [
                IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded)),
                Text(isChannel ? 'قناة جديدة' : 'مجموعة جديدة',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 24),
              Stack(children: [
                CircleAvatar(
                  radius: 48, backgroundColor: panel,
                  child: Icon(
                      isChannel ? Icons.campaign_rounded : Icons.groups_rounded,
                      color: blue, size: 42),
                ),
                Positioned(
                  bottom: 0, left: 0,
                  child: CircleAvatar(
                    radius: 15, backgroundColor: blue,
                    child: const Icon(Icons.camera_alt_rounded,
                        size: 15, color: Colors.white),
                  ),
                ),
              ]),
              const SizedBox(height: 26),
              TextField(
                  controller: name,
                  style: const TextStyle(color: Colors.white),
                  decoration: fieldDecoration(isChannel ? 'اسم القناة' : 'اسم المجموعة',
                      icon: isChannel
                          ? Icons.campaign_rounded
                          : Icons.groups_rounded)),
              const SizedBox(height: 12),
              UsernameField(controller: slug, taken: takenNames),
              const SizedBox(height: 6),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'الرابط: shadowchat.app/${isChannel ? 'c' : 'g'}/${slug.text.trim().isEmpty ? '...' : slug.text.trim().toLowerCase()}',
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                  controller: description,
                  maxLines: 2,
                  style: const TextStyle(color: Colors.white),
                  decoration: fieldDecoration('الوصف', icon: Icons.notes_rounded)),
              const SizedBox(height: 12),
              Glass(
                radius: 20,
                child: ListTile(
                  dense: true,
                  leading: Icon(
                      isPublic ? Icons.public_rounded : Icons.lock_rounded,
                      color: blue),
                  title: Text(isPublic ? 'عامة' : 'خاصة',
                      style: const TextStyle(fontSize: 15)),
                  subtitle: Text(
                      isPublic
                          ? 'أي حد يقدر يلاقيها وينضم من الرابط'
                          : 'بالدعوة فقط، ومش بتظهر في البحث',
                      style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  trailing: Switch(
                    value: isPublic,
                    activeThumbColor: blue,
                    onChanged: (v) => setState(() => isPublic = v),
                  ),
                ),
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
}

class InfoScreen extends StatefulWidget {
  final ChatItem item;
  const InfoScreen({super.key, required this.item});
  @override
  State<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen> {
  @override
  Widget build(BuildContext context) {
    final c = widget.item;
    final title = c.type == ChatType.group
        ? 'معلومات المجموعة'
        : c.type == ChatType.channel
            ? 'معلومات القناة'
            : 'الملف الشخصي';
    Widget row(IconData icon, String text, {Color? color, VoidCallback? onTap, String? sub}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Glass(
          radius: 18,
          child: ListTile(
            dense: true,
            leading: Icon(icon, color: color ?? blue),
            title: Text(text,
                style: TextStyle(fontSize: 15, color: color ?? Colors.white)),
            subtitle: sub == null
                ? null
                : Text(sub,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.start,
                    style: const TextStyle(color: Colors.white54, fontSize: 12)),
            onTap: onTap,
          ),
        ),
      );
    }

    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: GlowBackground()),
        SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 30),
            children: [
              Row(children: [
                IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded)),
                Text(title,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 18),
              Center(
                child: ringAvatar(
                  radius: 46,
                  child: c.type == ChatType.direct
                      ? Text(c.name.characters.first,
                          style: const TextStyle(
                              color: blue, fontSize: 38, fontWeight: FontWeight.bold))
                      : Icon(
                          c.type == ChatType.group
                              ? Icons.groups_rounded
                              : Icons.campaign_rounded,
                          color: blue, size: 42),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                  child: Text(c.name,
                      style: const TextStyle(
                          fontSize: 21, fontWeight: FontWeight.bold))),
              const SizedBox(height: 5),
              Center(
                child: Text(
                  c.type == ChatType.direct ? '@  ${c.slug}' : c.members,
                  textDirection:
                      c.type == ChatType.direct ? TextDirection.ltr : TextDirection.rtl,
                  style: const TextStyle(color: blue, fontSize: 14),
                ),
              ),
              const SizedBox(height: 26),
              row(Icons.link_rounded, 'رابط الدعوة', sub: c.link, onTap: () {
                Clipboard.setData(ClipboardData(text: c.link));
                showGlassToast(context, 'تم نسخ الرابط');
              }),
              row(
                c.muted ? Icons.notifications_rounded : Icons.notifications_off_rounded,
                c.muted ? 'إلغاء الكتم' : 'كتم الإشعارات',
                onTap: () {
                  setState(() => c.muted = !c.muted);
                  showGlassToast(context, c.muted ? 'تم الكتم' : 'تم إلغاء الكتم');
                },
              ),
              if (c.type == ChatType.direct) ...[
                row(
                  c.saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  c.saved ? 'إزالة من المحفوظة' : 'حفظ عندي',
                  onTap: () {
                    setState(() => c.saved = !c.saved);
                    showGlassToast(context, c.saved ? 'تم الحفظ' : 'تمت الإزالة');
                  },
                ),
                row(Icons.call_rounded, 'مكالمة صوتية', onTap: () {}),
                row(Icons.videocam_rounded, 'مكالمة فيديو', onTap: () {}),
                row(
                  Icons.block_rounded,
                  c.blocked ? 'إلغاء الحظر' : 'حظر',
                  color: c.blocked ? blue : Colors.redAccent,
                  onTap: () {
                    setState(() => c.blocked = !c.blocked);
                    showGlassToast(context, c.blocked ? 'تم الحظر' : 'تم إلغاء الحظر');
                  },
                ),
              ],
              if (c.type != ChatType.direct)
                row(
                  c.joined ? Icons.exit_to_app_rounded : Icons.group_add_rounded,
                  c.type == ChatType.channel
                      ? (c.joined ? 'إلغاء الاشتراك' : 'اشتراك')
                      : (c.joined ? 'مغادرة المجموعة' : 'انضمام إلى المجموعة'),
                  color: c.joined ? Colors.redAccent : blue,
                  onTap: () {
                    setState(() => c.joined = !c.joined);
                    showGlassToast(context, c.joined ? 'تم الانضمام' : 'تمت المغادرة');
                  },
                ),
            ],
          ),
        ),
      ]),
    );
  }
}

class Msg {
  String text;
  final bool mine;
  final String time;
  final IconData? icon;
  final bool sticker;
  String? replyTo;
  String? reaction;
  bool deletedForAll;
  Msg(this.text, this.mine, this.time,
      {this.icon, this.sticker = false, this.replyTo, this.deletedForAll = false});
}

class ChatScreen extends StatefulWidget {
  final ChatItem item;
  const ChatScreen({super.key, required this.item});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final input = TextEditingController();
  late final List<Msg> messages;
  bool mediaPermission = false;
  bool showStickers = false;
  Msg? replyingTo;
  Msg? pinnedMessage;

  static const stickers = [
    '😂', '❤️', '🔥', '😍', '🥳', '😎', '🤔', '😴',
    '👍', '🙏', '💙', '✈️', '🌙', '⭐', '🎉', '😭',
    '🥰', '😅', '🤝', '💯', '👀', '🫡', '🍕', '☕',
  ];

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
                Msg('محمود: نلتقي غدًا', false, '09:10'),
                Msg('سارة: اتفقنا، الساعة الخامسة', false, '09:12'),
                Msg('تمام، سأكون هناك', true, '09:13'),
              ]
            : [
                Msg('مرحبًا، كيف حالك؟', false, '10:20'),
                Msg('بخير الحمد لله، وأنت؟', true, '10:22'),
                Msg(widget.item.last, false, widget.item.time),
              ];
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

  void sendSticker(String sticker) {
    setState(() {
      messages.add(Msg(sticker, true, 'الآن', sticker: true));
      widget.item.last = sticker;
      widget.item.time = 'الآن';
    });
  }

  void addMedia(String label, IconData icon) {
    setState(() {
      messages.add(Msg(label, true, 'الآن', icon: icon));
      widget.item.last = label;
      widget.item.time = 'الآن';
    });
  }

  void messageOptions(Msg m) {
    if (m.deletedForAll) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: panel,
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
                  child: Text(r, style: const TextStyle(fontSize: 27)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          ListTile(
            leading: const Icon(Icons.reply_rounded, color: blue),
            title: const Text('رد'),
            onTap: () {
              setState(() => replyingTo = m);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.copy_rounded, color: blue),
            title: const Text('نسخ'),
            onTap: () {
              Clipboard.setData(ClipboardData(text: m.text));
              Navigator.pop(context);
              showGlassToast(context, 'تم النسخ');
            },
          ),
          ListTile(
            leading: Icon(
                pinnedMessage == m
                    ? Icons.push_pin_rounded
                    : Icons.push_pin_outlined,
                color: blue),
            title: Text(pinnedMessage == m ? 'إلغاء تثبيت الرسالة' : 'تثبيت الرسالة'),
            onTap: () {
              setState(() => pinnedMessage = pinnedMessage == m ? null : m);
              Navigator.pop(context);
              showGlassToast(
                  context, pinnedMessage == m ? 'تم التثبيت' : 'تم إلغاء التثبيت');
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
              leading: const Icon(Icons.delete_forever_rounded, color: Colors.redAccent),
              title: const Text('حذف عند الكل',
                  style: TextStyle(color: Colors.redAccent)),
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
          content: const Text(
              'يحتاج SHADOW CHAT إلى الوصول إلى الصور والفيديوهات لإرسالها في المحادثات.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('رفض', style: TextStyle(color: Colors.white70))),
            TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('سماح', style: TextStyle(color: blue))),
          ],
        ),
      );
      if (allowed != true) {
        if (mounted) showGlassToast(context, 'لم يتم منح الصلاحية');
        return;
      }
      mediaPermission = true;
    }
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: panel,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _attachOption(Icons.image_rounded, 'صورة', () {
                Navigator.pop(context);
                addMedia('صورة', Icons.image_rounded);
              }),
              _attachOption(Icons.videocam_rounded, 'فيديو', () {
                Navigator.pop(context);
                addMedia('فيديو', Icons.videocam_rounded);
              }),
              _attachOption(Icons.insert_drive_file_rounded, 'ملف', () {
                Navigator.pop(context);
                addMedia('ملف', Icons.insert_drive_file_rounded);
              }),
              _attachOption(Icons.camera_alt_rounded, 'كاميرا', () {
                Navigator.pop(context);
                addMedia('صورة', Icons.camera_alt_rounded);
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _attachOption(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        CircleAvatar(
          radius: 27,
          backgroundColor: blue.withValues(alpha: 0.16),
          child: Icon(icon, color: blue, size: 25),
        ),
        const SizedBox(height: 7),
        Text(label, style: const TextStyle(fontSize: 13)),
      ]),
    );
  }

  String get subtitle {
    final c = widget.item;
    if (c.blocked) return 'محظور';
    if (c.type != ChatType.direct) return c.members;
    return c.online ? 'متصل الآن' : 'آخر ظهور قريبًا';
  }

  Widget _bubble(Msg m) {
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
            constraints:
                BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.74),
            decoration: BoxDecoration(
              color: m.mine
                  ? const Color(0xFF0E7FC4)
                  : Colors.white.withValues(alpha: 0.06),
              border: Border.all(
                  color: m.mine
                      ? Colors.transparent
                      : Colors.white.withValues(alpha: 0.08)),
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
                      border: const Border(
                          right: BorderSide(color: blue, width: 3)),
                    ),
                    child: Text(m.replyTo!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.white70)),
                  ),
                if (m.icon != null && !m.deletedForAll) ...[
                  Container(
                    width: 190, height: 130,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(m.icon, size: 44, color: Colors.white70),
                  ),
                  const SizedBox(height: 6),
                ],
                Text(
                  m.deletedForAll ? 'حُذفت هذه الرسالة' : m.text,
                  style: TextStyle(
                      fontSize: 15,
                      fontStyle:
                          m.deletedForAll ? FontStyle.italic : FontStyle.normal,
                      color: m.deletedForAll ? Colors.white60 : Colors.white),
                ),
                const SizedBox(height: 3),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(m.time,
                      style: const TextStyle(fontSize: 10, color: Colors.white54)),
                  if (m.mine && !m.deletedForAll) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.done_all_rounded,
                        size: 14, color: Colors.white70),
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
                child: Text(m.reaction!, style: const TextStyle(fontSize: 13)),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.item;
    final canWrite = c.type != ChatType.channel && c.joined && !c.blocked;
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: GlowBackground()),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(children: [
                IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded)),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.of(context)
                        .push(MaterialPageRoute(
                            builder: (_) => InfoScreen(item: c)))
                        .then((_) => setState(() {})),
                    child: Row(children: [
                      ringAvatar(
                        radius: 18,
                        child: c.type == ChatType.direct
                            ? Text(c.name.characters.first,
                                style: const TextStyle(
                                    color: blue, fontWeight: FontWeight.bold))
                            : Icon(
                                c.type == ChatType.group
                                    ? Icons.groups_rounded
                                    : Icons.campaign_rounded,
                                color: blue, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold)),
                              Text(subtitle,
                                  style: TextStyle(
                                      color: c.online && c.type == ChatType.direct
                                          ? const Color(0xFF2ECC71)
                                          : Colors.white54,
                                      fontSize: 12)),
                            ]),
                      ),
                    ]),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() => c.muted = !c.muted);
                    showGlassToast(context, c.muted ? 'تم الكتم' : 'تم إلغاء الكتم');
                  },
                  icon: Icon(c.muted
                      ? Icons.notifications_off_rounded
                      : Icons.notifications_rounded),
                ),
                if (c.type == ChatType.direct && !c.blocked)
                  IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.call_rounded)),
              ]),
            ),
            const Divider(color: Colors.white10, height: 1),
            if (pinnedMessage != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: blue.withValues(alpha: 0.10),
                child: Row(children: [
                  const Icon(Icons.push_pin_rounded, size: 15, color: blue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(pinnedMessage!.text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, color: Colors.white70)),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => pinnedMessage = null),
                    child: const Icon(Icons.close_rounded,
                        size: 17, color: Colors.white54),
                  ),
                ]),
              ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (_, i) {
                  final m = messages[i];
                  return Align(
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
                      child: Text(replyingTo!.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 13, color: Colors.white70)),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => replyingTo = null),
                      child: const Icon(Icons.close_rounded,
                          size: 17, color: Colors.white54),
                    ),
                  ]),
                ),
              ),
            if (c.blocked)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                child: ghostButton('إلغاء الحظر', () {
                  setState(() => c.blocked = false);
                  showGlassToast(context, 'تم إلغاء الحظر');
                }),
              )
            else if (!c.joined)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                child: primaryButton(
                  c.type == ChatType.channel ? 'اشتراك' : 'انضمام إلى المجموعة',
                  () {
                    setState(() => c.joined = true);
                    showGlassToast(context, 'تم الانضمام');
                  },
                ),
              )
            else if (c.type == ChatType.channel)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                child: ghostButton('إلغاء الاشتراك', () {
                  setState(() => c.joined = false);
                  showGlassToast(context, 'تم إلغاء الاشتراك');
                }),
              )
            else if (canWrite) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                child: Row(children: [
                  GestureDetector(
                    onTap: attach,
                    child: Container(
                      width: 46, height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.06),
                        border: Border.all(
                            color: blue.withValues(alpha: 0.35)),
                      ),
                      child: const Icon(Icons.add_rounded, color: blue, size: 24),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: input,
                      style: const TextStyle(color: Colors.white),
                      decoration: fieldDecoration('اكتب رسالة').copyWith(
                        suffixIcon: IconButton(
                          onPressed: () =>
                              setState(() => showStickers = !showStickers),
                          icon: Icon(
                              showStickers
                                  ? Icons.keyboard_rounded
                                  : Icons.emoji_emotions_rounded,
                              color: blue, size: 23),
                        ),
                      ),
                      onSubmitted: (_) => send(),
                      onTap: () => setState(() => showStickers = false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: send,
                    child: Container(
                      width: 52, height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                            colors: [Color(0xFF35B6F2), Color(0xFF0E7FC4)]),
                        boxShadow: [
                          BoxShadow(
                              color: blue.withValues(alpha: 0.4),
                              blurRadius: 14,
                              offset: const Offset(0, 4))
                        ],
                      ),
                      // طيارة ورقية
                      child: const Icon(Icons.send_rounded,
                          color: Colors.white, size: 23),
                    ),
                  ),
                ]),
              ),
              if (showStickers)
                Container(
                  height: 210,
                  padding: const EdgeInsets.all(14),
                  child: GridView.count(
                    crossAxisCount: 6,
                    children: [
                      for (final s in stickers)
                        GestureDetector(
                          onTap: () => sendSticker(s),
                          child: Center(
                              child: Text(s, style: const TextStyle(fontSize: 34))),
                        ),
                    ],
                  ),
                ),
            ],
          ]),
        ),
      ]),
    );
  }
}
