
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../core/app_colors.dart';
import '../core/app_routes.dart';
import '../core/app_text.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class _Profession {
  const _Profession(this.icon, this.label);

  final FaIconData icon;
  final String label;
}

const List<_Profession> _professions = [
  _Profession(FontAwesomeIcons.helmetSafety, 'Mason (راج مستری)'),
  _Profession(FontAwesomeIcons.faucetDrip, 'Plumber'),
  _Profession(FontAwesomeIcons.hammer, 'Carpenter'),
  _Profession(FontAwesomeIcons.paintRoller, 'Painter'),
  _Profession(FontAwesomeIcons.bolt, 'Electrician'),
  _Profession(FontAwesomeIcons.peopleCarryBox, 'General Helper'),
  _Profession(FontAwesomeIcons.ellipsis, 'Other (کوئی اور)'),
];

/// 08 - Select Profession (Step 4 of 4)
class ProfessionScreen extends StatelessWidget {
  const ProfessionScreen({super.key});

  Widget _card(BuildContext context, AppState s, int index) {
    final p = _professions[index];
    final selected = s.professionIndex == index;

    return Tappable(
      onTap: () {
        s.setProfession(index);

        final name = p.label.split(' (').first;
        showToast(context, 'Selected $name');
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 116,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? AppColors.softMint : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? AppColors.emerald600
                : AppColors.slate200,
            width: selected ? 2 : 1,
          ),
          boxShadow: AppShadows.sm,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconBox(
              icon: p.icon,
              size: 48,
              bg: selected
                  ? AppColors.emerald600
                  : AppColors.slate100,
              fg: selected
                  ? Colors.white
                  : AppColors.emerald700,
              iconSize: 18,
              shadow: selected ? AppShadows.sm : null,
            ),
            const SizedBox(height: 8),
            Text(
              p.label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: appText(
                12,
                weight: FontWeight.w700,
              ),
            ),
            if (selected) ...[
              const SizedBox(height: 4),
              Text(
                'Selected',
                style: appText(
                  9,
                  weight: FontWeight.w600,
                  color: AppColors.emerald800,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.lightBg,
      body: SafeArea(
        child: BetweenScroll(
          padding: const EdgeInsets.all(24),
          top: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScreenTopBar(
                onBack: () => Nav.back(context, Routes.cnic),
                badge: 'Step 4 of 4',
              ),

              Text(
                'Select Profession',
                style: appText(
                  24,
                  weight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                'پیشہ منتخب کریں / خپله مسلک وټاکئ',
                style: appText(
                  12,
                  color: AppColors.secondaryText,
                ),
              ),

              const SizedBox(height: 24),

              for (var row = 0; row < _professions.length; row += 2) ...[
                if (row > 0)
                  const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _card(context, s, row),
                    ),

                    const SizedBox(width: 12),

                    if (row + 1 < _professions.length)
                      Expanded(
                        child: _card(context, s, row + 1),
                      )
                    else
                      const Expanded(
                        child: SizedBox(),
                      ),
                  ],
                ),
              ],
            ],
          ),

          bottom: Padding(
            padding: const EdgeInsets.only(top: 16),
            child: PrimaryButton(
              label: 'Complete Registration',
              icon: FontAwesomeIcons.check,
              weight: FontWeight.w600,
              onTap: () {
                Nav.reset(context, Routes.workerHome);
              },
            ),
          ),
        ),
      ),
    );
  }
}
