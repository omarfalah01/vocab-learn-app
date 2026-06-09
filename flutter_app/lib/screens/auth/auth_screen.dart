import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/auth_form_card.dart';

enum AuthMode { login, register }

class AuthScreen extends ConsumerStatefulWidget {
  final AuthMode mode;

  const AuthScreen({
    super.key,
    required this.mode,
  });

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();

  bool _loading = false;
  bool _obscure = true;
  String? _passwordError;

  bool get _isRegister => widget.mode == AuthMode.register;

  String? _validatePassword(String? value) {
    if (_passwordError != null) return _passwordError;
    if (value == null || value.length < 6) return 'Min 6 characters';
    return null;
  }

  void _clearPasswordError() {
    if (_passwordError == null) return;
    setState(() => _passwordError = null);
    _formKey.currentState?.validate();
  }

  String? _loginPasswordError(Object error) {
    if (error is DioException && error.response?.statusCode == 401) {
      return 'Incorrect password';
    }
    return null;
  }

  String _genericErrorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['error'] is String) return data['error'] as String;
      return error.message ?? 'Something went wrong';
    }
    return error.toString();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _passwordError = null;
    });

    if (_isRegister) {
      await ref.read(authStateProvider.notifier).register(
            name: _nameCtrl.text.trim(),
            email: _emailCtrl.text.trim(),
            password: _passCtrl.text,
          );
    } else {
      await ref.read(authStateProvider.notifier).login(
            email: _emailCtrl.text.trim(),
            password: _passCtrl.text,
          );
    }

    if (!mounted) return;

    final authState = ref.read(authStateProvider);
    if (authState.hasError) {
      final loginPasswordError = !_isRegister ? _loginPasswordError(authState.error!) : null;
      if (loginPasswordError != null) {
        setState(() {
          _passwordError = loginPasswordError;
          _loading = false;
        });
        _formKey.currentState!.validate();
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_genericErrorMessage(authState.error!)),
          backgroundColor: Colors.red.shade400,
          behavior: SnackBarBehavior.floating,
        ),
      );
      setState(() => _loading = false);
      return;
    }

    setState(() => _loading = false);
    context.go('/');
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isRegister,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || !_isRegister) return;
        context.go('/login');
      },
      child: Scaffold(
        body: AuthFormCard(
          showBackButton: _isRegister,
          onBack: () => context.go('/login'),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthHeader(
                  title: _isRegister ? 'Create your account' : 'Welcome back',
                  emoji: _isRegister ? '✨' : '👋',
                ),
                AuthFormPanel(
                  title: _isRegister ? 'Sign up' : 'Sign in',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_isRegister) ...[
                        TextFormField(
                          controller: _nameCtrl,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Name',
                            prefixIcon: Icon(Icons.person_outline_rounded, size: 22),
                          ),
                          validator: (v) => v == null || v.isEmpty ? 'Enter your name' : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined, size: 22),
                        ),
                        validator: (v) =>
                            v != null && v.contains('@') ? null : 'Enter a valid email',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _passCtrl,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        onChanged: (_) => _clearPasswordError(),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline_rounded, size: 22),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                              size: 20,
                            ),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: _validatePassword,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FilledButton.icon(
                        onPressed: _loading ? null : _submit,
                        icon: _loading
                            ? const SizedBox.shrink()
                            : Icon(
                                _isRegister ? Icons.rocket_launch_rounded : Icons.login_rounded,
                                size: 20,
                              ),
                        label: _loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(_isRegister ? 'Create account' : 'Log in'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AuthFooterPrompt(
                  prompt: _isRegister ? 'Already have an account?' : "Don't have an account?",
                  actionLabel: _isRegister ? 'Log in' : 'Sign up',
                  onAction: () => context.go(_isRegister ? '/login' : '/register'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
