import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../core/app_colors.dart';
import '../core/app_routes.dart';
import '../core/app_text.dart' hide AppStrings;
import '../l10n/app_strings.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// 02 - Get Started
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final t = AppStrings.of(state.lang);

    return Scaffold(
      backgroundColor: AppColors.lightBg,
      body: Column(
        children: [
          const _Header(),
          Expanded(
            child: BetweenScroll(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              top: Column(
                children: [
                  const SizedBox(height: 6),
                  Text(
                    t.getStartedTitle,
                    textAlign: TextAlign.center,
                    style: appText(
                      24,
                      weight: FontWeight.w800,
                      height: 1.25,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      t.getStartedSub,
                      textAlign: TextAlign.center,
                      style: appText(
                        13.5,
                        color: AppColors.secondaryText,
                        height: 1.55,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _TrustHighlights(),
                ],
              ),
              bottom: Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  children: [
                    PrimaryButton(
                      label: t.getStartedBtn,
                      icon: FontAwesomeIcons.arrowRight,
                      onTap: () {
                        state.setAuthMode(AuthMode.register);
                        Nav.go(context, Routes.auth);
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: appText(
                            12.5,
                            color: AppColors.secondaryText,
                          ),
                        ),
                        Tappable(
                          onTap: () {
                            state.setAuthMode(AuthMode.login);
                            Nav.go(context, Routes.auth);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            child: Text(
                              'Sign In',
                              style: appText(
                                12.5,
                                weight: FontWeight.w700,
                                color: AppColors.emerald700,
                              ),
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
        ],
      ),
    );
  }
}

class _TrustHighlights extends StatelessWidget {
  const _TrustHighlights();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _pill(
            icon: FontAwesomeIcons.idCard,
            label: 'CNIC Verified',
          ),
          _divider(),
          _pill(
            icon: FontAwesomeIcons.microphoneLines,
            label: 'Voice Notes',
          ),
          _divider(),
          _pill(
            icon: FontAwesomeIcons.handHoldingDollar,
            label: '0% Fee',
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(
      height: 24,
      width: 1,
      color: const Color(0xFFE2E8F0),
    );
  }

  Widget _pill({required FaIconData icon, required String label}) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: AppColors.emerald100.withValues(alpha: 0.65),
              shape: BoxShape.circle,
            ),
            child: FaIcon(
              icon,
              size: 13,
              color: AppColors.emerald700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: appText(
              10.5,
              weight: FontWeight.w700,
              color: AppColors.slate900,
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(32),
        ),
        boxShadow: AppShadows.lg,
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(32),
        ),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            20,
            topInset + 16,
            20,
            24,
          ),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.emerald700,
                AppColors.emerald600,
                AppColors.teal600,
              ],
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                right: -50,
                top: -70,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Color(0x2EFFFFFF),
                        Color(0x00FFFFFF),
                      ],
                    ),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(9),
                              child: Image.asset(
                                'assets/images/logo.png',
                                width: 28,
                                height: 28,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'RozgarConnect',
                            style: appText(
                              15,
                              weight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x29FFFFFF),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: const Color(0x33FFFFFF),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              size: 12,
                              color: Color(0xFFA7F3D0),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Peshawar, PK',
                              style: appText(
                                10.5,
                                weight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const _GlassCard(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard();

  Widget _stat(String title, String sub) {
    return Column(
      children: [
        Text(
          title,
          style: appText(
            12,
            weight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          sub,
          style: appText(
            9.5,
            color: AppColors.emerald100,
          ),
        ),
      ],
    );
  }

  Widget _overlappingAvatarStack() {
    final images = [
      'assets/images/workers/worker_2.jpg',
      'assets/images/workers/worker_3.jpg',
      'assets/images/workers/worker_4.jpg',
      'assets/images/workers/worker_5.jpg',
      'assets/images/workers/worker_1.jpg',
    ];

    const double size = 38;
    const double overlap = 26;

    return SizedBox(
      height: size,
      width: (images.length * overlap) + 46,
      child: Stack(
        children: [
          for (int i = 0; i < images.length; i++)
            Positioned(
              left: i * overlap,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.emerald700,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: Image.asset(
                    images[i],
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: AppColors.emerald100,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.person_rounded,
                          color: AppColors.emerald700,
                          size: 20,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          Positioned(
            left: images.length * overlap,
            child: Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.amber400,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.emerald700,
                  width: 2,
                ),
              ),
              child: Text(
                '500+',
                style: appText(
                  9.5,
                  weight: FontWeight.w800,
                  color: AppColors.slate900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _workersSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0x14000000),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _overlappingAvatarStack(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    color: Color(0xFF6EE7B7),
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Active Today',
                    style: appText(
                      10.5,
                      weight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                'Across Peshawar',
                style: appText(
                  9,
                  color: AppColors.emerald100,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 12,
          sigmaY: 12,
        ),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0x1FFFFFFF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0x38FFFFFF),
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const IconBox(
                          icon: FontAwesomeIcons.helmetSafety,
                          bg: AppColors.amber400,
                          fg: AppColors.slate900,
                          iconSize: 15,
                          shadow: AppShadows.sm,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Verified Skilled Workers',
                                style: appText(
                                  12.5,
                                  weight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'CNIC & Community Checked',
                                style: appText(
                                  10,
                                  color: AppColors.emerald100,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: const Color(0x66FFFFFF),
                      ),
                    ),
                    child: Text(
                      '100% Free',
                      style: appText(
                        10,
                        weight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _workersSection(),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.only(top: 10),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Color(0x26FFFFFF),
                    ),
                  ),
                ),
                child: IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: _stat(
                          'Voice First',
                          'Urdu & Pashto',
                        ),
                      ),
                      const VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: Color(0x26FFFFFF),
                      ),
                      Expanded(
                        child: _stat(
                          'Live Map',
                          'Real-Time ETA',
                        ),
                      ),
                      const VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: Color(0x26FFFFFF),
                      ),
                      Expanded(
                        child: _stat(
                          'Fair Wages',
                          'Direct PKR Pay',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}