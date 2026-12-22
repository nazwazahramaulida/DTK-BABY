import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../theme.dart';
import 'education_screens.dart';
import 'guide_screen.dart';
import 'history_screens.dart';
import 'home_screen.dart';
import 'profile_screens.dart';

/// Empat menu utama dan tombol Cek di tengah.
class Shell extends StatelessWidget {
  const Shell({super.key});

  static void openCheck(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const GuideScreen()));

  @override
  Widget build(BuildContext context) {
    final store = AppStore.watch(context);
    return PopScope(
      canPop: store.tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) store.openTab(0);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          // ValueKey: tiap menu mulai dari atas lagi saat dibuka.
          child: KeyedSubtree(
            key: ValueKey(store.tab),
            child: switch (store.tab) {
              1 => const EducationScreen(),
              2 => const HistoryScreen(),
              3 => const ProfileScreen(),
              _ => const HomeScreen(),
            },
          ),
        ),
        bottomNavigationBar: const _BottomBar(),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final store = AppStore.watch(context);
    Widget item(int index, String label, IconData icon, IconData active) {
      final selected = store.tab == index;
      final color = selected ? AppColors.pinkText : AppColors.muted;
      return Expanded(
        child: Semantics(
          selected: selected,
          button: true,
          child: InkResponse(
            onTap: () => store.openTab(index),
            radius: 40,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(selected ? active : icon, color: color, size: 26),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Material(
        color: Colors.white,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 96,
            child: Stack(
              children: [
                Positioned.fill(
                  top: 22,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: AppColors.line)),
                    ),
                    child: Row(
                      children: [
                        item(
                          0,
                          'Beranda',
                          Icons.home_outlined,
                          Icons.home_rounded,
                        ),
                        item(
                          1,
                          'Edukasi',
                          Icons.import_contacts_outlined,
                          Icons.menu_book_rounded,
                        ),
                        const Spacer(),
                        item(
                          2,
                          'Riwayat',
                          Icons.show_chart_rounded,
                          Icons.show_chart_rounded,
                        ),
                        item(
                          3,
                          'Profil',
                          Icons.person_outline_rounded,
                          Icons.person_rounded,
                        ),
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.topCenter,
                  child: Semantics(
                    button: true,
                    label: 'Cek bilirubin',
                    excludeSemantics: true,
                    onTap: () => Shell.openCheck(context),
                    child: Column(
                      children: [
                        Material(
                          color: AppColors.pink,
                          shape: const CircleBorder(
                            side: BorderSide(color: Colors.white, width: 5),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => Shell.openCheck(context),
                            child: const SizedBox.square(
                              dimension: 66,
                              child: Icon(
                                Icons.photo_camera_outlined,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                          ),
                        ),
                        const Text(
                          'Cek',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.pinkText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
