import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/result_store.dart';
import '../services/sample_store.dart';
import 'bilicam_colors.dart';

/// Rapor: daftar hasil yang disimpan di HP ini (hanya angka, tanpa foto).
class SavedScreen extends StatefulWidget {
  const SavedScreen({
    super.key,
    required this.results,
    required this.samples,
  });

  final ResultStore results;

  /// Dipakai hanya untuk menyalin data latih (CSV).
  final SampleStore samples;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  late final Future<List<SavedResult>> _rows = widget.results.all();

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  String _when(DateTime d) {
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '${d.day} ${_months[d.month - 1]} · $hh.$mm';
  }

  Future<void> _copyCsv() async {
    final count = (await widget.samples.rows()).length;
    await Clipboard.setData(ClipboardData(text: await widget.samples.csv()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$count data latih disalin sebagai CSV.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: BiliColors.ink,
        elevation: 0,
        title: const Text(
          'Hasil tersimpan',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (_) => _copyCsv(),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'csv',
                child: Text('Salin data latih (CSV)'),
              ),
            ],
          ),
        ],
      ),
      body: FutureBuilder<List<SavedResult>>(
        future: _rows,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final rows = snap.data!;
          return ListView(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: Text(
                  'Disimpan di HP ini saja, hanya angka tanpa foto. '
                  'Ini estimasi eksperimen, bukan hasil pemeriksaan. '
                  'Angka berlabel SIMULASI adalah angka contoh.',
                  style: TextStyle(fontSize: 12, color: BiliColors.muted),
                ),
              ),
              if (rows.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: Text('Belum ada hasil tersimpan.')),
                ),
              for (var i = rows.length - 1; i >= 0; i--) _item(i + 1, rows[i]),
            ],
          );
        },
      ),
    );
  }

  Widget _item(int number, SavedResult r) {
    final id = '#${number.toString().padLeft(3, '0')}';
    final tagColor = r.simulated ? BiliColors.warn : BiliColors.muted;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: BiliColors.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: BiliColors.soft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              id,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: BiliColors.muted,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  id,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: BiliColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _when(r.time),
                  style: const TextStyle(
                    fontSize: 12,
                    color: BiliColors.muted,
                  ),
                ),
                Text(
                  r.simulated
                      ? 'SIMULASI'
                      : 'ESTIMASI'
                            '${r.errorMgDl == null ? '' : ' · galat ±${r.errorMgDl!.toStringAsFixed(1)}'}',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 0.5,
                    color: tagColor,
                  ),
                ),
              ],
            ),
          ),
          Text(
            r.mgDl.toStringAsFixed(1),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w500,
              color: BiliColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
