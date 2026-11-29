import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../models/pengguna.dart';

/// Profil pengguna: ambil, ubah, hapus akun.
class PenggunaService {
  PenggunaService._();

  static SupabaseClient get _db => Supabase.instance.client;

  static Future<Pengguna?> ambilProfil(String idPengguna) async {
    final row = await _db
        .from(SupabaseConfig.tPengguna)
        .select()
        .eq('id_pengguna', idPengguna)
        .maybeSingle();
    return row == null ? null : Pengguna.fromMap(row);
  }

  static Future<void> ubahProfil(Pengguna p) async {
    await _db.from(SupabaseConfig.tPengguna).update({
      'nama': p.nama,
      'departemen': p.departemen,
      'no_whatsapp': p.noWhatsapp,
    }).eq('id_pengguna', p.idPengguna);
  }

  /// Memanggil fungsi `hapus_akun()` di database, lalu keluar.
  static Future<void> hapusAkun() async {
    await _db.rpc('hapus_akun');
    await _db.auth.signOut();
  }
}
