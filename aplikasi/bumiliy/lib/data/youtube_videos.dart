/// Video YouTube pilihan untuk Bunda.
///
/// Cara menambah: salin satu baris di bawah, lalu ganti isinya. `id` adalah
/// kode di tautan YouTube, misalnya youtube.com/watch?v=dcpThgCh6rQ berarti
/// 'dcpThgCh6rQ'. Pakai kanal resmi (rumah sakit, kampus, Kemenkes, IDAI) dan
/// tonton sampai habis dulu. Jangan mengunduh videonya, cukup tautannya.
library;

class YoutubeVideo {
  const YoutubeVideo(
    this.id,
    this.title,
    this.channel, {
    this.cleft = false,
    this.advanced = false,
  });

  final String id;
  final String title;
  final String channel;

  /// true = topik sumbing, false = topik bilirubin.
  final bool cleft;

  /// Materi mendalam: hanya di halaman "Video YouTube", tidak di Beranda.
  final bool advanced;

  Uri get link => Uri.https('www.youtube.com', '/watch', {'v': id});
  String get thumbnail => 'https://i.ytimg.com/vi/$id/mqdefault.jpg';
}

const youtubeVideos = [
  YoutubeVideo(
    'sk5RUhHWo_I',
    'Bayi kuning: kapan normal, kapan bahaya?',
    'Dokter Levi',
  ),
  YoutubeVideo(
    '3zYTaPi_DPU',
    'Bayi kuning, perlukah dijemur?',
    'RS Pondok Indah',
  ),
  YoutubeVideo(
    'dcpThgCh6rQ',
    'Bayi kuning, apakah benar cukup dijemur?',
    'Hermina Hospitals',
  ),
  YoutubeVideo(
    'eij2UBWEhNM',
    'Penyakit kuning pada bayi',
    'Rumah Sakit Akademik UGM',
  ),
  YoutubeVideo(
    'xQtt8Yd07_Y',
    'Kenali bibir sumbing dan celah langit-langit',
    'Hermina Hospitals',
    cleft: true,
  ),
  YoutubeVideo(
    '4ccyO4BeOkw',
    'Kenali penyebab bibir sumbing',
    'Unhas TV',
    cleft: true,
  ),
  YoutubeVideo(
    '_-JFqnBYmzc',
    'Metabolisme bilirubin (bahasa Inggris)',
    'Armando Hasudungan',
    advanced: true,
  ),
];

/// Video sesuai perhatian khusus. Dua-duanya atau belum ada: semua, selang-
/// seling supaya kedua topik terlihat di urutan awal.
List<YoutubeVideo> videosFor({required bool bilirubin, required bool cleft}) {
  final yellow = [
    for (final v in youtubeVideos)
      if (!v.cleft && !v.advanced) v,
  ];
  final lip = [
    for (final v in youtubeVideos)
      if (v.cleft && !v.advanced) v,
  ];
  if (bilirubin != cleft) return cleft ? lip : yellow;
  return [
    for (var i = 0; i < yellow.length || i < lip.length; i++) ...[
      if (i < yellow.length) yellow[i],
      if (i < lip.length) lip[i],
    ],
  ];
}
