import 'package:flutter/material.dart';

const _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli',
  'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

/// "12 Nov" (pendek) atau "12 November 2026" (panjang).
String formatTanggal(DateTime? d, {bool panjang = false}) {
  if (d == null) return '-';
  final b = _bulan[d.month - 1];
  return panjang ? '${d.day} $b ${d.year}' : '${d.day} ${b.substring(0, 3)}';
}

/// "14 Nov 2026" — isi input tanggal di form.
String formatTanggalInput(DateTime d) => '${formatTanggal(d)} ${d.year}';

/// "22 Nov 2026, 18.12"
String formatWaktu(DateTime d) {
  final l = d.toLocal();
  String dua(int n) => n.toString().padLeft(2, '0');
  return '${formatTanggalInput(l)}, ${dua(l.hour)}.${dua(l.minute)}';
}

/// "± 10.00"
String formatJam(TimeOfDay t) =>
    '± ${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}';

/// "Rp50.000"
String formatRupiah(int n) {
  final s = n.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return 'Rp$buf';
}

/// "840 KB" atau "1,2 MB"
String formatUkuran(int kb) => kb < 1024
    ? '$kb KB'
    : '${(kb / 1024).toStringAsFixed(1).replaceAll('.', ',')} MB';

/// Hapus spasi/strip: "0813-1234 5678" → "081312345678".
String bersihkanNomorWa(String v) => v.replaceAll(RegExp(r'[^0-9+]'), '');

/// Ubah nomor ke format internasional untuk link wa.me: 0813… → 62813…
String nomorWaInternasional(String v) {
  var n = v.replaceAll(RegExp(r'[^0-9]'), '');
  if (n.startsWith('0')) n = '62${n.substring(1)}';
  return n;
}

/// Samarkan nomor di Profil: 081312345678 → 0813-xxxx-xxxx
String samarkanNomor(String? v) {
  if (v == null || v.length < 4) return v ?? '-';
  return '${v.substring(0, 4)}-xxxx-xxxx';
}

// ---------------------------------------------------------------- validasi
String? wajib(String? v) =>
    (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null;

/// NRP ITS: 10 digit angka (sesuai constraint database).
String? validasiNrp(String? v) {
  if (v == null || v.trim().isEmpty) return 'Wajib diisi';
  if (!RegExp(r'^[0-9]{10}$').hasMatch(v.trim())) return 'NRP harus 10 digit';
  return null;
}

/// Sesuai constraint `no_whatsapp`: diawali 08 / 628 / +628.
String? validasiWhatsapp(String? v) {
  final n = bersihkanNomorWa(v ?? '');
  if (n.isEmpty) return 'Wajib diisi';
  if (!RegExp(r'^(\+62|62|0)8[0-9]{7,11}$').hasMatch(n)) {
    return 'Format: 08xxxxxxxxxx';
  }
  return null;
}

String? validasiEmail(String? v) {
  if (v == null || v.trim().isEmpty) return 'Wajib diisi';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) {
    return 'Email tidak valid';
  }
  return null;
}
