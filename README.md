## Kelompok 4

Repository ini dibuat untuk memenuhi tugas Mata Kuliah **Teknologi Berkembang**.

## Anggota Kelompok

1. **Muhammad Aqzhara Fathyan Khairi** — 5026241053
2. **Yustisio Priyatno** — 5026241104
3. **Claudio Huge Siburian** — 5026241112
4. **Rafi Bartie Putra Nayar** — 5026241178
5. **Athallah Hilman Hilalazka** — 5026241145
6. **Muhammad Ajie Aditya Pratama** — 5026241172
7. **Faiz Abdulhaq** — 5026241030

---
### Cara menjalankan
```bash
flutter pub get
flutter run -d chrome
```
Aplikasi terbuka di layar Login. Daftar akun dulu lewat **Daftar**.

### Layar (Figma "FindKTM Final")
| No | Layar | File |
|---|---|---|
| 1 | Login | `lib/features/auth/login_screen.dart` |
| 2 | Register | `lib/features/auth/register_screen.dart` |
| 3 | Beranda | `lib/features/beranda/beranda_screen.dart` |
| 4 | Detail Laporan | `lib/features/detail_laporan/detail_laporan_screen.dart` |
| 5, 5b | Form Laporan (Ditemukan / Hilang) | `lib/features/form_laporan/form_laporan_screen.dart` |
| 6 | Laporan Saya | `lib/features/laporan_saya/laporan_saya_screen.dart` |
| 7 | Panduan Urus KTM | `lib/features/panduan/panduan_screen.dart` |
| 7b | Unggah Dokumen | `lib/features/panduan/unggah_dokumen_screen.dart` |
| 8, 8b | Pembayaran QRIS + Memeriksa | `lib/features/pembayaran/pembayaran_screen.dart` |
| 9 | Lini Masa Progres KTM | `lib/features/progres/lini_masa_screen.dart` |
| 10 | Profil (+ Ubah Profil) | `lib/features/profil/` |
| – | BottomNav | `lib/app/main_shell.dart` |

Tampilan responsif: di HP memakai BottomNav, di layar lebar (≥ 840 px)
berubah jadi NavigationRail dan isi halaman dibatasi lebarnya.

### Tabel database (Supabase)
| Tabel | Isi |
|---|---|
| `pengguna` | profil (id_pengguna = akun auth), nama, nrp, departemen, email, no_whatsapp |
| `laporan_ktm` | laporan KTM hilang/ditemukan |
| `progres_panduan` | centang 6 langkah panduan |
| `dokumen_panduan` | file yang diunggah di langkah 3, 5, 6 (bucket `dokumen-panduan`) |
| `pembayaran` | pembayaran QRIS simulasi Rp50.000 |
| `status_pembuatan_ktm` | tahap lini masa, diisi petugas |

Baris `pengguna` dibuat otomatis oleh trigger `saat_akun_dibuat` saat user mendaftar.
Jalankan `supabase/migrations/20261128_laporan_kolom_tambahan.sql` sekali di SQL Editor
untuk kolom departemen pemilik, lokasi dititipkan, jam perkiraan, dan login pakai NRP.

