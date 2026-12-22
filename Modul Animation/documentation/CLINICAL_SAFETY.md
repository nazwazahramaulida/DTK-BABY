# Keselamatan klinis dan tampilan status

## Prinsip tampilan

- Halaman artikel dan video **tidak** menampilkan label besar "DRAFT — NEEDS CLINICAL REVIEW". Status review disimpan di
  metadata internal (`review_status` pada katalog dan JSON artikel) dan dipakai untuk mengontrol ketersediaan.
- Modul tidak mengklaim konten sudah disetujui klinis.
- Setiap halaman artikel, halaman video, dan Education Center menampilkan pesan keselamatan:
  - "Informasi ini bertujuan membantu Bunda memahami kesehatan si Kecil dan bukan merupakan diagnosis."
  - "Jika Bunda khawatir dengan kondisi si Kecil atau menemukan tanda bahaya, segera hubungi tenaga kesehatan atau kunjungi
    fasilitas kesehatan terdekat. Jika kondisi bayi tampak darurat, segera cari pertolongan di IGD."
- Setiap video ditutup kartu: informasi membantu memahami, bukan diagnosis; bila khawatir atau ada tanda bahaya, hubungi tenaga kesehatan.
- Label "Suara narasi dibuat dengan AI" tampil di pemutar artikel dan video.

## Item yang ditahan (BLOCKED, protocol-gated)

ART-C07, ART-C08, ART-C09, ART-C12, VTOP-C05, VTOP-C06, VTOP-C07, VTOP-C09 tetap ada di katalog dengan ID-nya,
berstatus `blocked`, tanpa file konten, dan tidak pernah ditampilkan. Tidak ada instruksi NAM, stent, atau pasca-operasi.

## Keputusan PIC yang diterapkan (22 Desember 2026)

| Kode | Keputusan | Penerapan |
|---|---|---|
| 5A | VTOP-C02 = penyebab & faktor risiko, VTOP-C03 = kesulitan menyusu (ID & judul tetap) | Storyboard, narasi, subtitle, audio, dan video diperbaiki; bagian jenis celah digabung ke VTOP-C01 sesuai judulnya |
| 5B | VTOP-C08: narasi "operasi perbaikan bibir/langit-langit" | Paragraf 3 disintesis ulang (profil B); istilah cheiloplasty/palatoplasty hanya di teks layar |
| 5C | Mode penelitian dipisah dari mode keluarga | ART-B10 `research_only` (tampil hanya bila host menandai peserta riset); ART-B09/B10/B12 menyatakan gambar diambil orang tua atau petugas riset sesuai protokol, bukan fitur diagnostik |
| 5D | Telapak tangan/kaki tetap di ART-B07; "tidak kuning ≠ pasti aman" | Ditambahkan di ART-B03/B06/B13/B15 dan di peta tubuh interaktif |
| 5E | "Bunda" konsisten | Satu-satunya "Anda" (ART-B07 paragraf 10) diganti dan disintesis ulang; sapaan tetap "Selamat pagi/siang/sore/malam, Bunda." |

## Batas konten yang dijaga

- Tidak ada perkiraan kadar bilirubin dari foto atau warna kulit; peta tubuh dan video menyatakan warna ilustrasi bukan acuan.
- Kuning dalam 24 jam pertama = perlu segera diperiksa (timeline interaktif, VTOP-B02, VTOP-B05).
- Tidak ada anjuran menjemur bayi atau memberi air putih/air gula (VTOP-B09 dan VTOP-B10 menampilkannya sebagai mitos).
- Tidak ada target pemberian minum atau pertumbuhan individual; grafik pertumbuhan di video berlabel ilustrasi tanpa angka.
- Kamera smartphone/Mode Penelitian tidak disajikan sebagai alat diagnosis (VTOP-B07, ART-B09/B10).
- Tidak ada DOI, URL, angka, ambang, atau protokol baru; label di video mengulang kata dari narasi dan teks layar yang sudah ada.

## Yang perlu direview tenaga kesehatan

Semua artikel (`content/articles/*/*_clinical_review_questions.md`), narasi, dan 16 video. Fokus khusus: animasi fototerapi
(pelindung mata digambarkan), alat bantu minum pada VTOP-C03/C04, ilustrasi wajah dan langit-langit pada VTOP-C01/C08,
dan daftar tanda bahaya VTOP-B05.
