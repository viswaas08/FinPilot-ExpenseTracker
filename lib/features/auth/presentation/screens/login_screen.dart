import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/features/auth/presentation/controllers/auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final success = await ref.read(authControllerProvider.notifier).signIn(
          _emailController.text.trim(),
          _passwordController.text.trim(),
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
                          Container(
                            padding: const EdgeInsets.all(FinPilotSpacing.s12),
                            decoration: BoxDecoration(
                              color: fp.primary,
                              borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet_rounded,
                              size: 24,
                              color: Colors.white,
                            ),
                          ),
                          FinPilotSpacing.gap12,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('FinPilot 2.0', style: FinPilotTypography.heading3(fp.textPrimary)),
                                Text(
                                  'Personal Finance & Wealth OS',
                                  style: FinPilotTypography.caption(fp.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      FinPilotSpacing.gap24,
                      Text('Welcome back', style: FinPilotTypography.heading2(fp.textPrimary)),
                      FinPilotSpacing.gap4,
                      Text(
                        'Sign in to access your synced accounts and budgets.',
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
                          child: Row(
                            children: [
                              Icon(Icons.error_outline_rounded, size: 18, color: fp.error),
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
                            return 'Enter a valid email address (e.g. name@domain.com).';
                          }
                          return null;
                        },
                      ),
                      FinPilotSpacing.gap16,
                      FinPilotTextField(
                        controller: _passwordController,
                        label: 'Password',
                        hintText: 'Enter your password',
                        prefixIcon: Icons.lock_outline_rounded,
                        obscureText: _obscurePassword,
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
                          if (val == null || val.isEmpty) {
                            return 'Enter your password.';
                          }
                          if (val.length < 6) {
                            return 'Password must be at least 6 characters.';
                          }
                          return null;
                        },
                      ),
                      FinPilotSpacing.gap12,
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Checkbox(
                                value: authState.rememberMe,
                                activeColor: fp.primary,
                                onChanged: (v) => ref
                                    .read(authControllerProvider.notifier)
                                    .toggleRememberMe(v ?? true),
                              ),
                              Text('Remember me', style: FinPilotTypography.bodySmall(fp.textSecondary)),
                            ],
                          ),
                          TextButton(
                            onPressed: () => context.push('/forgot-password'),
                            child: const Text('Forgot password?'),
                          ),
                        ],
                      ),
                      FinPilotSpacing.gap16,
                      FinPilotButton(
                        label: 'Sign In',
                        expand: true,
                        isLoading: authState.isLoading,
                        onPressed: _handleLogin,
                      ),
                      FinPilotSpacing.gap16,
                      Row(
                        children: [
                          Expanded(child: Divider(color: fp.border)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: FinPilotSpacing.s12),
                            child: Text('OR', style: FinPilotTypography.caption(fp.textMuted)),
                          ),
                          Expanded(child: Divider(color: fp.border)),
                        ],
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'New to FinPilot? ',
                            style: FinPilotTypography.bodySmall(fp.textSecondary),
                          ),
                          TextButton(
                            onPressed: () => context.push('/register'),
                            child: const Text('Create account'),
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
