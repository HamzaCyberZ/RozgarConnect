
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../core/app_colors.dart';
import '../core/app_routes.dart';
import '../core/app_text.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// Language Selection Screen
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);

    final fromSettings =
        ModalRoute.of(context)?.settings.arguments == true;

    Future<void> pick(String code) async {
      await s.setLang(code);

      if (!context.mounted) return;

      if (fromSettings) {
        Nav.back(context);
      } else {
        Nav.go(context, Routes.voice);
      }
    }

    void next() {
      if (fromSettings) {
        Nav.back(context);
      } else {
        Nav.go(context, Routes.voice);
      }
    }

    return Scaffold(
      backgroundColor: AppColors.lightBg,
      body: SafeArea(
        child: BetweenScroll(
          padding: const EdgeInsets.all(24),
          top: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScreenTopBar(
                onBack: () => Nav.back(context, Routes.auth),
                badge: fromSettings
                    ? AppStrings.get(s.lang, 'language')
                    : 'Step 1 of 4',
                bottom: 24,
              ),
              Text(
                AppStrings.get(s.lang, 'select_language'),
                style: appText(24, weight: FontWeight.w700),
                textDirection: s.textDirection,
              ),
              const SizedBox(height: 4),
              Text(
                'زبان منتخب کریں / پښتو ژبه وټاکئ',
                style: appText(
                  12,
                  color: AppColors.secondaryText,
                ),
                textAlign: TextAlign.start,
              ),
              const SizedBox(height: 24),

              _LangTile(
                selected: s.lang == 'ur',
                title: 'اردو',
                subtitle: 'Urdu (Pakistan)',
                arabicScript: true,
                onTap: () => pick('ur'),
              ),

              const SizedBox(height: 12),

              _LangTile(
                selected: s.lang == 'ps',
                title: 'پښتو',
                subtitle: 'Pashto (KPK)',
                arabicScript: true,
                onTap: () => pick('ps'),
              ),

              const SizedBox(height: 12),

              _LangTile(
                selected: s.lang == 'en',
                title: 'English',
                subtitle: 'English',
                onTap: () => pick('en'),
              ),
            ],
          ),
          bottom: Padding(
            padding: const EdgeInsets.only(top: 24),
            child: PrimaryButton(
              label: AppStrings.get(s.lang, 'continue'),
              icon: FontAwesomeIcons.arrowRight,
              weight: FontWeight.w600,
              onTap: next,
            ),
          ),
        ),
      ),
    );
  }
}

class _LangTile extends StatelessWidget {
  const _LangTile({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.arabicScript = false,
  });

  final bool selected;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool arabicScript;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      scale: 0.98,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? AppColors.emerald600
                : AppColors.slate200,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected ? AppShadows.md : AppShadows.sm,
        ),
        child: Row(
          children: [
            IconBox(
              icon: FontAwesomeIcons.volumeHigh,
              bg: selected
                  ? AppColors.softMint
                  : AppColors.slate100,
              fg: selected
                  ? AppColors.emerald700
                  : AppColors.secondaryText,
              iconSize: 16,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: appText(
                      14,
                      weight: FontWeight.w700,
                      height: arabicScript ? 1.5 : null,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: appText(
                      10,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.emerald600
                    : Colors.transparent,
                shape: BoxShape.circle,
                border: selected
                    ? null
                    : Border.all(
                        color: AppColors.slate300,
                        width: 2,
                      ),
              ),
              child: selected
                  ? const FaIcon(
                      FontAwesomeIcons.check,
                      size: 12,
                      color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
