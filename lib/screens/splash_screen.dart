import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_colors.dart';
import '../core/app_routes.dart';
import '../core/app_text.dart' hide AppStrings;
import '../l10n/app_strings.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// 01 - Splash Screen
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..repeat(reverse: true);

  late final AnimationController _ping = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2500),
  )..repeat();

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  )..repeat(reverse: true);

  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..forward();

  Timer? _timer;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    _timer = Timer(
      const Duration(milliseconds: 2600),
      _next,
    );
  }

  void _next() {
    if (!mounted || _hasNavigated) return;

    _hasNavigated = true;
    _timer?.cancel();

    final state = AppScope.of(context);

    // Existing authenticated account:
    // open the dashboard according to its saved role.
    if (state.currentUser != null) {
      if (state.hasValidSessionRole) {
        if (state.sessionRole == UserRole.household) {
          Nav.reset(context, Routes.householdHome);
        } else {
          Nav.reset(context, Routes.workerHome);
        }
      } else {
        // Account exists but role could not be identified.
        state.setAuthMode(AuthMode.login);
        Nav.reset(context, Routes.auth);
      }

      return;
    }

    // No logged-in account.
    Nav.replace(context, Routes.welcome);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _float.dispose();
    _ping.dispose();
    _pulse.dispose();
    _progress.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final t = AppStrings.of(state.lang);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.slate950,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _next,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.deepGreen,
                  AppColors.emerald900,
                  AppColors.slate950,
                ],
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Soft pulsing glow.
                AnimatedBuilder(
                  animation: _pulse,
                  builder: (context, _) => Opacity(
                    opacity: 1 -
                        0.5 *
                            Curves.easeInOut.transform(
                              _pulse.value,
                            ),
                    child: Container(
                      width: 288,
                      height: 288,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            Color(0x4010B981),
                            Color(0x0010B981),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                FadeInUp(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildLogo(),
                        const SizedBox(height: 24),
                        Text(
                          t.splashTitle,
                          textAlign: TextAlign.center,
                          style: appText(
                            30,
                            weight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.75,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'RozgarConnect • روزگار کنیکٹ',
                          textAlign: TextAlign.center,
                          style: appText(
                            14,
                            color: const Color(0xE66EE7B7),
                            letterSpacing: 0.35,
                          ),
                        ),
                        const SizedBox(height: 32),
                        _buildProgress(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return SizedBox(
      width: 128,
      height: 128,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Expanding ping ring.
          AnimatedBuilder(
            animation: _ping,
            builder: (context, _) {
              final v = const Cubic(0, 0, 0.2, 1).transform(
                _ping.value,
              );

              return Opacity(
                opacity: 1 - v,
                child: Transform.scale(
                  scale: 1 + v,
                  child: Container(
                    width: 128,
                    height: 128,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(36),
                      border: Border.all(
                        color: const Color(0x4D34D399),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          // Floating logo.
          AnimatedBuilder(
            animation: _float,
            builder: (context, child) => Transform.translate(
              offset: Offset(
                0,
                -6 * Curves.easeInOut.transform(_float.value),
              ),
              child: child,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xCC022C22),
                    blurRadius: 50,
                    spreadRadius: -12,
                    offset: Offset(0, 25),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 96,
                  height: 96,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 96,
                      height: 96,
                      color: Colors.white,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.handshake_rounded,
                        color: Color(0xFF059669),
                        size: 48,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgress() {
    return Container(
      width: 144,
      height: 4,
      decoration: BoxDecoration(
        color: const Color(0x26FFFFFF),
        borderRadius: BorderRadius.circular(999),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.centerLeft,
      child: AnimatedBuilder(
        animation: _progress,
        builder: (context, _) => FractionallySizedBox(
          widthFactor: const Cubic(0.4, 0, 0.2, 1).transform(
            _progress.value,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.emerald400,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ),
    );
  }
}