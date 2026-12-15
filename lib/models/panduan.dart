// Data untuk alur Panduan Urus KTM → Pembayaran → Lini Masa.

/// Jenis dokumen (enum `jenis_dokumen` di database).
enum JenisDokumen {
  suratPolisi('surat_polisi', 'Surat kehilangan polisi'),
  formulirPermohonan('formulir_permohonan', 'Formulir Permohonan'),
  suratPernyataan('surat_pernyataan', 'Surat Pernyataan');

  const JenisDokumen(this.kode, this.label);
  final String kode;
  final String label;

  static JenisDokumen dariKode(String k) =>
      values.firstWhere((e) => e.kode == k);
}

/// Satu langkah checklist (6 langkah, sesuai constraint progres_panduan).
class LangkahPanduan {
  const LangkahPanduan({
    required this.nomor,
    required this.judul,
    this.dokumen,
    this.templateUnduhan = const [],
    this.keterangan,
  });

  final int nomor;
  final String judul;

  /// Jika terisi, langkah ini diselesaikan dengan mengunggah dokumen.
  final JenisDokumen? dokumen;

  /// Nama file template di bucket `template-surat` (langkah 4).
  final List<(String label, String file)> templateUnduhan;
  final String? keterangan;

  static const List<LangkahPanduan> semua = [
    LangkahPanduan(nomor: 1, judul: 'Ajukan surat di SIAKAD'),
    LangkahPanduan(nomor: 2, judul: 'Urus surat kehilangan di polsek'),
    LangkahPanduan(
      nomor: 3,
      judul: 'Unggah surat kehilangan polisi',
      dokumen: JenisDokumen.suratPolisi,
    ),
    LangkahPanduan(
      nomor: 4,
      judul: 'Unduh template surat Dirpendik',
      keterangan: 'Isi kedua template, lalu unggah di langkah 5 dan 6.',
      templateUnduhan: [
        ('Unduh Formulir Permohonan', 'formulir_permohonan.docx'),
        ('Unduh Surat Pernyataan', 'surat_pernyataan.docx'),
      ],
    ),
    LangkahPanduan(
      nomor: 5,
      judul: 'Unggah formulir permohonan',
      dokumen: JenisDokumen.formulirPermohonan,
      keterangan:
          'Isi template yang sudah diunduh, tanda tangani, lalu foto atau pindai dan unggah.',
    ),
    LangkahPanduan(
      nomor: 6,
      judul: 'Unggah surat pernyataan',
      dokumen: JenisDokumen.suratPernyataan,
      keterangan:
          'Isi template yang sudah diunduh, tanda tangani, lalu foto atau pindai dan unggah.',
    ),
  ];
}

/// Baris tabel `dokumen_panduan`.
class DokumenPanduan {
  DokumenPanduan({
    required this.idDokumen,
    required this.nomorLangkah,
    required this.jenis,
    required this.namaFile,
    required this.tipeFile,
    required this.ukuranKb,
    required this.lokasiFile,
  });

  final String idDokumen;
  final int nomorLangkah;
  final JenisDokumen jenis;
  final String namaFile;
  final String tipeFile;
  final int ukuranKb;
  final String lokasiFile;

  factory DokumenPanduan.fromMap(Map<String, dynamic> m) => DokumenPanduan(
        idDokumen: m['id_dokumen'] as String,
        nomorLangkah: (m['nomor_langkah'] as num).toInt(),
        jenis: JenisDokumen.dariKode(m['jenis_dokumen'] as String),
        namaFile: m['nama_file'] as String,
        tipeFile: m['tipe_file'] as String,
        ukuranKb: (m['ukuran_kb'] as num).toInt(),
        lokasiFile: m['lokasi_file'] as String,
      );
}

/// Baris tabel `pembayaran`.
class Pembayaran {
  Pembayaran({required this.nominal, required this.status, this.waktuBayar});

  final int nominal;
  final String status; // 'menunggu' | 'lunas'
  final DateTime? waktuBayar;

  bool get lunas => status == 'lunas';

  factory Pembayaran.fromMap(Map<String, dynamic> m) => Pembayaran(
        nominal: (m['nominal'] as num).toInt(),
        status: m['status'] as String,
        waktuBayar: m['waktu_bayar'] == null
            ? null
            : DateTime.parse(m['waktu_bayar'] as String),
      );
}

/// Tahap pembuatan KTM di Lini Masa (5 tahap, diperbarui petugas).
class TahapKtm {
  const TahapKtm(this.nomor, this.nama, this.keterangan);

  final int nomor;
  final String nama;
  final String keterangan;

  static const List<TahapKtm> semua = [
    TahapKtm(1, 'Permintaan Diproses', 'Sedang berjalan'),
    TahapKtm(2, 'Dokumen Diverifikasi',
        'Petugas memeriksa dokumen yang diunggah'),
    TahapKtm(3, 'Data KTM Disiapkan', 'Data disiapkan untuk pencetakan'),
    TahapKtm(4, 'KTM Dicetak', 'KTM baru dalam proses cetak'),
    TahapKtm(5, 'KTM Selesai Dibuat', 'dan bisa diambil di tempat'),
  ];
}

/// Ringkasan semua data panduan milik satu pengguna.
class StatusPanduan {
  StatusPanduan({
    required this.selesai,
    required this.dokumen,
    this.pembayaran,
    this.tahap = const {},
  });

  /// Nomor langkah yang sudah dicentang.
  final Set<int> selesai;
  final Map<int, DokumenPanduan> dokumen; // per nomor langkah
  final Pembayaran? pembayaran;

  /// nomor tahap → waktu mulai.
  final Map<int, DateTime> tahap;

  int get jumlahSelesai => selesai.length;
  bool get semuaSelesai => selesai.length >= LangkahPanduan.semua.length;
  bool get lunas => pembayaran?.lunas ?? false;

  /// Langkah terkunci jika langkah sebelumnya belum selesai.
  bool terkunci(int nomor) => nomor > 1 && !selesai.contains(nomor - 1);
}
