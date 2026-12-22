import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../bilicam/services/sample_store.dart';
import '../data/app_store.dart';
import '../data/format.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'baby_form_screen.dart';
import 'condition_screen.dart';
import 'education_screens.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.watch(context);
    final account = store.account!;
    final baby = account.baby!;
    void open(Widget screen) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => screen));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(account.name, style: AppText.tabTitle),
                  Text(
                    account.email,
                    style: AppText.sub.copyWith(fontSize: 15),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () async {
                final name = await askText(
                  context,
                  title: 'Nama Bunda',
                  initial: account.name,
                );
                if (name != null && name.trim().isNotEmpty) {
                  if (!context.mounted) return;
                  await trySave(context, store.rename(name));
                }
              },
              child: const Text('Ubah'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Text('Data si kecil', style: AppText.h2),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          decoration: BoxDecoration(
            color: AppColors.pinkPale,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      baby.name,
                      style: AppText.strong.copyWith(fontSize: 16),
                    ),
                    Text(
                      'Lahir ${formatDate(baby.birth)}, '
                      '${formatTime(baby.birth)}',
                      style: AppText.small,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => open(BabyFormScreen(existing: baby)),
                child: const Text('Ubah'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text('Lainnya', style: AppText.h2),
        _MenuRow(
          Icons.favorite_border_rounded,
          'Perhatian khusus',
          () => open(ConditionScreen(baby: baby, editing: true)),
        ),
        _MenuRow(
          Icons.bookmark_border_rounded,
          'Artikel tersimpan',
          () => open(const SavedArticlesScreen()),
        ),
        _MenuRow(
          Icons.water_drop_outlined,
          'Tentang metode cek kamera',
          () => open(const MethodScreen()),
        ),
        _MenuRow(
          Icons.help_outline_rounded,
          'Bantuan',
          () => open(const HelpScreen()),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () async {
              final yes = await confirm(
                context,
                title: 'Keluar akun?',
                text:
                    'Data tetap tersimpan. Masuk lagi dengan email yang sama.',
                action: 'Keluar',
              );
              if (yes) await store.signOut();
            },
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Keluar akun'),
          ),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 17),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.pinkText),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    ),
  );
}

/// Judul dan paragraf untuk halaman informasi.
class _Section extends StatelessWidget {
  const _Section(this.title, this.text);
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppText.h2),
        const SizedBox(height: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            height: 1.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}

class MethodScreen extends StatefulWidget {
  const MethodScreen({super.key});

  @override
  State<MethodScreen> createState() => _MethodScreenState();
}

class _MethodScreenState extends State<MethodScreen> {
  final _samples = SampleStore();
  bool _team = false;

  @override
  void initState() {
    super.initState();
    _samples.teamMode().then((v) {
      if (mounted) setState(() => _team = v);
    });
  }

  Future<void> _copyCsv() async {
    final count = (await _samples.rows()).length;
    await Clipboard.setData(ClipboardData(text: await _samples.csv()));
    if (mounted) showMessage(context, '$count data latih disalin sebagai CSV.');
  }

  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'Tentang metode cek kamera',
    children: [
      const _Section(
        'Cara kerjanya',
        'Aplikasi mengambil dua foto, tanpa dan dengan senter. Warna kulit '
            'dibandingkan dengan kartu putih, lalu dihitung menjadi perkiraan '
            'bilirubin oleh sebuah model.',
      ),
      const _Section(
        'Data yang dipakai',
        'Model dilatih dari dataset NeoJaundice, berisi foto 745 bayi.',
      ),
      const _Section(
        'Seberapa tepat?',
        'Di data latih, perkiraannya rata-rata meleset 2,8 mg/dL. Di HP Bunda '
            'bisa lebih besar karena kamera, kartu, dan cahayanya berbeda. '
            'Metode ini belum divalidasi secara klinis, jadi hasilnya tidak '
            'boleh menggantikan TcB atau TSB.',
      ),
      const _Section(
        'Foto si kecil',
        'Foto dihapus dari HP begitu selesai dihitung. Yang disimpan hanya '
            'angkanya, dan hanya kalau Bunda menekan simpan.',
      ),
      const Divider(color: AppColors.line),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        value: _team,
        onChanged: (v) {
          setState(() => _team = v);
          _samples.setTeamMode(v);
        },
        title: const Text(
          'Mode pengumpulan data',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        subtitle: const Text(
          'Khusus tim pengembang, untuk melatih ulang model.',
          style: AppText.small,
        ),
      ),
      if (_team)
        OutlinedButton(
          onPressed: _copyCsv,
          child: const Text('Salin data latih (CSV)'),
        ),
    ],
  );
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) => const PageFrame(
    title: 'Bantuan',
    children: [
      _Section(
        'Kenapa foto sering diminta ulang?',
        'Biasanya karena buram, kurang terang, atau kartu putih tidak masuk '
            'ke kotak bawah. Jaga jarak 10–15 cm dan tahan HP tetap diam.',
      ),
      _Section(
        'Kartu putih apa yang dipakai?',
        'Kartu putih polos yang tidak mengilap. Kartu mengilap memantulkan '
            'senter sehingga hitungannya salah.',
      ),
      _Section(
        'Apa beda TcB, TSB, dan cek kamera?',
        'TcB diukur dengan alat di kulit dan TSB lewat tes darah, keduanya '
            'oleh tenaga kesehatan. Cek kamera hanya perkiraan awal.',
      ),
      _Section(
        'Angkanya rendah, apakah aman?',
        'Belum tentu. Arti angka bilirubin bergantung pada umur bayi dalam '
            'jam dan kondisinya. Tetap ikuti jadwal periksa, dan segera ke '
            'fasilitas kesehatan bila ada tanda bahaya.',
      ),
      _Section(
        'Data saya disimpan di mana?',
        'Di akun Bunda, di database online. Ganti HP pun data tetap ada, '
            'tinggal masuk dengan email yang sama. Foto kamera tidak disimpan, '
            'hanya angkanya. Tanpa internet, riwayat terakhir masih bisa '
            'dibaca, tapi menyimpan data baru perlu internet.',
      ),
    ],
  );
}
