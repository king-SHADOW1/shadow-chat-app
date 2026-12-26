import 'dart:io';

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Official Shadow Chat logo: chat-bubble with a bold "S" cut — friendly,
/// instantly recognizable, professional.
class ShadowLogo extends StatelessWidget {
  final double size;
  const ShadowLogo({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.30),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ShadowPalette.teal, ShadowPalette.tealDark],
        ),
        boxShadow: [
          BoxShadow(
            color: ShadowPalette.teal.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            'S',
            style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.52,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
          Positioned(
            bottom: size * 0.13,
            right: size * 0.15,
            child: Container(
              width: size * 0.10,
              height: size * 0.10,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Blue verified badge (WhatsApp/Telegram style).
class VerifiedBadge extends StatelessWidget {
  final double size;
  const VerifiedBadge({super.key, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: ShadowPalette.verifiedBlue,
      ),
      child: Icon(Icons.check, size: size * 0.72, color: Colors.white),
    );
  }
}

class NameWithBadge extends StatelessWidget {
  final String name;
  final bool verified;
  final TextStyle? style;
  final double badgeSize;
  const NameWithBadge(this.name,
      {super.key, this.verified = false, this.style, this.badgeSize = 17});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(name, style: style, overflow: TextOverflow.ellipsis, maxLines: 1),
        ),
        if (verified) ...[
          const SizedBox(width: 5),
          VerifiedBadge(size: badgeSize),
        ],
      ],
    );
  }
}

/// Avatar with image or initials; deterministic pleasant color per name.
class UserAvatar extends StatelessWidget {
  final String? imagePath;
  final String name;
  final double radius;
  final bool online;
  const UserAvatar({
    super.key,
    this.imagePath,
    required this.name,
    this.radius = 26,
    this.online = false,
  });

  static const _colors = [
    Color(0xFF00A884), Color(0xFF1DA1F2), Color(0xFF7C4DFF),
    Color(0xFFFF7043), Color(0xFF26A69A), Color(0xFFEC407A),
    Color(0xFF5C6BC0), Color(0xFF78909C),
  ];

  Color _colorFor(String n) {
    var h = 0;
    for (final c in n.codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    return _colors[h % _colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? 'S' : name.trim()[0].toUpperCase();
    final hasImg = imagePath != null &&
        imagePath!.isNotEmpty &&
        File(imagePath!).existsSync();
    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: _colorFor(name),
      child: hasImg
          ? ClipOval(
              child: Image.file(File(imagePath!),
                  width: radius * 2, height: radius * 2, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Text(initial,
                      style: TextStyle(color: Colors.white, fontSize: radius * 0.85, fontWeight: FontWeight.w800))),
            )
          : Text(initial,
              style: TextStyle(color: Colors.white, fontSize: radius * 0.85, fontWeight: FontWeight.w800)),
    );
    if (!online) return avatar;
    return Stack(
      children: [
        avatar,
        PositionedDirectional(
          bottom: 1,
          end: 1,
          child: Container(
            width: radius * 0.52,
            height: radius * 0.52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF25D366),
              border: Border.all(color: Theme.of(context).colorScheme.surface, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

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
              child: const Icon(Icons.chat_bubble_outline, size: 38, color: ShadowPalette.teal),
            ),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(subtitle!, style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }
}

/// Correctly-sized primary button (never an over-wide bar): centered,
/// min width, comfortable padding — used on auth/profile screens.
class PrimaryActionButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  const PrimaryActionButton(
      {super.key, required this.label, this.onPressed, this.loading = false, this.icon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 200, maxWidth: 340),
        child: FilledButton.icon(
          onPressed: loading ? null : onPressed,
          icon: loading
              ? const SizedBox(
                  width: 20, height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
              : Icon(icon ?? Icons.arrow_forward, size: 19),
          label: Text(label),
          style: FilledButton.styleFrom(
            minimumSize: const Size(200, 52),
            padding: const EdgeInsets.symmetric(horizontal: 28),
          ),
        ),
      ),
    );
  }
}
