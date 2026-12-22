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

  /// Galat rata-rata di data latih.
  final double? typicalErrorMgDl;
}
