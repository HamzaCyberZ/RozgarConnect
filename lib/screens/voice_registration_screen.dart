import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../core/app_colors.dart';
import '../core/app_routes.dart';
import '../core/app_text.dart';
import '../widgets/common.dart';

/// 06 - Voice Registration (Step 2 of 4)
class VoiceRegistrationScreen extends StatefulWidget {
  const VoiceRegistrationScreen({super.key});

  @override
  State<VoiceRegistrationScreen> createState() =>
      _VoiceRegistrationScreenState();
}

class _VoiceRegistrationScreenState extends State<VoiceRegistrationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ping = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat();

  @override
  void dispose() {
    _ping.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      body: SafeArea(
        child: BetweenScroll(
          padding: const EdgeInsets.all(24),
          top: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScreenTopBar(
                onBack: () => Nav.back(context, Routes.language),
                badge: 'Step 2 of 4',
              ),
              Text(
                'Voice Registration',
                style: appText(24, weight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap mic and state your name, trade, and years of experience.',
                style: appText(12, color: AppColors.secondaryText),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    SizedBox(
                      width: 144,
                      height: 144,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _ping,
                            builder: (context, _) {
                              final v = const Cubic(
                                0,
                                0,
                                0.2,
                                1,
                              ).transform(_ping.value);
                              return Opacity(
                                opacity: 0.75 * (1 - v),
                                child: Transform.scale(
                                  scale: 1 + v,
                                  child: Container(
                                    width: 144,
                                    height: 144,
                                    decoration: const BoxDecoration(
                                      color: AppColors.emerald100,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          Tappable(
                            onTap: () =>
                                showToast(context, 'Recording audio...'),
                            child: Container(
                              width: 96,
                              height: 96,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.bottomLeft,
                                  end: Alignment.topRight,
                                  colors: [
                                    AppColors.emerald600,
                                    AppColors.teal500,
                                  ],
                                ),
                                boxShadow: AppShadows.xl2,
                              ),
                              child: const FaIcon(
                                FontAwesomeIcons.microphone,
                                size: 30,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const SizedBox(
                      height: 40,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _WaveBar(ms: 1200, delayMs: 0),
                          SizedBox(width: 6),
                          _WaveBar(ms: 800, delayMs: 200),
                          SizedBox(width: 6),
                          _WaveBar(ms: 1500, delayMs: 400),
                          SizedBox(width: 6),
                          _WaveBar(ms: 900, delayMs: 100),
                          SizedBox(width: 6),
                          _WaveBar(ms: 800, delayMs: 200),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Listening... (Speak in Urdu or Pashto)',
                      style: appText(
                        12,
                        weight: FontWeight.w600,
                        color: AppColors.emerald700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: cardDeco(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LIVE TRANSCRIPTION',
                      style: appText(
                        10,
                        weight: FontWeight.w700,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '"زه ګل رحمان یم، ۶ کاله تجربه لرم، په پیښور کې راج مستری یم."',
                      style: appText(12, weight: FontWeight.w500, height: 1.6),
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottom: Padding(
            padding: const EdgeInsets.only(top: 24),
            child: PrimaryButton(
              label: 'Confirm & Continue',
              icon: FontAwesomeIcons.arrowRight,
              weight: FontWeight.w600,
              onTap: () => Nav.go(context, Routes.cnic),
            ),
          ),
        ),
      ),
    );
  }
}

/// One bouncing bar of the audio waveform (8px <-> 32px).
class _WaveBar extends StatefulWidget {
  const _WaveBar({required this.ms, required this.delayMs});

  final int ms;
  final int delayMs;

  @override
  State<_WaveBar> createState() => _WaveBarState();
}

class _WaveBarState extends State<_WaveBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.ms ~/ 2),
  );

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _c.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Container(
        width: 6,
        height: 8 + 24 * Curves.easeInOut.transform(_c.value),
        decoration: BoxDecoration(
          color: AppColors.emerald600,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}
