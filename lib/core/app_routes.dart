
import 'package:flutter/material.dart';

import '../screens/auth_screen.dart';
import '../screens/chat_screen.dart';
import '../screens/cnic_screen.dart';
import '../screens/edit_profile_screen.dart';
import '../screens/forgot_password_screen.dart';
import '../screens/household_home_screen.dart';
import '../screens/job_details_screen.dart';
import '../screens/language_screen.dart';
import '../screens/live_map_screen.dart';
import '../screens/messages_screen.dart';
import '../screens/my_jobs_screen.dart';
import '../screens/post_job_screen.dart';
import '../screens/profession_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/voice_registration_screen.dart';
import '../screens/welcome_screen.dart';
import '../screens/worker_home_screen.dart';

/// All application route names.
abstract final class Routes {
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String auth = '/auth';

  static const String language = '/language';
  static const String voiceRegistration = '/voice-registration';
  static const String voice = voiceRegistration;

  static const String cnic = '/cnic';
  static const String profession = '/profession';

  static const String workerHome = '/worker-home';
  static const String householdHome = '/household-home';

  static const String postJob = '/post-job';
  static const String jobDetails = '/job-details';
  static const String myJobs = '/my-jobs';

  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';

  static const String messages = '/messages';
  static const String chat = '/chat';

  static const String liveMap = '/live-map';
  static const String forgotPassword = '/forgot-password';
}

/// Navigation helper methods.
abstract final class Nav {
  /// Navigate to another screen.
  static Future<T?> go<T>(
    BuildContext context,
    String route, {
    Object? arguments,
  }) {
    return Navigator.pushNamed<T>(
      context,
      route,
      arguments: arguments,
    );
  }

  /// Replace the current screen.
  static Future<T?> replace<T, TO>(
    BuildContext context,
    String route, {
    Object? arguments,
    TO? result,
  }) {
    return Navigator.pushReplacementNamed<T, TO>(
      context,
      route,
      arguments: arguments,
      result: result,
    );
  }

  /// Clear previous screens and open a new screen.
  static Future<T?> reset<T>(
    BuildContext context,
    String route, {
    Object? arguments,
  }) {
    return Navigator.pushNamedAndRemoveUntil<T>(
      context,
      route,
      (Route<dynamic> route) => false,
      arguments: arguments,
    );
  }

  /// Go back, or open a fallback screen if there is no previous screen.
  static void back(
    BuildContext context, [
    String? fallbackRoute,
  ]) {
    if (!context.mounted) return;

    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else if (fallbackRoute != null) {
      Navigator.pushReplacementNamed(
        context,
        fallbackRoute,
      );
    }
  }
}

/// Central route generator for RozgarConnect.
abstract final class AppRoutes {
  static Route<dynamic> onGenerateRoute(
    RouteSettings settings,
  ) {
    final String routeName = settings.name ?? Routes.splash;
    final Object? arguments = settings.arguments;

    switch (routeName) {
      case Routes.splash:
        return _page(
          settings,
          const SplashScreen(),
        );

      case Routes.welcome:
        return _page(
          settings,
          const WelcomeScreen(),
        );

      case Routes.auth:
        return _page(
          settings,
          const AuthScreen(),
        );

      case Routes.language:
        return _page(
          settings,
          const LanguageScreen(),
        );

      case Routes.voiceRegistration:
        return _page(
          settings,
          const VoiceRegistrationScreen(),
        );

      case Routes.cnic:
        return _page(
          settings,
          const CnicScreen(),
        );

      case Routes.profession:
        return _page(
          settings,
          const ProfessionScreen(),
        );

      case Routes.workerHome:
        return _page(
          settings,
          const WorkerHomeScreen(),
        );

      case Routes.householdHome:
        return _page(
          settings,
          const HouseholdHomeScreen(),
        );

      case Routes.postJob:
        return _page(
          settings,
          const PostJobScreen(),
        );

      case Routes.jobDetails:
        final Map<String, String> job =
            _getJobArguments(arguments);

        return _page(
          settings,
          JobDetailsScreen(job: job),
        );

      case Routes.myJobs:
        return _page(
          settings,
          const MyJobsScreen(),
        );

      case Routes.profile:
        return _page(
          settings,
          const ProfileScreen(),
        );

      case Routes.editProfile:
        return _page(
          settings,
          const EditProfileScreen(),
        );

      case Routes.messages:
        return _page(
          settings,
          const MessagesScreen(),
        );

      case Routes.chat:
        return _page(
          settings,
          const ChatScreen(),
        );

      case Routes.liveMap:
        return _page(
          settings,
          const LiveMapScreen(),
        );

      case Routes.forgotPassword:
        return _page(
          settings,
          const ForgotPasswordScreen(),
        );

      default:
        return _page(
          settings,
          const SplashScreen(),
        );
    }
  }

  /// Safely reads job details from Navigator arguments.
  static Map<String, String> _getJobArguments(
    Object? arguments,
  ) {
    if (arguments is Map<String, String>) {
      return arguments;
    }

    if (arguments is Map) {
      return arguments.map(
        (key, value) => MapEntry(
          key.toString(),
          value?.toString() ?? '',
        ),
      );
    }

    return <String, String>{
      'jobTitle': 'Job Details',
      'workerName': '',
      'description': '',
      'location': '',
      'salary': '',
    };
  }

  /// Creates a Material page route.
  static MaterialPageRoute<dynamic> _page(
    RouteSettings settings,
    Widget screen,
  ) {
    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (_) => screen,
    );
  }
}
