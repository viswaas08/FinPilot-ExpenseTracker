import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/features/auth/presentation/controllers/auth_controller.dart';

class LinkPasswordDialog extends ConsumerStatefulWidget {
  const LinkPasswordDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const LinkPasswordDialog(),
    );
  }

  @override
  ConsumerState<LinkPasswordDialog> createState() => _LinkPasswordDialogState();
}

class _LinkPasswordDialogState extends ConsumerState<LinkPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;
  bool _isSaving = false;
  String? _errorText;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    final error = await ref
        .read(authControllerProvider.notifier)
        .linkPassword(_passwordController.text.trim());

    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password linked! You can now sign in with Google or Email/Password.'),
        ),
      );
    } else {
      setState(() {
        _isSaving = false;
        _errorText = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final email = ref.watch(authControllerProvider).user?.email ?? '';

    return Dialog(
      backgroundColor: fp.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FinPilotSpacing.radiusXl),
        side: BorderSide(color: fp.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: FinPilotSpacing.cardPadding,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(FinPilotSpacing.s8),
                      decoration: BoxDecoration(
                        color: fp.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(FinPilotSpacing.radiusSm),
                      ),
                      child: Icon(Icons.lock_outline_rounded, color: fp.primary, size: 20),
                    ),
                    FinPilotSpacing.gap12,
                    Expanded(
                      child: Text(
                        'Set Account Password',
                        style: FinPilotTypography.heading3(fp.textPrimary),
                      ),
                    ),
                  ],
                ),
                FinPilotSpacing.gap12,
                Text(
                  'Create a password for $email so you can also sign in with Email & Password without creating a separate account.',
                  style: FinPilotTypography.bodySmall(fp.textSecondary),
                ),
                FinPilotSpacing.gap16,
                if (_errorText != null) ...[
                  Container(
                    padding: const EdgeInsets.all(FinPilotSpacing.s12),
                    decoration: BoxDecoration(
                      color: fp.error.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(FinPilotSpacing.radiusSm),
                      border: Border.all(color: fp.error.withValues(alpha: 0.4)),
                    ),
                    child: Text(_errorText!, style: FinPilotTypography.caption(fp.error)),
                  ),
                  FinPilotSpacing.gap12,
                ],
                FinPilotTextField(
                  controller: _passwordController,
                  label: 'Password',
                  hintText: 'Minimum 6 characters',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: _obscure,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      color: fp.textSecondary,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                  validator: (val) {
                    if (val == null || val.length < 6) {
                      return 'Password must be at least 6 characters.';
                    }
                    return null;
                  },
                ),
                FinPilotSpacing.gap12,
                FinPilotTextField(
                  controller: _confirmController,
                  label: 'Confirm Password',
                  hintText: 'Re-enter password',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: _obscure,
                  validator: (val) {
                    if (val != _passwordController.text) {
                      return 'Passwords do not match.';
                    }
                    return null;
                  },
                ),
                FinPilotSpacing.gap24,
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FinPilotButton(
                      label: 'Skip for now',
                      variant: FinPilotButtonVariant.ghost,
                      onPressed: _isSaving
                          ? null
                          : () {
                              ref
                                  .read(authControllerProvider.notifier)
                                  .dismissPasswordLinkPrompt();
                              Navigator.of(context).pop();
                            },
                    ),
                    FinPilotSpacing.gap8,
                    FinPilotButton(
                      label: 'Link Password',
                      icon: Icons.check_rounded,
                      isLoading: _isSaving,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
