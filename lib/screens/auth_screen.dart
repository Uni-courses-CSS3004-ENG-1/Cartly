import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/account_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/cartly_logo.dart';
import '../widgets/labeled_field.dart';

/// Sign in / Create account, on one screen with a switch at the top.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.startWithSignUp = false});

  final bool startWithSignUp;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  late bool _signUp = widget.startWithSignUp;
  bool _hidePassword = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _switchMode(bool signUp) {
    setState(() {
      _signUp = signUp;
      _error = null;
    });
    _form.currentState?.reset();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    final account = context.read<AccountProvider>();
    String? error;
    if (_signUp) {
      await account.signUp(
        name: _name.text,
        email: _email.text,
        password: _password.text,
      );
    } else {
      error = await account.signIn(
        email: _email.text,
        password: _password.text,
      );
    }

    if (!mounted) return;
    if (error == null) {
      context.pop();
    } else {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  String? _validateEmail(String? value) {
    final email = (value ?? '').trim();
    final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    return valid ? null : 'Enter a valid email';
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').length < 6) return 'At least 6 characters';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(child: _header()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ModeSwitch(signUp: _signUp, onChanged: _switchMode),
                      const SizedBox(height: 24),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.topCenter,
                        child: _signUp
                            ? Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: LabeledField(
                                  key: const Key('authName'),
                                  label: 'Name',
                                  hint: 'Abror Imamsidikov',
                                  controller: _name,
                                  autofillHints: const [AutofillHints.name],
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.next,
                                  validator: (value) =>
                                      (value ?? '').trim().length < 2
                                      ? 'Enter your name'
                                      : null,
                                ),
                              )
                            : const SizedBox(width: double.infinity),
                      ),
                      LabeledField(
                        key: const Key('authEmail'),
                        label: 'Email',
                        hint: 'you@example.com',
                        controller: _email,
                        autofillHints: const [AutofillHints.email],
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: _validateEmail,
                      ),
                      const SizedBox(height: 16),
                      _passwordField(),
                      if (_error != null) ...[
                        const SizedBox(height: 16),
                        _ErrorBanner(message: _error!),
                      ],
                      const SizedBox(height: 24),
                      FilledButton(
                        key: const Key('authSubmit'),
                        onPressed: _busy ? null : _submit,
                        child: _busy
                            ? SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: palette.muted,
                                ),
                              )
                            : Text(_signUp ? 'Create account' : 'Sign in'),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: TextButton(
                          onPressed: () => _switchMode(!_signUp),
                          child: Text(
                            _signUp
                                ? 'I already have an account'
                                : 'New here? Create an account',
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your account is stored only on this phone. '
                        'The password is encrypted in the Keychain.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall,
                      ),
                      SizedBox(
                        height: MediaQuery.paddingOf(context).bottom + 24,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Emerald block with the basket, the title and a close button.
  Widget _header() {
    final top = MediaQuery.paddingOf(context).top;
    const cream = AppColors.cream;

    return Container(
      padding: EdgeInsets.fromLTRB(20, top + 8, 12, 28),
      decoration: BoxDecoration(
        color: context.isDark ? const Color(0xFF12493B) : AppColors.emerald,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              tooltip: 'Close',
              onPressed: () => context.pop(),
              icon: const Icon(Icons.close_rounded, color: cream),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Column(
                    key: ValueKey(_signUp),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _signUp ? 'Create your\naccount' : 'Welcome\nback',
                        style: display(36, color: cream, height: 1.02),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _signUp
                            ? 'Save your name for checkout in seconds.'
                            : 'Sign in to pick up where you left off.',
                        style: TextStyle(
                          color: cream.withValues(alpha: 0.75),
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const CartlyMark(size: 96, onDark: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _passwordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            'Password',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: context.palette.title,
            ),
          ),
        ),
        TextFormField(
          key: const Key('authPassword'),
          controller: _password,
          obscureText: _hidePassword,
          autofillHints: [
            _signUp ? AutofillHints.newPassword : AutofillHints.password,
          ],
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submit(),
          validator: _validatePassword,
          decoration: InputDecoration(
            hintText: _signUp ? 'At least 6 characters' : 'Your password',
            suffixIcon: IconButton(
              tooltip: _hidePassword ? 'Show password' : 'Hide password',
              onPressed: () => setState(() => _hidePassword = !_hidePassword),
              icon: Icon(
                _hidePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: context.palette.muted,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// [ Sign in | Create account ] pill switch.
class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.signUp, required this.onChanged});

  final bool signUp;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    Widget option(String label, bool value) {
      final selected = signUp == value;
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? palette.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(Radii.pill),
              boxShadow: selected && !context.isDark
                  ? const [
                      BoxShadow(
                        color: Color(0x143A2A10),
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: selected ? palette.title : palette.muted,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      height: 50,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.field,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Row(
        children: [option('Sign in', false), option('Create account', true)],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.sale.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.sale),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.sale,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
