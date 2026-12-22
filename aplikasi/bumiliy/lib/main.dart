import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/app_store.dart';
import 'data/backend.dart';
import 'screens/onboarding_screen.dart';
import 'screens/baby_form_screen.dart';
import 'screens/shell.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Ganti LocalBackend() dengan database online kalau sudah siap.
  await AppStore.instance.init(LocalBackend());
  runApp(StoreScope(child: const NewbornCareApp()));
}

class NewbornCareApp extends StatelessWidget {
  const NewbornCareApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'NewbornCare Assistant',
    theme: buildTheme(),
    locale: const Locale('id'),
    supportedLocales: const [Locale('id'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: const _Root(),
  );
}

/// Belum masuk -> pembuka. Belum isi data bayi -> form. Selain itu -> menu.
class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final store = AppStore.watch(context);
    if (store.account == null) return const OnboardingScreen();
    if (store.baby == null) return const BabyFormScreen();
    return const Shell();
  }
}
