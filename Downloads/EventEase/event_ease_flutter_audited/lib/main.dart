import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app/app_root.dart';
import 'app/theme/app_colors.dart';
import 'app/theme/app_theme.dart';
import 'services/data_service.dart';
import 'services/firebase_options.dart';
import 'state/auth_controller.dart';
import 'state/navigation_controller.dart';
import 'state/toast_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    final apiKey = DefaultFirebaseOptions.currentPlatform.apiKey;
    if (apiKey.isNotEmpty && !apiKey.contains('REPLACE-ME')) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      DataService.instance.useFirebase = true;
    } else {
      debugPrint('Firebase is using placeholder keys. Using SharedPreferences mock data.');
    }
  } catch (e) {
    debugPrint('Firebase initialization failed: $e. Using SharedPreferences mock data.');
  }

  await DataService.instance.init();

  Get.put(ToastController(), permanent: true);
  final auth = Get.put(AuthController(), permanent: true);
  final nav = Get.put(NavigationController(), permanent: true);

  ever(auth.currentUser, (_) => nav.handleAuthChange(auth));
  ever(auth.isLoading, (_) => nav.handleAuthChange(auth));

  await auth.refreshUser();

  runApp(const EventEaseApp());
}

class EventEaseApp extends StatelessWidget {
  const EventEaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'EventEase',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      scrollBehavior: const _NoGlowScrollBehavior(),
      builder: (context, child) => ColoredBox(color: AppColors.appBackdrop, child: child),
      home: const AppRoot(),
    );
  }
}

class _NoGlowScrollBehavior extends MaterialScrollBehavior {
  const _NoGlowScrollBehavior();
  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) => child;
}
