# BiliCam (riset)

Prototipe pengambilan data warna kulit bayi. **Bukan alat diagnosis.**

## Alur
1. Kunci exposure dan fokus dengan torch menyala.
2. Foto tanpa torch, lalu dengan torch.
3. Cek kualitas (buram, gelap, silau, gerak).
4. Kurangi cahaya ruangan, bandingkan kulit dengan kartu putih matte.
5. Hitung fitur warna. Angka bilirubin hanya muncul kalau ada model terlatih.

## Mengumpulkan data dan melatih model
1. Perlu persetujuan etik dan persetujuan orang tua.
2. Setelah foto lolos, tekan "Simpan sebagai data latih" dan isi hasil TSB
   (atau TcB) yang diambil pada waktu yang berdekatan.
3. Tekan "Salin data latih (CSV)", simpan sebagai `data.csv`.
4. `python tools/train_model.py data.csv` (butuh numpy), lalu build ulang.

## Keterbatasan
- Semua ambang kualitas adalah tebakan awal. Setel dengan foto asli.
- White balance tidak bisa dikunci oleh plugin kamera.
- Pakai kartu yang sama dan satu tipe HP per model.
- Model linear ini titik awal. Sebelum dipakai klinis perlu validasi pada data
  terpisah, mencakup berbagai warna kulit.

## Tes
`flutter test`
