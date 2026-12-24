
import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Urdu / Pashto glyphs fall back to Noto Sans Arabic.
const List<String> kFontFallback = ['NotoSansArabic'];

/// Central text style builder.
TextStyle appText(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = AppColors.primaryText,
  double? height,
  double? letterSpacing,
  bool mono = false,
  TextDecoration? decoration,
}) {
  return TextStyle(
    fontFamily: mono ? 'monospace' : 'Inter',
    fontFamilyFallback: mono ? const ['Menlo', 'Courier'] : kFontFallback,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    decoration: decoration,
  );
}

/// App-wide translations.
class AppStrings {
  static const Map<String, Map<String, String>> _translations = {
    'en': {
      'select_language': 'Select Language',
      'continue': 'Continue',
      'language': 'Language',
      'settings': 'Settings',
      'profile': 'Profile',
      'home': 'Home',
      'my_jobs': 'My Jobs',
      'messages': 'Messages',
      'logout': 'Logout',
      'edit_profile': 'Edit Profile',
      'save': 'Save Changes',
      'cancel': 'Cancel',
      'worker': 'Worker',
      'household': 'Household',
      'welcome': 'Welcome',
      'search_jobs': 'Search Jobs',
      'notifications': 'Notifications',
      'change_language': 'Change App Language',
      'job_details': 'Job Details',
      'apply_job': 'Apply for Job',
      'post_job': 'Post a Job',
      'active': 'Active',
      'completed': 'Completed',
      'email': 'Email',
      'password': 'Password',
      'full_name': 'Full Name',
      'sign_in': 'Sign In',
      'sign_up': 'Sign Up',
      'forgot_password': 'Forgot Password?',
    },
    'ur': {
      'select_language': 'زبان منتخب کریں',
      'continue': 'جاری رکھیں',
      'language': 'زبان',
      'settings': 'ترتیبات',
      'profile': 'پروفائل',
      'home': 'ہوم',
      'my_jobs': 'میرے کام',
      'messages': 'پیغامات',
      'logout': 'لاگ آؤٹ',
      'edit_profile': 'پروفائل میں ترمیم',
      'save': 'تبدیلیاں محفوظ کریں',
      'cancel': 'منسوخ کریں',
      'worker': 'مزدور',
      'household': 'گھرانہ',
      'welcome': 'خوش آمدید',
      'search_jobs': 'کام تلاش کریں',
      'notifications': 'اطلاعات',
      'change_language': 'ایپ کی زبان تبدیل کریں',
      'job_details': 'کام کی تفصیلات',
      'apply_job': 'کام کے لیے درخواست دیں',
      'post_job': 'کام پوسٹ کریں',
      'active': 'فعال',
      'completed': 'مکمل',
      'email': 'ای میل',
      'password': 'پاس ورڈ',
      'full_name': 'پورا نام',
      'sign_in': 'لاگ اِن',
      'sign_up': 'رجسٹر کریں',
      'forgot_password': 'پاس ورڈ بھول گئے؟',
    },
    'ps': {
      'select_language': 'ژبه وټاکئ',
      'continue': 'دوام ورکړئ',
      'language': 'ژبه',
      'settings': 'امستنې',
      'profile': 'پروفایل',
      'home': 'کور',
      'my_jobs': 'زما کارونه',
      'messages': 'پیغامونه',
      'logout': 'وتل',
      'edit_profile': 'پروفایل سمول',
      'save': 'بدلونونه خوندي کړئ',
      'cancel': 'لغوه کول',
      'worker': 'کارګر',
      'household': 'کورنۍ',
      'welcome': 'ښه راغلاست',
      'search_jobs': 'د کارونو لټون',
      'notifications': 'خبرتیاوې',
      'change_language': 'د اپلېکېشن ژبه بدله کړئ',
      'job_details': 'د کار معلومات',
      'apply_job': 'د کار لپاره غوښتنه وکړئ',
      'post_job': 'کار خپور کړئ',
      'active': 'فعال',
      'completed': 'بشپړ شوی',
      'email': 'برېښنالیک',
      'password': 'پټ نوم',
      'full_name': 'بشپړ نوم',
      'sign_in': 'ننوتل',
      'sign_up': 'نوم لیکنه',
      'forgot_password': 'پټ نوم مو هېر شوی؟',
    },
  };

  static String get(String language, String key) {
    return _translations[language]?[key] ??
        _translations['en']?[key] ??
        key;
  }

  static bool isRtl(String language) {
    return language == 'ur' || language == 'ps';
  }

  static TextDirection direction(String language) {
    return isRtl(language)
        ? TextDirection.rtl
        : TextDirection.ltr;
  }
}
