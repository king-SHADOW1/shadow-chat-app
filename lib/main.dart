import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const ShadowApp());

const bg = Color(0xFF0A1420);
const panel = Color(0xFF0D1B2A);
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
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.25),
          radius: 1.15,
          colors: [Color(0xFF14344F), bg],
        ),
      ),
    );
  }
}

// ®KIRA في أول واجهة بس، ومكانها ثابت مش بيتحرك مع الكيبورد
class KiraMark extends StatelessWidget {
  const KiraMark({super.key});
  @override
  Widget build(BuildContext context) {
    return const Positioned(
      left: 0, right: 0, bottom: 56,
      child: Text('®KIRA',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white54, letterSpacing: 3, fontSize: 12)),
    );
  }
}

class PlaneLogo extends StatelessWidget {
  final double progress; // حركة الدايرة
  final double appear;   // ظهور الطيارة تدريجي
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
    // الجزء الأزرق بيلف ويهدى ويقف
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
    // الطيارة بتظهر تدريجي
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
    width: double.infinity, height: 56,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
            colors: [Color(0xFF35B6F2), Color(0xFF0E7FC4)]),
        boxShadow: [
          BoxShadow(color: blue.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 6))
        ],
      ),
      child: TextButton(
        onPressed: onTap,
        child: Text(text,
            style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
      ),
    ),
  );
}

Widget ghostButton(String text, VoidCallback onTap) {
  return SizedBox(
    width: double.infinity, height: 56,
    child: OutlinedButton(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        side: BorderSide(color: blue.withValues(alpha: 0.5)),
        backgroundColor: Colors.white.withValues(alpha: 0.03),
      ),
      onPressed: onTap,
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 16)),
    ),
  );
}

InputDecoration fieldDecoration(String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.white38),
    filled: true,
    fillColor: Colors.white.withValues(alpha: 0.05),
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12))),
    enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12))),
    focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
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
                // الطيارة تظهر تدريجي في أول الحركة
                final appear = Curves.easeOut.transform(
                    (c.value / 0.6).clamp(0.0, 1.0));
                // الدايرة تلف وتهدى وتقف مكانها
                final spin = Curves.easeOutCubic.transform(c.value);
                return PlaneLogo(progress: spin * 0.85, appear: appear, size: 230);
              },
            ),
            const SizedBox(height: 28),
            AnimatedBuilder(
              animation: c,
              builder: (_, child) => Opacity(
                opacity: ((c.value - 0.4) / 0.6).clamp(0.0, 1.0),
                child: child,
              ),
              child: const Text('SHADOW CHAT',
                  style: TextStyle(fontSize: 26, letterSpacing: 6, fontWeight: FontWeight.w300)),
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
  ('أمريكا', '+1', '🇺🇸'), ('بريطانيا', '+44', '🇬🇧'), ('ألمانيا', '+49', '🇩🇪'),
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
            decoration: fieldDecoration('ابحث عن دولة أو كود'),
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

// ---------- الدخول ----------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String dialCode = '+20';
  final phone = TextEditingController();

  void goOtp(String channel) {
    if (phone.text.trim().length < 7) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('اكتب رقم تليفون صحيح الأول')));
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => OtpScreen(
            fullNumber: '$dialCode${phone.text.trim()}', channel: channel)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // الكيبورد يطلع فوق الشاشة، مفيش حاجة بتتزق ولا بتترفع
      resizeToAvoidBottomInset: false,
      body: Stack(children: [
        const Positioned.fill(child: GlowBackground()),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(children: [
              const SizedBox(height: 60),
              const PlaneLogo(size: 150),
              const SizedBox(height: 16),
              const Text('SHADOW CHAT',
                  style: TextStyle(fontSize: 22, letterSpacing: 5, fontWeight: FontWeight.w300)),
              const Spacer(),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                ),
                child: Row(children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(28),
                    onTap: () async {
                      final picked = await showCountryPicker(context, dialCode);
                      if (picked != null) setState(() => dialCode = picked);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                      child: Text(dialCode,
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  Container(width: 1, height: 28, color: Colors.white24),
                  Expanded(
                    child: TextField(
                      controller: phone,
                      keyboardType: TextInputType.phone,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.start,
                      style: const TextStyle(fontSize: 17, color: Colors.white),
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
              const SizedBox(height: 16),
              primaryButton('إرسال الكود على واتساب', () => goOtp('واتساب')),
              const SizedBox(height: 12),
              ghostButton('تأكيد بتيليجرام', () => goOtp('تيليجرام')),
              const SizedBox(height: 110),
            ]),
          ),
        ),
        const KiraMark(),
      ]),
    );
  }
}

// ---------- الكود ----------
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
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('اكتب الكود كامل، 6 أرقام')));
      return;
    }
    Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => SetupScreen(fullNumber: widget.fullNumber)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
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
              const SizedBox(height: 20),
              const PlaneLogo(size: 110),
              const SizedBox(height: 24),
              Text('الكود اتبعت على ${widget.channel}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(widget.fullNumber,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(color: Colors.white60, fontSize: 16)),
              const SizedBox(height: 36),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(6, (i) {
                    return SizedBox(
                      width: 48, height: 60,
                      child: TextField(
                        controller: boxes[i],
                        focusNode: nodes[i],
                        autofocus: i == 0,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                        decoration: InputDecoration(
                          counterText: '',
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.05),
                          // من غير حشو جانبي عشان الرقم يبان في النص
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
              const SizedBox(height: 28),
              primaryButton('تأكيد', verify),
              const SizedBox(height: 18),
              Text(
                seconds > 0
                    ? 'إعادة الإرسال بعد $seconds ثانية'
                    : 'لم يصلك الكود؟ إعادة الإرسال',
                style: TextStyle(color: seconds > 0 ? Colors.white38 : blue),
              ),
            ]),
          ),
        ),
        // مفيش ®KIRA هنا
      ]),
    );
  }
}

// ---------- إعداد البروفايل ----------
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
      resizeToAvoidBottomInset: false,
      body: Stack(children: [
        const Positioned.fill(child: GlowBackground()),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(children: [
              const SizedBox(height: 50),
              Stack(children: [
                CircleAvatar(
                  radius: 56,
                  backgroundColor: panel,
                  child: Icon(Icons.person, size: 56, color: blue.withValues(alpha: 0.8)),
                ),
                Positioned(
                  bottom: 0, left: 0,
                  child: CircleAvatar(
                    radius: 18, backgroundColor: blue,
                    child: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                  ),
                ),
              ]),
              const SizedBox(height: 16),
              const Text('أهلًا بيك في SHADOW CHAT',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 36),
              TextField(
                  controller: name,
                  style: const TextStyle(color: Colors.white),
                  decoration: fieldDecoration('اسمك')),
              const SizedBox(height: 14),
              TextField(
                controller: username,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.start,
                style: const TextStyle(color: Colors.white),
                decoration: fieldDecoration('@اسم المستخدم'),
              ),
              const SizedBox(height: 28),
              primaryButton('ابدأ', () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                      builder: (_) => HomeScreen(
                            myName: name.text.trim().isEmpty ? 'أنا' : name.text.trim(),
                            myUsername: username.text.trim(),
                            myNumber: widget.fullNumber,
                          )),
                  (_) => false,
                );
              }),
            ]),
          ),
        ),
      ]),
    );
  }
}

class ChatItem {
  final String name;
  final String last;
  final String time;
  final int unread;
  final bool online;
  final bool pinned;
  const ChatItem(this.name, this.last, this.time,
      {this.unread = 0, this.online = false, this.pinned = false});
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
  bool offlineMode = false;

  final chats = const [
    ChatItem('أحمد', 'تمام، هبعتلك الملف دلوقتي', '10:24', unread: 2, online: true, pinned: true),
    ChatItem('سارة', 'شفت التصميم الجديد؟', '09:41', unread: 1, online: true),
    ChatItem('محمود', 'هنتقابل بكرة إن شاء الله', 'أمس'),
    ChatItem('نور', '😂😂', 'أمس', online: true),
    ChatItem('كريم', 'خلصت الشغل؟', 'الاثنين'),
  ];

  @override
  Widget build(BuildContext context) {
    final pages = [_chatsPage(), _nearbyPage(), _profilePage()];
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: GlowBackground()),
        SafeArea(child: pages[tab]),
      ]),
      floatingActionButton: tab == 0
          ? FloatingActionButton(
              backgroundColor: blue,
              onPressed: () {},
              child: const Icon(Icons.edit, color: Colors.white),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: blue.withValues(alpha: 0.25),
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'المحادثات'),
          NavigationDestination(icon: Icon(Icons.radar), label: 'القريبين'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'البروفايل'),
        ],
      ),
    );
  }

  Widget _chatsPage() {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
        child: Row(children: [
          const Text('SHADOW CHAT',
              style: TextStyle(fontSize: 20, letterSpacing: 3, fontWeight: FontWeight.w400)),
          const Spacer(),
          IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
          CircleAvatar(
            radius: 18, backgroundColor: panel,
            child: Text(widget.myName.characters.first,
                style: const TextStyle(color: blue, fontWeight: FontWeight.bold)),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: TextField(
            style: const TextStyle(color: Colors.white),
            decoration: fieldDecoration('دور على حد')),
      ),
      Expanded(
        child: ListView.builder(
          itemCount: chats.length,
          itemBuilder: (_, i) {
            final c = chats[i];
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              leading: Stack(children: [
                CircleAvatar(
                  radius: 27, backgroundColor: panel,
                  child: Text(c.name.characters.first,
                      style: const TextStyle(color: blue, fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                if (c.online)
                  Positioned(
                    bottom: 1, left: 1,
                    child: Container(
                      width: 13, height: 13,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2ECC71),
                        shape: BoxShape.circle,
                        border: Border.all(color: bg, width: 2),
                      ),
                    ),
                  ),
              ]),
              title: Row(children: [
                Text(c.name,
                    style: TextStyle(
                        fontWeight: c.unread > 0 ? FontWeight.bold : FontWeight.w500,
                        fontSize: 17)),
                if (c.pinned) ...[
                  const SizedBox(width: 6),
                  const Icon(Icons.push_pin, size: 14, color: Colors.white38),
                ],
              ]),
              subtitle: Text(c.last,
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: c.unread > 0 ? Colors.white : Colors.white54)),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(c.time,
                      style: TextStyle(
                          color: c.unread > 0 ? blue : Colors.white38, fontSize: 12)),
                  const SizedBox(height: 5),
                  if (c.unread > 0)
                    CircleAvatar(
                      radius: 11, backgroundColor: blue,
                      child: Text('${c.unread}',
                          style: const TextStyle(fontSize: 12, color: Colors.white)),
                    ),
                ],
              ),
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ChatScreen(name: c.name, online: c.online))),
            );
          },
        ),
      ),
    ]);
  }

  Widget _nearbyPage() {
    final people = [('يوسف', 'على بعد 12 متر'), ('مريم', 'على بعد 30 متر'), ('عمر', 'على بعد 55 متر')];
    return Column(children: [
      const Padding(
        padding: EdgeInsets.all(20),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text('القريبين منك',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ),
      ),
      const PlaneLogo(size: 190),
      const SizedBox(height: 8),
      Text(offlineMode ? 'وضع بدون نت شغال، بندور حواليك' : 'شغل وضع بدون نت عشان تدور حواليك',
          style: const TextStyle(color: Colors.white60)),
      const SizedBox(height: 20),
      Expanded(
        child: ListView(
          children: [
            for (final p in people)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                leading: CircleAvatar(
                  radius: 27, backgroundColor: panel,
                  child: Text(p.$1.characters.first,
                      style: const TextStyle(color: blue, fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                title: Text(p.$1, style: const TextStyle(fontSize: 17)),
                subtitle: Text(p.$2, style: const TextStyle(color: Colors.white54)),
                trailing: TextButton(
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ChatScreen(name: p.$1, online: true))),
                  child: const Text('محادثة', style: TextStyle(color: blue)),
                ),
              ),
          ],
        ),
      ),
    ]);
  }

  Widget _profilePage() {
    return ListView(children: [
      const SizedBox(height: 40),
      Center(
        child: CircleAvatar(
          radius: 56, backgroundColor: panel,
          child: Text(widget.myName.characters.first,
              style: const TextStyle(color: blue, fontSize: 44, fontWeight: FontWeight.bold)),
        ),
      ),
      const SizedBox(height: 16),
      Center(child: Text(widget.myName,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
      if (widget.myUsername.isNotEmpty)
        Center(child: Text('@${widget.myUsername.replaceAll('@', '')}',
            textDirection: TextDirection.ltr,
            style: const TextStyle(color: blue, fontSize: 16))),
      Center(child: Text(widget.myNumber,
          textDirection: TextDirection.ltr,
          style: const TextStyle(color: Colors.white54))),
      const SizedBox(height: 30),
      ListTile(
        leading: const Icon(Icons.edit_outlined, color: blue),
        title: const Text('تعديل البروفايل'),
        onTap: () {},
      ),
      ListTile(
        leading: const Icon(Icons.lock_outline, color: blue),
        title: const Text('الخصوصية'),
        onTap: () {},
      ),
      ListTile(
        leading: const Icon(Icons.notifications_none, color: blue),
        title: const Text('الإشعارات'),
        onTap: () {},
      ),
      SwitchListTile(
        secondary: const Icon(Icons.bluetooth, color: blue),
        title: const Text('وضع بدون نت'),
        subtitle: const Text('كلم القريبين منك بالبلوتوث'),
        value: offlineMode,
        activeThumbColor: blue,
        onChanged: (v) => setState(() => offlineMode = v),
      ),
      ListTile(
        leading: const Icon(Icons.logout, color: Colors.redAccent),
        title: const Text('تسجيل الخروج', style: TextStyle(color: Colors.redAccent)),
        onTap: () => Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false),
      ),
    ]);
  }
}

class ChatScreen extends StatefulWidget {
  final String name;
  final bool online;
  const ChatScreen({super.key, required this.name, required this.online});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final input = TextEditingController();
  final messages = <(String, bool)>[
    ('أهلًا، عامل إيه؟', false),
    ('تمام الحمد لله، إنت عامل إيه؟', true),
    ('بخير، شفت تصميم التطبيق الجديد؟', false),
    ('أيوه، شكله فخم جدًا', true),
  ];

  void send() {
    final text = input.text.trim();
    if (text.isEmpty) return;
    setState(() {
      messages.add((text, true));
      input.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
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
                  radius: 21, backgroundColor: panel,
                  child: Text(widget.name.characters.first,
                      style: const TextStyle(color: blue, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 10),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.name,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  Text(widget.online ? 'متصل الآن' : 'آخر ظهور قريب',
                      style: TextStyle(
                          color: widget.online ? const Color(0xFF2ECC71) : Colors.white54,
                          fontSize: 12)),
                ]),
                const Spacer(),
                IconButton(onPressed: () {}, icon: const Icon(Icons.call_outlined)),
                IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert)),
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
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.72),
                      decoration: BoxDecoration(
                        color: mine ? const Color(0xFF0E7FC4) : panel,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(18),
                          topRight: const Radius.circular(18),
                          bottomLeft: Radius.circular(mine ? 18 : 4),
                          bottomRight: Radius.circular(mine ? 4 : 18),
                        ),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Flexible(child: Text(m.$1, style: const TextStyle(fontSize: 16))),
                        if (mine) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.done_all, size: 16, color: Colors.white70),
                        ],
                      ]),
                    ),
                  );
                },
              ),
            ),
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
                  radius: 27, backgroundColor: blue,
                  child: IconButton(
                    onPressed: send,
                    icon: const Icon(Icons.send, color: Colors.white),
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
