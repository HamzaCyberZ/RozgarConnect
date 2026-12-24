
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../core/app_colors.dart';
import '../core/app_routes.dart';
import '../core/app_text.dart';
import '../state/app_state.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/common.dart';

/// Role-based Profile Screen
/// Separate UI for Worker and Household accounts.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _tr(String key, String lang) {
    const translations = {
      'worker_profile': {
        'en': 'Worker Profile',
        'ur': 'مزدور پروفائل',
        'ps': 'د کارګر پروفایل',
      },
      'household_profile': {
        'en': 'Household Profile',
        'ur': 'گھر کا پروفائل',
        'ps': 'د کورنۍ پروفایل',
      },
      'verified': {
        'en': 'Verified',
        'ur': 'تصدیق شدہ',
        'ps': 'تصدیق شوی',
      },
      'jobs_completed': {
        'en': 'Jobs Completed',
        'ur': 'مکمل کیے گئے کام',
        'ps': 'بشپړ شوي کارونه',
      },
      'cnic_status': {
        'en': 'CNIC Status',
        'ur': 'شناختی کارڈ کی حیثیت',
        'ps': 'د شناختي کارډ حالت',
      },
      'experience': {
        'en': 'Experience',
        'ur': 'تجربہ',
        'ps': 'تجربه',
      },
      'years': {
        'en': 'Years',
        'ur': 'سال',
        'ps': 'کاله',
      },
      'edit_skills': {
        'en': 'Edit Skills & Voice Bio',
        'ur': 'مہارتیں اور وائس بائیو تبدیل کریں',
        'ps': 'مهارتونه او غږیزه پېژندنه سمول',
      },
      'skills_soon': {
        'en': 'Skills editing will be available soon.',
        'ur': 'مہارتوں میں ترمیم کی سہولت جلد دستیاب ہوگی۔',
        'ps': 'د مهارتونو سمون به ډېر ژر فعال شي.',
      },
      'sign_out': {
        'en': 'Sign Out',
        'ur': 'لاگ آؤٹ',
        'ps': 'وتل',
      },
      'mason': {
        'en': 'Mason',
        'ur': 'راج مستری',
        'ps': 'مستري',
      },
      'peshawar': {
        'en': 'Peshawar',
        'ur': 'پشاور',
        'ps': 'پېښور',
      },
      'user': {
        'en': 'User',
        'ur': 'صارف',
        'ps': 'کارن',
      },
      'change_language': {
        'en': 'Change App Language',
        'ur': 'ایپ کی زبان تبدیل کریں',
        'ps': 'د اپلېکېشن ژبه بدله کړئ',
      },
      'household': {
        'en': 'Household Account',
        'ur': 'گھر کا اکاؤنٹ',
        'ps': 'د کورنۍ حساب',
      },
      'contact_details': {
        'en': 'Contact Details',
        'ur': 'رابطے کی تفصیلات',
        'ps': 'د اړیکو معلومات',
      },
      'phone': {
        'en': 'Phone Number',
        'ur': 'فون نمبر',
        'ps': 'د ټیلیفون شمېره',
      },
      'address': {
        'en': 'Home Address',
        'ur': 'گھر کا پتہ',
        'ps': 'د کور پته',
      },
      'notes': {
        'en': 'Additional Information',
        'ur': 'اضافی معلومات',
        'ps': 'نور معلومات',
      },
      'not_added': {
        'en': 'Not added yet',
        'ur': 'ابھی شامل نہیں کیا گیا',
        'ps': 'تر اوسه نه دی اضافه شوی',
      },
      'household_description': {
        'en': 'Manage your household profile and contact information.',
        'ur': 'اپنے گھر کی پروفائل اور رابطے کی معلومات کا انتظام کریں۔',
        'ps': 'د خپلې کورنۍ پروفایل او اړیکو معلومات تنظیم کړئ.',
      },
    };

    return translations[key]?[lang] ??
        translations[key]?['en'] ??
        key;
  }

  Widget _stat(String label, Widget value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: appText(
              10,
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 4),
          value,
        ],
      ),
    );
  }

  Widget _tile({
    required String label,
    required VoidCallback onTap,
    FaIconData icon = FontAwesomeIcons.chevronRight,
    bool danger = false,
  }) {
    return Tappable(
      onTap: onTap,
      scale: 0.98,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: cardDeco(
          radius: 12,
          color: danger ? AppColors.red50 : Colors.white,
          border: danger ? AppColors.red200 : AppColors.slate200,
        ),
        child: Row(
          children: [
            FaIcon(
              icon,
              size: 15,
              color: danger
                  ? AppColors.red600
                  : AppColors.emerald700,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: appText(
                  12,
                  weight: FontWeight.w700,
                  color: danger
                      ? AppColors.red700
                      : AppColors.primaryText,
                ),
              ),
            ),
            FaIcon(
              FontAwesomeIcons.chevronRight,
              size: 11,
              color: danger
                  ? AppColors.red600
                  : AppColors.secondaryText,
            ),
          ],
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .toList();

    if (parts.isEmpty) return 'U';

    return parts
        .map((part) => part.characters.first.toUpperCase())
        .join();
  }

  Widget _profileAvatar(String? imagePath, String initials) {
    if (imagePath != null &&
        imagePath.isNotEmpty &&
        File(imagePath).existsSync()) {
      return Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.emerald100,
            width: 4,
          ),
          image: DecorationImage(
            image: FileImage(File(imagePath)),
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    return InitialsAvatar(
      initials: initials,
      size: 80,
      fontSize: 20,
      borderColor: AppColors.emerald100,
      borderWidth: 4,
      shadow: AppShadows.md,
    );
  }

  Widget _householdDetails(
    BuildContext context,
    AppState s,
    String lang,
  ) {
    final phone = s.householdPhone.trim();
    final address = s.householdAddress.trim();
    final notes = s.householdNotes.trim();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const FaIcon(
                FontAwesomeIcons.house,
                size: 16,
                color: AppColors.emerald700,
              ),
              const SizedBox(width: 10),
              Text(
                _tr('contact_details', lang),
                style: appText(
                  14,
                  weight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _detailRow(
            icon: FontAwesomeIcons.phone,
            title: _tr('phone', lang),
            value: phone.isEmpty
                ? _tr('not_added', lang)
                : phone,
          ),
          const SizedBox(height: 16),
          _detailRow(
            icon: FontAwesomeIcons.locationDot,
            title: _tr('address', lang),
            value: address.isEmpty
                ? _tr('not_added', lang)
                : address,
          ),
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 16),
            _detailRow(
              icon: FontAwesomeIcons.noteSticky,
              title: _tr('notes', lang),
              value: notes,
            ),
          ],
        ],
      ),
    );
  }

  Widget _detailRow({
    required FaIconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FaIcon(
          icon,
          size: 14,
          color: AppColors.emerald700,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: appText(
                  10,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: appText(
                  12,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _workerDetails(
    String lang,
    String about,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDeco(),
      child: Column(
        children: [
          Row(
            children: [
              _stat(
                _tr('cnic_status', lang),
                Row(
                  children: [
                    const FaIcon(
                      FontAwesomeIcons.shieldHalved,
                      size: 12,
                      color: AppColors.emerald700,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _tr('verified', lang),
                      style: appText(
                        12,
                        weight: FontWeight.w700,
                        color: AppColors.emerald700,
                      ),
                    ),
                  ],
                ),
              ),
              _stat(
                _tr('experience', lang),
                Text(
                  '6 ${_tr('years', lang)}',
                  style: appText(
                    12,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (about.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            const Divider(color: AppColors.slate100),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                about,
                style: appText(
                  12,
                  color: AppColors.secondaryText,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _signOut(
    BuildContext context,
    AppState s,
  ) async {
    try {
      await s.signOut();

      if (!context.mounted) return;

      Nav.reset(context, Routes.splash);
    } catch (e) {
      if (!context.mounted) return;

      showToast(
        context,
        'Sign out failed. Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final lang = s.lang;
    final isHousehold = s.isHousehold;

    final name = s.nameController.text.trim().isEmpty
        ? _tr('user', lang)
        : s.nameController.text.trim();

    final email = s.currentUser?.email ??
        s.emailController.text.trim();

    final imagePath = s.profileImagePath;
    final about = s.profileAbout;

    final languageName = lang == 'ur'
        ? 'اردو'
        : lang == 'ps'
            ? 'پښتو'
            : 'English';

    final roleTitle = isHousehold
        ? _tr('household_profile', lang)
        : _tr('worker_profile', lang);

    return Scaffold(
      backgroundColor: AppColors.lightBg,
      bottomNavigationBar: AppBottomNav.forRole(
        household: isHousehold,
        worker: 3,
        house: 3,
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),

              // Profile heading
              Row(
                children: [
                  Expanded(
                    child: Text(
                      roleTitle,
                      style: appText(
                        20,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (!isHousehold)
                    PillBadge(
                      _tr('verified', lang),
                      hPad: 10,
                    ),
                ],
              ),

              const SizedBox(height: 16),

              // Main profile card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: cardDeco(),
                child: Column(
                  children: [
                    _profileAvatar(
                      imagePath,
                      _getInitials(name),
                    ),
                    const SizedBox(height: 12),

                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: appText(
                        16,
                        weight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      email,
                      textAlign: TextAlign.center,
                      style: appText(
                        11,
                        color: AppColors.secondaryText,
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (isHousehold) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.emerald50,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const FaIcon(
                              FontAwesomeIcons.house,
                              size: 12,
                              color: AppColors.emerald700,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              _tr('household', lang),
                              style: appText(
                                11,
                                weight: FontWeight.w700,
                                color: AppColors.emerald700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _tr('household_description', lang),
                        textAlign: TextAlign.center,
                        style: appText(
                          11,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ] else ...[
                      Text(
                        '${_tr('mason', lang)} • ${_tr('peshawar', lang)}',
                        textAlign: TextAlign.center,
                        style: appText(
                          12,
                          weight: FontWeight.w600,
                          color: AppColors.emerald700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const FaIcon(
                            FontAwesomeIcons.solidStar,
                            size: 12,
                            color: AppColors.amber500,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '4.9',
                            style: appText(
                              12,
                              weight: FontWeight.w700,
                              color: AppColors.amber500,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '(142 ${_tr('jobs_completed', lang)})',
                            style: appText(
                              11,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Role-specific information
              if (isHousehold)
                _householdDetails(context, s, lang)
              else
                _workerDetails(lang, about),

              const SizedBox(height: 16),

              // Common profile settings
              _tile(
                label: AppStrings.get(lang, 'edit_profile'),
                icon: FontAwesomeIcons.userPen,
                onTap: () {
                  Nav.go(context, Routes.editProfile);
                },
              ),

              // Only workers can edit professional skills
              if (!isHousehold) ...[
                const SizedBox(height: 8),
                _tile(
                  label: _tr('edit_skills', lang),
                  icon: FontAwesomeIcons.briefcase,
                  onTap: () {
                    showToast(
                      context,
                      _tr('skills_soon', lang),
                    );
                  },
                ),
              ],

              const SizedBox(height: 8),

              _tile(
                label: '${_tr('change_language', lang)} ($languageName)',
                icon: FontAwesomeIcons.language,
                onTap: () {
                  Navigator.of(context).pushNamed(
                    Routes.language,
                    arguments: true,
                  );
                },
              ),

              const SizedBox(height: 8),

              _tile(
                label: _tr('sign_out', lang),
                icon: FontAwesomeIcons.rightFromBracket,
                danger: true,
                onTap: () => _signOut(context, s),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
