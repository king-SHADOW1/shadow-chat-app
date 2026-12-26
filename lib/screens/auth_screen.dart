import 'package:flutter/material.dart';

import '../core/media_tools.dart';
import '../core/store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'home_shell.dart';
import 'profile_setup_screen.dart';

/// Username + password auth with correctly-sized buttons, live validation,
/// and a full photo flow (preview -> change / retake / remove -> confirm).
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

  Future<void> _pickAvatar() async {
    final path = await MediaTools.pickFromSheet(context);
    if (path == null || !mounted) return;
    setState(() => _avatarPath = path);
  }

  void _removeAvatar() => setState(() => _avatarPath = null);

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
      final errKey = result;
      setState(() => _error = s.t(errKey));
      return;
    }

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
    final isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
              const SizedBox(height: 10),
              Center(child: ShadowLogo(size: 92)),
              const SizedBox(height: 18),
              Text(s.t('app_name'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(
                _isRegister ? s.t('create_account_sub') : s.t('login_sub'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.62)),
              ),
              const SizedBox(height: 24),

              // Tabs — compact, centered, not full-width slabs
              Center(
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark ? ShadowPalette.cardDark : Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _TabPill(
                        label: s.t('login'),
                        selected: !_isRegister,
                        onTap: () => setState(() {
                          _isRegister = false;
                          _error = null;
                        }),
                      ),
                      _TabPill(
                        label: s.t('register'),
                        selected: _isRegister,
                        onTap: () => setState(() {
                          _isRegister = true;
                          _error = null;
                        }),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),

              if (_isRegister) ...[
                Center(
                  child: Stack(
                    children: [
                      UserAvatar(
                        imagePath: _avatarPath,
                        name: _nameCtrl.text.isEmpty ? 'S' : _nameCtrl.text,
                        radius: 46,
                      ),
                      PositionedDirectional(
                        bottom: 0,
                        end: 0,
                        child: GestureDetector(
                          onTap: _pickAvatar,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: ShadowPalette.teal,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: _pickAvatar,
                      icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                      label: Text(s.t('choose_avatar')),
                    ),
                    if (_avatarPath != null)
                      TextButton.icon(
                        onPressed: _removeAvatar,
                        icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                        label: Text(s.t('remove_photo'),
                            style: const TextStyle(color: Colors.redAccent)),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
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
                    icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                    onPressed: () => setState(() => _obscure = !_obscure),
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
                      icon: Icon(_obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                      onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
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
                    DropdownMenuItem(value: 'available', child: Text(s.t('status_available'))),
                    DropdownMenuItem(value: 'busy', child: Text(s.t('status_busy'))),
                    DropdownMenuItem(value: 'dnd', child: Text(s.t('status_dnd'))),
                    DropdownMenuItem(value: 'offline', child: Text(s.t('status_offline'))),
                  ],
                  onChanged: (v) => setState(() => _status = v ?? 'available'),
                ),
              ],

              if (_error != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: ShadowPalette.danger.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: ShadowPalette.danger, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(_error!,
                            style: const TextStyle(
                                color: ShadowPalette.danger, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 26),
              PrimaryActionButton(
                label: _isRegister ? s.t('register_btn') : s.t('login_btn'),
                icon: _isRegister ? Icons.person_add_outlined : Icons.login,
                loading: _submitting,
                onPressed: _submit,
              ),

              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: ShadowPalette.gold.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: ShadowPalette.gold.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified_user_outlined, color: ShadowPalette.gold, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(s.t('owner_hint'), style: theme.textTheme.bodySmall),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(s.t('tagline'),
                  textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TabPill({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? ShadowPalette.teal : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 14.5,
            color: selected
                ? Colors.white
                : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ),
    );
  }
}
