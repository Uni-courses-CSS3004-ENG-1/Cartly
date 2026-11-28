import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../theme/app_theme.dart';
import '../auth/auth_cubit.dart';
import '../auth/auth_state.dart';
import 'catalog_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() {
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().login(
      _emailController.text,
      _passwordController.text,
    );
  }

  void _fillDemo() {
    _emailController.text = AuthCubit.demoEmail;
    _passwordController.text = AuthCubit.demoPassword;
  }

  void _onAuthChanged(BuildContext context, AuthState state) {
    if (state is AuthError) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.red,
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(child: Text(state.message)),
              ],
            ),
          ),
        );
    }

    if (state is AuthSuccess) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const CatalogScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: storeAppBar(context, title: const Text('Lab 12 · Sign in')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 12),
          const Icon(
            Icons.lock_person_outlined,
            size: 64,
            color: AppColors.orange,
          ),
          const SizedBox(height: 12),
          const Text(
            'Welcome back',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Sign in to open the catalog',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 28),
          TextField(
            key: const Key('lab12Email'),
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'student@narxoz.kz',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('lab12Password'),
            controller: _passwordController,
            obscureText: _hidePassword,
            onSubmitted: (_) => _login(),
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                onPressed: () => setState(() => _hidePassword = !_hidePassword),
                icon: Icon(
                  _hidePassword ? Icons.visibility : Icons.visibility_off,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          BlocConsumer<AuthCubit, AuthState>(
            listener: _onAuthChanged,
            builder: (context, state) {
              if (state is AuthLoading) {
                return const SizedBox(
                  height: 52,
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return FilledButton(
                key: const Key('lab12LoginButton'),
                onPressed: _login,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                child: const Text('Sign in'),
              );
            },
          ),
          const SizedBox(height: 16),
          Center(
            child: ActionChip(
              avatar: const Icon(Icons.bolt, size: 18),
              label: const Text('Fill demo account'),
              onPressed: _fillDemo,
            ),
          ),
        ],
      ),
    );
  }
}
