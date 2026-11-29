import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';

/// Upload & ambil file dari Supabase Storage. Semua bucket privat, jadi
/// file dibuka lewat signed URL. File disimpan di folder `<id_pengguna>/`
/// sesuai policy storage.
class StorageService {
  StorageService._();

  static SupabaseClient get _db => Supabase.instance.client;

  static String _ext(String namaFile) => namaFile.contains('.')
      ? namaFile.split('.').last.toLowerCase()
      : 'jpg';

  static String _mime(String ext) => switch (ext) {
        'pdf' => 'application/pdf',
        'png' => 'image/png',
        _ => 'image/jpeg',
      };

  /// Upload foto KTM, kembalikan path-nya (disimpan di kolom `foto`).
  static Future<String> uploadFotoKtm(
      Uint8List bytes, String namaFile, String idPengguna) async {
    final ext = _ext(namaFile);
    final path = '$idPengguna/${DateTime.now().millisecondsSinceEpoch}.$ext';
    await _db.storage.from(SupabaseConfig.bucketFotoKtm).uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: _mime(ext)),
        );
    return path;
  }

  /// Upload dokumen panduan (PDF/JPG/PNG), kembalikan path-nya.
  static Future<String> uploadDokumen(
      Uint8List bytes, String namaFile, String idPengguna, String jenis) async {
    final ext = _ext(namaFile);
    final path =
        '$idPengguna/${jenis}_${DateTime.now().millisecondsSinceEpoch}.$ext';
    await _db.storage.from(SupabaseConfig.bucketDokumen).uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: _mime(ext)),
        );
    return path;
  }

  static Future<void> hapus(String bucket, String path) =>
      _db.storage.from(bucket).remove([path]);

  /// URL sementara (1 jam) untuk menampilkan/mengunduh file privat.
  static Future<String> urlSementara(String bucket, String path) =>
      _db.storage.from(bucket).createSignedUrl(path, 3600);
}
