import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/features/auth/presentation/controllers/auth_controller.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  double _passwordStrength = 0.0;
  String _passwordStrengthLabel = '';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onPasswordChanged(String val) {
    if (val.isEmpty) {
      setState(() {
        _passwordStrength = 0.0;
        _passwordStrengthLabel = '';
      });
      return;
    }

    double strength = 0.0;
    if (val.length >= 6) strength += 0.33;
    if (val.contains(RegExp(r'[A-Z]')) && val.contains(RegExp(r'[0-9]'))) strength += 0.34;
    if (val.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) strength += 0.33;

    setState(() {
      _passwordStrength = strength;
      _passwordStrengthLabel = strength > 0.66
          ? 'Strong'
          : (strength > 0.33 ? 'Moderate' : 'Weak');
    });
  }

  Future<void> _handleRegister() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final success = await ref.read(authControllerProvider.notifier).signUp(
          _emailController.text.trim(),
          _passwordController.text.trim(),
          _nameController.text.trim(),
        );
    if (success && mounted) {
      context.go('/home');
    }
  }

  Future<void> _handleGoogleLogin() async {
    final success = await ref.read(authControllerProvider.notifier).signInWithGoogle();
    if (success && mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final fp = context.fpColors;

    final Color strengthColor = _passwordStrength > 0.66
        ? fp.success
        : (_passwordStrength > 0.33 ? fp.warning : fp.error);

    return Scaffold(
      backgroundColor: fp.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(context.horizontalPadding),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: FinPilotCard(
                padding: const EdgeInsets.all(FinPilotSpacing.s24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'Back to sign in',
                            icon: Icon(Icons.arrow_back_rounded, color: fp.textPrimary),
                            onPressed: () => context.pop(),
                          ),
                          FinPilotSpacing.gap8,
                          Expanded(
                            child: Text(
                              'Create your account',
                              style: FinPilotTypography.heading2(fp.textPrimary),
                            ),
                          ),
                        ],
                      ),
                      FinPilotSpacing.gap4,
                      Text(
                        'Start tracking expenses, budgets, and savings goals.',
                        style: FinPilotTypography.bodySmall(fp.textSecondary),
                      ),
                      FinPilotSpacing.gap20,
                      if (authState.errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(FinPilotSpacing.s12),
                          decoration: BoxDecoration(
                            color: fp.error.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
                            border: Border.all(color: fp.error.withValues(alpha: 0.4)),
                          ),
                          child: Text(
                            authState.errorMessage!,
                            style: FinPilotTypography.bodySmall(fp.error),
                          ),
                        ),
                        FinPilotSpacing.gap16,
                      ],
                      FinPilotTextField(
                        controller: _nameController,
                        label: 'Full name',
                        hintText: 'Alex Morgan',
                        prefixIcon: Icons.person_outline_rounded,
                        validator: (val) =>
                            (val == null || val.trim().isEmpty) ? 'Enter your full name.' : null,
                      ),
                      FinPilotSpacing.gap16,
                      FinPilotTextField(
                        controller: _emailController,
                        label: 'Email address',
                        hintText: 'you@example.com',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Enter your email address.';
                          }
                          if (!val.contains('@')) {
                            return 'Enter a valid email address.';
                          }
                          return null;
                        },
                      ),
                      FinPilotSpacing.gap16,
                      FinPilotTextField(
                        controller: _passwordController,
                        label: 'Password',
                        hintText: 'Minimum 6 characters',
                        prefixIcon: Icons.lock_outline_rounded,
                        obscureText: _obscurePassword,
                        onChanged: _onPasswordChanged,
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: fp.textSecondary,
                          ),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                        validator: (val) {
                          if (val == null || val.length < 6) {
                            return 'Use at least 6 characters for your password.';
                          }
                          return null;
                        },
                      ),
                      if (_passwordStrengthLabel.isNotEmpty) ...[
                        FinPilotSpacing.gap8,
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(FinPilotSpacing.radiusPill),
                                child: LinearProgressIndicator(
                                  value: _passwordStrength,
                                  minHeight: 6,
                                  backgroundColor: fp.secondaryBackground,
                                  valueColor: AlwaysStoppedAnimation<Color>(strengthColor),
                                ),
                              ),
                            ),
                            FinPilotSpacing.gap12,
                            Text(
                              _passwordStrengthLabel,
                              style: FinPilotTypography.caption(strengthColor).copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                      FinPilotSpacing.gap24,
                      FinPilotButton(
                        label: 'Create Account',
                        expand: true,
                        isLoading: authState.isLoading,
                        onPressed: _handleRegister,
                      ),
                      FinPilotSpacing.gap12,
                      FinPilotButton(
                        label: 'Continue with Google',
                        icon: Icons.g_mobiledata_rounded,
                        variant: FinPilotButtonVariant.outline,
                        expand: true,
                        isLoading: authState.isLoading,
                        onPressed: _handleGoogleLogin,
                      ),
                      FinPilotSpacing.gap16,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account? ',
                            style: FinPilotTypography.bodySmall(fp.textSecondary),
                          ),
                          TextButton(
                            onPressed: () => context.pop(),
                            child: const Text('Sign in'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
