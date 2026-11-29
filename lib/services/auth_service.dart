import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';

/// Login (Email atau NRP), daftar akun, dan logout lewat Supabase Auth.
class AuthService {
  AuthService._();

  static SupabaseClient get _db => Supabase.instance.client;

  static User? get currentUser => _db.auth.currentUser;
  static String get uid => _db.auth.currentUser!.id;

  /// [emailAtauNrp] boleh berisi email atau NRP mahasiswa.
  static Future<void> login(String emailAtauNrp, String password) async {
    var email = emailAtauNrp.trim();
    if (!email.contains('@')) email = await _emailDariNrp(email);
    await _db.auth.signInWithPassword(email: email, password: password);
  }

  /// Cari email dari NRP. Butuh fungsi `email_dari_nrp` di database
  /// (supabase/migrations), karena tabel pengguna hanya bisa dibaca
  /// oleh pengguna yang sudah login.
  static Future<String> _emailDariNrp(String nrp) async {
    try {
      final res = await _db.rpc('email_dari_nrp', params: {'p_nrp': nrp});
      if (res is String && res.isNotEmpty) return res;
    } on PostgrestException {
      // fungsi belum dibuat, coba query biasa
    }
    final row = await _db
        .from(SupabaseConfig.tPengguna)
        .select('email')
        .eq('nrp', nrp)
        .maybeSingle();
    final email = row?['email'] as String?;
    if (email == null || email.isEmpty) {
      throw const AuthException(
          'NRP tidak ditemukan. Coba masuk menggunakan email.');
    }
    return email;
  }

  /// Daftar akun. Profil di tabel `pengguna` dibuat otomatis oleh trigger
  /// `saat_akun_dibuat` dari metadata di bawah.
  /// Mengembalikan true jika langsung login, false jika perlu konfirmasi email.
  static Future<bool> daftar({
    required String nama,
    required String nrp,
    required String departemen,
    required String email,
    required String noWhatsapp,
    required String password,
  }) async {
    final res = await _db.auth.signUp(
      email: email.trim(),
      password: password,
      data: {
        'nama': nama.trim(),
        'nrp': nrp.trim(),
        'departemen': departemen,
        'no_whatsapp': noWhatsapp,
      },
    );
    return res.session != null;
  }

  static Future<void> logout() => _db.auth.signOut();
}
