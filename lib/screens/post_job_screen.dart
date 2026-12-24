import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../core/app_colors.dart';
import '../core/app_routes.dart';
import '../core/app_text.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// 12 - Post a Job (household)
class PostJobScreen extends StatefulWidget {
  const PostJobScreen({super.key});

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  static const List<String> _professions = [
    'Mason (راج مستری)',
    'Plumber',
    'Electrician',
    'Painter',
    'General Helper',
  ];

  String _profession = _professions.first;
  final TextEditingController _wage = TextEditingController(text: '2500');
  final TextEditingController _address = TextEditingController(
    text: 'Hayatabad Phase 3, Peshawar',
  );

  @override
  void dispose() {
    _wage.dispose();
    _address.dispose();
    super.dispose();
  }

  Widget _dropdown() {
    return PopupMenuButton<String>(
      initialValue: _profession,
      position: PopupMenuPosition.under,
      color: Colors.white,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (value) => setState(() => _profession = value),
      itemBuilder: (context) => [
        for (final p in _professions)
          PopupMenuItem<String>(
            value: p,
            child: Text(p, style: appText(12, weight: FontWeight.w600)),
          ),
      ],
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.slate200),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_profession, style: appText(12, weight: FontWeight.w600)),
            const FaIcon(
              FontAwesomeIcons.chevronDown,
              size: 10,
              color: AppColors.slate400,
            ),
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
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.slate200)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: PrimaryButton(
              label: 'Publish Job Now',
              icon: FontAwesomeIcons.solidCircleCheck,
              weight: FontWeight.w600,
              onTap: () {
                showToast(context, 'Job published! Nearby workers notified.');
                Nav.replace(context, Routes.myJobs);
              },
            ),
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScreenTopBar(
                onBack: () => Nav.back(
                  context,
                  s.isHousehold ? Routes.householdHome : Routes.workerHome,
                ),
                badge: 'Post New Job',
                balanceRight: true,
              ),
              const FieldLabel('Select Profession Required'),
              _dropdown(),
              const SizedBox(height: 16),
              const FieldLabel('Daily Wage Offer (PKR)'),
              AppField(
                controller: _wage,
                weight: FontWeight.w700,
                mono: true,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              const FieldLabel('Location / Address'),
              AppField(controller: _address),
              const SizedBox(height: 16),
              Tappable(
                onTap: () => showToast(context, 'Recording voice job post...'),
                scale: 0.98,
                child: DashedBox(
                  child: Column(
                    children: [
                      const IconBox(
                        icon: FontAwesomeIcons.microphone,
                        bg: AppColors.emerald50,
                        fg: AppColors.emerald700,
                        iconSize: 16,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Record Voice Description',
                        style: appText(12, weight: FontWeight.w700),
                      ),
                      Text(
                        'Speak job details in Urdu or Pashto for workers',
                        textAlign: TextAlign.center,
                        style: appText(10, color: AppColors.secondaryText),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
