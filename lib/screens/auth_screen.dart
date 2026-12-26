import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/pulse.dart';
import '../core/store.dart';
import '../widgets/common.dart';

class AuthScreen extends StatefulWidget {
  final ShadowStore store;
  final VoidCallback onDone;
  const AuthScreen({super.key, required this.store, required this.onDone});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _busy = false;
  bool _obscure = true;
  String? _error;
  final _user = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  final _name = TextEditingController();
  final _bio = TextEditingController();

  ShadowStore get store => widget.store;

  @override
  void dispose() {
    _user.dispose(); _pass.dispose(); _confirm.dispose(); _name.dispose(); _bio.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() { _busy = true; _error = null; });
    await Future.delayed(const Duration(milliseconds: 350));
    String? err;
    if (_isLogin) {
      err = store.login(username: _user.text, password: _pass.text);
    } else {
      if (_pass.text != _confirm.text) {
        err = 'password_mismatch';
      } else {
        err = store.register(
          username: _user.text,
          password: _pass.text,
          displayName: _name.text.trim().isEmpty ? _user.text.trim() : _name.text.trim(),
          bio: _bio.text,
        );
      }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) {
      setState(() => _error = store.strings.t(err!));
      return;
    }
    Pulse.celebrate();
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        const MeshBackground(),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
              const SizedBox(height: 14),
              const ShadowLogo(size: 66),
              const SizedBox(height: 14),
              Text(s.t('app_name'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text(s.t('tagline'), style: TextStyle(color: G.muted(context), fontSize: 13)),
              const SizedBox(height: 20),
              // segmented tabs (small, glass)
              GlassBox(
                a: 0.14,
                padding: const EdgeInsets.all(5),
                child: Row(children: [
                  Expanded(child: _tab(s.t('login'), _isLogin, () => setState(() { _isLogin = true; _error = null; }))),
                  Expanded(child: _tab(s.t('register'), !_isLogin, () => setState(() { _isLogin = false; _error = null; }))),
                ]),
              ),
              const SizedBox(height: 14),
              Text(_isLogin ? s.t('login_sub') : s.t('create_account_sub'),
                  textAlign: TextAlign.center, style: TextStyle(color: G.muted(context), fontSize: 13)),
              const SizedBox(height: 16),
              GlassBox(
                a: 0.13,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  TextField(
                    controller: _user,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(labelText: s.t('username'), hintText: s.t('username_hint'), prefixIcon: const Icon(Icons.alternate_email_outlined, size: 19, color: G.teal)),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _pass,
                    obscureText: _obscure,
                    textInputAction: _isLogin ? TextInputAction.done : TextInputAction.next,
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: s.t('password'), hintText: s.t('password_hint'),
                      prefixIcon: const Icon(Icons.lock_outline, size: 19, color: G.teal),
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 19),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                  if (!_isLogin) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _confirm,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(labelText: s.t('confirm_password'), prefixIcon: const Icon(Icons.lock_outline, size: 19, color: G.teal)),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _name,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(labelText: s.t('display_name'), hintText: s.t('display_name_hint'), prefixIcon: const Icon(Icons.person_outline, size: 19, color: G.teal)),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _bio,
                      maxLines: 2,
                      decoration: InputDecoration(labelText: s.t('bio'), hintText: s.t('bio_hint'), prefixIcon: const Icon(Icons.edit_outlined, size: 19, color: G.teal)),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(color: G.danger.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(13), border: Border.all(color: G.danger.withValues(alpha: 0.3))),
                      child: Row(children: [
                        const Icon(Icons.error_outline, size: 17, color: G.danger),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_error!, style: const TextStyle(color: G.danger, fontSize: 13, fontWeight: FontWeight.w700))),
                      ]),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Center(child: GButton(label: _isLogin ? s.t('login_btn') : s.t('register_btn'), icon: _isLogin ? Icons.login : Icons.person_add_outlined, loading: _busy, onPressed: _submit)),
                ]),
              ),
              const SizedBox(height: 14),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.shield_outlined, size: 15, color: G.muted(context)),
                const SizedBox(width: 6),
                Text(s.t('security_note'), style: TextStyle(color: G.muted(context), fontSize: 12)),
              ]),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _tab(String label, bool active, VoidCallback onTap) {
    return TapScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: active ? G.teal.withValues(alpha: 0.92) : Colors.transparent,
          boxShadow: active ? [BoxShadow(color: G.teal.withValues(alpha: 0.30), blurRadius: 10, offset: const Offset(0, 4))] : null,
        ),
        alignment: Alignment.center,
        child: Text(label, style: TextStyle(color: active ? Colors.white : G.muted(context), fontWeight: FontWeight.w800, fontSize: 14)),
      ),
    );
  }
}
