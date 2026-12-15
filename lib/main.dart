import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const ShadowApp());

const bg = Color(0xFF0A1420);
const panel = Color(0xFF10233A);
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
        textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Roboto'),
      ),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const SplashScreen(),
    );
  }
}

// ---------- أساسيات التصميم ----------
class GlowBackground extends StatelessWidget {
  const GlowBackground({super.key});
  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF16334E), Color(0xFF0C1B2C), Color(0xFF0A1624)],
        ),
      ),
    );
  }
}

// زجاجي شفاف
class Glass extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  const Glass({super.key, required this.child, this.radius = 22, this.padding});
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.055),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
          ),
          child: child,
        ),
      ),
    );
  }
}

// تنبيه زجاجي عائم عصري
void showGlassToast(BuildContext context, String message, {bool error = true}) {
  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => Positioned(
      left: 20, right: 20,
      bottom: MediaQuery.of(context).viewInsets.bottom + 28,
      child: Material(
        color: Colors.transparent,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          builder: (_, v, child) => Opacity(
            opacity: v,
            child: Transform.translate(offset: Offset(0, 18 * (1 - v)), child: child),
          ),
          child: Glass(
            radius: 20,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(children: [
              Icon(error ? Icons.info_outline : Icons.check_circle_outline,
                  color: error ? const Color(0xFFFFC24B) : const Color(0xFF2ECC71)),
              const SizedBox(width: 10),
              Expanded(child: Text(message, style: const TextStyle(fontSize: 15))),
            ]),
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  Timer(const Duration(seconds: 3), () => entry.remove());
}

class KiraMark extends StatelessWidget {
  const KiraMark({super.key});
  @override
  Widget build(BuildContext context) {
    return const Positioned(
      left: 0, right: 0, bottom: 48,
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

InputDecoration fieldDecoration(String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.white38),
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

// ---------- أول واجهة ----------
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
            FadeTransition(opacity: a, child: const LoginScreen()),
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
            decoration: fieldDecoration('ابحث عن دولة أو رمز'),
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
                    const Icon(Icons.check_circle, color: blue, size: 20),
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

// ---------- تسجيل الدخول ----------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String dialCode = '+20';
  final phone = TextEditingController();

  void goOtp(String channel) {
    var number = phone.text.trim().replaceAll(' ', '');
    if (number.isEmpty) {
      showGlassToast(context, 'أدخل رقم الهاتف أولًا');
      return;
    }
    if (dialCode == '+20') {
      if (number.startsWith('0')) number = number.substring(1);
      if (number.length < 10) {
        showGlassToast(context, 'الرقم أقصر من المطلوب، الرقم المصري 10 أرقام بعد رمز الدولة');
        return;
      }
      if (number.length > 10) {
        showGlassToast(context, 'الرقم أطول من المطلوب، الرقم المصري 10 أرقام بعد رمز الدولة');
        return;
      }
      if (!number.startsWith('1')) {
        showGlassToast(context, 'الرقم المصري يبدأ برقم 1 بعد رمز الدولة');
        return;
      }
    } else {
      if (number.length < 7) {
        showGlassToast(context, 'الرقم أقصر من المطلوب');
        return;
      }
      if (number.length > 12) {
        showGlassToast(context, 'الرقم أطول من المطلوب');
        return;
      }
    }
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => OtpScreen(fullNumber: '$dialCode$number', channel: channel)));
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.of(context).viewInsets.bottom;
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: GlowBackground()),
        SafeArea(
          child: AnimatedPadding(
            // الخانة والزراران يرتفعون مع لوحة المفاتيح بنعومة
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.only(bottom: keyboard > 0 ? 12 : 0),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(children: [
                const SizedBox(height: 48),
                const PlaneLogo(size: 140),
                const SizedBox(height: 14),
                const Text('SHADOW CHAT',
                    style: TextStyle(fontSize: 17, letterSpacing: 3.5, fontWeight: FontWeight.w300)),
                const Spacer(),
                Glass(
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
                          hintStyle: TextStyle(color: Colors.white38),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 16),
                        ),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 14),
                primaryButton('إرسال الرمز عبر واتساب', () => goOtp('واتساب')),
                const SizedBox(height: 10),
                ghostButton('التأكيد عبر تيليجرام', () => goOtp('تيليجرام')),
                SizedBox(height: keyboard > 0 ? 16 : 96),
              ]),
            ),
          ),
        ),
        if (keyboard == 0) const KiraMark(),
      ]),
    );
  }
}

// ---------- رمز التحقق ----------
class OtpScreen extends StatefulWidget {
  final String fullNumber;
  final String channel;
  const OtpScreen({super.key, required this.fullNumber, required this.channel});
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
      showGlassToast(context, 'الرمز ناقص، أدخل الأرقام الستة كاملة');
      return;
    }
    Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => SetupScreen(fullNumber: widget.fullNumber)));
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
                    icon: const Icon(Icons.arrow_back)),
              ),
              const SizedBox(height: 16),
              const PlaneLogo(size: 104),
              const SizedBox(height: 22),
              Text('أُرسل الرمز عبر ${widget.channel}',
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(widget.fullNumber,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(color: Colors.white60, fontSize: 15)),
              const SizedBox(height: 34),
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
                        showGlassToast(context, 'أُعيد إرسال الرمز', error: false);
                      }
                    : null,
                child: Text(
                  seconds > 0
                      ? 'إعادة الإرسال بعد $seconds ثانية'
                      : 'لم يصلك الرمز؟ إعادة الإرسال',
                  style: TextStyle(color: seconds > 0 ? Colors.white38 : blue),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

// ---------- إعداد الحساب ----------
class SetupScreen extends StatefulWidget {
  final String fullNumber;
  const SetupScreen({super.key, required this.fullNumber});
  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final name = TextEditingController();
  final username = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: GlowBackground()),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(children: [
              const SizedBox(height: 44),
              Stack(children: [
                CircleAvatar(
                  radius: 54,
                  backgroundColor: panel,
                  child: Icon(Icons.person, size: 54, color: blue.withValues(alpha: 0.8)),
                ),
                Positioned(
                  bottom: 0, left: 0,
                  child: CircleAvatar(
                    radius: 17, backgroundColor: blue,
                    child: const Icon(Icons.camera_alt, size: 17, color: Colors.white),
                  ),
                ),
              ]),
              const SizedBox(height: 16),
              const Text('مرحبًا بك في SHADOW CHAT',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              const SizedBox(height: 34),
              TextField(
                  controller: name,
                  style: const TextStyle(color: Colors.white),
                  decoration: fieldDecoration('الاسم')),
              const SizedBox(height: 12),
              TextField(
                controller: username,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.start,
                style: const TextStyle(color: Colors.white),
                decoration: fieldDecoration('@اسم المستخدم'),
              ),
              const SizedBox(height: 26),
              primaryButton('ابدأ', () {
                if (name.text.trim().isEmpty) {
                  showGlassToast(context, 'أدخل اسمك أولًا');
                  return;
                }
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                      builder: (_) => HomeScreen(
                            myName: name.text.trim(),
                            myUsername: username.text.trim(),
                            myNumber: widget.fullNumber,
                          )),
                  (_) => false,
                );
              }),
              const SizedBox(height: 40),
            ]),
          ),
        ),
      ]),
    );
  }
}

// ---------- البيانات ----------
enum ChatType { direct, group, channel }

class ChatItem {
  final String name;
  String last;
  String time;
  int unread;
  bool online;
  bool pinned;
  bool muted;
  bool joined;
  final ChatType type;
  final String members;
  ChatItem(this.name, this.last, this.time,
      {this.unread = 0,
      this.online = false,
      this.pinned = false,
      this.muted = false,
      this.joined = true,
      this.type = ChatType.direct,
      this.members = ''});
}

// ---------- الواجهة الرئيسية ----------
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
  int filter = 0; // الكل، محادثات، مجموعات، قنوات
  String query = '';
  bool offlineMode = false;
  bool notifications = true;
  bool readReceipts = true;

  final chats = <ChatItem>[
    ChatItem('أحمد', 'سأرسل لك الملف الآن', '10:24', unread: 2, online: true, pinned: true),
    ChatItem('سارة', 'هل رأيت التصميم الجديد؟', '09:41', unread: 1, online: true),
    ChatItem('أصدقاء الجامعة', 'محمود: نلتقي غدًا', '09:12',
        unread: 5, type: ChatType.group, members: '24 عضوًا'),
    ChatItem('أخبار التقنية', 'إطلاق تحديث جديد اليوم', '08:30',
        unread: 3, type: ChatType.channel, members: '12 ألف مشترك'),
    ChatItem('محمود', 'نلتقي غدًا إن شاء الله', 'أمس'),
    ChatItem('نور', '😂😂', 'أمس', online: true),
    ChatItem('مطورون عرب', 'من جرّب الإصدار الأخير؟', 'أمس',
        type: ChatType.group, members: '340 عضوًا', joined: false),
    ChatItem('تصميم واجهات', 'أفكار جديدة للوضع الليلي', 'الاثنين',
        type: ChatType.channel, members: '8 آلاف مشترك', joined: false),
    ChatItem('كريم', 'هل أنهيت العمل؟', 'الاثنين'),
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
            leading: Icon(c.muted ? Icons.volume_up_outlined : Icons.volume_off_outlined, color: blue),
            title: Text(c.muted ? 'إلغاء الكتم' : 'كتم الإشعارات'),
            onTap: () {
              setState(() => c.muted = !c.muted);
              Navigator.pop(context);
              showGlassToast(context, c.muted ? 'تم كتم ${c.name}' : 'تم إلغاء كتم ${c.name}',
                  error: false);
            },
          ),
          ListTile(
            leading: Icon(c.pinned ? Icons.push_pin : Icons.push_pin_outlined, color: blue),
            title: Text(c.pinned ? 'إلغاء التثبيت' : 'تثبيت في الأعلى'),
            onTap: () {
              setState(() => c.pinned = !c.pinned);
              Navigator.pop(context);
            },
          ),
          if (c.type != ChatType.direct)
            ListTile(
              leading: Icon(c.joined ? Icons.exit_to_app : Icons.group_add_outlined,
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
                showGlassToast(
                    context,
                    c.joined ? 'تم الانضمام إلى ${c.name}' : 'غادرت ${c.name}',
                    error: false);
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
              padding: const EdgeInsets.only(bottom: 76),
              child: FloatingActionButton(
                backgroundColor: blue,
                onPressed: () => showGlassToast(context, 'اختر جهة اتصال لبدء محادثة', error: false),
                child: const Icon(Icons.edit, color: Colors.white),
              ),
            )
          : null,
      bottomNavigationBar: _glassNav(),
    );
  }

  // الشريط السفلي الزجاجي العائم
  Widget _glassNav() {
    final items = [
      (Icons.chat_bubble_outline, Icons.chat_bubble, 'المحادثات'),
      (Icons.radar, Icons.radar, 'القريبون'),
      (Icons.settings_outlined, Icons.settings, 'الإعدادات'),
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 14),
        child: Glass(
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
                      color: selected
                          ? blue.withValues(alpha: 0.22)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                          color: selected
                              ? blue.withValues(alpha: 0.35)
                              : Colors.transparent),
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
    );
  }

  Widget _chatsPage() {
    final filters = ['الكل', 'محادثات', 'مجموعات', 'قنوات'];
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        child: SizedBox(
          height: 42,
          child: TextField(
            onChanged: (v) => setState(() => query = v.trim()),
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'ابحث عن محادثة أو مجموعة أو قناة',
              hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
              prefixIcon: const Icon(Icons.search, size: 19, color: Colors.white38),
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
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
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
                        fontSize: 13,
                        color: selected ? Colors.white : Colors.white70)),
              ),
            );
          },
        ),
      ),
      Expanded(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
          itemCount: visible.length,
          itemBuilder: (_, i) => _chatCard(visible[i]),
        ),
      ),
    ]);
  }

  Widget _chatCard(ChatItem c) {
    final icon = c.type == ChatType.group
        ? Icons.groups_outlined
        : c.type == ChatType.channel
            ? Icons.campaign_outlined
            : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Glass(
        radius: 20,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => openChat(c),
          onLongPress: () => chatOptions(c),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(children: [
              Stack(children: [
                CircleAvatar(
                  radius: 26, backgroundColor: panel,
                  child: icon != null
                      ? Icon(icon, color: blue, size: 24)
                      : Text(c.name.characters.first,
                          style: const TextStyle(
                              color: blue, fontSize: 19, fontWeight: FontWeight.bold)),
                ),
                if (c.online)
                  Positioned(
                    bottom: 1, left: 1,
                    child: Container(
                      width: 12, height: 12,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2ECC71),
                        shape: BoxShape.circle,
                        border: Border.all(color: bg, width: 2),
                      ),
                    ),
                  ),
              ]),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Flexible(
                      child: Text(c.name,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight:
                                  c.unread > 0 && !c.muted ? FontWeight.bold : FontWeight.w500)),
                    ),
                    if (c.pinned) ...[
                      const SizedBox(width: 5),
                      const Icon(Icons.push_pin, size: 13, color: Colors.white38),
                    ],
                    if (c.muted) ...[
                      const SizedBox(width: 5),
                      const Icon(Icons.volume_off, size: 14, color: Colors.white38),
                    ],
                  ]),
                  const SizedBox(height: 3),
                  Text(
                    c.type != ChatType.direct && !c.joined
                        ? '${c.members} · لم تنضم بعد'
                        : c.last,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 13,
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
                const SizedBox(height: 6),
                if (c.unread > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: c.muted ? Colors.white24 : blue,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text('${c.unread}',
                        style: const TextStyle(fontSize: 11, color: Colors.white)),
                  )
                else
                  const SizedBox(height: 18),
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
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
          children: [
            for (final p in people)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Glass(
                  radius: 20,
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: 25, backgroundColor: panel,
                      child: Text(p.$1.characters.first,
                          style: const TextStyle(
                              color: blue, fontSize: 19, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(p.$1, style: const TextStyle(fontSize: 16)),
                    subtitle: Text(p.$2,
                        style: const TextStyle(color: Colors.white54, fontSize: 13)),
                    trailing: TextButton(
                      onPressed: () => openChat(
                          ChatItem(p.$1, '', 'الآن', online: true)),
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
    Widget tile(IconData icon, String title, {String? sub, VoidCallback? onTap, Widget? trailing}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Glass(
          radius: 20,
          child: ListTile(
            leading: Icon(icon, color: blue),
            title: Text(title, style: const TextStyle(fontSize: 15)),
            subtitle: sub == null
                ? null
                : Text(sub, style: const TextStyle(color: Colors.white54, fontSize: 12)),
            trailing: trailing ??
                const Icon(Icons.chevron_left, color: Colors.white38, size: 20),
            onTap: onTap,
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 110),
      children: [
        const Padding(
          padding: EdgeInsets.only(right: 4, bottom: 16),
          child: Text('الإعدادات',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
        ),
        Glass(
          radius: 22,
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            CircleAvatar(
              radius: 30, backgroundColor: panel,
              child: Text(widget.myName.characters.first,
                  style: const TextStyle(
                      color: blue, fontSize: 26, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.myName,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                if (widget.myUsername.isNotEmpty)
                  Text('@${widget.myUsername.replaceAll('@', '')}',
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(color: blue, fontSize: 13)),
                Text(widget.myNumber,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(color: Colors.white54, fontSize: 13)),
              ]),
            ),
            IconButton(
                onPressed: () {},
                icon: const Icon(Icons.edit_outlined, color: blue)),
          ]),
        ),
        const SizedBox(height: 18),
        tile(Icons.lock_outline, 'الخصوصية', sub: 'آخر ظهور، الصورة، من يمكنه مراسلتك', onTap: () {}),
        tile(Icons.notifications_none, 'الإشعارات',
            trailing: Switch(
              value: notifications,
              activeThumbColor: blue,
              onChanged: (v) => setState(() => notifications = v),
            )),
        tile(Icons.done_all, 'مؤشرات القراءة',
            trailing: Switch(
              value: readReceipts,
              activeThumbColor: blue,
              onChanged: (v) => setState(() => readReceipts = v),
            )),
        tile(Icons.bluetooth, 'وضع عدم الاتصال', sub: 'مراسلة القريبين عبر البلوتوث',
            trailing: Switch(
              value: offlineMode,
              activeThumbColor: blue,
              onChanged: (v) => setState(() => offlineMode = v),
            )),
        tile(Icons.language, 'اللغة', sub: 'العربية', onTap: () {}),
        tile(Icons.palette_outlined, 'المظهر', sub: 'داكن زجاجي', onTap: () {}),
        tile(Icons.storage_outlined, 'التخزين والبيانات', onTap: () {}),
        tile(Icons.help_outline, 'المساعدة', onTap: () {}),
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Glass(
            radius: 20,
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text('تسجيل الخروج',
                  style: TextStyle(color: Colors.redAccent, fontSize: 15)),
              onTap: () => Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false),
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Center(
            child: Text('®KIRA',
                style: TextStyle(color: Colors.white30, letterSpacing: 3, fontSize: 11))),
      ],
    );
  }
}

// ---------- المحادثة والمجموعة والقناة ----------
class ChatScreen extends StatefulWidget {
  final ChatItem item;
  const ChatScreen({super.key, required this.item});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final input = TextEditingController();
  late final List<(String, bool, String)> messages;

  @override
  void initState() {
    super.initState();
    widget.item.unread = 0;
    messages = widget.item.type == ChatType.channel
        ? [
            ('مرحبًا بكم في ${widget.item.name}', false, '08:30'),
            ('سننشر هنا كل جديد أولًا بأول', false, '08:31'),
          ]
        : widget.item.type == ChatType.group
            ? [
                ('محمود: نلتقي غدًا', false, '09:10'),
                ('سارة: اتفقنا، الساعة الخامسة', false, '09:12'),
                ('تمام، سأكون هناك', true, '09:13'),
              ]
            : [
                ('مرحبًا، كيف حالك؟', false, '10:20'),
                ('بخير الحمد لله، وأنت؟', true, '10:22'),
                (widget.item.last, false, widget.item.time),
              ];
  }

  void send() {
    final text = input.text.trim();
    if (text.isEmpty) return;
    setState(() {
      messages.add((text, true, 'الآن'));
      widget.item.last = text;
      widget.item.time = 'الآن';
      input.clear();
    });
  }

  String get subtitle {
    final c = widget.item;
    if (c.type == ChatType.group) return c.members;
    if (c.type == ChatType.channel) return c.members;
    return c.online ? 'متصل الآن' : 'آخر ظهور قريبًا';
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.item;
    final canWrite = c.type != ChatType.channel && c.joined;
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
                    icon: const Icon(Icons.arrow_back)),
                CircleAvatar(
                  radius: 20, backgroundColor: panel,
                  child: c.type == ChatType.direct
                      ? Text(c.name.characters.first,
                          style: const TextStyle(color: blue, fontWeight: FontWeight.bold))
                      : Icon(
                          c.type == ChatType.group
                              ? Icons.groups_outlined
                              : Icons.campaign_outlined,
                          color: blue, size: 21),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(c.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    Text(subtitle,
                        style: TextStyle(
                            color: c.online && c.type == ChatType.direct
                                ? const Color(0xFF2ECC71)
                                : Colors.white54,
                            fontSize: 12)),
                  ]),
                ),
                IconButton(
                  onPressed: () {
                    setState(() => c.muted = !c.muted);
                    showGlassToast(context,
                        c.muted ? 'تم كتم الإشعارات' : 'تم إلغاء كتم الإشعارات',
                        error: false);
                  },
                  icon: Icon(c.muted ? Icons.volume_off_outlined : Icons.volume_up_outlined),
                ),
                if (c.type == ChatType.direct)
                  IconButton(onPressed: () {}, icon: const Icon(Icons.call_outlined)),
              ]),
            ),
            const Divider(color: Colors.white10, height: 1),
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
                            : Colors.white.withValues(alpha: 0.06),
                        border: Border.all(
                            color: mine
                                ? Colors.transparent
                                : Colors.white.withValues(alpha: 0.08)),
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
                          Text(m.$1, style: const TextStyle(fontSize: 15)),
                          const SizedBox(height: 3),
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            Text(m.$3,
                                style: const TextStyle(
                                    fontSize: 10, color: Colors.white54)),
                            if (mine) ...[
                              const SizedBox(width: 4),
                              const Icon(Icons.done_all, size: 14, color: Colors.white70),
                            ],
                          ]),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (!c.joined)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                child: primaryButton(
                  c.type == ChatType.channel ? 'اشتراك' : 'انضمام إلى المجموعة',
                  () {
                    setState(() => c.joined = true);
                    showGlassToast(context, 'تم الانضمام إلى ${c.name}', error: false);
                  },
                ),
              )
            else if (c.type == ChatType.channel)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                child: ghostButton('إلغاء الاشتراك', () {
                  setState(() => c.joined = false);
                  showGlassToast(context, 'تم إلغاء الاشتراك', error: false);
                }),
              )
            else if (canWrite)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                child: Row(children: [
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
                      icon: const Icon(Icons.send, color: Colors.white, size: 20),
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
