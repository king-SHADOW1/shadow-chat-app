import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../core/design.dart';
import '../core/pulse.dart';

/// Glass logo: rounded bubble with bold S.
class ShadowLogo extends StatelessWidget {
  final double size;
  const ShadowLogo({super.key, this.size = 64});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.32),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [G.teal, G.tealDark]),
        boxShadow: [BoxShadow(color: G.teal.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: Stack(alignment: Alignment.center, children: [
        Text('S', style: TextStyle(color: Colors.white, fontSize: size * 0.52, fontWeight: FontWeight.w900, height: 1)),
        Positioned(bottom: size * 0.14, right: size * 0.16, child: Container(width: size * 0.10, height: size * 0.10, decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white))),
      ]),
    );
  }
}

class VerifiedBadge extends StatelessWidget {
  final double size;
  const VerifiedBadge({super.key, this.size = 16});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: const BoxDecoration(shape: BoxShape.circle, color: G.verified),
      child: Icon(Icons.check, size: size * 0.72, color: Colors.white),
    );
  }
}

class NameWithBadge extends StatelessWidget {
  final String name;
  final bool verified;
  final TextStyle? style;
  final double badgeSize;
  const NameWithBadge(this.name, {super.key, this.verified = false, this.style, this.badgeSize = 15});
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Flexible(child: Text(name, style: style, overflow: TextOverflow.ellipsis, maxLines: 1)),
      if (verified) ...[const SizedBox(width: 5), VerifiedBadge(size: badgeSize)],
    ]);
  }
}

class UserAvatar extends StatelessWidget {
  final String? imagePath;
  final String name;
  final double radius;
  final bool online;
  const UserAvatar({super.key, this.imagePath, required this.name, this.radius = 24, this.online = false});

  static const _colors = [Color(0xFF00C2A8), Color(0xFF3FA9F5), Color(0xFF7C6CFF), Color(0xFFFF6B9D), Color(0xFFFF9F43), Color(0xFF26C6DA), Color(0xFFAB47BC), Color(0xFF78909C)];

  Color _colorFor(String n) {
    var h = 0;
    for (final c in n.codeUnits) { h = (h * 31 + c) & 0x7fffffff; }
    return _colors[h % _colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? 'S' : name.trim()[0].toUpperCase();
    final hasImg = imagePath != null && imagePath!.isNotEmpty && File(imagePath!).existsSync();
    final avatar = Container(
      width: radius * 2, height: radius * 2,
      decoration: BoxDecoration(shape: BoxShape.circle, color: _colorFor(name), boxShadow: [BoxShadow(color: _colorFor(name).withValues(alpha: 0.30), blurRadius: 8, offset: const Offset(0, 3))]),
      child: hasImg
          ? ClipOval(child: Image.file(File(imagePath!), width: radius * 2, height: radius * 2, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Center(child: Text(initial, style: TextStyle(color: Colors.white, fontSize: radius * 0.85, fontWeight: FontWeight.w800)))))
          : Center(child: Text(initial, style: TextStyle(color: Colors.white, fontSize: radius * 0.85, fontWeight: FontWeight.w800))),
    );
    if (!online) return avatar;
    return Stack(children: [
      avatar,
      PositionedDirectional(
        bottom: 1, end: 1,
        child: Container(width: radius * 0.5, height: radius * 0.5, decoration: BoxDecoration(shape: BoxShape.circle, color: G.green, border: Border.all(color: Theme.of(context).scaffoldBackgroundColor == Colors.transparent ? Colors.white : Theme.of(context).colorScheme.surface, width: 2))),
      ),
    ]);
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  const EmptyState({super.key, required this.icon, required this.title, this.subtitle});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 76, height: 76,
            decoration: BoxDecoration(shape: BoxShape.circle, color: G.teal.withValues(alpha: 0.12), border: Border.all(color: G.teal.withValues(alpha: 0.25))),
            child: Icon(icon, size: 34, color: G.teal),
          ),
          const SizedBox(height: 14),
          Text(title, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(subtitle!, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
          ],
        ]),
      ),
    );
  }
}

/// Animated counter (profile visitors etc.) — counts up with easing.
class AnimatedCounter extends StatefulWidget {
  final int value;
  final TextStyle? style;
  const AnimatedCounter({super.key, required this.value, this.style});
  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  int _from = 0;

  @override
  void initState() {
    super.initState();
    _c.forward();
  }

  @override
  void didUpdateWidget(AnimatedCounter old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _from = old.value;
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final t = Curves.easeOut.transform(_c.value);
        final v = (_from + (widget.value - _from) * t).round();
        return Text('$v', style: widget.style);
      },
    );
  }
}

final _urlRe = RegExp(r'(https?://[^\s]+|www\.[^\s]+)');
final _emailRe = RegExp(r'[\w.+-]+@[\w-]+\.[\w.]+');
final _phoneRe = RegExp(r'\+?\d[\d\s-]{7,}\d');

/// Text with tappable links (Telegram/WhatsApp style). Links open INSIDE the
/// app in a sliding WebView sheet; emails/phones show a small action sheet.
class LinkText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final Color linkColor;
  const LinkText(this.text, {super.key, this.style, this.linkColor = G.teal});

  @override
  Widget build(BuildContext context) {
    final spans = <TextSpan>[];
    var rest = text;
    final baseStyle = style ?? const TextStyle(fontSize: 15);

    void addPlain(String s) { if (s.isNotEmpty) spans.add(TextSpan(text: s, style: baseStyle)); }
    void addLink(String s, String kind) {
      spans.add(TextSpan(
        text: s,
        style: baseStyle.copyWith(color: linkColor, decoration: TextDecoration.underline, fontWeight: FontWeight.w700),
        recognizer: TapGestureRecognizer()
          ..onTap = () {
            Pulse.tap();
            if (kind == 'url') {
              final url = s.startsWith('http') ? s : 'https://$s';
              openInApp(context, url);
            } else {
              _otherLinkSheet(context, s, kind);
            }
          },
      ));
    }

    while (rest.isNotEmpty) {
      final candidates = <({int start, int end, String kind})>[];
      for (final (re, kind) in [(_urlRe, 'url'), (_emailRe, 'email'), (_phoneRe, 'phone')]) {
        final m = re.firstMatch(rest);
        if (m != null) candidates.add((start: m.start, end: m.end, kind: kind));
      }
      if (candidates.isEmpty) { addPlain(rest); break; }
      candidates.sort((a, b) => a.start.compareTo(b.start));
      final c = candidates.first;
      addPlain(rest.substring(0, c.start));
      addLink(rest.substring(c.start, c.end), c.kind);
      rest = rest.substring(c.end);
    }
    return Text.rich(TextSpan(children: spans), style: baseStyle);
  }

  void _otherLinkSheet(BuildContext context, String value, String kind) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              ListTile(
                leading: Icon(kind == 'email' ? Icons.mail_outline : Icons.phone_outlined, color: G.teal),
                title: Text(value, textDirection: TextDirection.ltr),
                onTap: () => Navigator.pop(ctx),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Open a URL inside the app (sliding sheet with WebView) — Telegram style.
void openInApp(BuildContext context, String url) {
  final title = Uri.tryParse(url)?.host ?? url;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _WebSheet(url: url, title: title),
  );
}

class _WebSheet extends StatefulWidget {
  final String url;
  final String title;
  const _WebSheet({required this.url, required this.title});
  @override
  State<_WebSheet> createState() => _WebSheetState();
}

class _WebSheetState extends State<_WebSheet> {
  late final WebViewController _ctrl;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _ctrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) { if (mounted) setState(() => _loading = true); },
        onPageFinished: (_) { if (mounted) setState(() => _loading = false); },
      ))
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height * 0.82;
    return Container(
      height: h,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
          child: Row(children: [
            IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
            Expanded(child: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800))),
            IconButton(icon: const Icon(Icons.open_in_browser_outlined), onPressed: () => Navigator.pop(context)),
          ]),
        ),
        if (_loading) const LinearProgressIndicator(color: G.teal, minHeight: 2),
        Expanded(child: WebViewWidget(controller: _ctrl)),
      ]),
    );
  }
}
