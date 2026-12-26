import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../core/design.dart';
import '../core/pulse.dart';
import '../core/services.dart';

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
  final String? imageUrl;
  final String name;
  final double radius;
  final bool online;
  const UserAvatar({super.key, this.imagePath, this.imageUrl, required this.name, this.radius = 24, this.online = false});

  static const _colors = [Color(0xFF00A884), Color(0xFF2AABEE), Color(0xFF7C6CFF), Color(0xFFFF6B9D), Color(0xFFFF9F43), Color(0xFF26C6DA), Color(0xFFAB47BC), Color(0xFF78909C)];

  Color _colorFor(String n) {
    var h = 0;
    for (final c in n.codeUnits) { h = (h * 31 + c) & 0x7fffffff; }
    return _colors[h % _colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? 'S' : name.trim()[0].toUpperCase();
    final hasLocal = imagePath != null && imagePath!.isNotEmpty && File(imagePath!).existsSync();
    final hasNet = imageUrl != null && imageUrl!.isNotEmpty;
    final fallback = Center(child: Text(initial, style: TextStyle(color: Colors.white, fontSize: radius * 0.85, fontWeight: FontWeight.w800)));
    Widget inner;
    if (hasNet) {
      inner = CachedNetworkImage(
        imageUrl: imageUrl!,
        width: radius * 2, height: radius * 2, fit: BoxFit.cover,
        placeholder: (_, __) => fallback,
        errorWidget: (_, __, ___) => hasLocal
            ? Image.file(File(imagePath!), width: radius * 2, height: radius * 2, fit: BoxFit.cover)
            : fallback,
      );
    } else if (hasLocal) {
      inner = Image.file(File(imagePath!), width: radius * 2, height: radius * 2, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback);
    } else {
      inner = fallback;
    }
    final avatar = Container(
      width: radius * 2, height: radius * 2,
      decoration: BoxDecoration(shape: BoxShape.circle, color: _colorFor(name)),
      child: ClipOval(child: inner),
    );
    if (!online) return avatar;
    return Stack(children: [
      avatar,
      PositionedDirectional(
        bottom: 1, end: 1,
        child: Container(width: radius * 0.5, height: radius * 0.5, decoration: BoxDecoration(shape: BoxShape.circle, color: G.green, border: Border.all(color: G.surface(context), width: 2))),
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

/// Text with tappable links (Telegram/WhatsApp style).
/// URLs open INSIDE the app (WebView sheet, Telegram-style);
/// emails/phones open real mail/dialer actions.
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
            } else if (kind == 'email') {
              MediaOpener.mailto(s);
            } else {
              MediaOpener.tel(s.replaceAll(' ', ''));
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
}

/// Open a URL inside the app (sliding sheet with WebView) — Telegram style.
/// The browser button now really opens it externally.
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
            IconButton(
              icon: const Icon(Icons.open_in_browser_outlined),
              onPressed: () async {
                await launchUrl(Uri.parse(widget.url), mode: LaunchMode.externalApplication);
                if (mounted) Navigator.pop(context);
              },
            ),
          ]),
        ),
        if (_loading) const LinearProgressIndicator(color: G.teal, minHeight: 2),
        Expanded(child: WebViewWidget(controller: _ctrl)),
      ]),
    );
  }
}

/// Share helper (channels, profiles, messages).
Future<void> shareText(String text) async {
  try {
    await Share.share(text);
  } catch (_) {}
}

/// Real waveform bars from recorded amplitudes (or placeholder pattern).
class WaveformBars extends StatelessWidget {
  final List<double> values;
  final Color color;
  final double height;
  final int count;
  const WaveformBars({super.key, required this.values, required this.color, this.height = 26, this.count = 28});

  @override
  Widget build(BuildContext context) {
    final vals = values.isEmpty
        ? List.generate(count, (i) => 0.35 + 0.4 * ((i * 37) % 10) / 10)
        : values;
    final shown = vals.length <= count ? vals : vals.sublist(vals.length - count);
    return SizedBox(
      height: height,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final v in shown)
            Container(
              width: 3,
              height: (3 + v * (height - 6)).clamp(3, height),
              margin: const EdgeInsetsDirectional.only(end: 2.5),
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
            ),
        ],
      ),
    );
  }
}
