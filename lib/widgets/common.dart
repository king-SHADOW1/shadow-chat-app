import 'dart:io';

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Official Shadow Chat logo: an elegant geometric "S" shield made of two
/// arcs — calm, professional, no childish glow.
class ShadowLogo extends StatelessWidget {
  final double size;
  const ShadowLogo({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ShadowPalette.navy700, ShadowPalette.navy850],
        ),
        border: Border.all(color: ShadowPalette.teal.withValues(alpha: 0.55), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size * 0.62, size * 0.62),
            painter: _LogoPainter(),
          ),
          Positioned(
            bottom: size * 0.14,
            right: size * 0.16,
            child: Container(
              width: size * 0.09,
              height: size * 0.09,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: ShadowPalette.gold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.13
      ..strokeCap = StrokeCap.round
      ..color = ShadowPalette.tealLight;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.36;
    // Upper arc (open to the right-bottom) + lower arc (open to the left-top)
    // forming a refined S-like monogram.
    canvas.drawArc(
      Rect.fromCenter(center: center, width: radius * 2, height: radius * 2),
      -0.5,
      3.4,
      false,
      paint,
    );
    final paint2 = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.13
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.92);
    canvas.drawArc(
      Rect.fromCenter(center: center, width: radius * 1.15, height: radius * 1.15),
      2.6,
      3.4,
      false,
      paint2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Blue verified badge (like WhatsApp/Telegram official check).
class VerifiedBadge extends StatelessWidget {
  final double size;
  const VerifiedBadge({super.key, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Verified',
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: ShadowPalette.verifiedBlue,
        ),
        child: Icon(Icons.check, size: size * 0.72, color: Colors.white),
      ),
    );
  }
}

/// Name + optional verified badge in reading direction.
class NameWithBadge extends StatelessWidget {
  final String name;
  final bool verified;
  final TextStyle? style;
  final double badgeSize;
  const NameWithBadge(
    this.name, {
    super.key,
    this.verified = false,
    this.style,
    this.badgeSize = 17,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            name,
            style: style,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
        if (verified) ...[
          const SizedBox(width: 5),
          VerifiedBadge(size: badgeSize),
        ],
      ],
    );
  }
}

/// Circular avatar: image file if available, else elegant initials.
class UserAvatar extends StatelessWidget {
  final String? imagePath;
  final String name;
  final double radius;
  const UserAvatar({
    super.key,
    this.imagePath,
    required this.name,
    this.radius = 26,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? 'S' : name.trim()[0].toUpperCase();
    return CircleAvatar(
      radius: radius,
      backgroundColor: ShadowPalette.navy700,
      child: (imagePath != null && imagePath!.isNotEmpty && File(imagePath!).existsSync())
          ? ClipOval(
              child: Image.file(
                File(imagePath!),
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Text(
                  initial,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: radius * 0.85,
                      fontWeight: FontWeight.w800),
                ),
              ),
            )
          : Text(
              initial,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: radius * 0.85,
                  fontWeight: FontWeight.w800),
            ),
    );
  }
}

/// Elegant empty state with icon.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  const EmptyState({super.key, required this.icon, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ShadowPalette.teal.withValues(alpha: 0.12),
              ),
              child: Icon(icon, size: 38, color: ShadowPalette.teal),
            ),
            const SizedBox(height: 16),
            Text(title,
                style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(subtitle!,
                  style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }
}

/// Full-screen gradient backdrop used on splash/auth.
class GradientBackdrop extends StatelessWidget {
  final Widget child;
  const GradientBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [ShadowPalette.navy850, ShadowPalette.navy900]
              : [ShadowPalette.paper, Colors.white],
        ),
      ),
      child: child,
    );
  }
}
