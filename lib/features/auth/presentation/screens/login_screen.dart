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
      final isAdmin = ref.read(authControllerProvider).isAdmin;
      context.go(isAdmin ? '/admin' : '/home');
    }
  }

  Future<void> _handleGoogleLogin() async {
    final success = await ref.read(authControllerProvider.notifier).signInWithGoogle();
    if (success && mounted) {
      final isAdmin = ref.read(authControllerProvider).isAdmin;
      context.go(isAdmin ? '/admin' : '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final fp = context.fpColors;

    return CaBankHeaderScaffold(
      title: 'Sign in',
      headerHeight: 108,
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
                    'Welcome Back',
                    style: FinPilotTypography.heading1(fp.primary).copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  FinPilotSpacing.gap4,
                  Text(
                    'Hello there, sign in to FinPilot to continue',
                    style: FinPilotTypography.bodySmall(fp.textPrimary).copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  FinPilotSpacing.gap24,
                  const Center(
                    child: CaBankIllustrationBadge(
                      icon: Icons.lock_outline_rounded,
                      size: 148,
                    ),
                  ),
                  FinPilotSpacing.gap24,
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
                    controller: _emailController,
                    hintText: 'Email or username',
                    prefixIcon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      if (trimmed.isEmpty) {
                        return 'Enter your email or username.';
                      }
                      if (trimmed.toLowerCase() != 'admin' && !trimmed.contains('@')) {
                        return 'Enter a valid email address.';
                      }
                      return null;
                    },
                  ),
                  FinPilotSpacing.gap16,
                  FinPilotTextField(
                    controller: _passwordController,
                    hintText: 'Password',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: _obscurePassword,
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
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter your password.';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters.';
                      }
                      return null;
                    },
                  ),
                  FinPilotSpacing.gap8,
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => context.push('/forgot-password'),
                      child: Text(
                        'Forgot your password ?',
                        style: FinPilotTypography.caption(fp.textMuted).copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  FinPilotSpacing.gap16,
                  FinPilotButton(
                    label: 'Sign in',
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
                        child: Text('or', style: FinPilotTypography.caption(fp.textSecondary)),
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
                  FinPilotSpacing.gap24,
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        "Don't have an account?",
                        style: FinPilotTypography.bodySmall(fp.textPrimary),
                      ),
                      TextButton(
                        onPressed: () => context.push('/register'),
                        child: Text(
                          'Sign Up',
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
