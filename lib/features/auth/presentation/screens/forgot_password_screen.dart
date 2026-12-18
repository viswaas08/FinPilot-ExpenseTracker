import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/features/auth/presentation/controllers/auth_controller.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleReset() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final success = await ref.read(authControllerProvider.notifier).sendPasswordResetEmail(
          _emailController.text.trim(),
        );
    if (success && mounted) {
      setState(() => _isSent = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final fp = context.fpColors;

    return CaBankHeaderScaffold(
      title: 'Forgot password',
      headerHeight: 108,
      onBack: () => context.canPop() ? context.pop() : context.go('/login'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: _isSent
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(
                        child: CaBankIllustrationBadge(
                          icon: Icons.mark_email_read_outlined,
                          size: 148,
                        ),
                      ),
                      FinPilotSpacing.gap24,
                      Text(
                        'Check your inbox',
                        textAlign: TextAlign.center,
                        style: FinPilotTypography.heading2(fp.primary),
                      ),
                      FinPilotSpacing.gap8,
                      Text(
                        'We sent a password reset link to ${_emailController.text.trim()}.',
                        textAlign: TextAlign.center,
                        style: FinPilotTypography.bodySmall(fp.textSecondary),
                      ),
                      FinPilotSpacing.gap24,
                      FinPilotButton(
                        label: 'Back to Sign in',
                        expand: true,
                        onPressed: () => context.go('/login'),
                      ),
                    ],
                  )
                : Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Reset Password',
                          style: FinPilotTypography.heading1(fp.primary).copyWith(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        FinPilotSpacing.gap4,
                        Text(
                          'Enter your email address to receive a password reset link.',
                          style: FinPilotTypography.bodySmall(fp.textPrimary),
                        ),
                        FinPilotSpacing.gap24,
                        const Center(
                          child: CaBankIllustrationBadge(
                            icon: Icons.key_rounded,
                            size: 144,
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
                            child: Text(
                              authState.errorMessage!,
                              style: FinPilotTypography.bodySmall(fp.error),
                            ),
                          ),
                          FinPilotSpacing.gap16,
                        ],
                        FinPilotTextField(
                          controller: _emailController,
                          hintText: 'Email address',
                          prefixIcon: Icons.mail_outline_rounded,
                          keyboardType: TextInputType.emailAddress,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Enter your email address.';
                            }
                            if (!val.contains('@')) return 'Enter a valid email address.';
                            return null;
                          },
                        ),
                        FinPilotSpacing.gap24,
                        FinPilotButton(
                          label: 'Send Reset Link',
                          expand: true,
                          isLoading: authState.isLoading,
                          onPressed: _handleReset,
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
