import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/drawings.dart';
import 'auth_screens.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void open(Widget screen) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => screen));

    return Scaffold(
      backgroundColor: AppColors.pinkLight,
      body: Column(
        children: [
          Expanded(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'NewbornCare Assistant',
                      textAlign: TextAlign.center,
                      style: AppText.h2.copyWith(
                        fontSize: 20,
                        color: const Color(0xFFA92A5B),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Flexible(child: FittedBox(child: BabyDrawing())),
                  ],
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Teman Bunda merawat si kecil',
                      style: AppText.h1.copyWith(fontSize: 30),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Cek perkiraan bilirubin lewat foto, simpan hasil '
                      'pemeriksaan, dan baca panduan perawatan bayi.',
                      style: AppText.sub.copyWith(fontSize: 17, height: 1.45),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => open(const RegisterScreen()),
                      child: const Text('Buat akun'),
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: () => open(const SignInScreen()),
                      child: const Text('Sudah punya akun? Masuk'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
