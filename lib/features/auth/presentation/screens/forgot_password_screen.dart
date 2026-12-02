import 'dart:async';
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
  Timer? _cooldownTimer;
  int _cooldownSeconds = 0;

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _emailController.dispose();
    super.dispose();
  }

  void _startCooldown([int seconds = 60]) {
    setState(() => _cooldownSeconds = seconds);
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_cooldownSeconds > 1) {
        setState(() => _cooldownSeconds--);
      } else {
        timer.cancel();
        setState(() => _cooldownSeconds = 0);
      }
    });
  }

  Future<void> _handleReset() async {
    if (_cooldownSeconds > 0) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final success = await ref
        .read(authControllerProvider.notifier)
        .sendPasswordResetEmail(_emailController.text.trim());
    if (success && mounted) {
      _startCooldown(60);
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
                          IconButton(
                            tooltip: 'Back',
                            icon: Icon(Icons.arrow_back_rounded, color: fp.textPrimary),
                            onPressed: () => context.pop(),
                          ),
                          FinPilotSpacing.gap8,
                          Expanded(
                            child: Text(
                              'Reset password',
                              style: FinPilotTypography.heading2(fp.textPrimary),
                            ),
                          ),
                        ],
                      ),
                      FinPilotSpacing.gap8,
                      Text(
                        'Enter your account email and we will send a password reset link.',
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
                      if (authState.successMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(FinPilotSpacing.s12),
                          decoration: BoxDecoration(
                            color: fp.success.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
                            border: Border.all(color: fp.success.withValues(alpha: 0.4)),
                          ),
                          child: Text(
                            authState.successMessage!,
                            style: FinPilotTypography.bodySmall(fp.success),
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
                            return 'Enter a valid email address.';
                          }
                          return null;
                        },
                      ),
                      FinPilotSpacing.gap24,
                      FinPilotButton(
                        label: _cooldownSeconds > 0
                            ? 'Resend in ${_cooldownSeconds}s'
                            : 'Send Reset Link',
                        expand: true,
                        isLoading: authState.isLoading,
                        onPressed: _cooldownSeconds > 0 ? null : _handleReset,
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
