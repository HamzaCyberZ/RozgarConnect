import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../core/app_colors.dart';
import '../core/app_routes.dart';
import '../core/app_text.dart' hide AppStrings;
import '../l10n/app_strings.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// 04 - Forgot Password (two steps: enter email -> link sent)
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  TextEditingController? _email;

  @override
  void dispose() {
    _email?.dispose();
    super.dispose();
  }

  void _toSignIn(AppState s) {
    s.setAuthMode(AuthMode.login);
    s.setForgotSent(false);
    Nav.back(context, Routes.auth);
  }

  void _send(AppState s) {
    final value = _email!.text.trim();
    if (value.isNotEmpty) s.setResetEmail(value);
    s.setForgotSent(true);
    showToast(context, 'Password reset link sent!');
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = AppStrings.of(s.lang);
    _email ??= TextEditingController(text: s.resetEmail);
    final isSent = s.forgotSent;

    return Scaffold(
      backgroundColor: AppColors.lightBg,
      body: SafeArea(
        child: BetweenScroll(
          padding: const EdgeInsets.all(24),
          top: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScreenTopBar(
                onBack: () => _toSignIn(s),
                badge: 'Account Recovery',
                bottom: 24,
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: isSent
                    ? _SentView(
                        key: const ValueKey('sent'),
                        email: s.resetEmail,
                      )
                    : _EmailView(
                        key: const ValueKey('email'),
                        title: t.forgotTitle,
                        sub: t.forgotSub,
                        controller: _email!,
                        onChanged: s.setResetEmail,
                      ),
              ),
            ],
          ),
          bottom: Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Column(
              children: [
                if (!isSent)
                  PrimaryButton(
                    label: 'Send Reset Link',
                    icon: FontAwesomeIcons.solidPaperPlane,
                    onTap: () => _send(s),
                  )
                else
                  PrimaryButton(
                    label: 'Back to Sign In',
                    icon: FontAwesomeIcons.arrowRight,
                    onTap: () => _toSignIn(s),
                  ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Remembered your password? ',
                      style: appText(11, color: AppColors.secondaryText),
                    ),
                    Tappable(
                      onTap: () => _toSignIn(s),
                      child: Text(
                        'Sign In',
                        style: appText(
                          11,
                          weight: FontWeight.w700,
                          color: AppColors.emerald700,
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
    );
  }
}

class _EmailView extends StatelessWidget {
  const _EmailView({
    super.key,
    required this.title,
    required this.sub,
    required this.controller,
    required this.onChanged,
  });

  final String title;
  final String sub;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.softMint,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.emerald200),
                boxShadow: AppShadows.sm,
              ),
              child: const FaIcon(
                FontAwesomeIcons.key,
                size: 20,
                color: AppColors.emerald700,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(title, style: appText(24, weight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            sub,
            style: appText(12, color: AppColors.secondaryText, height: 1.625),
          ),
          const SizedBox(height: 24),
          const FieldLabel('Registered Email Address', bottom: 6),
          AppField(
            controller: controller,
            hint: 'name@example.com',
            icon: FontAwesomeIcons.solidEnvelope,
            padV: 14,
            keyboardType: TextInputType.emailAddress,
            onChanged: onChanged,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: cardDeco(),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: FaIcon(
                    FontAwesomeIcons.circleInfo,
                    size: 12,
                    color: AppColors.emerald600,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      style: appText(
                        11,
                        color: AppColors.secondaryText,
                        height: 1.625,
                      ),
                      children: [
                        const TextSpan(
                          text:
                              'Check your inbox and spam folder for a secure password reset link from ',
                        ),
                        TextSpan(
                          text: 'no-reply@rozgarconnect.pk',
                          style: appText(
                            11,
                            weight: FontWeight.w600,
                            color: AppColors.primaryText,
                            height: 1.625,
                          ),
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SentView extends StatelessWidget {
  const _SentView({super.key, required this.email});

  final String email;

  Widget _step(String n, String text) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.emerald600,
            shape: BoxShape.circle,
          ),
          child: Text(
            n,
            style: appText(10, weight: FontWeight.w700, color: Colors.white),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: appText(12, weight: FontWeight.w700)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.emerald100,
                shape: BoxShape.circle,
              ),
              child: const FaIcon(
                FontAwesomeIcons.envelopeCircleCheck,
                size: 24,
                color: AppColors.emerald700,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Reset Link Sent!',
              style: appText(20, weight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'We sent a password recovery link to:',
              textAlign: TextAlign.center,
              style: appText(12, color: AppColors.secondaryText, height: 1.625),
            ),
            Text(
              email,
              textAlign: TextAlign.center,
              style: appText(12, weight: FontWeight.w700, height: 1.625),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: cardDeco(),
              child: Column(
                children: [
                  _step('1', 'Open the email in your inbox'),
                  const SizedBox(height: 10),
                  _step('2', 'Tap "Reset My Password"'),
                  const SizedBox(height: 10),
                  _step('3', 'Create a new password & sign in'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Tappable(
              onTap: () => showToast(context, 'Reset email resent!'),
              child: Text(
                "Didn't receive it? Resend Email",
                style: appText(
                  12,
                  weight: FontWeight.w700,
                  color: AppColors.emerald700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
