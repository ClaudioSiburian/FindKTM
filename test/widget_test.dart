import 'package:flutter_findktm/core/config/supabase_config.dart';
import 'package:flutter_findktm/core/utils/format.dart';
import 'package:flutter_findktm/models/panduan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('konfigurasi Supabase terisi', () {
    expect(SupabaseConfig.url, startsWith('https://'));
    expect(SupabaseConfig.publishableKey, startsWith('sb_publishable_'));
  });

  test('format & validasi', () {
    expect(formatRupiah(50000), 'Rp50.000');
    expect(formatUkuran(840), '840 KB');
    expect(formatUkuran(1229), '1,2 MB');
    expect(validasiNrp('5026231045'), isNull);
    expect(validasiNrp('123'), isNotNull);
    expect(validasiWhatsapp('0813-1234-5678'), isNull);
    expect(nomorWaInternasional('081312345678'), '6281312345678');
  });

  test('langkah terkunci sampai langkah sebelumnya selesai', () {
    final s = StatusPanduan(selesai: {1, 2}, dokumen: {});
    expect(s.terkunci(3), isFalse);
    expect(s.terkunci(4), isTrue);
    expect(LangkahPanduan.semua.length, 6);
  });
}
