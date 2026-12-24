import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/app_colors.dart';
import 'core/app_routes.dart';
import 'core/app_theme.dart';
import 'state/app_state.dart';

const String supabaseUrl = 'https://tbxiubuliclqllqigvav.supabase.co';

const String supabasePublishableKey =
    'sb_publishable_4C7mHjtUx4t-jTC4YLq7TA_IKik3XpN';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  runApp(const RozgarConnectApp());
}

class RozgarConnectApp extends StatefulWidget {
  const RozgarConnectApp({super.key});

  @override
  State<RozgarConnectApp> createState() => _RozgarConnectAppState();
}

class _RozgarConnectAppState extends State<RozgarConnectApp> {
  late final AppState _state;

  @override
  void initState() {
    super.initState();
    _state = AppState();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: 'RozgarConnect',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: Routes.splash,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        builder: (context, child) {
          final appState = AppScope.of(context);

          return Directionality(
            textDirection: appState.textDirection,
            child: _PhoneWidth(
              child: child ?? const SizedBox.shrink(),
            ),
          );
        },
      ),
    );
  }
}

class _PhoneWidth extends StatelessWidget {
  const _PhoneWidth({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    if (width <= 600) {
      return child;
    }

    return ColoredBox(
      color: AppColors.slate900,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: ClipRect(
            child: child,
          ),
        ),
      ),
    );
  }
}
