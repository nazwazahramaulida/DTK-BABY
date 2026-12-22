/// Artikel perawatan bayi umum.
///
/// Artikel bilirubin dan sumbing ada di paket `bumiliy_education`.
library;

class Article {
  const Article(
    this.id,
    this.title,
    this.category,
    this.description,
    this.readTime,
    this.headings,
    this.paragraphs,
  );

  final String id;
  final String title;
  final String category;
  final String description;
  final String readTime;
  final List<String> headings;
  final List<String> paragraphs;
}

const articles = <Article>[
  Article(
    'care',
    'Perawatan Bayi Setelah Lahir',
    'Perawatan',
    'Tips umum menjaga kenyamanan dan kesehatan bayi baru lahir.',
    '4 menit',
    ['Kebersihan', 'Pemberian makan', 'Pemantauan'],
    [
      'Cuci tangan sebelum menyentuh bayi dan jaga kebersihan perlengkapan.',
      'Berikan ASI atau asupan sesuai anjuran tenaga kesehatan dan perhatikan tanda bayi cukup minum.',
      'Ikuti jadwal kunjungan neonatal, imunisasi, dan pemantauan tumbuh kembang.',
    ],
  ),
  Article(
    'skin',
    'Perawatan Kulit Bayi',
    'Perawatan',
    'Perawatan kulit bayi yang lembut dan aman.',
    '3 menit',
    [
      'Mandi dan kebersihan',
      'Kulit kering atau iritasi',
      'Kapan berkonsultasi',
    ],
    [
      'Gunakan air hangat suam-suam kuku dan produk lembut yang sesuai untuk bayi.',
      'Hindari penggunaan produk berpewangi kuat dan hentikan produk yang menyebabkan iritasi.',
      'Konsultasikan ruam yang meluas, luka, atau disertai demam kepada tenaga kesehatan.',
    ],
  ),
  Article(
    'growth',
    'Pemantauan Tumbuh Kembang Bayi',
    'Perawatan',
    'Mengapa pemantauan rutin penting untuk si kecil.',
    '3 menit',
    ['Apa yang dipantau?', 'Catatan orang tua', 'Konsultasi'],
    [
      'Pemantauan mencakup berat badan, panjang badan, lingkar kepala, dan perkembangan sesuai usia.',
      'Catat hasil pengukuran dan perubahan pola makan atau perilaku bayi.',
      'Diskusikan hasil pengukuran dengan tenaga kesehatan; satu angka saja tidak cukup untuk menyimpulkan kondisi bayi.',
    ],
  ),
];
