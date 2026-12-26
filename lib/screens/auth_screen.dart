import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'home_shell.dart';
import 'profile_setup_screen.dart';

/// Username + password auth (the username is the communication identity),
/// with an elegant official design and a language switcher.
class AuthScreen extends StatefulWidget {
  final ShadowStore store;
  const AuthScreen({super.key, required this.store});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isRegister = false;
  bool _obscure = true;
  bool _obscureConfirm = true;
  bool _submitting = false;
  String? _error;

  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  String _status = 'available';
  String? _avatarPath;

  ShadowStore get store => widget.store;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar(ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: source, maxWidth: 512, maxHeight: 512);
    if (file == null || !mounted) return;
    setState(() => _avatarPath = file.path);
  }

  void _showAvatarSheet() {
    final s = store.strings;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(s.t('gallery')),
              onTap: () {
                Navigator.pop(ctx);
                _pickAvatar(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(s.t('camera')),
              onTap: () {
                Navigator.pop(ctx);
                _pickAvatar(ImageSource.camera);
              },
            ),
            if (_avatarPath != null)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
                title: Text(s.t('remove_photo'),
                    style: const TextStyle(color: Colors.redAccent)),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _avatarPath = null);
                },
              ),
          ],
        ),
      ),
    );
  }

  String _errText(String key) {
    final s = store.strings;
    return s.t(key);
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final s = store.strings;
    final username = _usernameCtrl.text.trim();
    final password = _passwordCtrl.text;

    String? error;
    if (store.validateUsername(username) != null) {
      error = s.t('username_invalid');
    } else if (password.length < 6) {
      error = s.t('password_short');
    } else if (_isRegister) {
      if (_nameCtrl.text.trim().isEmpty) {
        error = s.t('name_required');
      } else if (_confirmCtrl.text != password) {
        error = s.t('password_mismatch');
      } else if (store.usernameExists(username)) {
        error = s.t('username_taken');
      }
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    String? result;
    if (_isRegister) {
      result = store.register(
        username: username,
        password: password,
        displayName: _nameCtrl.text.trim(),
        bio: _bioCtrl.text.trim(),
        status: _status,
        avatarPath: _avatarPath,
      );
    } else {
      result = store.login(username: username, password: password);
    }

    if (!mounted) return;
    setState(() => _submitting = false);
    if (result != null) {
      setState(() => _error = _errText(result!));
      return;
    }

    // New accounts go through the profile setup step once.
    if (_isRegister) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ProfileSetupScreen(
            store: store,
            isFirstSetup: true,
            onDone: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => HomeShell(store: store)),
              );
            },
          ),
        ),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => HomeShell(store: store)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final theme = Theme.of(context);
    return Scaffold(
      body: GradientBackdrop(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Language switcher (top corner, direction-aware).
                Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'ar', label: Text('العربية')),
                      ButtonSegment(value: 'en', label: Text('English')),
                    ],
                    selected: {store.languageCode},
                    onSelectionChanged: (v) => store.setLanguage(v.first),
                    style: const ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 12)),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(child: ShadowLogo(size: 88)),
                const SizedBox(height: 16),
                Text(s.t('app_name'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium),
                const SizedBox(height: 6),
                Text(
                  _isRegister ? s.t('create_account_sub') : s.t('login_sub'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.65)),
                ),
                const SizedBox(height: 22),

                // Login / Register tabs
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: theme.dividerColor.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _TabButton(
                          label: s.t('login'),
                          selected: !_isRegister,
                          onTap: () => setState(() {
                            _isRegister = false;
                            _error = null;
                          }),
                        ),
                      ),
                      Expanded(
                        child: _TabButton(
                          label: s.t('register'),
                          selected: _isRegister,
                          onTap: () => setState(() {
                            _isRegister = true;
                            _error = null;
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_isRegister) ...[
                          // Avatar picker (optional)
                          Center(
                            child: Stack(
                              children: [
                                UserAvatar(
                                  imagePath: _avatarPath,
                                  name: _nameCtrl.text.isEmpty
                                      ? 'S'
                                      : _nameCtrl.text,
                                  radius: 42,
                                ),
                                PositionedDirectional(
                                  bottom: 0,
                                  end: 0,
                                  child: GestureDetector(
                                    onTap: _showAvatarSheet,
                                    child: Container(
                                      padding: const EdgeInsets.all(7),
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: ShadowPalette.teal,
                                      ),
                                      child: const Icon(Icons.camera_alt,
                                          size: 16, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: _showAvatarSheet,
                            child: Text(s.t('choose_avatar')),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _nameCtrl,
                            decoration: InputDecoration(
                              labelText: s.t('display_name'),
                              hintText: s.t('display_name_hint'),
                              prefixIcon: const Icon(Icons.person_outline),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _bioCtrl,
                            maxLines: 2,
                            decoration: InputDecoration(
                              labelText: s.t('bio'),
                              hintText: s.t('bio_hint'),
                              prefixIcon: const Icon(Icons.notes_outlined),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                        TextField(
                          controller: _usernameCtrl,
                          autocorrect: false,
                          enableSuggestions: false,
                          decoration: InputDecoration(
                            labelText: s.t('username'),
                            hintText: s.t('username_hint'),
                            prefixIcon: const Icon(Icons.alternate_email),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _passwordCtrl,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: s.t('password'),
                            hintText: s.t('password_hint'),
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(_obscure
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined),
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                            ),
                          ),
                        ),
                        if (_isRegister) ...[
                          const SizedBox(height: 14),
                          TextField(
                            controller: _confirmCtrl,
                            obscureText: _obscureConfirm,
                            decoration: InputDecoration(
                              labelText: s.t('confirm_password'),
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                icon: Icon(_obscureConfirm
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined),
                                onPressed: () => setState(
                                    () => _obscureConfirm = !_obscureConfirm),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                            value: _status,
                            decoration: InputDecoration(
                              labelText: s.t('status'),
                              prefixIcon: const Icon(Icons.circle_outlined),
                            ),
                            items: [
                              DropdownMenuItem(
                                  value: 'available',
                                  child: Text(s.t('status_available'))),
                              DropdownMenuItem(
                                  value: 'busy',
                                  child: Text(s.t('status_busy'))),
                              DropdownMenuItem(
                                  value: 'dnd',
                                  child: Text(s.t('status_dnd'))),
                              DropdownMenuItem(
                                  value: 'offline',
                                  child: Text(s.t('status_offline'))),
                            ],
                            onChanged: (v) =>
                                setState(() => _status = v ?? 'available'),
                          ),
                        ],
                        if (_error != null) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF97066).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline,
                                    color: Color(0xFFF97066), size: 19),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _error!,
                                    style: const TextStyle(
                                        color: Color(0xFFF97066),
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: _submitting ? null : _submit,
                          child: _submitting
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2.4, color: Colors.white),
                                )
                              : Text(_isRegister
                                  ? s.t('register_btn')
                                  : s.t('login_btn')),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: ShadowPalette.gold.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: ShadowPalette.gold.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.verified_user_outlined,
                          color: ShadowPalette.gold, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          s.t('owner_hint'),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  s.t('tagline'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
                if (Platform.isAndroid || Platform.isIOS) const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TabButton(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected ? ShadowPalette.teal : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: selected
                ? Colors.white
                : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65),
          ),
        ),
      ),
    );
  }
}
