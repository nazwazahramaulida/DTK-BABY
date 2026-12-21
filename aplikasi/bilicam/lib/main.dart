import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'bilicam/bilicam.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Kotak panduan dihitung untuk posisi tegak.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: BiliCamScreen(),
    );
  }
}
