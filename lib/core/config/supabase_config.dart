class SupabaseConfig {
  SupabaseConfig._();

  static const String url = 'https://unnbckaujqkksuljkdnx.supabase.co';

  static const String publishableKey =
      'sb_publishable_MIkJvWwp0mlyL-qZjPciSg_DEybLQON';

  // tabel
  static const String tPengguna = 'pengguna';
  static const String tLaporan = 'laporan_ktm';
  static const String tProgresPanduan = 'progres_panduan';
  static const String tDokumenPanduan = 'dokumen_panduan';
  static const String tPembayaran = 'pembayaran';
  static const String tStatusPembuatan = 'status_pembuatan_ktm';

  // bucket storage
  static const String bucketFotoKtm = 'foto-ktm';
  static const String bucketDokumen = 'dokumen-panduan';
  static const String bucketTemplate = 'template-surat';
}
