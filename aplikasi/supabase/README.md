# Database online (Supabase, proyek "BABY")

| Tabel | Isi |
|---|---|
| `profiles` | nama Bunda (dibuat otomatis saat daftar) |
| `children` | data bayi dan pilihan kondisi (kuning/sumbing) |
| `bilirubin_exams` | hasil bilirubin: TcB, TSB, cek kamera. Hanya angka, tanpa foto |
| `visits` | jadwal kontrol |
| `care_settings` | catatan untuk dokter, artikel tersimpan, ukuran huruf |

SQL di `migrations/` SUDAH dijalankan di proyek BABY (23 Des 2026). Jangan
dijalankan lagi, kecuali membuat proyek Supabase baru.

Alamat dan kunci publik ada di `bumiliy/lib/data/supabase_config.dart`.
Jangan pernah menaruh kunci `secret` / `service_role` atau password database
di kode maupun di GitHub.

## Setelan email

1. **Konfirmasi email.** Email bawaan Supabase hanya terkirim ke anggota tim.
   Untuk demo: Authentication > Sign In / Providers > matikan "Confirm email".
   Nyalakan lagi sebelum dipakai ibu sungguhan.
2. **Lupa kata sandi.** Aplikasi meminta kode angka. Di Authentication > Emails,
   template "Reset password", tambahkan baris:
   `Kode kamu: {{ .Token }}`
   Supaya bisa terkirim ke semua orang, pasang layanan email sendiri (SMTP).
