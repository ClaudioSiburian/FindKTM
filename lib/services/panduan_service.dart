import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../models/panduan.dart';
import 'storage_service.dart';

/// Checklist panduan, dokumen, pembayaran, dan lini masa pembuatan KTM
class PanduanService {
  PanduanService._();

  static SupabaseClient get _db => Supabase.instance.client;

  /// Naik setiap ada perubahan supaya layar Panduan memuat ulang.
  static final ValueNotifier<int> revisi = ValueNotifier(0);

  /// Minta semua layar yang mendengarkan untuk mengambil data terbaru.
  /// Dipakai juga saat kembali dari layar unggah, sebagai jaring pengaman.
  static void picuMuatUlang() => revisi.value++;

  static Future<StatusPanduan> ambilStatus(String uid) async {
    final hasil = await Future.wait([
      _db
          .from(SupabaseConfig.tProgresPanduan)
          .select('nomor_langkah, sudah_selesai')
          .eq('id_pengguna', uid),
      _db.from(SupabaseConfig.tDokumenPanduan).select().eq('id_pengguna', uid),
      _db.from(SupabaseConfig.tPembayaran).select().eq('id_pengguna', uid),
      _db
          .from(SupabaseConfig.tStatusPembuatan)
          .select('nomor_tahap, waktu_mulai')
          .eq('id_pengguna', uid),
    ]);
    final progres = hasil[0];
    final dokumen = hasil[1].map(DokumenPanduan.fromMap);
    final bayar = hasil[2];
    final tahap = hasil[3];
    return StatusPanduan(
      selesai: {
        for (final p in progres)
          if (p['sudah_selesai'] == true) (p['nomor_langkah'] as num).toInt(),
      },
      dokumen: {for (final d in dokumen) d.nomorLangkah: d},
      pembayaran: bayar.isEmpty ? null : Pembayaran.fromMap(bayar.first),
      tahap: {
        for (final t in tahap)
          (t['nomor_tahap'] as num).toInt():
              DateTime.parse(t['waktu_mulai'] as String),
      },
    );
  }

  /// Centang / hapus centang satu langkah.
  static Future<void> setLangkah(String uid, int nomor, bool selesai) async {
    final ada = await _db
        .from(SupabaseConfig.tProgresPanduan)
        .select('id_progres')
        .eq('id_pengguna', uid)
        .eq('nomor_langkah', nomor)
        .maybeSingle();
    if (ada == null) {
      await _db.from(SupabaseConfig.tProgresPanduan).insert({
        'id_pengguna': uid,
        'nomor_langkah': nomor,
        'sudah_selesai': selesai,
      });
    } else {
      await _db
          .from(SupabaseConfig.tProgresPanduan)
          .update({'sudah_selesai': selesai}).eq('id_progres', ada['id_progres']);
    }
    revisi.value++;
  }

  /// Unggah dokumen untuk satu langkah. Dokumen lama (jika ada) diganti,
  /// lalu langkahnya otomatis tercentang.
  static Future<void> unggahDokumen({
    required String uid,
    required LangkahPanduan langkah,
    required Uint8List bytes,
    required String namaFile,
    DokumenPanduan? lama,
  }) async {
    final jenis = langkah.dokumen!;
    final path =
        await StorageService.uploadDokumen(bytes, namaFile, uid, jenis.kode);
    final data = {
      'id_pengguna': uid,
      'nomor_langkah': langkah.nomor,
      'jenis_dokumen': jenis.kode,
      'nama_file': namaFile,
      'tipe_file': namaFile.split('.').last.toLowerCase(),
      'ukuran_kb': (bytes.length / 1024).ceil().clamp(1, 5120),
      'lokasi_file': path,
      'tanggal_unggah': DateTime.now().toUtc().toIso8601String(),
    };
    if (lama == null) {
      await _db.from(SupabaseConfig.tDokumenPanduan).insert(data);
    } else {
      await _db
          .from(SupabaseConfig.tDokumenPanduan)
          .update(data)
          .eq('id_dokumen', lama.idDokumen);
      await StorageService.hapus(SupabaseConfig.bucketDokumen, lama.lokasiFile);
    }
    await setLangkah(uid, langkah.nomor, true);
  }

  /// Hapus dokumen, dan hapus centang langkahnya.
  static Future<void> hapusDokumen(String uid, DokumenPanduan d) async {
    await _db
        .from(SupabaseConfig.tDokumenPanduan)
        .delete()
        .eq('id_dokumen', d.idDokumen);
    await StorageService.hapus(SupabaseConfig.bucketDokumen, d.lokasiFile);
    await setLangkah(uid, d.nomorLangkah, false);
  }

  /// URL unduhan template surat dari bucket `template-surat`.
  static Future<String> urlTemplate(String namaFile) =>
      StorageService.urlSementara(SupabaseConfig.bucketTemplate, namaFile);

  /// Simulasi pembayaran QRIS: catat pembayaran lunas. Trigger database
  /// menolak jika 6 langkah belum selesai, lalu membuat tahap pertama
  /// lini masa ("Permintaan Diproses").
  static Future<void> bayar(String uid) async {
    await _db.from(SupabaseConfig.tPembayaran).insert({
      'id_pengguna': uid,
      'status': 'lunas',
    });
    revisi.value++;
  }
}
