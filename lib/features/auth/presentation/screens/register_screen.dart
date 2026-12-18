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
  bool _acceptedTerms = true;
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
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept the Terms and Conditions to continue.')),
      );
      return;
    }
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

    return CaBankHeaderScaffold(
      title: 'Sign up',
      headerHeight: 108,
      onBack: () => context.canPop() ? context.pop() : context.go('/login'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Welcome to us,',
                    style: FinPilotTypography.heading1(fp.primary).copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  FinPilotSpacing.gap4,
                  Text(
                    'Hello there, create your FinPilot account',
                    style: FinPilotTypography.bodySmall(fp.textPrimary).copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  FinPilotSpacing.gap20,
                  const Center(
                    child: CaBankIllustrationBadge(
                      icon: Icons.person_add_alt_1_rounded,
                      size: 132,
                    ),
                  ),
                  FinPilotSpacing.gap20,
                  if (authState.errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(FinPilotSpacing.s12),
                      decoration: BoxDecoration(
                        color: fp.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: fp.error.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline_rounded, color: fp.error, size: 18),
                          FinPilotSpacing.gap8,
                          Expanded(
                            child: Text(
                              authState.errorMessage!,
                              style: FinPilotTypography.bodySmall(fp.error),
                            ),
                          ),
                        ],
                      ),
                    ),
                    FinPilotSpacing.gap16,
                  ],
                  FinPilotTextField(
                    controller: _nameController,
                    hintText: 'Full name',
                    prefixIcon: Icons.person_outline_rounded,
                    validator: (val) =>
                        val == null || val.trim().isEmpty ? 'Enter your name.' : null,
                  ),
                  FinPilotSpacing.gap16,
                  FinPilotTextField(
                    controller: _emailController,
                    hintText: 'Email address',
                    prefixIcon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Enter your email address.';
                      if (!val.contains('@')) return 'Enter a valid email address.';
                      return null;
                    },
                  ),
                  FinPilotSpacing.gap16,
                  FinPilotTextField(
                    controller: _passwordController,
                    hintText: 'Password (min 6 characters)',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: _obscurePassword,
                    onChanged: _onPasswordChanged,
                    suffixIcon: IconButton(
                      tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                        color: fp.textSecondary,
                      ),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Enter a password.';
                      if (val.length < 6) return 'Password must be at least 6 characters.';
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
                        FinPilotSpacing.gap8,
                        Text(
                          _passwordStrengthLabel,
                          style: FinPilotTypography.caption(strengthColor).copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                  FinPilotSpacing.gap16,
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Checkbox(
                        value: _acceptedTerms,
                        activeColor: fp.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                        onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
                      ),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: 'By creating an account you agree to our ',
                            style: FinPilotTypography.bodySmall(fp.textPrimary),
                            children: [
                              TextSpan(
                                text: 'Terms and Conditions',
                                style: FinPilotTypography.bodySmall(fp.primary).copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  FinPilotSpacing.gap20,
                  FinPilotButton(
                    label: 'Sign up',
                    expand: true,
                    isLoading: authState.isLoading,
                    onPressed: _handleRegister,
                  ),
                  FinPilotSpacing.gap16,
                  FinPilotButton(
                    label: 'Continue with Google',
                    icon: Icons.g_mobiledata_rounded,
                    variant: FinPilotButtonVariant.outline,
                    expand: true,
                    isLoading: authState.isLoading,
                    onPressed: _handleGoogleLogin,
                  ),
                  FinPilotSpacing.gap20,
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Have an account?',
                        style: FinPilotTypography.bodySmall(fp.textPrimary),
                      ),
                      TextButton(
                        onPressed: () => context.canPop() ? context.pop() : context.go('/login'),
                        child: Text(
                          'Sign In',
                          style: FinPilotTypography.label(fp.primary).copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
