import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const ShadowApp());

const bg = Color(0xFF163A5C);
const panel = Color(0xFF1D4A73);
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
              colors: [Color(0xFF265A87), Color(0xFF1D4A73), Color(0xFF1A456B)],
            ),
          ),
        ),
      ),
      Positioned(
        left: -80, right: -80, bottom: -140, height: 320,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [blue.withValues(alpha: 0.22), Colors.transparent],
            ),
          ),
        ),
      ),
      Positioned(
        left: -60, right: -60, top: -120, height: 300,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [blue.withValues(alpha: 0.16), Colors.transparent],
            ),
          ),
        ),
      ),
    ]);
  }
}

// زجاجي خفيف من غير ضبابية، عشان الأداء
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
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.11)),
      ),
      child: child,
    );
  }
}

// ضبابية للشريط السفلي والتنبيه بس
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
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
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
                  color: const Color(0xFF0E7FC4).withValues(alpha: 0.32),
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
          style: TextStyle(color: Colors.white60, letterSpacing: 3, fontSize: 12)),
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
        Paint()..color = Colors.white.withValues(alpha: 0.04));
    canvas.drawCircle(
        center, r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Colors.white.withValues(alpha: 0.10));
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
        side: BorderSide(color: blue.withValues(alpha: 0.55)),
        backgroundColor: Colors.white.withValues(alpha: 0.04),
      ),
      onPressed: onTap,
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 15)),
    ),
  );
}

InputDecoration fieldDecoration(String hint, {IconData? icon}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.white54),
    prefixIcon: icon == null ? null : Icon(icon, color: Colors.white54, size: 21),
    filled: true,
    fillColor: Colors.white.withValues(alpha: 0.06),
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(27),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.13))),
    enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(27),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.13))),
    focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(27),
        borderSide: const BorderSide(color: blue)),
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

// ---------- إنشاء حساب / تسجيل دخول ----------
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
  final identifier = TextEditingController(); // رقم أو اسم مستخدم
  final loginPassword = TextEditingController();

  final taken = {'ahmed', 'sara', 'shadow', 'kira', 'admin', 'mohamed', 'nour'};

  String get user => username.text.trim().toLowerCase();
  bool get userValid => RegExp(r'^[a-z][a-z0-9_]{3,19}$').hasMatch(user);
  bool get userTaken => taken.contains(user);
  List<String> get suggestions {
    if (!userValid || !userTaken) return [];
    return ['${user}_1', '${user}2026', 'the_$user', '${user}_official']
        .where((o) => !taken.contains(o))
        .toList();
  }

  String? validatePhone() {
    var number = phone.text.trim();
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

  String get fullNumber {
    var number = phone.text.trim();
    if (dialCode == '+20' && number.startsWith('0')) number = number.substring(1);
    return '$dialCode$number';
  }

  void register(String channel) {
    if (name.text.trim().isEmpty) {
      showGlassToast(context, 'أدخل اسمك');
      return;
    }
    if (!userValid) {
      showGlassToast(context, 'اسم المستخدم غير صحيح');
      return;
    }
    if (userTaken) {
      showGlassToast(context, 'اسم المستخدم مستخدم');
      return;
    }
    final phoneError = validatePhone();
    if (phoneError != null) {
      showGlassToast(context, phoneError);
      return;
    }
    if (password.text.length < 6) {
      showGlassToast(context, 'كلمة السر قصيرة');
      return;
    }
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => OtpScreen(
              fullNumber: fullNumber,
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

  Widget usernameField() {
    return TextField(
      controller: username,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.start,
      autocorrect: false,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_]'))],
      onChanged: (_) => setState(() {}),
      style: const TextStyle(color: Colors.white),
      decoration: fieldDecoration('').copyWith(
        hintText: '',
        prefixText: '@  ',
        prefixStyle: const TextStyle(color: blue, fontSize: 16, fontWeight: FontWeight.w600),
        suffixIcon: user.isEmpty
            ? null
            : Icon(
                userValid && !userTaken
                    ? Icons.check_circle_rounded
                    : Icons.cancel_rounded,
                color: userValid && !userTaken
                    ? const Color(0xFF2ECC71)
                    : Colors.redAccent,
                size: 20),
      ),
    );
  }

  Widget passwordField(TextEditingController controller) {
    return TextField(
      controller: controller,
      obscureText: !showPassword,
      style: const TextStyle(color: Colors.white),
      decoration: fieldDecoration('كلمة السر', icon: Icons.lock_rounded).copyWith(
        suffixIcon: IconButton(
          onPressed: () => setState(() => showPassword = !showPassword),
          icon: Icon(
              showPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
              color: Colors.white54, size: 21),
        ),
      ),
    );
  }

  Widget phoneField() {
    return Glass(
      radius: 27,
      child: Row(children: [
        InkWell(
          borderRadius: BorderRadius.circular(27),
          onTap: () async {
            final picked = await showCountryPicker(context, dialCode);
            if (picked != null) setState(() => dialCode = picked);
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
            controller: phone,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.start,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(fontSize: 16, color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'رقم الهاتف',
              hintStyle: TextStyle(color: Colors.white54),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
        ),
      ]),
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
              // إنشاء حساب / تسجيل دخول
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
                            color: isRegister == entry.$1
                                ? blue
                                : Colors.transparent,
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
                          usernameField(),
                          if (user.isNotEmpty) ...[
                            const SizedBox(height: 9),
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                !userValid
                                    ? 'إنجليزي فقط، يبدأ بحرف، من 4 إلى 20 حرفًا'
                                    : userTaken
                                        ? 'هذا الاسم مستخدم، جرّب أحد الاقتراحات'
                                        : 'الاسم متاح',
                                style: TextStyle(
                                    fontSize: 13,
                                    color: userValid && !userTaken
                                        ? const Color(0xFF2ECC71)
                                        : Colors.white70),
                              ),
                            ),
                            if (suggestions.isNotEmpty) ...[
                              const SizedBox(height: 9),
                              Wrap(
                                spacing: 8, runSpacing: 8,
                                children: [
                                  for (final s in suggestions)
                                    GestureDetector(
                                      onTap: () =>
                                          setState(() => username.text = s),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 14, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: blue.withValues(alpha: 0.18),
                                          borderRadius: BorderRadius.circular(18),
                                          border: Border.all(
                                              color: blue.withValues(alpha: 0.45)),
                                        ),
                                        child: Text('@  $s',
                                            textDirection: TextDirection.ltr,
                                            style: const TextStyle(
                                                color: blue, fontSize: 13)),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ],
                          const SizedBox(height: 12),
                          phoneField(),
                          const SizedBox(height: 12),
                          passwordField(password),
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
                          passwordField(loginPassword),
                          const SizedBox(height: 20),
                          primaryButton('تسجيل الدخول', login),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () =>
                                showGlassToast(context, 'سيصلك رمز الاستعادة'),
                            child: const Text('نسيت كلمة السر؟',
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

class OtpScreen extends StatefulWidget {
  final String fullNumber;
  final String channel;
  final String myName;
  final String myUsername;
  const OtpScreen(
      {super.key,
      required this.fullNumber,
      required this.channel,
      required this.myName,
      required this.myUsername});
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
                  style: const TextStyle(color: Colors.white70, fontSize: 15)),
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
                          fillColor: Colors.white.withValues(alpha: 0.06),
                          contentPadding: EdgeInsets.zero,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.13))),
                          enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.13))),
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
                  style: TextStyle(color: seconds > 0 ? Colors.white54 : blue),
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

  List<ChatItem> get visible {
    var list = chats.where((c) => c.name.contains(query)).toList();
    if (filter == 1) list = list.where((c) => c.type == ChatType.direct).toList();
    if (filter == 2) list = list.where((c) => c.type == ChatType.group).toList();
    if (filter == 3) list = list.where((c) => c.type == ChatType.channel).toList();
    list.sort((a, b) => (b.pinned ? 1 : 0).compareTo(a.pinned ? 1 : 0));
    return list;
  }

  void openChat(ChatItem c) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => ChatScreen(item: c)))
        .then((_) => setState(() {}));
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
    final pages = [_chatsPage(), _nearbyPage(), _settingsPage()];
    return Scaffold(
      extendBody: true,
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
      ]),
      floatingActionButton: tab == 0
          ? Padding(
              padding: const EdgeInsets.only(bottom: 72),
              child: FloatingActionButton(
                backgroundColor: blue,
                onPressed: () => showGlassToast(context, 'اختر جهة اتصال لبدء محادثة'),
                child: const Icon(Icons.edit_rounded, color: Colors.white),
              ),
            )
          : null,
      bottomNavigationBar: _glassNav(),
    );
  }

  Widget _glassNav() {
    final items = [
      (Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, 'المحادثات'),
      (Icons.radar_rounded, Icons.radar_rounded, 'القريبون'),
      (Icons.settings_outlined, Icons.settings_rounded, 'الإعدادات'),
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 14),
        child: BlurGlass(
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
                      color: selected ? blue.withValues(alpha: 0.24) : Colors.transparent,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                          color: selected ? blue.withValues(alpha: 0.38) : Colors.transparent),
                    ),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(selected ? items[i].$2 : items[i].$1,
                          size: 22, color: selected ? blue : Colors.white70),
                      const SizedBox(height: 3),
                      Text(items[i].$3,
                          style: TextStyle(
                              fontSize: 12,
                              color: selected ? Colors.white : Colors.white70)),
                    ]),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _chatsPage() {
    final filters = ['الكل', 'محادثات', 'مجموعات', 'قنوات'];
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 6),
        child: Row(children: [
          const Text('SHADOW CHAT',
              style: TextStyle(fontSize: 16, letterSpacing: 2.5, fontWeight: FontWeight.w400)),
          const Spacer(),
          CircleAvatar(
            radius: 17, backgroundColor: panel,
            child: Text(widget.myName.characters.first,
                style: const TextStyle(color: blue, fontWeight: FontWeight.bold)),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 6),
        child: SizedBox(
          height: 42,
          child: TextField(
            onChanged: (v) => setState(() => query = v.trim()),
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'ابحث عن محادثة أو مجموعة أو قناة',
              hintStyle: const TextStyle(color: Colors.white54, fontSize: 13),
              prefixIcon: const Icon(Icons.search_rounded, size: 19, color: Colors.white54),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.06),
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(21),
                  borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.11))),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(21),
                  borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.11))),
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
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 4),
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
                  color: selected ? blue : Colors.white.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                      color: selected ? blue : Colors.white.withValues(alpha: 0.11)),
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
          // المستطيلات أضيق، مسافة من الجناب
          padding: const EdgeInsets.fromLTRB(28, 8, 28, 110),
          itemCount: visible.length,
          itemBuilder: (_, i) => _chatCard(visible[i]),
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
                      const Icon(Icons.push_pin_rounded, size: 12, color: Colors.white54),
                    ],
                    if (c.muted) ...[
                      const SizedBox(width: 5),
                      const Icon(Icons.notifications_off_rounded,
                          size: 13, color: Colors.white54),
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
                        color: c.unread > 0 && !c.muted ? Colors.white : Colors.white60),
                  ),
                ]),
              ),
              const SizedBox(width: 8),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(c.time,
                    style: TextStyle(
                        fontSize: 11,
                        color: c.unread > 0 && !c.muted ? blue : Colors.white54)),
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
          style: const TextStyle(color: Colors.white70, fontSize: 13)),
      const SizedBox(height: 18),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(28, 0, 28, 110),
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
                        style: const TextStyle(color: Colors.white60, fontSize: 12)),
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

  Widget _settingsPage() {
    Widget tile(IconData icon, String title,
        {String? sub, VoidCallback? onTap, Widget? trailing}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Glass(
          radius: 18,
          child: ListTile(
            dense: true,
            leading: Icon(icon, color: blue),
            title: Text(title, style: const TextStyle(fontSize: 15)),
            subtitle: sub == null
                ? null
                : Text(sub, style: const TextStyle(color: Colors.white60, fontSize: 12)),
            trailing: trailing ??
                const Icon(Icons.chevron_left_rounded, color: Colors.white54, size: 20),
            onTap: onTap,
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 110),
      children: [
        const Padding(
          padding: EdgeInsets.only(right: 4, bottom: 16),
          child: Text('الإعدادات',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
        ),
        Glass(
          radius: 20,
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            CircleAvatar(
              radius: 28, backgroundColor: panel,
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
                    style: const TextStyle(color: Colors.white60, fontSize: 13)),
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
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Glass(
            radius: 18,
            child: ListTile(
              dense: true,
              leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
              title: const Text('تسجيل الخروج',
                  style: TextStyle(color: Colors.redAccent, fontSize: 15)),
              onTap: () => Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const AuthScreen()), (_) => false),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Center(
            child: Text('®KIRA',
                style: TextStyle(color: Colors.white38, letterSpacing: 3, fontSize: 11))),
      ],
    );
  }
}

// ---------- صفحة المعلومات: الرابط والحظر والحفظ هنا ----------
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
                    style: const TextStyle(color: Colors.white60, fontSize: 12)),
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
            padding: const EdgeInsets.fromLTRB(28, 8, 28, 30),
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
                child: CircleAvatar(
                  radius: 48, backgroundColor: panel,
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
                  c.type == ChatType.direct
                      ? '@  ${c.slug}'
                      : c.members,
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

class ChatScreen extends StatefulWidget {
  final ChatItem item;
  const ChatScreen({super.key, required this.item});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final input = TextEditingController();
  late final List<(String, bool, String, IconData?)> messages;
  bool mediaPermission = false;

  @override
  void initState() {
    super.initState();
    widget.item.unread = 0;
    messages = widget.item.type == ChatType.channel
        ? [
            ('مرحبًا بكم في ${widget.item.name}', false, '08:30', null),
            ('سننشر هنا كل جديد أولًا بأول', false, '08:31', null),
          ]
        : widget.item.type == ChatType.group
            ? [
                ('محمود: نلتقي غدًا', false, '09:10', null),
                ('سارة: اتفقنا، الساعة الخامسة', false, '09:12', null),
                ('تمام، سأكون هناك', true, '09:13', null),
              ]
            : [
                ('مرحبًا، كيف حالك؟', false, '10:20', null),
                ('بخير الحمد لله، وأنت؟', true, '10:22', null),
                (widget.item.last, false, widget.item.time, null),
              ];
  }

  void send() {
    final text = input.text.trim();
    if (text.isEmpty) return;
    setState(() {
      messages.add((text, true, 'الآن', null));
      widget.item.last = text;
      widget.item.time = 'الآن';
      input.clear();
    });
  }

  void addMedia(String label, IconData icon) {
    setState(() {
      messages.add((label, true, 'الآن', icon));
      widget.item.last = label;
      widget.item.time = 'الآن';
    });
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
          backgroundColor: blue.withValues(alpha: 0.20),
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
                // الدوس على الاسم أو الصورة يفتح المعلومات، وهناك الرابط
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.of(context)
                        .push(MaterialPageRoute(
                            builder: (_) => InfoScreen(item: c)))
                        .then((_) => setState(() {})),
                    child: Row(children: [
                      CircleAvatar(
                        radius: 20, backgroundColor: panel,
                        child: c.type == ChatType.direct
                            ? Text(c.name.characters.first,
                                style: const TextStyle(
                                    color: blue, fontWeight: FontWeight.bold))
                            : Icon(
                                c.type == ChatType.group
                                    ? Icons.groups_rounded
                                    : Icons.campaign_rounded,
                                color: blue, size: 21),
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
                                          : Colors.white60,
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
            const Divider(color: Colors.white12, height: 1),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (_, i) {
                  final m = messages[i];
                  final mine = m.$2;
                  return Align(
                    alignment: mine
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.centerStart,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 7),
                      constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.74),
                      decoration: BoxDecoration(
                        color: mine
                            ? const Color(0xFF0E7FC4)
                            : Colors.white.withValues(alpha: 0.08),
                        border: Border.all(
                            color: mine
                                ? Colors.transparent
                                : Colors.white.withValues(alpha: 0.10)),
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(18),
                          topRight: const Radius.circular(18),
                          bottomLeft: Radius.circular(mine ? 18 : 4),
                          bottomRight: Radius.circular(mine ? 4 : 18),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (m.$4 != null) ...[
                            Container(
                              width: 190, height: 130,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(m.$4, size: 44, color: Colors.white70),
                            ),
                            const SizedBox(height: 6),
                          ],
                          Text(m.$1, style: const TextStyle(fontSize: 15)),
                          const SizedBox(height: 3),
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            Text(m.$3,
                                style: const TextStyle(
                                    fontSize: 10, color: Colors.white60)),
                            if (mine) ...[
                              const SizedBox(width: 4),
                              const Icon(Icons.done_all_rounded,
                                  size: 14, color: Colors.white70),
                            ],
                          ]),
                        ],
                      ),
                    ),
                  );
                },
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
            else if (canWrite)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                child: Row(children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    child: IconButton(
                      onPressed: attach,
                      icon: const Icon(Icons.add_rounded, color: blue),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: input,
                      style: const TextStyle(color: Colors.white),
                      decoration: fieldDecoration('اكتب رسالة'),
                      onSubmitted: (_) => send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 26, backgroundColor: blue,
                    child: IconButton(
                      onPressed: send,
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }
}
