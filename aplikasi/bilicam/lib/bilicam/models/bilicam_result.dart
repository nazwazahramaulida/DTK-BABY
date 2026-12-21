// Bentuk hasil estimasi.
//
// Sengaja TIDAK ada kategori "risiko rendah/tinggi": batas tindakan bilirubin
// bergantung pada umur bayi (jam), usia gestasi, dan faktor risiko.

enum EstimateStatus { ok, noModel, outOfRange }

class BiliEstimate {
  const BiliEstimate(double this.mgDl, double this.typicalErrorMgDl)
    : status = EstimateStatus.ok;

  const BiliEstimate.unavailable(this.status)
    : mgDl = null,
      typicalErrorMgDl = null;

  final EstimateStatus status;
  final double? mgDl;
  final double? typicalErrorMgDl;

  String get message {
    switch (status) {
      case EstimateStatus.ok:
        return 'Estimasi riset: ${mgDl!.toStringAsFixed(1)} mg/dL '
            '(galat rata-rata ${typicalErrorMgDl!.toStringAsFixed(1)}).';
      case EstimateStatus.noModel:
        return 'Belum ada model terlatih, jadi tidak ada angka bilirubin.';
      case EstimateStatus.outOfRange:
        return 'Foto di luar jangkauan data latih. Tidak ada angka.';
    }
  }
}

const safetyNotice =
    'Aplikasi riset, bukan alat diagnosis. Angka normal atau tidak adanya angka '
    'BUKAN berarti bayi aman. Periksa TcB/TSB ke tenaga kesehatan. Segera cari '
    'pertolongan bila bayi tampak kuning dalam 24 jam pertama, sangat kuning, '
    'sulit dibangunkan, atau tidak mau menyusu.';
