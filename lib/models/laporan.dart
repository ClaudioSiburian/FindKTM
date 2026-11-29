/// Satu baris tabel `laporan_ktm` (+ nama & WhatsApp pelapor dari `pengguna`).
class Laporan {
  Laporan({
    this.idLaporan,
    required this.idPengguna,
    required this.jenis,
    this.status = 'aktif',
    required this.namaPemilik,
    this.nrpPemilik,
    this.departemenPemilik,
    required this.tanggal,
    this.jamPerkiraan,
    required this.lokasi,
    this.lokasiDititipkan,
    this.keterangan,
    this.foto,
    this.createdAt,
    this.namaPelapor,
    this.waPelapor,
    this.departemenPelapor,
  });

  final String? idLaporan; // uuid
  final String idPengguna;
  final String jenis; // 'hilang' | 'ditemukan'
  final String status; // 'aktif' | 'selesai'
  final String namaPemilik;
  final String? nrpPemilik;
  final String? departemenPemilik; // kolom tambahan (lihat supabase/migrations)
  final DateTime tanggal;
  final String? jamPerkiraan; // "10:00", kolom tambahan, hanya KTM hilang
  final String lokasi;
  final String? lokasiDititipkan; // kolom tambahan, hanya KTM ditemukan
  final String? keterangan;
  final String? foto; // path file di bucket foto-ktm
  final DateTime? createdAt;
  final String? namaPelapor;
  final String? waPelapor;
  final String? departemenPelapor;

  bool get isHilang => jenis == 'hilang';
  bool get isSelesai => status == 'selesai';

  /// Departemen yang ditampilkan di kartu KTM.
  String? get departemen =>
      departemenPemilik ?? (isHilang ? departemenPelapor : null);

  static const String selectQuery =
      '*, pengguna(nama, no_whatsapp, departemen)';

  /// Kolom tambahan yang belum tentu ada di database lama.
  static const List<String> kolomTambahan = [
    'departemen_pemilik',
    'lokasi_dititipkan',
    'jam_perkiraan',
  ];

  factory Laporan.fromMap(Map<String, dynamic> m) {
    final p = m['pengguna'] as Map<String, dynamic>?;
    return Laporan(
      idLaporan: m['id_laporan'] as String?,
      idPengguna: m['id_pengguna'] as String,
      jenis: m['jenis'] as String,
      status: (m['status'] as String?) ?? 'aktif',
      namaPemilik: (m['nama_pemilik_ktm'] as String?) ?? '-',
      nrpPemilik: m['nrp_pemilik_ktm'] as String?,
      departemenPemilik: m['departemen_pemilik'] as String?,
      tanggal: DateTime.parse(m['tanggal'] as String),
      jamPerkiraan: (m['jam_perkiraan'] as String?)?.substring(0, 5),
      lokasi: (m['lokasi'] as String?) ?? '-',
      lokasiDititipkan: m['lokasi_dititipkan'] as String?,
      keterangan: m['keterangan'] as String?,
      foto: m['foto'] as String?,
      createdAt: m['created_at'] == null
          ? null
          : DateTime.parse(m['created_at'] as String),
      namaPelapor: p?['nama'] as String?,
      waPelapor: p?['no_whatsapp'] as String?,
      departemenPelapor: p?['departemen'] as String?,
    );
  }

  /// Data untuk insert/update (tanpa kolom otomatis & hasil join).
  Map<String, dynamic> toMap() => {
        'id_pengguna': idPengguna,
        'jenis': jenis,
        'status': status,
        'nama_pemilik_ktm': namaPemilik,
        'nrp_pemilik_ktm': nrpPemilik,
        'tanggal': tanggal.toIso8601String().substring(0, 10),
        'lokasi': lokasi,
        'keterangan': keterangan,
        'foto': foto,
        'departemen_pemilik': departemenPemilik,
        'lokasi_dititipkan': lokasiDititipkan,
        'jam_perkiraan': jamPerkiraan,
      };
}
