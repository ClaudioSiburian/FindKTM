import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../models/laporan.dart';

/// CRUD tabel `laporan_ktm`.
class LaporanService {
  LaporanService._();

  static SupabaseClient get _db => Supabase.instance.client;

  /// Naik setiap ada perubahan, supaya Beranda & Laporan Saya memuat ulang.
  static final ValueNotifier<int> revisi = ValueNotifier(0);
  static void _beriTahu() => revisi.value++;

  /// Minta semua layar yang mendengarkan untuk mengambil data terbaru.
  /// Dipakai juga saat kembali dari layar form, sebagai jaring pengaman.
  static void picuMuatUlang() => _beriTahu();

  /// Semua laporan aktif (Beranda), terbaru di atas.
  static Future<List<Laporan>> ambilLaporanAktif() async {
    final rows = await _db
        .from(SupabaseConfig.tLaporan)
        .select(Laporan.selectQuery)
        .eq('status', 'aktif')
        .order('created_at', ascending: false);
    return rows.map(Laporan.fromMap).toList();
  }

  /// Laporan milik user yang login (Laporan Saya).
  static Future<List<Laporan>> ambilLaporanSaya(String idPengguna) async {
    final rows = await _db
        .from(SupabaseConfig.tLaporan)
        .select(Laporan.selectQuery)
        .eq('id_pengguna', idPengguna)
        .order('created_at', ascending: false);
    return rows.map(Laporan.fromMap).toList();
  }

  static Future<Laporan> ambilDetail(String idLaporan) async {
    final row = await _db
        .from(SupabaseConfig.tLaporan)
        .select(Laporan.selectQuery)
        .eq('id_laporan', idLaporan)
        .single();
    return Laporan.fromMap(row);
  }

  static Future<void> tambah(Laporan laporan) async {
    await _simpan(
        laporan, (data) => _db.from(SupabaseConfig.tLaporan).insert(data));
    _beriTahu();
  }

  static Future<void> ubah(String idLaporan, Laporan laporan) async {
    await _simpan(
        laporan,
        (data) => _db
            .from(SupabaseConfig.tLaporan)
            .update(data)
            .eq('id_laporan', idLaporan));
    _beriTahu();
  }

  /// Jika kolom tambahan (departemen_pemilik, lokasi_dititipkan,
  /// jam_perkiraan) belum ada di database, simpan isinya ke `keterangan`
  /// supaya laporan tetap tersimpan.
  static Future<void> _simpan(
      Laporan l, Future<void> Function(Map<String, dynamic>) kirim) async {
    final data = l.toMap();
    try {
      await kirim(data);
    } on PostgrestException catch (e) {
      if (e.code != 'PGRST204') rethrow;
      final tambahan = [
        if (l.departemenPemilik != null) 'Departemen: ${l.departemenPemilik}',
        if (l.lokasiDititipkan != null) 'Dititipkan di: ${l.lokasiDititipkan}',
        if (l.jamPerkiraan != null) 'Perkiraan jam: ${l.jamPerkiraan}',
      ];
      for (final k in Laporan.kolomTambahan) {
        data.remove(k);
      }
      data['keterangan'] =
          [?l.keterangan, ...tambahan].where((s) => s.isNotEmpty).join('\n');
      await kirim(data);
    }
  }

  static Future<void> tandaiSelesai(String idLaporan) async {
    await _db
        .from(SupabaseConfig.tLaporan)
        .update({'status': 'selesai'}).eq('id_laporan', idLaporan);
    _beriTahu();
  }

  static Future<void> hapus(String idLaporan) async {
    await _db
        .from(SupabaseConfig.tLaporan)
        .delete()
        .eq('id_laporan', idLaporan);
    _beriTahu();
  }
}
